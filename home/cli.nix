{
  pkgs,
  torlink,
  system,
  ...
}:

{
  home.packages = with pkgs; [
    # --- File & text search ------------------------------------------------
    bat
    eza
    fd
    ripgrep
    fzf
    tree
    dua
    dust
    sd

    # --- Data ----------------------------------------------------------------
    jq
    yq-go

    # --- Git & version control ---------------------------------------------
    delta
    jujutsu
    gh
    difftastic

    # --- System info & monitoring ------------------------------------------
    btop

    # --- Network ------------------------------------------------------------
    wget
    whois
    socat
    torlink.packages.${system}.default # torlnk, from its own flake input

    # --- Build & misc tooling ----------------------------------------------
    just
    nh # nixos-rebuild front-end: build progress, package diffs, cleanup
    stow
    tealdeer
    tree-sitter
    qrencode
    yt-dlp
    hyperfine
  ];
}
