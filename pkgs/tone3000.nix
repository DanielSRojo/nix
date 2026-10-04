{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  makeDesktopItem,
  copyDesktopItems,
  alsa-lib,
  fontconfig,
  libX11,
  curl,
  glib,
}:

# Not in nixpkgs. Upstream ships only prebuilt release tarballs -- the source is
# MIT on GitHub, but building it means pulling JUCE and its submodules, so
# this repackages the official x86_64 binaries instead.
#
# The draw over neural-amp-modeler-lv2 is the browser: this one fetches captures
# and IRs from tone3000.com inside the plugin window, so picking a tone happens
# while playing rather than by downloading .nam files by hand beforehand.
stdenv.mkDerivation (finalAttrs: {
  pname = "tone3000";
  version = "0.0.11";

  src = fetchurl {
    url = "https://github.com/tone-3000/tone3000-plugin/releases/download/v${finalAttrs.version}/TONE3000-v${finalAttrs.version}-linux-x64.tar.gz";
    hash = "sha256-0W38+KAHdJ9nItgqnN2FNeETSQLq53P5LDOcgT79kYU=";
  };

  nativeBuildInputs = [
    autoPatchelfHook
    copyDesktopItems
  ];

  # Only what the ELFs actually declare as NEEDED; everything else is dlopened.
  # FreeType is linked statically since 0.0.11, so it no longer appears here.
  buildInputs = [
    alsa-lib
    fontconfig
    libX11
    stdenv.cc.cc.lib
  ];

  # JUCE dlopens libcurl (and, from the standalone and CLAP, libgio) by soname
  # rather than linking it, so neither appears in NEEDED and autoPatchelf
  # cannot infer them. glibc resolves a dlopen against the RUNPATH of the
  # object that calls it, so these have to land on the plugin .so files too --
  # without curl the plugin loads and plays audio but cannot download tones.
  #
  # appendRunpaths rather than runtimeDependencies: the latter is applied only
  # when the ELF is a dynamic executable (auto-patchelf.py gates it on
  # file_is_dynamic_executable), so it reaches the standalone and silently skips
  # every .so -- which is precisely the case that matters here.
  #
  # getLib because several of these default to a non-library output: plain
  # ${curl} is the -bin output, which has no lib/ at all.
  #
  # Before 0.0.11 the UI was a WebKitGTK webview and this also needed gtk3,
  # libsoup_3, webkitgtk_4_1 and glib-networking (plus GIO_EXTRA_MODULES);
  # the native JUCE UI port dropped all of that.
  appendRunpaths = map (p: "${lib.getLib p}/lib") [
    curl # native HTTPS for the tone downloads
    glib
  ];

  dontBuild = true;

  # install.sh is for FHS distros: it probes `ldconfig -p` (which does not
  # enumerate the store) and then shells out to apt/dnf/pacman/zypper, so it
  # reports every dependency missing here. The copies below are what it would
  # have done, minus the dependency handling that Nix already covers.
  installPhase = ''
    runHook preInstall

    mkdir -p $out/lib/{lv2,vst3,clap}

    cp -r TONE3000.lv2 $out/lib/lv2/
    cp -r TONE3000.vst3 $out/lib/vst3/
    install -Dm755 TONE3000.clap $out/lib/clap/TONE3000.clap
    install -Dm755 TONE3000 $out/bin/TONE3000
    install -Dm644 tone3000.png \
      $out/share/icons/hicolor/512x512/apps/tone3000.png

    # The installer copies these into ~/.config/TONE3000/Presets/Factory, which
    # a derivation cannot write to. They are linked into place from home.nix.
    mkdir -p $out/share/tone3000/presets
    cp factory-presets/*.t3kpreset $out/share/tone3000/presets/

    runHook postInstall
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "tone3000";
      desktopName = "TONE3000";
      comment = "Play NAM captures and IRs straight from TONE3000";
      exec = "TONE3000";
      icon = "tone3000";
      categories = [
        "AudioVideo"
        "Audio"
        "Music"
      ];
      startupWMClass = "TONE3000";
    })
  ];

  meta = {
    description = "Neural capture and IR player with a built-in TONE3000 model browser";
    homepage = "https://www.tone3000.com/plugin";
    downloadPage = "https://github.com/tone-3000/tone3000-plugin";
    license = lib.licenses.mit;
    mainProgram = "TONE3000";
    platforms = [ "x86_64-linux" ]; # upstream also ships aarch64, untested here
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
})
