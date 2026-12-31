{
  inputs,
  self,
  lib,
  ...
}:

{
  flake.darwinConfigurations.max = inputs.nix-darwin.lib.darwinSystem {
    specialArgs = { inherit inputs self; };
    modules = [ ../hosts/max ];
  };

  perSystem =
    { system, ... }:
    {
      checks = lib.optionalAttrs (system == "aarch64-darwin") {
        max = self.darwinConfigurations.max.system;
      };
    };
}
