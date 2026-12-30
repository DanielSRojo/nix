{ pkgs, ... }:

{
  boot = {
    loader = {
      systemd-boot.enable = true;
      efi.canTouchEfiVariables = true;
      systemd-boot.configurationLimit = 10;
    };
    kernelPackages = pkgs.linuxPackages_latest;

    # Required for autologin race condition (greetd before GPU)
    initrd.kernelModules = [ "amdgpu" ];
  };

  # The systemd initrd is the default since 26.05, so bootvine can show
  # the boot from the initrd without enabling it here.
  services.bootvine.enable = true;

  # No swap partition: compressed swap in RAM, never touching the SSD.
  zramSwap.enable = true;

  # Anything that ignores SIGTERM holds shutdown for the full stop timeout,
  # 90s by default -- the zellij server and cosmic-settings both have, one
  # after the other. 10s is plenty for anything that does shut down cleanly.
  # The system manager covers the login session scope, the user manager the
  # app scopes a terminal or launcher runs in.
  systemd.settings.Manager.DefaultTimeoutStopSec = "10s";
  systemd.user.settings.Manager.DefaultTimeoutStopSec = "10s";
}
