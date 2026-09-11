{ pkgs, ... }:

{
  home.username = "dsrojo";
  home.homeDirectory = "/home/dsrojo";

  # Do not bump casually: this pins state-migration behaviour, not package
  # versions. See the home-manager manual before changing it.
  home.stateVersion = "25.05";

  # Non-NixOS host: wires up XDG_DATA_DIRS, locales and .desktop files so
  # nix-installed programs integrate with Omarchy.
  targets.genericLinux.enable = true;

  # Let home-manager manage itself, so `home-manager` is on PATH.
  programs.home-manager.enable = true;

  # Dotfiles still live in ~/.dotfiles under stow. Only packages here.
  #
  # Scope: CLI and developer tooling. Anything that hooks into the desktop
  # (hyprland, portals, fonts, GUI apps, drivers) stays on pacman, where
  # Omarchy expects to find it.
  home.packages = with pkgs; [
    # --- Shell & navigation ------------------------------------------------
    # atuin stays on pacman: extra/atuin tracks upstream faster than
    # nixos-unstable, which still ships 18.19.0. That version cannot open a
    # history DB already migrated by 18.21.0, so installing it here downgrades
    # atuin into a broken state. Revisit once nixpkgs catches up.
    starship
    zoxide
    direnv
    nushell
    zellij
    tmux

    # --- File & text search ------------------------------------------------
    bat
    eza
    fd
    ripgrep
    fzf
    tree
    dua # arch: dua-cli

    # --- Git & version control ---------------------------------------------
    delta # arch: git-delta
    jujutsu
    lazygit

    # --- System info & monitoring ------------------------------------------
    btop
    fastfetch

    # --- Network ------------------------------------------------------------
    wget
    whois
    socat

    # --- Build & misc tooling ----------------------------------------------
    just
    stow
    tealdeer # arch: tldr
    tree-sitter # arch: tree-sitter-cli
    qrencode
    yt-dlp
  ];
}
