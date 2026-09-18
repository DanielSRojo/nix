{
  pkgs,
  zen-browser,
  system,
  ...
}:

{
  home.username = "dsrojo";
  home.homeDirectory = "/home/dsrojo";

  # Do not bump casually: this pins state-migration behaviour, not package
  # versions. See the home-manager manual before changing it.
  home.stateVersion = "25.05";

  # Dotfiles still live in ~/.dotfiles under stow. Only packages here.
  #
  # The Arch-era scope note is gone: there is no pacman to divide work with, so
  # the only split left is "does this belong to the machine or to the user".
  # Desktop, drivers, fonts and the bootstrap toolchain are in configuration.nix;
  # everything a shell session reaches for is here.
  home.packages = with pkgs; [
    # --- Editor -------------------------------------------------------------
    # The config is LazyVim, stowed from ~/.dotfiles/nvim. Everything in the
    # language-server block below exists to serve it.
    neovim

    # --- Desktop apps --------------------------------------------------------
    # GUI, but still the user's rather than the machine's. home-manager is wired
    # with useUserPackages, so desktop entries land in
    # /etc/profiles/per-user/dsrojo/share/applications and COSMIC's launcher
    # finds them without anything going in environment.systemPackages.
    #
    # ghostty's config is stowed from ~/.dotfiles/ghostty. It asks for
    # "MonaspiceAr Nerd Font" and "MonaspiceRn Nerd Font", both of which
    # configuration.nix already installs via nerd-fonts.monaspace.
    ghostty

    # Zen comes from its own flake input, not nixpkgs -- see the note in
    # flake.nix.
    #
    # `.default` is an alias for `.beta`, which despite the name is Zen's
    # general release channel; the flake has no separate "stable". The
    # alternative is `.twilight`, upstream's nightly. Both the binary and the
    # desktop entry are called zen-beta, not zen.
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
    # Were mise-managed on Arch. mise is gone: it existed to pin runtimes and
    # CLIs that nixpkgs now pins for us, through flake.lock, with rollback.
    claude-code

    # --- Language toolchains -------------------------------------------------
    go
    python3

    # nixpkgs' Rust rather than rustup: with no per-project toolchains wanted,
    # rustup's whole purpose is gone, and this pins the compiler in flake.lock
    # alongside everything else. ~/.rustup and ~/.cargo (3.1 GiB between them
    # on the old machine) stop existing.
    rustc
    cargo
    clippy
    rustfmt

    # --- Language servers, formatters, linters ------------------------------
    # Mason is disabled in ~/.dotfiles/nvim/lua/plugins/mason.lua; LazyVim
    # configures whatever it finds on PATH, so this list replaces it verbatim.
    #
    # Why bother: Mason's downloads are mutable state in ~/.local/share/nvim
    # that no config describes, and half of them are prebuilt binaries that
    # need nix-ld to run at all. Declared here they are pinned by flake.lock
    # and roll back with the system generation.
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
    # No codelldb: it is only packaged as a VS Code extension, and pulling an
    # editor extension in to get one debug adapter is not worth it. This drops
    # rustaceanvim's `:RustLsp debuggables`; add `lldb` for its lldb-dap if
    # stepping through Rust ever actually comes up.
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
