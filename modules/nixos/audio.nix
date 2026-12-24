{ pkgs, ... }:

{
  services = {
    # Required by Guitarix, Carla, and other guitar software
    pipewire.jack.enable = true;

    # WirePlumber suspends an ALSA device after 5s idle. Waking the 2i2 back
    # up takes a noticeable moment and can pop, so the first note after a
    # pause got lost or clicked. The Scarlett stays open; nothing else changes.
    pipewire.wireplumber.extraConfig."51-scarlett-no-suspend"."monitor.alsa.rules" = [
      {
        matches = [ { "node.name" = "~alsa_.*Focusrite_Scarlett.*"; } ];
        actions.update-props."session.suspend-timeout-seconds" = 0;
      }
    ];
  };

  # headsetcontrol talks to the Arctis 7+ over hidraw, which is root-only by
  # default -- without these rules it finds the headset and then fails with
  # "Could not open device". The binary itself is in home/gaming.nix.
  services.udev.packages = [ pkgs.headsetcontrol ];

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
