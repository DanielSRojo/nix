{ pkgs, self, ... }:

{
  imports = [
    ./common.nix
    self.homeModules.shell
    self.homeModules.rex
    self.homeModules.cli
    self.homeModules.editor
    self.homeModules.agents
    self.homeModules.desktop
    self.homeModules.clipboard
  ];

  home = {
    # --- Lock screen, disabled ------------------------------------------------
    packages = [ (import ../scripts { inherit pkgs; }).cosmic-greeter ];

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
}
