{ torlink }:
{ pkgs, ... }:

{
  home.packages = with pkgs; [
    # --- File & text search ------------------------------------------------
    dua
    dust
    sd

    # --- Data ----------------------------------------------------------------
    yq-go

    # --- Git & version control ---------------------------------------------
    difftastic

    # --- Network ------------------------------------------------------------
    whois
    socat
    torlink.packages.${pkgs.stdenv.hostPlatform.system}.default # torlnk, from its own flake input

    # --- Build & misc tooling ----------------------------------------------
    nh # nixos-rebuild front-end: build progress, package diffs, cleanup
    tree-sitter
    qrencode
    yt-dlp
    hyperfine
  ];
}
