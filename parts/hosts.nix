{ inputs, self, ... }:

let
  system = "x86_64-linux";
in
{
  flake.nixosConfigurations.bluebox = inputs.nixpkgs.lib.nixosSystem {
    inherit system;
    specialArgs = { inherit self; };
    modules = [
      ../hosts/bluebox

      inputs.bootvine.nixosModules.default

      inputs.nix-index-database.nixosModules.nix-index

      # Stops ssh passing TERM=xterm-rex to hosts that can't resolve it
      {
        programs.ssh.extraConfig = ''
          Include ${inputs.rex.packages.${system}.rex}/share/rex/ssh_config.d/50-rex.conf
        '';
      }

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

          sharedModules = [
            inputs.reader.homeManagerModules.default
            inputs.rex.homeManagerModules.default
          ];

          users.dsrojo = import ../home/linux.nix;
        };
      }
    ];
  };
}
