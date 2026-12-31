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

  withInputs = name: module: {
    key = "danielsrojo/nix#homeModules.${name}";
    imports = [ module ];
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
      agents = withInputs "agents" (
        import ../home/agents.nix {
          inherit (inputs) llm-agents;
          overlay = self.overlays.default;
        }
      );
      bat = ../home/bat.nix;
      cli = withInputs "cli" (import ../home/cli.nix { inherit (inputs) torlink; });
      clipboard = ../home/clipboard.nix;
      cloud = ../home/cloud.nix;
      containers = ../home/containers.nix;
      desktop = withInputs "desktop" (import ../home/desktop.nix { inherit (inputs) zen-browser; });
      editor = ../home/editor.nix;
      fish = ../home/fish.nix;
      gaming = ../home/gaming.nix;
      git-tools = ../home/git-tools.nix;
      guitar = withInputs "guitar" (import ../home/guitar.nix self.overlays.default);
      kubernetes = ../home/kubernetes.nix;
      packages = ../home/packages.nix;
      rex = withInputs "rex" {
        imports = [
          inputs.rex.homeManagerModules.default
          ../home/rex.nix
        ];
      };
      shell = ../home/shell.nix;
      starship = ../home/starship.nix;
      toolchains = ../home/toolchains.nix;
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
