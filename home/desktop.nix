{ zen-browser }:
{ lib, pkgs, ... }:

let
  scripts = import ../scripts { inherit pkgs; };
in
{
  home.packages = with pkgs; [
    ghostty
    # No text-to-speech: drops piper-tts and speechd from the closure
    (calibre.override { speechSupport = false; })
    # nixpkgs pins this to electron_43: electron >=44.11.5 breaks startup
    # and vault indexing (nixos/nixpkgs#594743).
    obsidian
    telegram-desktop
    qbittorrent
    rustdesk-flutter # plain rustdesk needs the unfree sciter UI
    zathura # PDF viewer
    bitwarden-desktop
    bitwarden-cli # bw
    rbw # unofficial Bitwarden CLI, with an agent
    pinentry-gnome3 # rbw's master-password prompt
    onlyoffice-desktopeditors # offimatic suite

    # From its own flake input
    zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.default

    brave-origin # the stripped-down Brave build, free on Linux

    scripts.pick-audio-output
    scripts.pick-audio-input
  ];

  programs = {
    fuzzel = {
      enable = true;
      settings.main.width = 80;
    };

    vicinae = {
      enable = true;
      systemd.enable = true;
    };
  };

  # Without a StatusNotifierWatcher, vicinae becomes the tray host itself. At
  # login it beats cosmic-panel by a few seconds, and tray items registered in
  # between show up twice. So wait for COSMIC's watcher, at most 30s. Polling
  # it is safe: it isn't D-Bus activatable.
  systemd.user.services.vicinae.Service.ExecStartPre = lib.getExe scripts.wait-for-tray;
}
