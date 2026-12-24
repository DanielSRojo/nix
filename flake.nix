{
  description = "My NixOS configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };

    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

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
    inputs@{ flake-parts, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [
        "x86_64-linux"
        "aarch64-darwin"
      ];

      imports = [
        ./parts/hosts.nix
        ./parts/packages.nix
        ./parts/treefmt.nix
        ./parts/devshell.nix
      ];
    };
}
