{
  lib,
  stdenvNoCC,
  fetchurl,
}:

# The server Herdr's desktop app runs its terminals in. Not in nixpkgs (the
# `herdr` there, like herdrdev/herdr-nix, is the older TUI with its own
# server). The release binary is static, so there is nothing to patch.
#
# It sees it lives under /nix/store and reports itself as package-managed,
# so the app never tries to update it in place.
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "herdr-core";
  version = "0.1.15";

  # Versions and hashes: https://releases.herdr.dev/core/latest.json
  src = fetchurl {
    url = "https://releases.herdr.dev/core/${finalAttrs.version}/herdr-core-linux-x86_64.tar.gz";
    hash = "sha256-77sTgto9UFPLIMYMFmpi7DTnPYKZl3+x9avtKN3sjWY=";
  };

  sourceRoot = ".";
  dontBuild = true;

  installPhase = ''
    runHook preInstall
    install -Dm755 herdr-core $out/bin/herdr-core
    # The upstream installer adds the short name too
    ln -s herdr-core $out/bin/hc
    runHook postInstall
  '';

  meta = {
    description = "Server that runs terminals and coding agents for the Herdr app";
    homepage = "https://github.com/herdrdev/herdr-core";
    license = lib.licenses.asl20;
    mainProgram = "herdr-core";
    platforms = [ "x86_64-linux" ]; # upstream also ships aarch64, untested here
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
})
