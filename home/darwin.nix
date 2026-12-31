{ self, username, ... }:

{
  imports = [
    ./common.nix
    self.homeModules.cloud
    self.homeModules.containers
    self.homeModules.kubernetes
    self.homeModules.toolchains
  ];

  home = {
    inherit username;
    homeDirectory = "/Users/${username}";

    # Pins state-migration behaviour. Do not bump!
    stateVersion = "26.11";
  };
}
