{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.local.guitar;

  aida-x = pkgs.callPackage ../pkgs/aida-x.nix { };
in
{
  options.local.guitar.enable = lib.mkEnableOption "guitar practice, amp modelling and recording tools";

  config = lib.mkIf cfg.enable {
    home.packages = with pkgs; [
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

      # neural-amp-modeler-lv2 has no cabinet, and most .nam captures of an amp head
      # sound fizzy without an IR. NeuralRack loads both; ir-lv2 convolves for the rest.
      neuralrack
      ir-lv2

      # TONE3000 takes only A2 .nam files; older WaveNet captures (e.g. in
      # ~/Music/nam/models) load only in neural-amp-modeler-lv2 and NeuralRack.
      tone3000

      # RTNeural .json models, not .nam. Not in nixpkgs.
      aida-x
      alsa-scarlett-gui # 48V, Air and Inst switches on the 2i2, without amixer

      ardour # DAW; native JACK, so it lands on PipeWire's JACK layer directly
      reaper # DAW; unfree, see the predicate in modules/nixos/nix.nix

      mpv
      klick # metronome
      sonic-visualiser # spectrogram and pitch track

      # Source separation
      demucs-rs

      solfege # ear training
    ];

    # Upstream's install.sh copies these into ~/.config, which a derivation cannot
    # do. The plugin's own saved presets live in the parent directory.
    xdg.configFile."TONE3000/Presets/Factory".source =
      "${pkgs.tone3000}/share/tone3000/factory-presets";
  };
}
