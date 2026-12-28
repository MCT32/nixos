{
  lib,
  mkProtonBinDerivation,
  # proton-bin-update-script,
  fetchzip,
  steamDisplayName ? null,
}:
assert
  steamDisplayName == null
  || throw "proton-rtsp-bin: The `steamDisplayName` interface has been changed to an attribute, which is overridable using `overrideAttrs`.";

mkProtonBinDerivation (finalAttrs: {
  # Can be overridden to alter the display name in steam
  # This could be useful if multiple versions should be installed together
  steamDisplayName = "RTSP-Proton";

  pname = "proton-rtsp-bin";
  version = "proton-rtsp-11.0-20260609-4";

  variants = {
    "x86_64-linux" = {
      toolName = "${finalAttrs.version}";
      src = fetchzip {
        url = "https://github.com/SpookySkeletons/proton-rtsp/releases/download/${finalAttrs.version}/${finalAttrs.version}.tar.gz";
        hash = "sha256-ENLAPkz6PhqBpGibwjnWJE8NEnUnmoM81IuPQB9Ufoc=";
      };
    };
  };

  /*
    We use the created releases, and not the tags, for the update script as nix-update loads releases.atom
    that contains both. Sometimes upstream pushes the tags but the GitHub releases don't get created due to
    CI errors. Last time this happened was on 8-33, where a tag was created but no releases were created.
    As of 2024-03-13, there have been no announcements indicating that the CI has been fixed, and thus
    we avoid nix-update-script and use our own update script instead.
    See: <https://github.com/NixOS/nixpkgs/pull/294532#issuecomment-1987359650>
  */
  # TODO: Get updates working
  # passthru.updateScript = proton-bin-update-script {
  #   latestVersionCommand = ''
  #     curl -fsSL "https://api.github.com/repos/SpookySkeletons/proton-rtsp/releases" \
  #       | jq -er 'map(select(.prerelease == false)) | .[0].tag_name'
  #   '';
  # };

  meta = {
    description = ''
      Compatibility tool for Steam Play based on Wine and additional components.

      (This is intended for use in the `programs.steam.extraCompatPackages` option only.)
    '';
    homepage = "https://github.com/SpookySkeletons/proton-rtsp";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [
      MCT32
    ];
  };
})
