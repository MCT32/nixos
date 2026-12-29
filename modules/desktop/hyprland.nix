{
  flake.modules.nixos.hyprland =
    {
      config,
      osConfig,
      lib,
      ...
    }:
    let
      cfg = config.os.desktop.hyprland;
    in
    {
      options.os.desktop.hyprland.enable = lib.mkEnableOption "Hyprland";

      config = lib.mkIf cfg.enable {
        programs.hyprland = {
          enable = true;
          xwayland.enable = true;
        };

        home-manager.users.sethh = {
          imports = [
            ../../home/sethh/features/desktop/common

            ../../home/sethh/features/desktop/hyprland/hyprlock.nix
            ../../home/sethh/features/desktop/hyprland/hyprpaper.nix
            ../../home/sethh/features/desktop/hyprland/mako.nix
            ../../home/sethh/features/desktop/hyprland/screenshot.nix
            ../../home/sethh/features/desktop/hyprland/waybar.nix
          ];

          wayland.windowManager.hyprland = {
            enable = true;

            systemd.enable = true;

            configType = "lua";

            settings = {
              config = {
                general = {
                  gaps_in = 0;
                  gaps_out = 0;

                  border_size = 1;
                };

                decoration = {
                  blur.passes = 3;
                };

                animations.enabled = false;
              };

              # TODO: Fix monitors module
              # monitor = map (m: {
              #   output = m.name;
              #   mode = "${toString m.width}x${toString m.height}@${toString m.refreshRate},${m.position}";
              #   inherit (m) scale;
              #   disabled = !m.enabled;
              # }) config.monitors;

              on = {
                _args = [
                  "hyprland.start"
                  (lib.generators.mkLuaInline (
                    "function()\n"
                    + builtins.concatStringsSep "\n" (
                      [
                        "hl.exec_cmd(\"waybar\")"
                        "hl.exec_cmd(\"discord\", {workspace = \"name:discord silent\"})"
                        # TODO: Use XDG for browser
                        "hl.exec_cmd(\"librewolf\", {workspace = \"name:browser silent\"})"
                        "hl.exec_cmd(\"tidal-hifi\", {workspace = \"name:music silent\"})"
                      ]
                      ++ lib.optionals config.os.gaming.steam.enable [
                        "hl.exec_cmd(\"steam\", {workspace = \"name:steam silent\"})"
                      ]
                    )
                    + "\nend"
                  ))
                ];
              };

              window_rule = [
                {
                  match.class = "^(discord)$";
                  workspace = "name:discord";
                  no_initial_focus = true;
                }
                {
                  match.class = "^(librewolf)$";
                  workspace = "name:browser";
                }
                {
                  match.class = "^(tidal-hifi)$";
                  workspace = "name:music";
                }
              ]
              ++ lib.optionals config.os.gaming.steam.enable [
                {
                  match.class = "^(steam)$";
                  workspace = "name:steam";
                  no_initial_focus = true;
                }
              ];
            };
          };
        };
      };
    };
}
