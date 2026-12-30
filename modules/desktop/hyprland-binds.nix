{
  flake.modules.nixos.hyprland-binds =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      home-manager.users.sethh.wayland.windowManager.hyprland = {
        # Ensure lua
        configType = "lua";

        settings = {
          # TODO: Remove after migrating grim and hyprlock
          mod = {
            _var = "SUPER";
          };

          # TODO: Consider experimenting with submaps
          bind =
            let
              inherit (lib.generators) mkLuaInline;

              mkBindWithFlags = key: dispatcher: flags: {
                _args = [
                  (mkLuaInline key)
                  (mkLuaInline dispatcher)
                  flags
                ];
              };

              mkBind = key: dispatcher: (mkBindWithFlags key dispatcher { });
              mkLockedBind = key: dispatcher: (mkBindWithFlags "\"${key}\"" dispatcher { locked = true; });
              mkLockedRepeatingBind =
                key: dispatcher:
                (mkBindWithFlags "\"${key}\"" dispatcher {
                  locked = true;
                  repeating = true;
                });

              mkSuperBind = key: dispatcher: (mkBind "\"SUPER + ${key}\"" dispatcher);
              mkShiftSuperBind = key: dispatcher: (mkSuperBind "SHIFT + ${key}" dispatcher);

              mkCommandBind = key: app: (mkSuperBind key "hl.dsp.exec_cmd(\"${app}\")");

              mkWorkspaceBinds = key: workspace: [
                (mkSuperBind key "hl.dsp.focus({workspace = \"${workspace}\"})")
                (mkShiftSuperBind key "hl.dsp.window.move({workspace = \"${workspace}\"})")
              ];
            in
            [
              # Applications
              # TODO: Dont hardcode
              (mkCommandBind "Q" "${pkgs.kitty}/bin/kitty")
              # TODO: Dont hardcode
              (mkCommandBind "E" "${pkgs.kitty}/bin/kitty ${pkgs.yazi}/bin/yazi")
              (mkCommandBind "R" "${pkgs.rofi}/bin/rofi -show drun")

              (mkSuperBind "C" "hl.dsp.window.close()")
              # TODO: Replace with hyprshutdown
              (mkSuperBind "M" "hl.dsp.exit()")
              (mkSuperBind "V" "hl.dsp.window.float()")
              (mkSuperBind "P" "hl.dsp.window.pseudo()")
              (mkSuperBind "J" "hl.dsp.layout(\"togglesplit\")")
              (mkSuperBind "F" "hl.dsp.window.fullscreen()")

              # Focus
              (mkSuperBind "left" "hl.dsp.focus({direction = \"left\"})")
              (mkSuperBind "right" "hl.dsp.focus({direction = \"right\"})")
              (mkSuperBind "up" "hl.dsp.focus({direction = \"up\"})")
              (mkSuperBind "down" "hl.dsp.focus({direction = \"down\"})")

              # Mouse
              (mkSuperBind "mouse:272" "hl.dsp.window.drag()")
              (mkSuperBind "mouse:273" "hl.dsp.window.resize()")

              # Media keys
              (mkLockedRepeatingBind "XF86AudioRaiseVolume" "hl.dsp.exec_cmd(\"wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+\")")
              (mkLockedRepeatingBind "XF86AudioLowerVolume" "hl.dsp.exec_cmd(\"wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%-\")")
              (mkLockedBind "XF86AudioMute" "hl.dsp.exec_cmd(\"wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle\")")
              (mkLockedBind "XF86AudioMicMute" "hl.dsp.exec_cmd(\"wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle\")")
              (mkLockedRepeatingBind "XF86MonBrightnessUp" "hl.dsp.exec_cmd(\"brightnessctl -e4 -n2 set 5%+\")")
              (mkLockedRepeatingBind "XF86MonBrightnessDown" "hl.dsp.exec_cmd(\"brightnessctl -e4 -n2 set 5%-\")")
            ]
            ++ builtins.concatLists [
              # Workspaces
              (mkWorkspaceBinds "A" "name:browser")
              (mkWorkspaceBinds "D" "name:discord")
              (mkWorkspaceBinds "T" "name:music")
              (lib.optionals config.os.gaming.steam.enable (mkWorkspaceBinds "S" "name:steam"))
              # Numbered workspaces
              (builtins.concatLists (
                builtins.genList (i: mkWorkspaceBinds "code:1${toString i}" (toString (i + 1))) 9
              ))
            ];
        };
      };
    };
}
