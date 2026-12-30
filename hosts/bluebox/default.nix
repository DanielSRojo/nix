{
  inputs,
  pkgs,
  self,
  ...
}:

{
  imports = [
    inputs.bootvine.nixosModules.default
    inputs.nix-index-database.nixosModules.nix-index
    inputs.home-manager.nixosModules.home-manager
    ./hardware-configuration.nix
    ../../modules/nixos/nix.nix
    ../../modules/nixos/boot.nix
    ../../modules/nixos/networking.nix
    ../../modules/nixos/desktop.nix
    self.nixosModules.low-latency
    self.nixosModules.gaming
    self.nixosModules.guitar
    self.nixosModules.server
  ];

  networking.hostName = "bluebox";

  # Required for autologin race condition (greetd before GPU)
  boot.initrd.kernelModules = [ "amdgpu" ];

  # Stops ssh passing TERM=xterm-rex to hosts that can't resolve it
  programs.ssh.extraConfig = ''
    Include ${
      inputs.rex.packages.${pkgs.stdenv.hostPlatform.system}.rex
    }/share/rex/ssh_config.d/50-rex.conf
  '';

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    extraSpecialArgs = { inherit inputs self; };
    sharedModules = [ inputs.reader.homeManagerModules.default ];
    users.dsrojo = {
      imports = [
        ../../home/linux.nix
        ./home.nix
      ];
      programs.rex.sshGuard = false;
    };
  };

  local = {
    # enp6s0 is the onboard Ethernet port. wlp4s0f0u5 is a USB Wi-Fi adapter, so
    # its name follows the USB port: update it here if the adapter moves or is
    # replaced.
    network.lanInterfaces = [
      "enp6s0"
      "wlp4s0f0u5"
    ];

    audio.lowLatency.enable = true;
    gaming.enable = true;
    guitar.enable = true;

    server = {
      enable = true;
      immich.enable = true;
      navidrome.enable = true;
      jellyfin.enable = true;
      # enp6s0 (Ethernet) plus the USB Wi-Fi adapter.
      lanInterfaces = [
        "enp6s0"
        "wlp4s0f0u5"
      ];
    };
  };

  time.timeZone = "Europe/Madrid";
  i18n.defaultLocale = "en_GB.UTF-8";
  i18n.extraLocaleSettings.LC_MONETARY = "es_ES.UTF-8";
  console.keyMap = "us";

  services.displayManager.autoLogin = {
    enable = true;
    user = "dsrojo";
  };

  fileSystems."/mnt/games" = {
    device = "/dev/disk/by-uuid/ddb125c6-9ea7-4e2b-8942-e51b1b3ddaeb";
    fsType = "ext4";
    options = [
      "defaults"
      "noatime"
      "nofail"
    ];
  };

  virtualisation.podman.enable = true;

  users.users.dsrojo = {
    isNormalUser = true;
    description = "Daniel S. Rojo";
    shell = pkgs.fish;
    extraGroups = [
      "wheel"
      "networkmanager"
      "audio" # picks up the rtprio and memlock limits from low-latency.nix
      "media"
    ];
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAF/Yi4lNORvtsSPgr8idJ7j+kGaEmaMSLx47h/rua0d" # max
    ];
  };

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
