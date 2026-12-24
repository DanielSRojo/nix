{
  pkgs,
  zen-browser,
  system,
  ...
}:

{
  home.packages =
    with pkgs;
    let
      scripts = import ../scripts { inherit pkgs; };
    in
    [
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

      # --- Audio device switching ------------------------------------------------
      scripts.pick-audio-output
      scripts.pick-audio-input

      # --- Lock screen, disabled ------------------------------------------------
      scripts.cosmic-greeter
    ];

  programs = {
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

  # When vicinae finds no StatusNotifierWatcher on the bus it becomes the tray
  # host itself. At login it beats cosmic-panel's status-area applet by a few
  # seconds, then hands the name over, and every tray item registered in the
  # meantime (vicinae's own, Bitwarden's) shows up twice in the panel. Hold it
  # until COSMIC's watcher owns the name. org.kde.StatusNotifierWatcher isn't
  # D-Bus activatable, so polling it doesn't start anything. Give up after 30s
  # so vicinae still starts in a session with no tray.
  systemd.user.services.vicinae.Service.ExecStartPre = "${pkgs.writeShellScript "wait-for-tray" ''
    for _ in $(${pkgs.coreutils}/bin/seq 60); do
      ${pkgs.systemd}/bin/busctl --user status org.kde.StatusNotifierWatcher >/dev/null 2>&1 && exit 0
      ${pkgs.coreutils}/bin/sleep 0.5
    done
    echo "no StatusNotifierWatcher after 30s; starting anyway"
  ''}";
}
