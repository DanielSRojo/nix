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
      # LazyVim, configured in home/config/nvim. The language servers below serve it.
      neovim

      go
      python3

      # Mason is disabled in home/config/nvim/lua/plugins/mason.lua; LazyVim uses
      # whatever is on PATH, pinned by flake.lock.
      #
      # Grouped by the LazyVim extra that needs each one.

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
