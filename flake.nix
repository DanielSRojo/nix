{
  description = "danielsrojo's NixOS configuration for bluebox";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Zen is not in nixpkgs, and this is the only third-party input here. It
    # repackages upstream's binary release rather than building from source, so
    # browser updates come from whoever maintains this flake -- a wider trust
    # boundary than everything else in this file. The pin in flake.lock is what
    # keeps that bounded: updates arrive on `just update`, never on their own.
    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
      # It pins its own home-manager too; without this the lock carries a
      # second copy at a different revision than the one actually activating
      # this system.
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

            # Flake inputs are not in scope inside home.nix on their own; only
            # what is named here reaches it.
            home-manager.extraSpecialArgs = { inherit zen-browser system; };

            home-manager.users.dsrojo = import ./home.nix;
          }
        ];
      };

      # nixfmt-tree wraps nixfmt for `nix fmt`; the bare nixfmt binary
      # reads stdin when given no paths and would hang.
      formatter.${system} = nixpkgs.legacyPackages.${system}.nixfmt-tree;
    };
}
