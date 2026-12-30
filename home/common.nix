{ pkgs, ... }:

{
  imports = [
    ./bat.nix
    ./git.nix
    ./jujutsu.nix
    ./starship.nix
  ];

  home.packages = import ../modules/shared/packages.nix pkgs;

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };
}
