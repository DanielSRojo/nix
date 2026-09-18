{
  description = "danielsrojo's NixOS configuration for bluebox";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Zen is not in nixpkgs. This input repackages upstream's binary release
    # rather than building from source -- a wider trust boundary than anything
    # else here, bounded by the pin in flake.lock.
    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
      # It pins its own home-manager too; without this the lock carries a second
      # copy at a different revision than the one activating this system.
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

          # As a NixOS module rather than standalone, so one `nixos-rebuild
          # switch` applies system and user config against the same generation.
          home-manager.nixosModules.home-manager
          {
            # Share the system nixpkgs; without this home.nix evaluates its own
            # and the closure is built twice from the same lock.
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;

            # Flake inputs are not in scope inside home.nix unless named here.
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
