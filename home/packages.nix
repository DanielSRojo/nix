# Command line tools every host gets.
{ pkgs, ... }:

{
  home.packages = with pkgs; [
    btop
    delta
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
    gh
    just
    nh
    neovim
    go
    gofumpt
    golangci-lint
    gopls
    gotools
    markdownlint-cli2
    prettier
    shellcheck
    tflint
    nixfmt
    statix
    croc
    openspec
  ];
}
