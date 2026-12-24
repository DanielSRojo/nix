{ pkgs, ... }:

{
  services = {
    # Required by Guitarix, Carla, and other guitar software
    pipewire.jack.enable = true;

    # The stock 1024-frame quantum is ~21ms each way, which is audible when
    # playing through an amp sim. 256 is ~5ms and still safe for desktop audio.
    # Clients that want tighter buffers can negotiate down to min-quantum.
    pipewire.extraConfig.pipewire."92-low-latency"."context.properties" = {
      "default.clock.quantum" = 256;
      "default.clock.min-quantum" = 64;
    };

    # WirePlumber suspends an ALSA device after 5s idle. Waking the 2i2 back
    # up takes a noticeable moment and can pop, so the first note after a
    # pause got lost or clicked. The Scarlett stays open; nothing else changes.
    pipewire.wireplumber.extraConfig."51-scarlett-no-suspend"."monitor.alsa.rules" = [
      {
        matches = [ { "node.name" = "~alsa_.*Focusrite_Scarlett.*"; } ];
        actions.update-props."session.suspend-timeout-seconds" = 0;
      }
    ];

    # The COSMIC module turns this on. It re-applies a nice/ionice profile to
    # every matching process on exec and again every 60s, and applying one also
    # resets the scheduling policy to SCHED_OTHER. That is what kept knocking
    # PipeWire's data loop out of RT a few minutes after boot, and it does the
    # same to any thread rtkit promotes -- DAW and plugin-host audio threads, a
    # browser's audio thread -- since "pipewire" in its config means every
    # PipeWire client. Games lose its small nice boost; gamemode renices them
    # instead, in gaming.nix.
    system76-scheduler.enable = false;
  };

  # headsetcontrol talks to the Arctis 7+ over hidraw, which is root-only by
  # default -- without these rules it finds the headset and then fails with
  # "Could not open device". The binary itself is in home/gaming.nix.
  services.udev.packages = [ pkgs.headsetcontrol ];

  # Real rlimits let PipeWire take RT directly instead of asking rtkit for it.
  # Applies at login, not at rebuild.
  security.rtkit.enable = true;
  security.pam.loginLimits = [
    {
      domain = "@audio";
      item = "rtprio";
      type = "-";
      value = "95";
    }
    {
      domain = "@audio";
      item = "memlock";
      type = "-";
      value = "unlimited";
    }
  ];

  # lilv's built-in default is ~/.lv2:/usr/local/lib/lv2:/usr/lib/lv2, none of
  # which exist here, so with LV2_PATH unset a host finds nothing at all -- not
  # Guitarix's gx_* plugins, not NAM, not AIDA-X. useUserPackages puts them in
  # the per-user profile, so that is the path that matters; the other two are
  # for anything installed system-wide or dropped in by hand.
  environment.sessionVariables.LV2_PATH = [
    "/home/dsrojo/.lv2"
    "/etc/profiles/per-user/dsrojo/lib/lv2"
    "/run/current-system/sw/lib/lv2"
  ];
}
