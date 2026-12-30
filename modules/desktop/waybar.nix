{
  flake.modules.nixos.waybar =
    { lib, config, ... }:
    let
      cfg = config.os.desktop.waybar;
    in
    {
      options.os.desktop.waybar.enable = lib.mkEnableOption "Waybar";

      config = lib.mkIf cfg.enable {
        home-manager.users.sethh = {
          programs = {
            waybar = {
              enable = true;

              settings = {
                mainBar = {
                  layer = "bottom";
                  position = "top";
                  height = 30;
                  # TODO: Add pomodoro timer
                  # TODO: Add unread emails
                  modules-left = [
                    "hyprland/workspaces"
                    # TODO: Configure after binds
                    "hyprland/submap"
                  ];
                  modules-center = [ "clock" ];
                  modules-right = [
                    "wireplumber"
                    "bluetooth"
                    "network"
                    "battery"
                    "tray"
                  ];

                  clock = {
                    format = "{:%H:%M %a %d %b}";
                  };

                  network = {
                    format-wifi = "{essid} ({signalStrength}%)  ";
                    format-ethernet = "{ipaddr}/{cidr}";
                    format-disconnected = "";
                  };
                  battery = {
                    interval = 60;
                    states = {
                      warning = 30;
                      critical = 15;
                    };
                    format = "{capacity}% {icon} ";
                    format-icons = {
                      default = [
                        "󰂎"
                        "󰁺"
                        "󰁻"
                        "󰁼"
                        "󰁽"
                        "󰁾"
                        "󰁿"
                        "󰂀"
                        "󰂁"
                        "󰂂"
                        "󰁹"
                      ];
                      charging = [
                        "󰢟"
                        "󰢜"
                        "󰂆"
                        "󰂇"
                        "󰂈"
                        "󰢝"
                        "󰂉"
                        "󰢞"
                        "󰂊"
                        "󰂋"
                        "󰂅"
                      ];
                    };
                  };
                  "hyprland/workspaces" = {
                    format = "{icon}";
                    format-icons = {
                      "browser" = "󰖟 ";
                      "discord" = " ";
                      "music" = "󰝚 ";
                    }
                    // lib.optionalAttrs config.os.gaming.steam.enable {
                      "steam" = "󰓓 ";
                    };
                    persistent-workspaces = {
                      "browser" = [ ];
                      "discord" = [ ];
                      "music" = [ ];
                    }
                    // lib.optionalAttrs config.os.gaming.steam.enable {
                      "steam" = [ ];
                    };
                  };
                };
              };

              # TODO: Continue styling
              style = ''
                * {
                  color: @base05;
                  font-family: "FiraCode", "Symbols Nerd Font", monospace;
                  font-weight: bold;
                }

                window#waybar {
                  all:unset;
                  background: @base01;
                }

                .modules-left {
                }

                .modules-center {
                }

                .modules-right {
                }

                #workspaces,
                #clock,
                #wireplumber,
                #bluetooth,
                #network,
                #battery,
                #tray {
                }

                #workspaces button {
                  padding: 0;
                  border-radius: 0;
                }

                #workspaces button.active {
                  background: @base02;
                }
              '';
            };
          };

          stylix.targets.waybar = {
            addCss = false;
          };
        };
      };
    };
}
