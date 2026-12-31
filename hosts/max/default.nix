{
  inputs,
  pkgs,
  self,
  ...
}:

let
  username = "dsrojo";
in
{
  imports = [
    ../../modules/darwin
    self.darwinModules.fish
    self.darwinModules.homebrew
    ./packages.nix
    ./homebrew.nix
    inputs.determinate.darwinModules.default
    inputs.home-manager-darwin.darwinModules.home-manager
  ];

  nixpkgs.hostPlatform = "aarch64-darwin";

  local = {
    homebrew.enable = true;
    fish.enable = true;
  };

  users.users.${username}.home = "/Users/${username}";

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    extraSpecialArgs = { inherit inputs self username; };
    users.${username}.imports = [
      ../../home/darwin.nix
      ./home.nix
    ];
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
