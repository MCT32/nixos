{
  lib,
  stdenv,
  pnpm,
  pnpmConfigHook,
  fetchPnpmDeps,
  nodejs,
  fetchFromGitHub,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "global_launch_options";
  version = "1.1.0";
  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "MCT32";
    repo = "steam-global-launch-options";
    rev = "68bc3ee";
    hash = "sha256-5rMCOQKLdcRVrDR8Orh52McyXOF/6wlj/EAxBaniUd4=";
  };

  nativeBuildInputs = [
    pnpm
    pnpmConfigHook
    nodejs
  ];

  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs)
      pname
      version
      src
      ;
    fetcherVersion = 4;
    hash = "sha256-QJ0W8byw8nPw93ddPEiNk8Z6sl2GM5ZpsNP/hIRu2Xc=";
  };

  buildPhase = ''
    runHook preBuild

    pnpm build

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out/.millennium/

    cp -r .millennium/Dist $out/.millennium
    cp plugin.json $out
    cp README.md $out
    cp LICENSE $out

    runHook postInstall
  '';

  meta = {
    description = "A plugin that automatically applies custom launch options globally across all your Steam games.";
    homepage = "https://github.com/BlafKing/steam-global-launch-options";
    changelog = "https://github.com/BlafKing/steam-global-launch-options/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ MCT32 ];
    mainProgram = "global_launch_options";
    platforms = lib.platforms.all;
  };
})
