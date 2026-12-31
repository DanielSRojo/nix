{
  inputs,
  self,
  lib,
  ...
}:

{
  flake.darwinConfigurations.max = inputs.nix-darwin.lib.darwinSystem {
    specialArgs = {
      inherit inputs self;
      username = "dsrojo";
    };
    modules = [
      ../hosts/max
      inputs.nix-homebrew.darwinModules.nix-homebrew
      inputs.home-manager-darwin.darwinModules.home-manager
      (
        { username, ... }:
        {
          users.users.${username}.home = "/Users/${username}";

          home-manager = {
            useGlobalPkgs = true;
            useUserPackages = true;
            extraSpecialArgs = { inherit inputs username; };
            users.${username} = import ../home/darwin.nix;
          };
        }
      )
    ];
  };

  perSystem =
    { system, ... }:
    {
      checks = lib.optionalAttrs (system == "aarch64-darwin") {
        max = self.darwinConfigurations.max.system;
      };
    };
}
