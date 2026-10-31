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

    # Ships a prebuilt nix-index database, so `nix-index` never has to be run
    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Terminal torrent finder; not in nixpkgs. Upstream's flake points its
    # README at a Forgejo mirror; the GitHub repo carries the same flake.
    torlink = {
      url = "github:baairon/torlink";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # KOReader -> Obsidian reading-time sync
    reader = {
      url = "git+file:///home/dsrojo/code/github.com/danielsrojo/reader";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      nixpkgs,
      home-manager,
      zen-browser,
      nix-index-database,
      torlink,
      reader,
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

          # The NixOS module rather than the home-manager one: it hooks fish
          # through `programs.fish.interactiveShellInit`, and home-manager's
          # fish module is off here because stow owns ~/.config/fish.
          nix-index-database.nixosModules.nix-index

          # As a NixOS module rather than standalone, so rebuilds
          # apply system and user config against the same generation.
          home-manager.nixosModules.home-manager
          {
            home-manager = {
              # Share the system nixpkgs
              useGlobalPkgs = true;
              useUserPackages = true;

              # Make flake input into home.nix' scope
              extraSpecialArgs = { inherit zen-browser torlink system; };

              sharedModules = [ reader.homeManagerModules.default ];

              users.dsrojo = import ./home.nix;

            };
          }
        ];
      };

      # nixfmt-tree wraps nixfmt for `nix fmt` to avoid hangs.
      formatter.${system} = nixpkgs.legacyPackages.${system}.nixfmt-tree;
    };
}
