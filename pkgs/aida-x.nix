{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  copyDesktopItems,
  makeDesktopItem,
  pkg-config,
  python3,
  alsa-lib,
  libGL,
  libjack2,
  libX11,
  libXcursor,
  libXext,
  libXrandr,
}:

# Not in nixpkgs. Reads RTNeural .json models, not NAM's .nam, and includes its
# own cabinet IR loader.
stdenv.mkDerivation (finalAttrs: {
  pname = "aida-x";
  version = "1.1.1";

  src = fetchFromGitHub {
    owner = "AidaDSP";
    repo = "aida-x";
    tag = finalAttrs.version;
    # The submodules are all header-only, so there is nothing to unbundle.
    fetchSubmodules = true;
    hash = "sha256-enMxNO6fxnevksXhQxJxNUjRH7KPDQJ2ls10a86IORg=";
  };

  nativeBuildInputs = [
    cmake
    copyDesktopItems
    pkg-config
    python3 # DPF generates Files.cpp with utils/res2c.py
  ];

  buildInputs = [
    alsa-lib
    libGL
    libX11
    libXcursor
    libXext
    libXrandr
  ];

  postPatch = ''
    patchShebangs modules/dpf/utils
  '';

  # The vendored RTNeural still declares cmake_minimum_required below 3.5,
  # which CMake 4 refuses outright.
  cmakeFlags = [ (lib.cmakeFeature "CMAKE_POLICY_VERSION_MINIMUM" "3.5") ];

  # Upstream ships no desktop entry, so launchers would not list the standalone.
  desktopItems = [
    (makeDesktopItem {
      name = "aida-x";
      desktopName = "AIDA-X";
      comment = "Amp model player";
      exec = "AIDA-X";
      categories = [
        "AudioVideo"
        "Audio"
      ];
    })
  ];

  # Upstream's CMake defines no install target; DPF drops everything in bin/.
  installPhase = ''
    runHook preInstall

    mkdir -p $out/lib/{lv2,vst3,clap,vst}

    cp -r bin/AIDA-X.lv2 $out/lib/lv2/
    cp -r bin/AIDA-X.vst3 $out/lib/vst3/
    cp bin/AIDA-X.clap $out/lib/clap/
    cp bin/AIDA-X-vst2.so $out/lib/vst/
    install -Dm755 bin/AIDA-X $out/bin/AIDA-X

    runHook postInstall
  '';

  # The standalone dlopens libjack.so.0. This rpath is the fallback:
  # home/guitar.nix puts PipeWire's libjack on LD_LIBRARY_PATH, which wins.
  postFixup = ''
    patchelf --add-rpath ${lib.getLib libjack2}/lib $out/bin/AIDA-X
  '';

  meta = {
    description = "Amp model player for AI-trained neural captures of guitar gear";
    homepage = "https://github.com/AidaDSP/aida-x";
    license = lib.licenses.gpl3Plus;
    mainProgram = "AIDA-X";
    platforms = lib.platforms.linux;
  };
})
