# Command line tools every host gets.
{ pkgs, ... }:

{
  home.packages = with pkgs; [
    btop
    eza
    fd
    fzf
    jq
    ripgrep
    stow
    tealdeer
    tree
    wget
    nushell
    just
    nh
    croc
  ];
}
