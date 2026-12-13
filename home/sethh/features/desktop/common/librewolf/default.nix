{
  config,
  lib,
  pkgs,
  ...
}:
# TODO: Clean up; split into subconfigs and use functions
let
  containers = {
    entertainment = {
      color = "red";
      icon = "chill";
      id = 1;
    };
  };
in
{
  imports = [
    ./style
  ];

  programs.librewolf = {
    enable = true;

    profiles = {
      default = {
        extensions = {
          force = true;

          packages = with pkgs.nur.repos.rycee.firefox-addons; [
            ublock-origin # TODO: Configure settings
            sidebery # TODO: Configure settings
            tridactyl # TODO: Configure settings
            multi-account-containers # TODO: Configure settings
            cookie-autodelete # TODO: Configure settings
            sponsorblock # TODO: Configure settings
            enhancer-for-youtube # TODO: Configure settings
            keepassxc-browser # TODO: Configure settings
          ];

          settings = {
            "@testpilot-containers".settings = {
              "siteContainerMap@@_www.youtube.com" = {
                userContextId = toString containers.entertainment.id;
                neverAsk = false;
                hostname = "www.youtube.com";
              };
              "siteContainerMap@@_youtu.be" = {
                userContextId = toString containers.entertainment.id;
                neverAsk = false;
                hostname = "youtu.be";
              };
            };

            "CookieAutoDelete@kennydo.com".settings = {
              state = builtins.toJSON {
                settings = {
                  # Clear cookies by default
                  activeMode = {
                    name = "activeMode";
                    value = true;
                  };
                  # Enable container support
                  contextualIdentities = {
                    name = "contextualIdentities";
                    value = true;
                  };
                  contextualIdentitiesAutoRemove = {
                    name = "contextualIdentitiesAutoRemove";
                    value = true;
                  };
                };

                lists = {
                  "firefox-container-${toString containers.entertainment.id}" = [
                    {
                      expression = "*.youtube.com";
                      listType = "WHITE";
                      storeId = "firefox-container-${toString containers.entertainment.id}";
                    }
                    {
                      expression = "*.google.com";
                      listType = "WHITE";
                      storeId = "firefox-container-${toString containers.entertainment.id}";
                    }
                  ];
                };
              };
            };
          };
        };

        settings = {
          # Must be whitelisted in HTTPS-Only exceptions, cant be done declaritively
          "browser.startup.homepage" = "http://hal9000/";

          # Disable cookie clearing, handled by extension instead
          "privacy.clearOnShutdown_v2.cookiesAndStorage" = false;
          "privacy.clearOnShutdown.cookies" = false;

          # Allows extensions to automatically be enabled declaritively
          "extensions.autoDisableScopes" = 0;
        };

        containersForce = true;
        inherit containers;
      };
    };
  };

  stylix.targets.librewolf = {
    profileNames = [ "default" ];

    colorTheme.enable = true;
  };
}
