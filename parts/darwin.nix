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
