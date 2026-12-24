{ pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../../modules/nixos/nix.nix
    ../../modules/nixos/boot.nix
    ../../modules/nixos/networking.nix
    ../../modules/nixos/desktop.nix
    ../../modules/nixos/audio.nix
    ../../modules/nixos/low-latency.nix
    ../../modules/nixos/gaming.nix
  ];

  networking.hostName = "bluebox";

  local.audio.lowLatency.enable = true;

  time.timeZone = "Europe/Madrid";
  i18n.defaultLocale = "en_GB.UTF-8";
  i18n.extraLocaleSettings.LC_MONETARY = "es_ES.UTF-8";
  console.keyMap = "us";

  services.displayManager.autoLogin = {
    enable = true;
    user = "dsrojo";
  };

  # Steam library on the secondary SSD. `nofail` lets the system still boot
  # even if the disk is absent instead of dropping to an emergency shell.
  fileSystems."/mnt/games" = {
    device = "/dev/disk/by-uuid/ddb125c6-9ea7-4e2b-8942-e51b1b3ddaeb";
    fsType = "ext4";
    options = [
      "defaults"
      "noatime"
      "nofail"
    ];
  };

  # WD My Cloud on the LAN, `Public` share, guest access. Automounted on first
  # access rather than at boot, so a sleeping or unplugged drive never holds
  # up boot or wifi, and released again after 10 idle minutes.
  fileSystems."/mnt/mycloud" = {
    device = "//192.168.0.25/Public";
    fsType = "cifs";
    options = [
      "guest"
      "uid=1000"
      "gid=100"
      "noauto"
      "nofail"
      "_netdev"
      "x-systemd.automount"
      "x-systemd.idle-timeout=600"
      "x-systemd.mount-timeout=10s"
    ];
  };

  # --- Containers ------------------------------------------------------------
  virtualisation.podman.enable = true;

  # --- Users ------------------------------------------------------------
  users.users.dsrojo = {
    isNormalUser = true;
    description = "Daniel S. Rojo";
    shell = pkgs.fish;
    extraGroups = [
      "wheel"
      "networkmanager"
      "audio" # picks up the rtprio and memlock limits from low-latency.nix
    ];
  };

  # --- System toolchain ------------------------------------------------------

  # Bare minimum for home-manager or a shell to be able to do anything useful.
  # Everything else lives in home/.
  environment.systemPackages = with pkgs; [
    git
    gcc # nvim-treesitter compiles its parsers with cc
    gnumake
    curl
    unzip
    pciutils
    usbutils
  ];

  # Pins state-migration behaviour. Do not bump!
  system.stateVersion = "26.05";
}
