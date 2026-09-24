{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  makeWrapper,
  makeDesktopItem,
  copyDesktopItems,
  alsa-lib,
  fontconfig,
  freetype,
  libX11,
  curl,
  glib-networking,
  gtk3,
  libsoup_3,
  webkitgtk_4_1,
}:

# Not in nixpkgs. Upstream ships only prebuilt release tarballs -- the source is
# MIT on GitHub, but building it means pulling JUCE plus a bundled web UI, so
# this repackages the official x86_64 binaries instead.
#
# The draw over neural-amp-modeler-lv2 is the browser: this one fetches captures
# and IRs from tone3000.com inside the plugin window, so picking a tone happens
# while playing rather than by downloading .nam files by hand beforehand.
stdenv.mkDerivation (finalAttrs: {
  pname = "tone3000";
  version = "0.0.9";

  src = fetchurl {
    url = "https://github.com/tone-3000/tone3000-plugin/releases/download/v${finalAttrs.version}/TONE3000-v${finalAttrs.version}-linux-x64.tar.gz";
    hash = "sha256-PiP7Y5ZfMQg0CQwcrgNX6gsnnPwU1pgOO+sLe1pUtUY=";
  };

  nativeBuildInputs = [
    autoPatchelfHook
    copyDesktopItems
    makeWrapper
  ];

  # Only what the ELFs actually declare as NEEDED; everything else is dlopened.
  buildInputs = [
    alsa-lib
    fontconfig
    freetype
    libX11
    stdenv.cc.cc.lib
  ];

  # JUCE dlopens the UI and networking stack by soname rather than linking it,
  # so none of this appears in NEEDED and autoPatchelf cannot infer it. glibc
  # resolves a dlopen against the RUNPATH of the object that calls it, so these
  # have to land on the plugin .so files too -- without them the plugin loads,
  # runs audio, and paints a black window, the exact failure upstream's README
  # warns about.
  #
  # appendRunpaths rather than runtimeDependencies: the latter is applied only
  # when the ELF is a dynamic executable (auto-patchelf.py gates it on
  # file_is_dynamic_executable), so it reaches the standalone and silently skips
  # every .so -- which is precisely the case that matters here.
  #
  # getLib because several of these default to a non-library output: plain
  # ${curl} is the -bin output, which has no lib/ at all.
  #
  # webkitgtk_4_1 is the only option left: the plugin falls back to the 4.0 ABI,
  # but nixpkgs removed webkitgtk_4_0 in favour of the libsoup3 build.
  appendRunpaths = map (p: "${lib.getLib p}/lib") [
    curl # native HTTPS for the tone downloads
    glib-networking # GIO TLS backend behind libsoup
    gtk3
    libsoup_3
    webkitgtk_4_1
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

  # glib-networking supplies the GIO TLS backend that libsoup -- and so every
  # https call the webview makes -- resolves through. It is loaded as a module
  # from a directory rather than by soname, so RUNPATH does not reach it and it
  # has to arrive through the environment.
  #
  # --prefix, not --set-default: a desktop session normally sets
  # GIO_EXTRA_MODULES already (dconf and gvfs under COSMIC), and --set-default
  # is a no-op whenever the variable is non-empty. That leaves libsoup with no
  # TLS backend and the UI reports "Couldn't make a secure connection to
  # TONE3000", which looks like a network or clock fault rather than a missing
  # module. Prefixing keeps the session's own modules working.
  #
  # Only the standalone can be wrapped. Hosted in a DAW the plugin inherits the
  # host's environment, so the same variable has to reach the host -- see the
  # GIO_EXTRA_MODULES session variable in configuration.nix.
  postFixup = ''
    wrapProgram $out/bin/TONE3000 \
      --prefix GIO_EXTRA_MODULES : ${glib-networking}/lib/gio/modules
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
