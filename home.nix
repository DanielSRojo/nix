{
  pkgs,
  zen-browser,
  system,
  ...
}:

{
  home.username = "dsrojo";
  home.homeDirectory = "/home/dsrojo";

  # Pins state-migration behaviour, not package versions. Do not bump casually.
  home.stateVersion = "25.05";

  # Dotfiles still live in ~/.dotfiles under stow. Only packages here, and only
  # the user's: desktop, drivers, fonts and the bootstrap toolchain are in
  # configuration.nix.
  home.packages = with pkgs; [
    # --- Editor -------------------------------------------------------------
    # The config is LazyVim, stowed from ~/.dotfiles/nvim. Everything in the
    # language-server block below exists to serve it.
    neovim

    # --- Desktop apps --------------------------------------------------------
    # GUI, but still the user's rather than the machine's. useUserPackages puts
    # desktop entries under /etc/profiles/per-user/dsrojo/share/applications,
    # which is where COSMIC's launcher looks.
    #
    # ghostty's config is stowed from ~/.dotfiles/ghostty and asks for the
    # Monaspace Nerd Font variants configuration.nix installs.
    ghostty

    # From its own flake input, not nixpkgs -- see the note in flake.nix.
    # `.default` aliases `.beta`, which despite the name is Zen's general
    # release channel; the binary and desktop entry are called zen-beta.
    zen-browser.packages.${system}.default

    # --- Shell & navigation ------------------------------------------------
    atuin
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
    dua

    # --- Git & version control ---------------------------------------------
    delta
    jujutsu
    gh

    # --- System info & monitoring ------------------------------------------
    btop

    # --- Network ------------------------------------------------------------
    wget
    whois
    socat

    # --- Build & misc tooling ----------------------------------------------
    just
    stow
    tealdeer
    tree-sitter
    qrencode
    yt-dlp

    # --- Agents -------------------------------------------------------------
    claude-code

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

    # lang.markdown
    marksman
    markdownlint-cli2
    markdown-toc

    # lang.nix
    nixd

    # lang.python
    pyright
    ruff

    # lang.rust
    # No codelldb: it is only packaged as a VS Code extension. Add `lldb` for
    # its lldb-dap if stepping through Rust ever comes up.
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
