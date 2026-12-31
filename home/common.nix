{ self, ... }:

{
  imports = [
    self.homeModules.bat
    self.homeModules.fish
    self.homeModules.packages
    self.homeModules.starship
    ./dotfiles.nix
    ./git.nix
    ./jujutsu.nix
  ];

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  services.syncthing.enable = true;
}
