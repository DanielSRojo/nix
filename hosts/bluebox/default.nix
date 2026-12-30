{ pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../../modules/nixos/nix.nix
    ../../modules/nixos/boot.nix
    ../../modules/nixos/networking.nix
    ../../modules/nixos/desktop.nix
    ../../modules/nixos/low-latency.nix
    ../../modules/nixos/gaming.nix
    ../../modules/nixos/guitar.nix
    ../../modules/nixos/server
  ];

  networking.hostName = "bluebox";

  local.audio.lowLatency.enable = true;
  local.gaming.enable = true;
  local.guitar.enable = true;

  local.server = {
    enable = true;
    immich.enable = true;
    navidrome.enable = true;
    jellyfin.enable = true;
  };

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
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAF/Yi4lNORvtsSPgr8idJ7j+kGaEmaMSLx47h/rua0d" # max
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
