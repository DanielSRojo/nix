{ pkgs, ... }:

{
  # Enable accents for GTK4 on Cosmic
  environment.sessionVariables.GTK_IM_MODULE = "simple";

  services = {
    desktopManager.cosmic.enable = true;
    displayManager.cosmic-greeter.enable = true;
    gnome.gnome-keyring.enable = false;
  };

  hardware = {
    # --- Bluetooth -------------------------------------------------------------
    bluetooth.enable = true;
    bluetooth.powerOnBoot = true;
  };

  programs = {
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
}
