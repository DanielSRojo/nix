_:

{
  imports = [
    ./common.nix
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
    username = "dsrojo";
    homeDirectory = "/home/dsrojo";

    # Pins state-migration behaviour. Do not bump!
    stateVersion = "25.05";
  };

  # --- Reading time ---------------------------------------------------------------
  services.koreader-sync = {
    enable = true;
    host = "192.168.0.17"; # e-reader's local address
  };

  # --- File sync ------------------------------------------------------------------
  services.syncthing.enable = true;
}
