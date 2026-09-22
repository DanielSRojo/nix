{
  pkgs,
  zen-browser,
  system,
  ...
}:

{
  home = {
    username = "dsrojo";
    homeDirectory = "/home/dsrojo";

    # Dotfiles live in ~/.dotfiles under stow. Only packages here, and only
    # the user's: desktop, drivers, fonts and the bootstrap toolchain are in
    # configuration.nix.
    packages = with pkgs; [
      # --- Editor -------------------------------------------------------------
      # The config is LazyVim, stowed from ~/.dotfiles/nvim. Everything in the
      # language-server block below exists to serve it.
      neovim

      # --- Desktop apps --------------------------------------------------------
      ghostty
      calibre
      obsidian
      telegram-desktop
      zathura # PDF viewer
      brave-origin

      # From its own flake input
      zen-browser.packages.${system}.default

      # --- Shell & navigation ------------------------------------------------
      atuin
      starship
      zoxide
      nushell
      zellij
      tmux
      wl-clipboard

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

      # --- Build & misc tooling ----------------------------------------------
      just
      stow
      tealdeer
      tree-sitter
      qrencode
      yt-dlp
      hyperfine

      # --- Gaming ---------------------------------------------------------------
      # Steam itself and the gamemode daemon are in configuration.nix.
      mangohud # frame times and sensors on an overlay; needs a per-title launch option
      protontricks # winetricks that knows about Proton prefixes

      # --- Guitar ---------------------------------------------------------------
      tuxguitar # Guitar Pro files
      lingot # chromatic tuner

      # Required by TuxGuitar
      fluidsynth
      soundfont-fluid

      guitarix # standalone amp and cab modeller
      carla # plugin host
      neural-amp-modeler-lv2 # amp captures
      qpwgraph # patchbay

      # --- Practice-along --------------------------------------------------------
      mpv
      klick # metronome
      sonic-visualiser # spectrogram and pitch track

      # Source separation
      demucs-rs

      # --- Theory ----------------------------------------------------------------
      musescore # notation
      solfege # ear training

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

      # lang.json -- also carries the html, css and eslint servers
      vscode-langservers-extracted

      # lang.markdown
      marksman
      markdownlint-cli2
      markdown-toc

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

      # --- Lock screen, disabled ------------------------------------------------
      # cosmic-session starts a second cosmic-greeter inside the session, next to
      # the panel and launcher. That one is the lock screen: it takes a `delay`
      # inhibitor on sleep and waits for logind's PrepareForSleep, so it locks on
      # the way into suspend and is already up on resume. cosmic-greeter 1.8.0
      # takes that inhibitor unconditionally -- no cosmic config key, no toggle in
      # cosmic-settings -- so the only way out is to keep the process from
      # starting.
      #
      # cosmic-session resolves it off PATH, and useUserPackages puts this ahead
      # of /run/current-system/sw/bin, so this shim wins the lookup. greetd is
      # unaffected: it runs the greeter as the cosmic-greeter system user from an
      # absolute store path, which never sees this profile.
      #
      # This is all-or-nothing. It also drops lock on lid close, lock on idle and
      # Super+Escape. With autologin and no disk encryption, nothing now stands
      # between a powered-on machine and the session.
      #
      # Blocks rather than exits so cosmic-session's launch_pad does not treat it
      # as a crash and restart it in a loop.
      (writeShellScriptBin "cosmic-greeter" ''
        exec ${coreutils}/bin/sleep infinity
      '')
    ];

    # Pins state-migration behaviour. Do not bump!
    stateVersion = "25.05";
  };

  # --- direnv ------------------------------------------------------------------
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };
}
