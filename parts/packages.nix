{ lib, ... }:

{
  perSystem =
    {
      config,
      pkgs,
      system,
      ...
    }:
    {
      packages = lib.optionalAttrs (system == "x86_64-linux") rec {
        aida-x = pkgs.callPackage ../pkgs/aida-x.nix { };
        herdr-core = pkgs.callPackage ../pkgs/herdr-core.nix { };
        herdr-app = pkgs.callPackage ../pkgs/herdr-app.nix { inherit herdr-core; };
        omp = pkgs.callPackage ../pkgs/omp.nix { };
        tone3000 = pkgs.callPackage ../pkgs/tone3000.nix { };
      };

      checks =
        config.packages
        // lib.optionalAttrs (system == "x86_64-linux") {
          low-latency = pkgs.testers.runNixOSTest ../tests/low-latency.nix;
        };
    };
}
