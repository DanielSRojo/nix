{ self, username, ... }:

{
  imports = [
    ./common.nix
    self.homeModules.editor
    self.homeModules.darwin-packages
  ];

  home = {
    inherit username;
    homeDirectory = "/Users/${username}";

    # Pins state-migration behaviour. Do not bump!
    stateVersion = "26.11";
  };
}
