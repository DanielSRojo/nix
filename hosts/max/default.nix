{
  pkgs,
  self,
  username,
  ...
}:

{
  imports = [
    ../../modules/darwin
    self.darwinModules.fish
    self.darwinModules.homebrew
    ./packages.nix
    ./homebrew.nix
  ];

  nixpkgs.hostPlatform = "aarch64-darwin";

  local = {
    homebrew.enable = true;
    fish.enable = true;
  };

  fonts.packages = with pkgs; [
    nerd-fonts.fira-code
    nerd-fonts.monaspace
  ];

  system = {
    primaryUser = username;
    stateVersion = 6;
    defaults.CustomUserPreferences."com.tinyspeck.slackmacgap" = {
      SlackNoAutoUpdates = true;
      SUEnableAutomaticChecks = 0;
    };
  };
}
