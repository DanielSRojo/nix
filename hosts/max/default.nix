{
  pkgs,
  lib,
  username,
  ...
}:

{
  imports = [
    ../../modules/darwin
    ./packages.nix
    ./homebrew.nix
  ];

  nixpkgs.hostPlatform = "aarch64-darwin";

  local = {
    homebrew.enable = true;
    fish.enable = true;
    syncthing.enable = true;
  };

  fonts.packages = with pkgs; [
    nerd-fonts.fira-code
    nerd-fonts.monaspace
  ];

  # The ghostty cask ships no `binary` stanza, so expose the CLI from the app bundle.
  environment.systemPath = lib.mkOrder 1002 [ "/Applications/Ghostty.app/Contents/MacOS" ];

  system = {
    primaryUser = username;
    stateVersion = 6;
    defaults.CustomUserPreferences."com.tinyspeck.slackmacgap" = {
      SlackNoAutoUpdates = true;
      SUEnableAutomaticChecks = 0;
    };
  };
}
