{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
}:

# Not in nixpkgs. Upstream's own flake builds from source with Bun and a
# rust-overlay toolchain, which misses the binary cache and makes the first
# rebuild long; this repackages the official release binary instead.
#
# The binary is a `bun build --compile` executable: the bundled JS lives in an
# ELF `.bun` section, so it survives autoPatchelf setting the interpreter (it
# only links glibc), but stripping would drop the payload.
stdenv.mkDerivation (finalAttrs: {
  pname = "omp";
  version = "18.8.7";

  src = fetchurl {
    url = "https://github.com/can1357/oh-my-pi/releases/download/v${finalAttrs.version}/omp-linux-x64";
    hash = "sha256-uH+YNaCs27gbu62Cc6otmZtgiiCFmEIalYTP/rMTmoo=";
  };

  dontUnpack = true;
  dontBuild = true;
  dontStrip = true;

  nativeBuildInputs = [ autoPatchelfHook ];

  installPhase = ''
    runHook preInstall
    install -Dm755 $src $out/bin/omp
    runHook postInstall
  '';

  meta = {
    description = "Coding agent with the IDE wired in";
    homepage = "https://omp.sh";
    downloadPage = "https://github.com/can1357/oh-my-pi/releases";
    license = lib.licenses.mit;
    mainProgram = "omp";
    platforms = [ "x86_64-linux" ]; # upstream also ships aarch64, untested here
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
})
