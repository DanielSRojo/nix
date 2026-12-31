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

  inherit (self) nixosModules darwinModules homeModules;

  homeInputs =
    if pkgs.stdenv.hostPlatform.isDarwin then
      {
        inherit (inputs) home-manager-darwin nixpkgs-darwin;
        home-manager = inputs.home-manager-darwin;
        nixpkgs = inputs.nixpkgs-darwin;
        homeDirectory = "/Users/alice";
      }
    else
      {
        inherit (inputs) home-manager nixpkgs;
        homeDirectory = "/home/alice";
      };

  homeConfiguration =
    modules:
    homeInputs.home-manager.lib.homeManagerConfiguration {
      pkgs = import homeInputs.nixpkgs {
        inherit system;
        config = {
          allowUnfree = true;
          problems.handlers."gtk+".broken = "warn";
        };
      };
      modules = modules ++ [
        {
          home = {
            username = "alice";
            inherit (homeInputs) homeDirectory;
            stateVersion = "26.05";
          };
        }
      ];
    };

  home = modules: (homeConfiguration modules).activationPackage.drvPath;

  homeCases =
    names:
    lib.listToAttrs (map (name: lib.nameValuePair "home-${name}" (home [ homeModules.${name} ])) names)
    // {
      every-home-module = home (map (name: homeModules.${name}) names);
    };

  shared = [
    "packages"
    "editor"
    "fish"
    "bat"
    "starship"
    "rex"
    "agents"
    "cli"
    "cloud"
    "git-tools"
    "kubernetes"
    "toolchains"
  ];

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

  requireThat =
    condition: message: config:
    lib.throwIfNot (condition config) message config;

  toplevel = config: config.system.build.toplevel.drvPath;

  cases = {
    x86_64-linux =
      homeCases (
        shared
        ++ [
          "shell"
          "desktop"
          "clipboard"
          "gaming"
          "guitar"
        ]
      )
      // {
        shell-leaves-rex-to-the-user =
          let
            packages = (homeConfiguration [ homeModules.shell ]).config.home.packages;
          in
          lib.throwIf (lib.any (p: lib.getName p == "rex") packages) "shell installs rex" (home [
            homeModules.shell
          ]);
        shell-beside-own-rex = home [
          homeModules.shell
          inputs.rex.homeManagerModules.default
          {
            programs.rex = {
              enable = true;
              sshGuard = false;
            };
          }
        ];
        desktop-keeps-lock-screen = toplevel (
          requireThat (
            _:
            !lib.any (p: lib.getName p == "cosmic-greeter")
              (homeConfiguration [ homeModules.desktop ]).config.home.packages
          ) "desktop replaces the COSMIC lock screen" (nixos [ ])
        );
        guitar-finds-plugins = toplevel (
          requireThat (
            c: lib.hasInfix "$HOME/.nix-profile/lib/lv2" c.environment.sessionVariables.LV2_PATH
          ) "guitar misses plugins in the default Home Manager profile" (nixos [ guitar ])
        );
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

    aarch64-darwin = homeCases (shared ++ [ "containers" ]) // {
      homebrew =
        (darwin [
          darwinModules.homebrew
          { local.homebrew.enable = true; }
        ]).system.build.toplevel.drvPath;
      homebrew-keeps-apps =
        (requireThat (c: c.homebrew.onActivation.cleanup == "none") "homebrew removes apps by default"
          (darwin [
            darwinModules.homebrew
            { local.homebrew.enable = true; }
          ])
        ).system.build.toplevel.drvPath;
      homebrew-keeps-existing-install =
        (requireThat (c: !c.nix-homebrew.autoMigrate && c.nix-homebrew.mutableTaps)
          "homebrew takes over an existing install by default"
          (darwin [
            darwinModules.homebrew
            { local.homebrew.enable = true; }
          ])
        ).system.build.toplevel.drvPath;
      homebrew-settings-are-overridable =
        (darwin [
          darwinModules.homebrew
          {
            local.homebrew.enable = true;
            nix-homebrew.enableRosetta = false;
            homebrew.onActivation = {
              autoUpdate = true;
              upgrade = true;
            };
          }
        ]).system.build.toplevel.drvPath;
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
