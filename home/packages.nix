# Command line tools every host gets.
{ lib, pkgs, ... }:

{
  home.packages =
    with pkgs;
    [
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
      zellij
      just
      nh
      croc
    ]
    ++ lib.optionals pkgs.stdenv.hostPlatform.isDarwin [
      nvd
    ];
}
