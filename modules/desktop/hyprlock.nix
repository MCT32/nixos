{
  flake.modules.nixos.hyprlock =
    {
      config,
      lib,
      ...
    }:
    let
      cfg = config.os.desktop.hyprlock;
    in
    {
      options.os.desktop.hyprlock.enable = lib.mkEnableOption "Hyprlock";

      config = lib.mkIf cfg.enable {
        home-manager.users.sethh = {
          programs.hyprlock = {
            enable = true;

            settings = {
              # TODO: Make part of OS option
              auth.fingerprint.enabled = true;

              general.hide_cursor = true;
            };
          };

          wayland.windowManager.hyprland = {
            settings = {
              bind =
                let
                  inherit (lib.generators) mkLuaInline;

                  # TODO: Import from hyprland-binds, might need a helper file
                  mkCommandBind = key: app: {
                    _args = [
                      (mkLuaInline "\"SUPER + ${key}\"")
                      (mkLuaInline "hl.dsp.exec_cmd(\"${app}\")")
                      { }
                    ];
                  };
                in
                [
                  (mkCommandBind "backspace" "hyprlock")
                ];
            };
          };

          stylix.targets.hyprlock.image.enable = false;
        };
      };
    };
}
