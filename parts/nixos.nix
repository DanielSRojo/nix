{ inputs, self, ... }:

{
  flake.nixosConfigurations.bluebox = inputs.nixpkgs.lib.nixosSystem {
    specialArgs = { inherit inputs self; };
    modules = [ ../hosts/bluebox ];
  };
}
