{
  description = "danielsrojo's home-manager configuration";

  inputs = {
    # Rolling, like Arch. Matches the freshness you get from pacman.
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
      pkgs = nixpkgs.legacyPackages.${system};
    in
    {
      # Standalone home-manager: this host runs Omarchy/Arch, not NixOS.
      # Activate with `just switch` (see justfile).
      homeConfigurations."dsrojo@bluebox" = home-manager.lib.homeManagerConfiguration {
        inherit pkgs;
        modules = [ ./home.nix ];
      };

      # Pinned by flake.lock, so `just switch` uses the same home-manager
      # the configuration was evaluated against.
      packages.${system}.home-manager = home-manager.packages.${system}.default;

      # nixfmt-tree wraps nixfmt for `nix fmt`; the bare nixfmt binary
      # reads stdin when given no paths and would hang.
      formatter.${system} = pkgs.nixfmt-tree;
    };
}
