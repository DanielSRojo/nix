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

      # --- Clipboard -----------------------------------------------------------
      # COSMIC 1.8 ships no clipboard manager -- there is no applet for it in
      # cosmic-applets and no section in cosmic-settings. cosmic-comp does
      # implement both zwlr_data_control_manager_v1 and ext_data_control_manager_v1,
      # so an external one works. Super+V in the COSMIC shortcuts already runs
      # the cliphist/fuzzel pipeline; these are the pieces it calls, plus the
      # watchers under systemd.user below.
      wl-clipboard # wl-copy and wl-paste, also the watcher for cliphist
      cliphist # the history store itself
      wl-clip-persist # see the service below
      # fuzzel, the --dmenu picker for the above, comes from programs.fuzzel

      # --- Audio device switching ------------------------------------------------
      # Bound to Super+VolumeUp and Super+VolumeDown in the COSMIC shortcuts.
      # cosmic-applet-audio can switch devices, but it is a panel click and two
      # dropdowns, and with the 2i2, the Arctis and HDMI all connected that is a
      # daily move.
      #
      # pactl rather than wpctl: it reports node names and descriptions as data,
      # where `wpctl status` only prints a tree meant for reading. Setting the
      # default is enough on its own -- PipeWire follows it for any stream that
      # was not pinned to a specific device, which is every ordinary app.
      (writeShellApplication {
        name = "pick-audio-output";
        runtimeInputs = [
          pulseaudio # pactl; the daemon is never started
          jq
          fuzzel
        ];
        text = ''
          current=$(pactl get-default-sink)
          # Two tab-separated columns: the description is shown, the node name is
          # what comes back out.
          choice=$(pactl -f json list sinks |
            jq -r --arg current "$current" \
              '.[] | [(if .name == $current then "* " else "  " end) + .description, .name] | @tsv' |
            fuzzel --dmenu --with-nth=1 --accept-nth=2 --prompt="output> ") || exit 0
          if [ -n "$choice" ]; then
            pactl set-default-sink "$choice"
          fi
        '';
      })

      (writeShellApplication {
        name = "pick-audio-input";
        runtimeInputs = [
          pulseaudio
          jq
          fuzzel
        ];
        text = ''
          current=$(pactl get-default-source)
          # Every sink also has a .monitor source, which is a loopback of what is
          # playing, not an input. Only the real captures belong in the list.
          choice=$(pactl -f json list sources |
            jq -r --arg current "$current" \
              '.[] | select(.name | endswith(".monitor") | not)
                   | [(if .name == $current then "* " else "  " end) + .description, .name] | @tsv' |
            fuzzel --dmenu --with-nth=1 --accept-nth=2 --prompt="input> ") || exit 0
          if [ -n "$choice" ]; then
            pactl set-default-source "$choice"
          fi
        '';
      })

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

      # Neural captures too, but a separate model format from NAM's: RTNeural
      # .json rather than .nam. Built here because it is not in nixpkgs.
      (callPackage ./pkgs/aida-x.nix { })
      alsa-scarlett-gui # 48V, Air and Inst switches on the 2i2, without amixer

      # --- Recording --------------------------------------------------------------
      ardour # DAW; native JACK, so it lands on PipeWire's JACK layer directly
      reaper # DAW; unfree, see the predicate in configuration.nix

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

  # --- fuzzel ---------------------------------------------------------------------
  # Only ever invoked as the --dmenu picker for cliphist, so it is configured for
  # that: the default 30-character window truncates almost every entry, and
  # cliphist previews run to 100 characters.
  programs.fuzzel = {
    enable = true;
    settings.main.width = 80;
  };

  # --- Clipboard daemons ---------------------------------------------------------
  # cosmic-session brings up graphical-session.target and puts WAYLAND_DISPLAY in
  # the systemd user environment, so these bind to it like they would under any
  # other compositor. They start at login, not at rebuild.
  systemd.user.services =
    let
      # All three follow the session: started with it, stopped with it, and
      # restarted if the compositor drops the connection.
      sessionService = description: exec: {
        Unit = {
          Description = description;
          PartOf = [ "graphical-session.target" ];
          After = [ "graphical-session.target" ];
        };
        Service = {
          ExecStart = exec;
          Restart = "on-failure";
        };
        Install.WantedBy = [ "graphical-session.target" ];
      };
    in
    {
      # Two watchers because wl-paste --watch takes a single MIME class. Without
      # the image one, screenshots and copied images never reach the history.
      cliphist-text = sessionService "Store text clipboard entries in cliphist" "${pkgs.wl-clipboard}/bin/wl-paste --type text --watch ${pkgs.cliphist}/bin/cliphist store";

      cliphist-image = sessionService "Store image clipboard entries in cliphist" "${pkgs.wl-clipboard}/bin/wl-paste --type image --watch ${pkgs.cliphist}/bin/cliphist store";

      # Wayland hands the clipboard to the source window, not to the compositor,
      # so copying from a program and then closing it leaves an empty clipboard.
      # This takes ownership of the selection once the original owner goes away.
      # `regular` only -- on `both` it also claims the primary selection, which is
      # what middle-click paste reads, and that gets noticeable in a terminal.
      wl-clip-persist = sessionService "Keep the Wayland clipboard after the source window exits" "${pkgs.wl-clip-persist}/bin/wl-clip-persist --clipboard regular";
    };
}
