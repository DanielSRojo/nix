_:

{
  imports = [
    ./bat.nix
    ./dotfiles.nix
    ./fish.nix
    ./git.nix
    ./jujutsu.nix
    ./packages.nix
    ./starship.nix
  ];

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  services.syncthing.enable = true;
}
