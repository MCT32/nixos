{
  flake.modules.nixos.steam =
    { pkgs, ... }:
    {
      programs = {
        steam = {
          enable = true;

          remotePlay.openFirewall = true;
          #   dedicatedServer.openFirewall = true;

          gamescopeSession.enable = true;

          protontricks.enable = true;

          extraCompatPackages = with pkgs; [
            proton-ge-bin
          ];
        };

        gamemode.enable = true;
        gamescope.enable = true;
      };

      environment.systemPackages = with pkgs; [
        protonup-qt
        # TODO: Configure mangohud
        mangohud
      ];

      preservation.preserveAt.${config.persistance.root}.users.sethh.directories = [
        ".local/share/Steam"
        ".steam"

        # Shader cache
        ".cache/mesa_shader_cache"
        ".cache/nvidia"

        # TODO: Add games
      ];
    };
}
