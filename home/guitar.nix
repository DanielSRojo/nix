{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.local.guitar;

  # Bound once: referenced both as a package and for its factory presets below.
  tone3000 = pkgs.callPackage ../pkgs/tone3000.nix { };
in
{
  options.local.guitar.enable = lib.mkEnableOption "guitar practice, amp modelling and recording tools";

  config = lib.mkIf cfg.enable {
    home.packages = with pkgs; [
      # --- Guitar ---------------------------------------------------------------
      tuxguitar # Guitar Pro files
      lingot # chromatic tuner
      hydrogen # drum machine for backing beats

      # Required by TuxGuitar
      fluidsynth
      soundfont-fluid

      guitarix # standalone amp and cab modeller
      carla # plugin host
      neural-amp-modeler-lv2 # amp captures
      qpwgraph # patchbay

      # neural-amp-modeler-lv2 is the model player alone -- its only ports are
      # input, output and quality. Most .nam captures are of the amp head into
      # a load box, so they need a cabinet IR after them or they sound like a
      # fizzy buzzsaw. NeuralRack loads the .nam and the IR in one plugin;
      # ir-lv2 is the general-purpose convolver for everything else.
      neuralrack
      ir-lv2

      # Browses and fetches tones from tone3000.com inside the plugin window.
      # Takes only A2-architecture .nam files; older WaveNet captures (e.g. in
      # ~/Music/nam/models) load only in neural-amp-modeler-lv2 and NeuralRack.
      tone3000

      # Neural captures too, but a separate model format from NAM's: RTNeural
      # .json rather than .nam. Built here because it is not in nixpkgs.
      (callPackage ../pkgs/aida-x.nix { })
      alsa-scarlett-gui # 48V, Air and Inst switches on the 2i2, without amixer

      # --- Recording --------------------------------------------------------------
      ardour # DAW; native JACK, so it lands on PipeWire's JACK layer directly
      reaper # DAW; unfree, see the predicate in modules/nixos/nix.nix

      # --- Practice-along --------------------------------------------------------
      mpv
      klick # metronome
      sonic-visualiser # spectrogram and pitch track

      # Source separation
      demucs-rs

      # --- Theory ----------------------------------------------------------------
      solfege # ear training
    ];

    # --- TONE3000 presets --------------------------------------------------------
    # The tarball's install.sh copies these into ~/.config/TONE3000/Presets/Factory,
    # which a derivation cannot write to, so link them from the store instead. The
    # plugin's own saved presets go in the parent directory and stay untouched.
    xdg.configFile."TONE3000/Presets/Factory".source = "${tone3000}/share/tone3000/presets";
  };
}
