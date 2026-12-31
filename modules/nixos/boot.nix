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

  # cosmic-settings ignores SIGTERM and held shutdown for the full 90s. Both the
  # system and user managers need the shorter timeout.
  systemd.settings.Manager.DefaultTimeoutStopSec = "10s";
  systemd.user.settings.Manager.DefaultTimeoutStopSec = "10s";
}
