{ lib, pkgs, ... }:

{
  # --- Unfree ----------------------------------------------------------------

  # A predicate rather than a blanket `allowUnfree`, so a new unfree dependency
  # has to be named here deliberately.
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

  # Mainline, not the 6.18 LTS the default would give, to match nixos-unstable
  # everywhere else. Takes effect on reboot, so it is a `just boot` change.
  boot.kernelPackages = pkgs.linuxPackages_latest;

  # Without this the GPU is still initialising when greetd starts and the
  # compositor exits with "Backend initialized without output". The greeter
  # survives by being respawned; an autologin session, which is not respawned,
  # does not -- so this is what makes the session below safe.
  boot.initrd.kernelModules = [ "amdgpu" ];

  # Every generation copies a kernel and initrd into the 2 GiB ESP. Without a
  # cap, rebuilds eventually fail partway through on a full /boot.
  boot.loader.systemd-boot.configurationLimit = 10;

  # --- Networking ------------------------------------------------------------

  networking.hostName = "bluebox";

  # COSMIC's network applet talks to NetworkManager.
  networking.networkmanager.enable = true;

  # --- Locale ----------------------------------------------------------------

  time.timeZone = "Europe/Madrid";
  i18n.defaultLocale = "en_US.UTF-8";
  console.keyMap = "us";

  # --- Desktop ---------------------------------------------------------------

  # COSMIC ships panel, launcher, notifications, screenshot, idle and lock as
  # one unit, and pulls in xdg-desktop-portal-cosmic and -gtk, so screen sharing
  # and file pickers need no extra portal config.
  services.desktopManager.cosmic.enable = true;
  services.displayManager.cosmic-greeter.enable = true;

  # The cosmic-greeter module turns these two options into greetd's
  # `initial_session`; the greeter is still used for every login after the first.
  # Single-user desktop with no disk encryption, so the boot prompt was not
  # protecting anything at rest -- the account keeps its password for the lock
  # screen and sudo.
  #
  # The sharp edge: greetd drops `Restart=on-success` when initial_session is
  # set, so a session that fails to start leaves a black screen and no greeter.
  # That is why amdgpu is in the initrd above, and why this is a `just boot`
  # change -- applying it without the new initrd has no way to recover.
  services.displayManager.autoLogin = {
    enable = true;
    user = "dsrojo";
  };

  # --- Graphics --------------------------------------------------------------

  # Both GPUs are amdgpu, so the in-tree driver and mesa's RADV cover
  # everything. No videoDrivers entry -- that option is X11-specific.
  hardware.graphics.enable = true;

  # 32-bit userland, required by Steam itself and by most Proton prefixes.
  hardware.graphics.enable32Bit = true;

  # --- Bluetooth -------------------------------------------------------------

  # COSMIC's bluetooth panel drives bluez over D-Bus; no tray applet needed.
  hardware.bluetooth.enable = true;
  hardware.bluetooth.powerOnBoot = true;

  # --- Printing --------------------------------------------------------------

  services.printing.enable = true;

  # Avahi gives CUPS driverless (IPP Everywhere) discovery, so no driver is
  # pinned; add to services.printing.drivers only if a model turns out to need
  # one.
  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true; # mDNS is UDP 5353 -- without this, discovery finds nothing
  };

  # --- Steam -----------------------------------------------------------------

  programs.steam.enable = true;

  # Opens the ports Remote Play needs. Harmless when unused.
  programs.steam.remotePlay.openFirewall = true;

  # --- Disks -----------------------------------------------------------------

  # The Steam library on the secondary SSD. `nofail` matters -- if the disk is
  # ever absent the system still boots instead of dropping to an emergency
  # shell.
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

  # The Quadlets in ~/.config/containers/systemd/ are driven by
  # `systemctl --user`, not by a system-level service.
  virtualisation.podman.enable = true;

  # --- nix-ld ----------------------------------------------------------------

  # Nothing here needs it; it is for the next prebuilt binary downloaded by
  # hand. Without it such binaries fail with "No such file or directory" naming
  # a file that plainly exists -- what is missing is the ELF interpreter at
  # /lib64/ld-linux-x86-64.so.2, which NixOS does not provide.
  programs.nix-ld.enable = true;
  programs.nix-ld.libraries = with pkgs; [
    stdenv.cc.cc.lib # libstdc++ / libgcc_s -- the usual missing pair
    zlib
    openssl
    curl
  ];

  # --- Shell -----------------------------------------------------------------

  # Not the same as setting the login shell below: this installs the vendor
  # completions and the /etc/fish wiring packaged programs write into.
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

  # Deliberately thin: what has to exist before home-manager or a shell can do
  # anything useful. Everything else lives in home.nix.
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

  # Weekly, keeping a month of generations, so a bad rebuild is always
  # rollback-able.
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 30d";
  };

  # Pins state-migration behaviour, not package versions: meant to stay at the
  # release this host was installed with. Do not bump casually.
  system.stateVersion = "26.05";
}
