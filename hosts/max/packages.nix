{ pkgs, ... }:
{
  # GUI apps only. Command line tools are in home/darwin-packages.nix.
  environment.systemPackages = with pkgs; [
    brave
    flameshot
    ghostty-bin
    maccy
    notion-app
    slack
    the-unarchiver
  ];
}
