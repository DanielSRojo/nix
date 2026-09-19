{
  description = "My NixOS configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
      # Pins its own home-manager to follow the same revision as this system
      inputs.home-manager.follows = "home-manager";
    };
  };

  outputs =
    {
      nixpkgs,
      home-manager,
      zen-browser,
      ...
    }:
    let
      system = "x86_64-linux";
    in
    {
      nixosConfigurations.bluebox = nixpkgs.lib.nixosSystem {
        inherit system;
        modules = [
          ./hardware-configuration.nix
          ./configuration.nix

          # As a NixOS module rather than standalone, so rebuilds
          # apply system and user config against the same generation.
          home-manager.nixosModules.home-manager
          {
            # Share the system nixpkgs
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;

            # Make flake input into home.nix' scope
            home-manager.extraSpecialArgs = { inherit zen-browser system; };

            home-manager.users.dsrojo = import ./home.nix;
          }
        ];
      };

      # nixfmt-tree wraps nixfmt for `nix fmt` to avoid hangs.
      formatter.${system} = nixpkgs.legacyPackages.${system}.nixfmt-tree;
    };
}
