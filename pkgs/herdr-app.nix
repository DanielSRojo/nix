{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  makeWrapper,
  makeDesktopItem,
  copyDesktopItems,
  libxcb,
  libxkbcommon,
  libGL,
  vulkan-loader,
  wayland,
  herdr-core,
}:

# Herdr's desktop app, from the herdr.dev release tarball. Not in nixpkgs;
# building from source needs pinned Rust and Zig toolchains plus vendored
# submodules.
#
# The app replaces itself only when `herdr-app.svg` sits beside its binary
# (src/update.rs, find_root), so installing the binary under bin/ and the
# icon under share/ is what keeps its updater off the read-only store.
stdenv.mkDerivation (finalAttrs: {
  pname = "herdr-app";
  version = "0.1.10";

  # Versions and hashes: https://releases.herdr.dev/app/latest.json. Its
  # `core_min` is the oldest herdr-core this release accepts.
  src = fetchurl {
    url = "https://releases.herdr.dev/app/${finalAttrs.version}/herdr-app-linux-x86_64.tar.gz";
    hash = "sha256-re8P6rEpyE2N5NlReWKb8pfnaCLTDg1eacJirSMs4zo=";
  };

  sourceRoot = "herdr-app";
  dontBuild = true;

  nativeBuildInputs = [
    autoPatchelfHook
    makeWrapper
    copyDesktopItems
  ];

  # Linked directly
  buildInputs = [
    libxcb
    libxkbcommon
    stdenv.cc.cc.lib # libgcc_s
  ];

  # dlopened at startup, so autoPatchelf can't see them
  runtimeDependencies = [
    libGL # libEGL
    vulkan-loader
    wayland
  ];

  desktopItems = [
    (makeDesktopItem {
      name = "herdr-app";
      desktopName = "Herdr";
      comment = "Terminals and coding agents that keep running";
      exec = "herdr-app";
      icon = "herdr-app";
      categories = [ "Development" ];
      startupWMClass = "herdr-app";
    })
  ];

  installPhase = ''
    runHook preInstall
    install -Dm755 herdr-app $out/bin/herdr-app
    install -Dm644 herdr-app.svg $out/share/icons/hicolor/scalable/apps/herdr-app.svg
    runHook postInstall
  '';

  # Finds the core on PATH; a launch from the COSMIC launcher may not carry
  # the profile, so put the matching core first.
  postFixup = ''
    wrapProgram $out/bin/herdr-app --prefix PATH : ${lib.makeBinPath [ herdr-core ]}
  '';

  meta = {
    description = "Desktop app for terminals and coding agents";
    homepage = "https://herdr.dev";
    downloadPage = "https://github.com/herdrdev/herdr-app";
    license = lib.licenses.asl20;
    mainProgram = "herdr-app";
    platforms = [ "x86_64-linux" ]; # upstream also ships aarch64, untested here
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
})
