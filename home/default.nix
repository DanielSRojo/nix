{ pkgs, ... }:

{
  imports = [
    ./shell.nix
    ./cli.nix
    ./editor.nix
    ./agents.nix
    ./desktop.nix
    ./clipboard.nix
    ./guitar.nix
    ./gaming.nix
  ];

  home = {
    packages = import ../modules/shared/packages.nix pkgs;

    username = "dsrojo";
    homeDirectory = "/home/dsrojo";

    # Pins state-migration behaviour. Do not bump!
    stateVersion = "25.05";
  };

  # --- Reading time ---------------------------------------------------------------
  services.koreader-sync = {
    enable = true;
    host = "192.168.0.17"; # the Kindle; change it when the LAN changes
  };

  # --- File sync ------------------------------------------------------------------
  services.syncthing.enable = true;
}
