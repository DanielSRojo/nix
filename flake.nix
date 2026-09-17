{
  description = "danielsrojo's NixOS configuration for bluebox";

  inputs = {
    # Rolling, like Arch. Matches the freshness pacman used to give.
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      nixpkgs,
      home-manager,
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

          # home-manager as a NixOS module rather than standalone: one
          # `nixos-rebuild switch` now applies system and user config together,
          # and the two can never be activated against different generations.
          home-manager.nixosModules.home-manager
          {
            # Share the system nixpkgs instead of instantiating a second one.
            # Without this, home.nix evaluates its own pkgs and the closure is
            # built twice from the same lock.
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.users.dsrojo = import ./home.nix;
          }
        ];
      };

      # nixfmt-tree wraps nixfmt for `nix fmt`; the bare nixfmt binary
      # reads stdin when given no paths and would hang.
      formatter.${system} = nixpkgs.legacyPackages.${system}.nixfmt-tree;
    };
}
