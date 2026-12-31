{
  config,
  lib,
  pkgs,
  ...
}:

let
  inherit (pkgs.stdenv.hostPlatform) isDarwin isLinux;
in
{
  home.sessionVariables = {
    GOPATH = lib.mkDefault "$HOME/code/go";
    EDITOR = lib.mkDefault "nvim";
    VISUAL = lib.mkDefault "nvim";
  };
  home.sessionPath = lib.mkAfter [ "${config.home.sessionVariables.GOPATH}/bin" ];

  home.packages =
    with pkgs;
    [
      # --- Editor -------------------------------------------------------------
      # The config is LazyVim, in home/config/nvim. Everything in the
      # language-server block below exists to serve it.
      neovim

      # --- Language toolchains -------------------------------------------------
      go
      python3

      # --- Language servers, formatters, linters ------------------------------
      # Mason is disabled in home/config/nvim/lua/plugins/mason.lua; LazyVim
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
      gofumpt
      golangci-lint
      gopls
      gotools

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
      markdownlint-cli2
      prettier

      # lang.nix
      nixd
      nixfmt
      statix

      # lang.rust -- a project devShell's own copy takes precedence
      rust-analyzer

      # lang.python
      pyright
      ruff

      # lang.terraform
      terraform-ls
      tflint

      # lang.toml
      taplo

      # lang.yaml
      yaml-language-server
    ]
    ++ lib.optionals isLinux [
      tree-sitter
    ]
    ++ lib.optionals isDarwin [
      helix
      vim
    ];
}
