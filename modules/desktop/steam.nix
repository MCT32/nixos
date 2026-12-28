{
  flake.modules.nixos.steam =
    { config, lib, pkgs, ... }:
    let
      cfg = config.os.gaming.steam;
    in
    {
      options.os.gaming.steam.enable = lib.mkEnableOption "Steam";

      config = lib.mkIf cfg.enable {
        programs = {
          steam = {
            enable = true;

            # Enable millennium
            package = pkgs.steamWithMillennium;

            # Allow streaming
            remotePlay.openFirewall = true;
            # Allow transfering games
            localNetworkGameTransfers.openFirewall = true;

            # Optimised game profile
            gamescopeSession.enable = true;

            # For configuring proton prefixes
            # TODO: Explore configuring declaritively
            protontricks.enable = true;

            # GE sometimes provides better compatibility
            # TODO: Add more versions of GE declaritively
            extraCompatPackages = with pkgs; [
              proton-ge-bin
              proton-rtsp-bin
            ];
          };

          # Optimised game profile
          gamemode.enable = true;
          # Fixes window issues, especially for older games
          # TODO: Consider enabling for all games
          gamescope.enable = true;
        };

        preservation.preserveAt.${config.persistance.root}.users.sethh.directories = [
          # Stean state and games
          ".local/share/Steam"
          ".steam"

          # Shader cache
          ".cache/mesa_shader_cache"
          ".cache/nvidia"

          # TODO: Add game specific saves if needed
        ];

        # Home manager
        home-manager.users.sethh = {
          programs = {
            steam = {
              config = {
                enable = true;

                # Notifications from the app wropper
                notifications = true;

                # Close steam when settings are changed
                onSteamRunning = "close";

                # Default to proton experimental
                defaultCompatTool = "proton_experimental";

                # Use bits/s
                displayRatesAsBits = true;

                # Create desktop entries for games
                desktopEntries.enable = false;

                # Game configs
                apps = {
                  # VRChat
                  "438100" = {
                    name = "VRChat";
                    compatTool = pkgs.proton-rtsp-bin;
                  };
                };
              };

              # TODO: Pick a theme
              # theme = pkgs.millenniumThemes.space;

              millenniumConfig = {
                # TODO: Set theme conditions

                # Plugin configs
                plugins = {
                  global_launch_options.config = {
                    globalLaunchOptions = "mangohud %command%";
                    excludedGameIds = "";
                  };
                };
              };

              # plugins = with pkgs.millenniumPlugins; [
              plugins = [
                # Enabling stuff like mangohud globally
                # TODO: Change if this gets merged
                # https://github.com/BlafKing/steam-global-launch-options/pull/7
                # And the package gets updated upstream
                # https://github.com/re1n0/nixos-millennium/blob/master/pkgs/millennium-plugins/global-launch-options.nix
                (pkgs.callPackage ../../pkgs/millennium-plugins/global-launch-options.nix { })
                pkgs.millenniumPlugins.non-steam-playtimes # TODO: Try syncing after setting up syncthing
                pkgs.millenniumPlugins.protondb
                pkgs.millenniumPlugins.size-on-disk
              ];
            };

            mangohud = {
              enable = true;
              settings = {
                gpu_stats = true;
                cpu_stats = true;

                vram = true;
                ram = true;
                swap = true;

                fps = true;
                frametime = true;
              };
            };
          };
        };
      };
    };
}
