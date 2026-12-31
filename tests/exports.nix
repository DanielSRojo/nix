{
  inputs,
  self,
  lib,
  system,
  pkgs,
}:

let
  nixos =
    modules:
    (inputs.nixpkgs.lib.nixosSystem {
      inherit system;
      modules = modules ++ [
        {
          boot.isContainer = true;
          nixpkgs.config.allowUnfree = true;
          system.stateVersion = "26.05";
          users.users.alice.isNormalUser = true;
        }
      ];
    }).config;

  darwin =
    modules:
    (inputs.nix-darwin.lib.darwinSystem {
      modules = modules ++ [
        {
          nixpkgs.hostPlatform = system;
          system.stateVersion = 6;
          system.primaryUser = "alice";
          users.users.alice.home = "/Users/alice";
        }
      ];
    }).config;

  withHomeManager = [
    inputs.home-manager.nixosModules.home-manager
    {
      home-manager.useGlobalPkgs = true;
      nixpkgs.config.problems.handlers."gtk+".broken = "warn";
      home-manager.users.alice.home.stateVersion = "25.05";
    }
  ];

  inherit (self) nixosModules darwinModules;

  gaming = {
    imports = [ nixosModules.gaming ];
    local.gaming.enable = true;
  };
  guitar = {
    imports = [ nixosModules.guitar ];
    local.guitar.enable = true;
  };
  low-latency = {
    imports = [ nixosModules.low-latency ];
    local.audio.lowLatency.enable = true;
    services.pipewire.enable = true;
  };
  server = {
    imports = [ nixosModules.server ];
    local.server = {
      enable = true;
      immich.enable = true;
      navidrome.enable = true;
      jellyfin.enable = true;
    };
  };

  requireThat = condition: message: config: lib.throwIfNot (condition config) message config;

  toplevel = config: config.system.build.toplevel.drvPath;

  cases = {
    x86_64-linux = {
      gaming = toplevel (nixos [ gaming ]);
      guitar = toplevel (nixos [ guitar ]);
      low-latency = toplevel (nixos [ low-latency ]);
      server = toplevel (
        requireThat (c: c.local.server.lanInterfaces == [ ]) "server opens an interface by default" (nixos [
          server
        ])
      );
      every-nixos-module = toplevel (
        requireThat (c: c.home-manager.users.alice.local.gaming.enable)
          "gaming did not turn on its home half"
          (
            requireThat (c: c.home-manager.users.alice.local.guitar.enable)
              "guitar did not turn on its home half"
              (
                nixos (
                  withHomeManager
                  ++ [
                    gaming
                    guitar
                    low-latency
                    server
                  ]
                )
              )
          )
      );
    };

    aarch64-darwin = {
      homebrew =
        (darwin [
          darwinModules.homebrew
          { local.homebrew.enable = true; }
        ]).system.build.toplevel.drvPath;
      homebrew-keeps-apps =
        (requireThat (c: c.homebrew.onActivation.cleanup == "none") "homebrew removes apps by default" (
          darwin [
            darwinModules.homebrew
            { local.homebrew.enable = true; }
          ]
        )).system.build.toplevel.drvPath;
      fish =
        (darwin [
          darwinModules.fish
          { local.fish.enable = true; }
        ]).system.build.toplevel.drvPath;
    };
  };
in
pkgs.writeText "exports" (
  lib.concatLines (
    lib.mapAttrsToList (name: drv: "${name} ${builtins.unsafeDiscardStringContext drv}") (
      cases.${system} or { }
    )
  )
)
