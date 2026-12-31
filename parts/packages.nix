{ lib, self, ... }:

{
  flake.overlays.default =
    final: _:
    lib.packagesFromDirectoryRecursive {
      inherit (final) callPackage;
      directory = ../pkgs;
    };

  perSystem =
    {
      config,
      pkgs,
      system,
      ...
    }:
    {
      packages = lib.optionalAttrs (system == "x86_64-linux") (
        self.overlays.default (pkgs.extend self.overlays.default) pkgs
      );

      checks =
        config.packages
        // lib.optionalAttrs (system == "x86_64-linux") {
          low-latency = pkgs.testers.runNixOSTest ../tests/low-latency.nix;
        };
    };
}
