{ pkgs, ... }:

{
  home.packages = with pkgs; [
    # --- Editor -------------------------------------------------------------
    # The config is LazyVim, stowed from ~/.dotfiles/nvim. Everything in the
    # language-server block below exists to serve it.

    # --- Language toolchains -------------------------------------------------
    python3

    # rustup rather than nixpkgs' Rust, so projects can pin their compiler in
    # rust-toolchain.toml. It also provides rust-analyzer.
    rustup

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
    shfmt

    # lang.docker
    dockerfile-language-server
    docker-compose-language-service

    # lang.helm
    helm-ls

    # lang.json -- also carries the html, css and eslint servers
    vscode-langservers-extracted

    # lang.markdown
    marksman
    markdown-toc

    # lang.nix
    nixd

    # lang.python
    pyright
    ruff

    # lang.terraform
    terraform-ls

    # lang.toml
    taplo

    # lang.yaml
    yaml-language-server
  ];
}
