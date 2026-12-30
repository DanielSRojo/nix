{ pkgs, ... }:

{
  home.packages = import ../modules/shared/packages.nix pkgs;

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };
}
