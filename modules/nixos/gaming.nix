{ pkgs, ... }:

{
  # NT sync primitives in the kernel rather than emulated by wineserver.
  # Proton picks it up on its own when /dev/ntsync exists; it cuts CPU
  # overhead and stutter in games that lean on those locks.
  boot.kernelModules = [ "ntsync" ];

  hardware = {
    graphics.enable = true;
    # Required by Steam and most Proton prefixes
    graphics.enable32Bit = true;
  };

  programs = {
    # --- Steam -----------------------------------------------------------------
    steam.enable = true;
    # Opens the ports Remote Play needs. Harmless when unused.
    steam.remotePlay.openFirewall = true;
    # Shows up as a compatibility tool in each game's Properties > Compatibility.
    # Usually ahead of Valve's Proton on fixes and codecs, and it uses ntsync
    # (see boot.kernelModules) when the device is there.
    steam.extraCompatPackages = [ pkgs.proton-ge-bin ];

    # For `gamescope -W 2560 -H 1440 -f -- %command%` as a launch option: fixes
    # games that pick the wrong resolution or monitor, and adds a frame limiter
    # and FSR upscaling.
    gamescope.enable = true;

    # Needs the system daemon and its polkit rules, so it cannot live in home.nix.
    gamemode.enable = true;
    # gamemode leaves priorities alone unless told how far to go; this is
    # nice -10, which also replaces what system76-scheduler used to give games.
    gamemode.settings.general.renice = 10;
  };
}
