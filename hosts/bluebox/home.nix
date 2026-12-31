{
  inputs,
  pkgs,
  ...
}:

let
  inherit (pkgs.stdenv.hostPlatform) system;
  omp = pkgs.callPackage ../../pkgs/omp.nix { };
in
{
  home.packages = with pkgs; [
    dua
    dust
    sd

    yq-go

    whois
    socat
    inputs.torlink.packages.${system}.default # torlnk, from its own flake input

    qrencode
    yt-dlp
    hyperfine

    difftastic

    tree-sitter

    omp # oh-my-pi
    herdr-desktop
    herdr-core # hc
  ];
}
