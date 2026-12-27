{
  flake.modules.nixos.steam =
    { config, pkgs, ... }:
    {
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
          ];
        };

        # Optimised game profile
        gamemode.enable = true;
        # Fixes window issues, especially for older games
        # TODO: Consider enabling for all games
        gamescope.enable = true;
      };

      environment.systemPackages = with pkgs; [
        # TODO: Configure mangohud
        # TODO: Enable for all games
        mangohud
      ];

      preservation.preserveAt.${config.persistance.root}.users.sethh.directories = [
        # Stean state and games
        ".local/share/Steam"
        ".steam"

        # Shader cache
        ".cache/mesa_shader_cache"
        ".cache/nvidia"

        # TODO: Add game specific saves if needed
      ];
    };

  flake.modules.homeManager.steam =
    { pkgs, ... }:
    {
      programs.steam = {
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
          desktopEntries.enable = true;
        };

        # TODO: Pick a theme
        # Will not work until this PR is merged into unstable
        # https://nixpkgs-tracker.ocfox.me/?pr=605340
        # theme = pkgs.millenniumThemes.space;

        millenniumConfig = {
          # TODO: Set theme conditions
          # TODO: Declaritively set global launch options if the plugin is made to use the configuration API
          # https://github.com/BlafKing/steam-global-launch-options/issues/6
        };

        # plugins = with pkgs.millenniumPlugins; [
        plugins = [
          # Enabling stuff like mangohud globally
          # TODO: Change if this gets merged
          # https://github.com/BlafKing/steam-global-launch-options/pull/7
          # And the package gets updated upstream
          # https://github.com/re1n0/nixos-millennium/blob/master/pkgs/millennium-plugins/global-launch-options.nix
          (pkgs.callPackage ../../pkgs/millennium-plugins/global-launch-options.nix {})
          pkgs.millenniumPlugins.protondb
        ];
      };
    };
}
