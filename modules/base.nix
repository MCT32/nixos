{ config, ... }:
{
  flake.modules.nixos.base.imports = with config.flake.modules.nixos; [
    custom-packages
    hyprland
    hyprland-binds
    hyprlock
    nix
    steam
    stylix
    tailscale
    waybar
  ];
}
