{ inputs, ... }:

let
  system = "x86_64-linux";
in
{
  flake.nixosConfigurations.bluebox = inputs.nixpkgs.lib.nixosSystem {
    inherit system;
    modules = [
      ../hosts/bluebox

      inputs.bootvine.nixosModules.default

      # The NixOS module rather than the home-manager one: it hooks fish
      # through `programs.fish.interactiveShellInit`, and home-manager's
      # fish module is off here because stow owns ~/.config/fish.
      inputs.nix-index-database.nixosModules.nix-index

      # As a NixOS module rather than standalone, so rebuilds
      # apply system and user config against the same generation.
      inputs.home-manager.nixosModules.home-manager
      {
        home-manager = {
          # Share the system nixpkgs
          useGlobalPkgs = true;
          useUserPackages = true;

          # Make flake input into home/ scope
          extraSpecialArgs = {
            inherit (inputs) zen-browser torlink;
            inherit system;
          };

          sharedModules = [ inputs.reader.homeManagerModules.default ];

          users.dsrojo = import ../home/linux.nix;
        };
      }
    ];
  };
}
