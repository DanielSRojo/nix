{
  inputs,
  self,
  lib,
  ...
}:

let
  withHomeHalf = system: home: {
    imports = [
      system
      (
        { options, ... }:
        {
          config = lib.optionalAttrs (options ? home-manager) {
            home-manager.sharedModules = [ home ];
          };
        }
      )
    ];
  };
in
{
  flake = {
    nixosModules = {
      gaming = withHomeHalf ../modules/nixos/gaming.nix self.homeModules.gaming;
      guitar = withHomeHalf ../modules/nixos/guitar.nix self.homeModules.guitar;
      low-latency = ../modules/nixos/low-latency.nix;
      server = ../modules/nixos/server;
    };

    darwinModules = {
      fish = ../modules/darwin/fish.nix;
      homebrew = {
        key = "danielsrojo/nix#darwinModules.homebrew";
        imports = [
          inputs.nix-homebrew.darwinModules.nix-homebrew
          (import ../modules/darwin/homebrew.nix { brewSrc = inputs.nix-homebrew.inputs.brew-src; })
        ];
      };
    };

    homeModules = {
      gaming = ../home/gaming.nix;
      guitar = ../home/guitar.nix;
    };
  };

  perSystem =
    { pkgs, system, ... }:
    {
      checks.exports = import ../tests/exports.nix {
        inherit
          inputs
          self
          lib
          system
          pkgs
          ;
      };
    };
}
