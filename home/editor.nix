{ pkgs, ... }:

{
  home.packages = with pkgs; [
    # --- Editor -------------------------------------------------------------
    # The config is LazyVim, stowed from ~/.dotfiles/nvim. Everything in the
    # language-server block below exists to serve it.
    neovim

    # --- Language toolchains -------------------------------------------------
    go
    python3

    # nixpkgs' Rust rather than rustup: no per-project toolchains are wanted,
    # and this pins the compiler in flake.lock alongside everything else.
    rustc
    cargo
    clippy
    rustfmt

    # --- Language servers, formatters, linters ------------------------------
    # Mason is disabled in ~/.dotfiles/nvim/lua/plugins/mason.lua; LazyVim
    # configures whatever it finds on PATH, so this list replaces it and is
    # pinned by flake.lock rather than living as mutable state in ~/.local.
    #
    # Grouped by the lazyvim.json extra that pulls each one in.

    # core / lua
    lua-language-server
    stylua

    # shell
    bash-language-server
    shellcheck
    shfmt

    # lang.go
    gopls
    gofumpt
    gotools # provides goimports
    golangci-lint

    # lang.docker
    dockerfile-language-server
    docker-compose-language-service
    hadolint

    # lang.helm
    helm-ls

    # lang.json -- also carries the html, css and eslint servers
    vscode-langservers-extracted

    # lang.markdown
    marksman
    markdownlint-cli2
    markdown-toc
    prettier

    # lang.nix
    nixd
    nixfmt
    statix

    # lang.python
    pyright
    ruff

    # lang.rust
    rust-analyzer

    # lang.terraform
    terraform-ls
    tflint

    # lang.toml
    taplo

    # lang.yaml
    yaml-language-server
  ];
}
