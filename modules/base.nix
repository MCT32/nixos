{ config, ... }:
{
  flake.modules.nixos.base.imports = with config.flake.modules.nixos; [
    custom-packages
    hyprland
    nix
    steam
    tailscale
  ];
}
