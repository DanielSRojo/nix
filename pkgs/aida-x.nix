{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  pkg-config,
  python3,
  alsa-lib,
  libGL,
  libX11,
  libXcursor,
  libXext,
  libXrandr,
}:

# Not in nixpkgs. Upstream is a DPF plugin, so one build produces every format:
# LV2, VST3, CLAP, VST2 and a standalone JACK app.
#
# Unlike NAM, which reads .nam captures, AIDA-X reads RTNeural .json models --
# the two model libraries are separate and neither reads the other's files.
# AIDA-X also carries its own cabinet IR loader, so it is a whole chain in one
# plugin rather than needing a convolver after it.
stdenv.mkDerivation (finalAttrs: {
  pname = "aida-x";
  version = "1.1.0";

  src = fetchFromGitHub {
    owner = "AidaDSP";
    repo = "aida-x";
    tag = finalAttrs.version;
    # DPF, RTNeural, FFTConvolver, r8brain, dr_libs and DPF-Widgets are all
    # vendored as submodules and all header-only, so there is nothing to
    # unbundle against nixpkgs.
    fetchSubmodules = true;
    hash = "sha256-qBoUojQDp7a5MrdIvbXmhcTuYIRPNwAaQ/ascTZ7NRI=";
  };

  nativeBuildInputs = [
    cmake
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

  # libjack is deliberately absent: DPF's standalone dlopens libjack.so.0 by
  # soname at runtime rather than linking it, and services.pipewire.jack
  # provides it.

  postPatch = ''
    patchShebangs modules/dpf/utils
  '';

  # The vendored RTNeural still declares cmake_minimum_required below 3.5,
  # which CMake 4 refuses outright.
  cmakeFlags = [ (lib.cmakeFeature "CMAKE_POLICY_VERSION_MINIMUM" "3.5") ];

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

  meta = {
    description = "Amp model player for AI-trained neural captures of guitar gear";
    homepage = "https://github.com/AidaDSP/aida-x";
    license = lib.licenses.gpl3Plus;
    mainProgram = "AIDA-X";
    platforms = lib.platforms.linux;
  };
})
