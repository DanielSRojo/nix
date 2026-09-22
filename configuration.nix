{ lib, pkgs, ... }:

{
  # --- Unfree ----------------------------------------------------------------

  nixpkgs.config.allowUnfreePredicate =
    pkg:
    builtins.elem (lib.getName pkg) [
      "steam"
      "steam-unwrapped"
      "claude-code"
      "obsidian"
    ];

  # --- Boot ------------------------------------------------------------------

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

  # --- Networking ------------------------------------------------------------

  networking.hostName = "bluebox";
  networking.networkmanager.enable = true;

  # --- Locale ----------------------------------------------------------------

  time.timeZone = "Europe/Madrid";
  i18n.defaultLocale = "en_US.UTF-8";
  console.keyMap = "us";

  services = {

    # --- Desktop ---------------------------------------------------------------
    desktopManager.cosmic.enable = true;
    displayManager = {
      cosmic-greeter.enable = true;
      autoLogin = {
        enable = true;
        user = "dsrojo";
      };
    };

    # --- Printing --------------------------------------------------------------
    printing.enable = true;
    avahi = {
      enable = true;
      nssmdns4 = true;
      openFirewall = true; # mDNS is UDP 5353 -- without this, discovery finds nothing
    };

    gnome.gnome-keyring.enable = false;

    # --- Audio -----------------------------------------------------------------
    # Required by Guitarix, Carla, and other guitar software
    pipewire.jack.enable = true;
  };

  hardware = {
    # --- Graphics --------------------------------------------------------------
    graphics.enable = true;
    # Required by Steam and most Proton prefixes
    graphics.enable32Bit = true;

    # --- Bluetooth -------------------------------------------------------------
    bluetooth.enable = true;
    bluetooth.powerOnBoot = true;
  };

  programs = {

    # --- Steam -----------------------------------------------------------------
    steam.enable = true;
    # Opens the ports Remote Play needs. Harmless when unused.
    steam.remotePlay.openFirewall = true;

    # Needs the system daemon and its polkit rules, so it cannot live in home.nix.
    gamemode.enable = true;

    # --- Command lookup --------------------------------------------------------
    # `,` runs a program without installing it
    nix-index-database.comma.enable = true;

    # --- nix-ld ----------------------------------------------------------------
    # Required for prebuilt binaries downloaded by hand
    nix-ld.enable = true;
    nix-ld.libraries = with pkgs; [
      stdenv.cc.cc.lib # libstdc++ / libgcc_s -- the usual missing pair
      zlib
      openssl
      curl
    ];

    # Installs the vendor completions and wirings
    fish.enable = true;
  };

  # --- Disks -----------------------------------------------------------------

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

  # No swap partition: compressed swap in RAM, never touching the SSD.
  zramSwap.enable = true;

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
    ];
  };

  # --- Fonts -----------------------------------------------------------------

  fonts.packages = with pkgs; [
    nerd-fonts.monaspace
    noto-fonts
    noto-fonts-color-emoji
  ];

  # --- System toolchain ------------------------------------------------------

  # Bare minimum for home-manager or a shell to be able to do anything useful.
  # Everything else lives in home.nix.
  environment.systemPackages = with pkgs; [
    git
    gcc # nvim-treesitter compiles its parsers with cc
    gnumake
    curl
    unzip
    pciutils
    usbutils
  ];

  # --- Nix --------------------------------------------------------------------

  nix = {
    settings.experimental-features = [
      "nix-command"
      "flakes"
    ];

    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 90d";
    };
  };

  # Pins state-migration behaviour. Do not bump!
  system.stateVersion = "26.05";
}
