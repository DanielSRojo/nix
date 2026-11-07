{
  pkgs,
  zen-browser,
  torlink,
  system,
  ...
}:

let
  # Bound once: referenced both as a package and for its factory presets below.
  tone3000 = pkgs.callPackage ./pkgs/tone3000.nix { };
  # Same: on the profile for `hc`, and on the app's own PATH.
  herdr-core = pkgs.callPackage ./pkgs/herdr-core.nix { };
  scripts = import ./scripts { inherit pkgs; };
in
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
      # No text-to-speech: drops piper-tts and speechd from the closure
      (calibre.override { speechSupport = false; })
      # Electron 43.8.3 leaves the window blank grey ("webFrame[t] is not a
      # function"), and electron_42 is now EOL; drop the pin once nixpkgs
      # ships a fixed electron_43.
      (obsidian.override { electron = electron_44; })
      telegram-desktop
      qbittorrent
      rustdesk-flutter # plain rustdesk needs the unfree sciter UI
      zathura # PDF viewer
      brave-origin
      bitwarden-desktop
      bitwarden-cli # bw
      rbw # unofficial Bitwarden CLI, with an agent
      pinentry-gnome3 # rbw's master-password prompt
      onlyoffice-desktopeditors # offimatic suite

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
      wl-clipboard # wl-copy and wl-paste, also the watcher for cliphist
      cliphist # the history store itself
      wl-clip-persist # see the service below

      # Bound to Super+V in the COSMIC shortcuts.
      scripts.pick-clipboard

      # --- Audio device switching ------------------------------------------------
      scripts.pick-audio-output
      scripts.pick-audio-input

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
      torlink.packages.${system}.default # torlnk, from its own flake input

      # --- Build & misc tooling ----------------------------------------------
      just
      nh # nixos-rebuild front-end: build progress, package diffs, cleanup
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
      headsetcontrol # Arctis 7+ sidetone, battery and inactive time; udev rules in configuration.nix

      # --- Guitar ---------------------------------------------------------------
      tuxguitar # Guitar Pro files
      lingot # chromatic tuner
      hydrogen # drum machine for backing beats

      # Required by TuxGuitar
      fluidsynth
      soundfont-fluid

      guitarix # standalone amp and cab modeller
      carla # plugin host
      neural-amp-modeler-lv2 # amp captures
      qpwgraph # patchbay

      # neural-amp-modeler-lv2 is the model player alone -- its only ports are
      # input, output and quality. Most .nam captures are of the amp head into
      # a load box, so they need a cabinet IR after them or they sound like a
      # fizzy buzzsaw. NeuralRack loads the .nam and the IR in one plugin;
      # ir-lv2 is the general-purpose convolver for everything else.
      neuralrack
      ir-lv2

      # Plays .nam captures and IRs like the two above, but browses and fetches
      # them from tone3000.com inside the plugin window, which beats collecting
      # .nam files by hand. Repackaged upstream binaries; see the file.
      #
      # Not a replacement for the two above: it takes only A2-architecture .nam
      # files (23 layers, kernel sizes 6/15, 3 or 8 channels) and rejects
      # anything else outright -- "Only A2 NAM files are supported". The older
      # standard WaveNet captures that most of the community archives hold, the
      # ones in ~/Music/nam/models included, are 20 layers at 16/8 channels and
      # load only in neural-amp-modeler-lv2 and NeuralRack. Catalogue tones
      # pulled in-plugin are A2, so the split is by where the model came from.
      tone3000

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
      solfege # ear training

      # --- Agents -------------------------------------------------------------
      claude-code
      # nixpkgs' opencode 2.2.5 ships a stale node_modules FOD hash; drop the
      # override once nixpkgs fixes it.
      (opencode.overrideAttrs (old: {
        node_modules = old.node_modules.overrideAttrs {
          outputHash = "sha256-prx9dX7kUvs/E3zopkaPk5LXh3xJAy5sZeum/W8L7cA=";
        };
      }))
      openspec
      (callPackage ./pkgs/omp.nix { }) # oh-my-pi
      (callPackage ./pkgs/herdr-app.nix { inherit herdr-core; })
      herdr-core # hc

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

      # --- Lock screen, disabled ------------------------------------------------
      scripts.cosmic-greeter
    ];

    # Pins state-migration behaviour. Do not bump!
    stateVersion = "25.05";
  };

  # --- TONE3000 presets --------------------------------------------------------
  # The tarball's install.sh copies these into ~/.config/TONE3000/Presets/Factory,
  # which a derivation cannot write to, so link them from the store instead. The
  # plugin's own saved presets go in the parent directory and stay untouched.
  xdg.configFile."TONE3000/Presets/Factory".source = "${tone3000}/share/tone3000/presets";

  # --- direnv ------------------------------------------------------------------
  programs = {
    direnv = {
      enable = true;
      nix-direnv.enable = true;
    };

    # --- fuzzel ---------------------------------------------------------------------
    fuzzel = {
      enable = true;
      settings.main.width = 80;
    };

    # --- vicinae --------------------------------------------------------------------
    vicinae = {
      enable = true;
      systemd.enable = true;
    };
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
      cliphist-text = sessionService "Store text clipboard entries in cliphist" "${pkgs.wl-clipboard}/bin/wl-paste --type text --watch ${pkgs.cliphist}/bin/cliphist store";
      cliphist-image = sessionService "Store image clipboard entries in cliphist" "${pkgs.wl-clipboard}/bin/wl-paste --type image --watch ${pkgs.cliphist}/bin/cliphist store";

      # Wayland hands the clipboard to the source window, not to the compositor,
      # so copying from a program and then closing it leaves an empty clipboard.
      # This takes ownership of the selection once the original owner goes away.
      # `regular` only -- on `both` it also claims the primary selection, which is
      # what middle-click paste reads, and that gets noticeable in a terminal.
      wl-clip-persist = sessionService "Keep the Wayland clipboard after the source window exits" "${pkgs.wl-clip-persist}/bin/wl-clip-persist --clipboard regular";

      # When vicinae finds no StatusNotifierWatcher on the bus it becomes the tray
      # host itself. At login it beats cosmic-panel's status-area applet by a few
      # seconds, then hands the name over, and every tray item registered in the
      # meantime (vicinae's own, Bitwarden's) shows up twice in the panel. Hold it
      # until COSMIC's watcher owns the name. org.kde.StatusNotifierWatcher isn't
      # D-Bus activatable, so polling it doesn't start anything. Give up after 30s
      # so vicinae still starts in a session with no tray.
      vicinae.Service.ExecStartPre = "${pkgs.writeShellScript "wait-for-tray" ''
        for _ in $(${pkgs.coreutils}/bin/seq 60); do
          ${pkgs.systemd}/bin/busctl --user status org.kde.StatusNotifierWatcher >/dev/null 2>&1 && exit 0
          ${pkgs.coreutils}/bin/sleep 0.5
        done
        echo "no StatusNotifierWatcher after 30s; starting anyway"
      ''}";
    };

  # --- Reading time ---------------------------------------------------------------
  services.koreader-sync.enable = true;

  # --- File sync ------------------------------------------------------------------
  services.syncthing.enable = true;

  # --- zellij at shutdown ---------------------------------------------------------
  # zellij 0.45.1 registers a SIGTERM handler each time a pane's process exits
  # (handle_command_exit in zellij-server/src/os_input_output_unix.rs runs only
  # after child.wait() has returned) and signal-hook never restores the default
  # action. So once any pane has closed, the server ignores SIGTERM for the rest
  # of its life, and stopping Ghostty's scope at shutdown sat out the full stop
  # timeout before the SIGKILL. SIGHUP is not caught, so sending it alongside
  # SIGTERM ends the server straight away. The prefix drop-in matches every
  # transient app-ghostty-surface-transient-<pid>.scope.
  xdg.configFile."systemd/user/app-ghostty-.scope.d/sighup.conf".text = ''
    [Scope]
    SendSIGHUP=yes
  '';
}
