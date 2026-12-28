{ self, ... }:
{
  flake.overlays.custom = final: prev:
  let
    mkProtonBinDerivation = final.callPackage
      "${final.path}/pkgs/build-support/proton/mk-proton-bin-derivation.nix"
      { };
  in
  {
    proton-rtsp-bin = final.callPackage ../../pkgs/proton-rtsp-bin.nix { inherit mkProtonBinDerivation; };
  };

  flake.modules.nixos.custom-packages = {
    nixpkgs.overlays = [ self.overlays.custom ];
  };
}
