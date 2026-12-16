# Configs for all hosts
{
  inputs,
  outputs,
  ...
}:
{
  imports = [
    inputs.home-manager.nixosModules.home-manager
    inputs.stylix.nixosModules.stylix
    ./fish.nix
    ./locale.nix
    ./sops.nix
    ./stylix.nix
    ./tailscale.nix
  ]
  ++ (builtins.attrValues outputs.nixosModules);

  users.mutableUsers = false;

  services.udisks2.enable = true;

  # Home manager global stuff
  home-manager = {
    useGlobalPkgs = true; # TODO: What about user packages?

    extraSpecialArgs = {
      # TODO: What does this do
      inherit inputs outputs;
    };

    sharedModules = [
      inputs.sops-nix.homeManagerModules.sops
    ];
  };

  nixpkgs = {
    config = {
      allowUnfree = true;
    };

    overlays = [ inputs.nur.overlays.default ];
  };

  nixpkgs.config.permittedInsecurePackages = [
    "fspy-1.0.3"
  ];

  nix.settings = {
    extra-substituters = [ "https://grimoire.cachix.org/" ];
    extra-trusted-public-keys = [ "grimoire.cachix.org-1:5Y9dQ9wk9z4BsOnkv9t8ULcsnnaJ1zSMnzOd1dV5QbA=" ];
  };

  # Enable ssh
  services.openssh = {
    enable = true;
    settings.PasswordAuthentication = false;
  };

  # Cloudflare DNS
  networking.nameservers = [
    "1.1.1.1"
    "1.0.0.1"
  ];

  system.stateVersion = "25.11";
}
