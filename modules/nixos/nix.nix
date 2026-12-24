{ lib, ... }:

{
  nixpkgs.config.allowUnfreePredicate =
    pkg:
    builtins.elem (lib.getName pkg) [
      "steam"
      "steam-unwrapped"
      "claude-code"
      "obsidian"
      "reaper"
    ];

  # gtk2 is marked broken ahead of its removal before NixOS 27.05, but
  # onlyoffice-desktopeditors still bundles it in its FHS env. Drop this once
  # onlyoffice migrates off it.
  nixpkgs.config.problems.handlers."gtk+".broken = "warn";

  nix = {
    settings.experimental-features = [
      "nix-command"
      "flakes"
    ];

    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 90d";
    };
  };
}
