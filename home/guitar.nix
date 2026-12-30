{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.local.guitar;

  aida-x = pkgs.callPackage ../pkgs/aida-x.nix { };

  # What pw-jack does, built in so launchers get it too: these find PipeWire's
  # libjack instead of looking for a JACK server.
  withPipewireJack =
    package:
    pkgs.symlinkJoin {
      inherit (package) name;
      paths = [ package ];
      nativeBuildInputs = [ pkgs.makeWrapper ];
      postBuild = ''
        rm -rf $out/bin
        for program in ${package}/bin/*; do
          makeWrapper "$program" "$out/bin/$(basename "$program")" \
            --prefix LD_LIBRARY_PATH : ${pkgs.pipewire.jack}/lib
        done
      '';
    };
in
{
  options.local.guitar.enable = lib.mkEnableOption "guitar practice, amp modelling and recording tools";

  config = lib.mkIf cfg.enable {
    home.packages =
      with pkgs;
      [
        # Required by TuxGuitar
        fluidsynth
        soundfont-fluid
        neural-amp-modeler-lv2 # amp captures
        qpwgraph # patchbay
        ir-lv2
        alsa-scarlett-gui # 48V, Air and Inst switches on the 2i2, without amixer

        mpv

        # Source separation
        demucs-rs

        solfege # ear training
      ]
      ++ map withPipewireJack [
        tuxguitar # Guitar Pro files
        lingot # chromatic tuner
        hydrogen # drum machine for backing beats

        guitarix # standalone amp and cab modeller
        carla # plugin host

        # neural-amp-modeler-lv2 has no cabinet, and most .nam captures of an amp head
        # sound fizzy without an IR. NeuralRack loads both; ir-lv2 convolves for the rest.
        neuralrack

        # TONE3000 takes only A2 .nam files; older WaveNet captures (e.g. in
        # ~/Music/nam/models) load only in neural-amp-modeler-lv2 and NeuralRack.
        tone3000

        # RTNeural .json models, not .nam. Not in nixpkgs.
        aida-x

        ardour # DAW; native JACK, so it lands on PipeWire's JACK layer directly
        reaper # DAW; unfree, see the predicate in modules/unfree.nix
        klick # metronome
        sonic-visualiser # spectrogram and pitch track
      ];

    # Upstream's install.sh copies these into ~/.config, which a derivation cannot
    # do. The plugin's own saved presets live in the parent directory.
    xdg.configFile."TONE3000/Presets/Factory".source =
      "${pkgs.tone3000}/share/tone3000/factory-presets";
  };
}
