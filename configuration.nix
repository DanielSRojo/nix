{ lib, pkgs, ... }:

{
  # --- Unfree ----------------------------------------------------------------

  # A predicate rather than a blanket `allowUnfree`, so that a new unfree
  # dependency has to be named here deliberately instead of slipping in with
  # some future package bump.
  nixpkgs.config.allowUnfreePredicate =
    pkg:
    builtins.elem (lib.getName pkg) [
      "steam"
      "steam-unwrapped"
      "claude-code"
    ];

  # --- Boot ------------------------------------------------------------------

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Mainline, not the LTS. Without this NixOS defaults to `linuxPackages`, which
  # is the 6.18 LTS -- tracking nixos-unstable everywhere else and then quietly
  # taking the conservative kernel is an inconsistency, not a decision. Arch
  # shipped mainline and this is meant to match it.
  #
  # Carried over from the installer's /etc/nixos/configuration.nix, which set
  # this and was missed when the boot section was ported: the first flake
  # generation dropped from 7.2.6 to 6.18.50 as a result.
  #
  # Costs a reboot to take effect, so it is a `just boot` change, not a switch.
  boot.kernelPackages = pkgs.linuxPackages_latest;

  # Every generation copies a kernel and initrd into the ESP. The partition is
  # 2 GiB, which is a few dozen generations at best -- without a cap, rebuilds
  # eventually fail partway through with a full /boot, which is a far more
  # confusing failure than simply keeping fewer entries.
  boot.loader.systemd-boot.configurationLimit = 10;

  # --- Networking ------------------------------------------------------------

  networking.hostName = "bluebox";

  # COSMIC's network applet talks to NetworkManager; nothing else is wired to
  # read networking.wireless.
  networking.networkmanager.enable = true;

  # --- Locale ----------------------------------------------------------------

  time.timeZone = "Europe/Madrid";
  i18n.defaultLocale = "en_US.UTF-8";
  console.keyMap = "us";

  # --- Desktop ---------------------------------------------------------------

  # COSMIC ships panel, launcher, notifications, screenshot, idle and lock as
  # one unit, so unlike the Hyprland setup this replaces there is nothing to
  # assemble by hand. The module also pulls in xdg-desktop-portal-cosmic and
  # -gtk, so screen sharing and file pickers work without extra portal config.
  services.desktopManager.cosmic.enable = true;
  services.displayManager.cosmic-greeter.enable = true;

  # --- Graphics --------------------------------------------------------------

  # RX 6650 XT and the 5600G's iGPU are both amdgpu, so the in-tree driver and
  # mesa's RADV cover everything. No proprietary driver, no videoDrivers entry
  # -- that option is X11-specific and COSMIC is Wayland.
  hardware.graphics.enable = true;

  # 32-bit userland, required by Steam itself and by most Proton prefixes.
  hardware.graphics.enable32Bit = true;

  # --- Bluetooth -------------------------------------------------------------

  # COSMIC's bluetooth panel drives bluez directly over D-Bus, so no separate
  # tray applet (blueman and friends) is needed.
  hardware.bluetooth.enable = true;
  hardware.bluetooth.powerOnBoot = true;

  # --- Printing --------------------------------------------------------------

  services.printing.enable = true;

  # No printer is configured on the machine this replaces, so nothing here pins
  # a driver. Avahi gives CUPS driverless (IPP Everywhere) discovery, which is
  # what any printer built in the last decade advertises; add to
  # services.printing.drivers only if a specific model turns out to need one.
  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true; # mDNS is UDP 5353 -- without this, discovery finds nothing
  };

  # --- Steam -----------------------------------------------------------------

  programs.steam.enable = true;

  # Opens the ports Remote Play needs. Harmless when unused, and much easier to
  # set now than to rediscover the next time streaming silently fails.
  programs.steam.remotePlay.openFirewall = true;

  # --- Disks -----------------------------------------------------------------

  # The Steam library on the secondary SSD, carried over from Arch untouched:
  # same UUID, same ext4, still a registered Steam library. `nofail` matters --
  # if the disk is ever absent the system still boots to a desktop instead of
  # dropping into an emergency shell.
  fileSystems."/mnt/games" = {
    device = "/dev/disk/by-uuid/ddb125c6-9ea7-4e2b-8942-e51b1b3ddaeb";
    fsType = "ext4";
    options = [
      "defaults"
      "noatime"
      "nofail"
    ];
  };

  # No swap partition. zram matches what Arch was doing and is the right shape
  # for 32 GiB of RAM: compressed swap in memory, never touching the SSD.
  zramSwap.enable = true;

  # --- Containers ------------------------------------------------------------

  # podman is the only runtime. The Quadlets in ~/.config/containers/systemd/
  # carry over unchanged; they are driven by `systemctl --user`, not by a
  # system-level service.
  #
  # The version-shadowing problem that forced podman to stay pacman-only on
  # Arch cannot happen here: there is only one package manager now, so there is
  # no second podman to lose the PATH race to.
  virtualisation.podman.enable = true;

  # --- nix-ld ----------------------------------------------------------------

  # Nothing in this configuration needs it -- every language server comes from
  # nixpkgs. It is here for the next prebuilt binary downloaded by hand.
  #
  # Without it such binaries fail with "No such file or directory" naming a file
  # that plainly exists, because what is missing is the ELF interpreter at
  # /lib64/ld-linux-x86-64.so.2, which NixOS does not provide. That error costs
  # an afternoon the first time; three lines here is cheaper.
  programs.nix-ld.enable = true;
  programs.nix-ld.libraries = with pkgs; [
    stdenv.cc.cc.lib # libstdc++ / libgcc_s -- the usual missing pair
    zlib
    openssl
    curl
  ];

  # --- Shell -----------------------------------------------------------------

  # Enabling fish system-wide is not the same as setting it as the login shell:
  # this is what installs the vendor completions and the /etc/fish wiring that
  # packaged programs drop their completions into.
  programs.fish.enable = true;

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
    # ghostty asks for "MonaspiceAr Nerd Font" and "MonaspiceRn Nerd Font";
    # both ship in this one package.
    nerd-fonts.monaspace
    noto-fonts
    noto-fonts-color-emoji
  ];

  # --- System toolchain ------------------------------------------------------

  # Deliberately thin. This is what has to exist before home-manager or a shell
  # can do anything useful -- everything else lives in home.nix.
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

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  # Mirrors the `just gc` recipe the Arch setup ran by hand. Weekly, keeping a
  # month of generations, so a bad rebuild is always rollback-able.
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 30d";
  };

  # Do not bump casually: this pins state-migration behaviour, not package
  # versions, and is meant to stay at the release this host was installed with.
  # Confirm against the installer ISO before the first build.
  system.stateVersion = "26.05";
}
