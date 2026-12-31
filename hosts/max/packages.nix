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

  launchd.user.agents.maccy.serviceConfig = {
    ProgramArguments = [
      "/usr/bin/open"
      "/Applications/Nix Apps/Maccy.app"
    ];
    RunAtLoad = true;
  };
}
