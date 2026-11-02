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
      "reaper"
    ];

  # gtk2 is marked broken ahead of its removal before NixOS 27.05, but
  # onlyoffice-desktopeditors still bundles it in its FHS env. Drop this once
  # onlyoffice migrates off it.
  nixpkgs.config.problems.handlers."gtk+".broken = "warn";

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

    # NT sync primitives in the kernel rather than emulated by wineserver.
    # Proton picks it up on its own when /dev/ntsync exists; it cuts CPU
    # overhead and stutter in games that lean on those locks.
    kernelModules = [ "ntsync" ];

    # The kernel defaults to lazy preemption, which holds off preempting a
    # running task until the next tick. system76-scheduler used to switch to
    # full on AC; with it disabled (see below) this keeps that behaviour, so
    # an audio thread that wakes up gets the CPU right away.
    kernelParams = [ "preempt=full" ];
  };

  # --- Networking ------------------------------------------------------------

  networking.hostName = "bluebox";
  networking.networkmanager.enable = true;
  networking.firewall.trustedInterfaces = [ "tailscale0" ];

  services.tailscale.enable = true;

  # --- Locale ----------------------------------------------------------------

  time.timeZone = "Europe/Madrid";
  i18n.defaultLocale = "en_GB.UTF-8";
  i18n.extraLocaleSettings.LC_MONETARY = "es_ES.UTF-8";
  console.keyMap = "us";

  # Enable accents for GTK4 on Cosmic
  environment.sessionVariables.GTK_IM_MODULE = "simple";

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

  # --- Headset -----------------------------------------------------------------

  # headsetcontrol talks to the Arctis 7+ over hidraw, which is root-only by
  # default -- without these rules it finds the headset and then fails with
  # "Could not open device". The binary itself is in home.nix.
  services.udev.packages = [ pkgs.headsetcontrol ];

  # --- Realtime audio ----------------------------------------------------------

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

  # The COSMIC module turns this on. It re-applies a nice/ionice profile to
  # every matching process on exec and again every 60s, and applying one also
  # resets the scheduling policy to SCHED_OTHER. That is what kept knocking
  # PipeWire's data loop out of RT a few minutes after boot, and it does the
  # same to any thread rtkit promotes -- DAW and plugin-host audio threads, a
  # browser's audio thread -- since "pipewire" in its config means every
  # PipeWire client. Games lose its small nice boost; gamemode renices them
  # instead, below.
  services.system76-scheduler.enable = false;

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

  # No swap partition: compressed swap in RAM, never touching the SSD.
  zramSwap.enable = true;

  # --- Shutdown ----------------------------------------------------------------

  # Anything that ignores SIGTERM holds shutdown for the full stop timeout,
  # 90s by default -- the zellij server and cosmic-settings both have, one
  # after the other. 10s is plenty for anything that does shut down cleanly.
  # The system manager covers the login session scope, the user manager the
  # app scopes a terminal or launcher runs in.
  systemd.settings.Manager.DefaultTimeoutStopSec = "10s";
  systemd.user.settings.Manager.DefaultTimeoutStopSec = "10s";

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
      "audio" # picks up the rtprio and memlock limits above
    ];
  };

  # --- Fonts -----------------------------------------------------------------

  fonts.packages = with pkgs; [
    nerd-fonts.monaspace
    noto-fonts
    noto-fonts-color-emoji
    libre-baskerville # open revival of Baskerville; the Apple one isn't packaged
    # Open serifs for writing
    eb-garamond
    literata
    lora
    merriweather
    source-serif
  ];

  # Let apps asking for plain "Baskerville" (e.g. Obsidian) get Libre Baskerville.
  fonts.fontconfig.localConf = ''
    <alias binding="same">
      <family>Baskerville</family>
      <prefer><family>Libre Baskerville</family></prefer>
    </alias>
  '';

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

  # --- Plugin discovery --------------------------------------------------------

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
