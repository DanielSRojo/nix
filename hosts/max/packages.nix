{ pkgs, ... }:
{
  # GUI apps only. Command line tools are in home/darwin-packages.nix.
  environment.systemPackages = with pkgs; [
    brave
    caffeine
    flameshot
    ghostty-bin
    maccy
    notion-app
    obsidian
    slack
    the-unarchiver
  ];
}
