{ config, inputs, ... }:

{
  nix-homebrew = {
    autoMigrate = true;
    mutableTaps = false;
    taps."lzhgus/homebrew-tap" = inputs.homebrew-lzhgus;
    trust.casks = [ "lzhgus/tap/capso" ];
  };

  homebrew = {
    taps = builtins.attrNames config.nix-homebrew.taps;
    onActivation.cleanup = "zap";

    brews = [
      # Not in nix: pulls python3.14-ecdsa, which nixpkgs marks insecure.
      "checkov"
      "droast"
    ];

    casks = [
      # Not in nix: depends on python3Packages.fabric, broken with invoke 3 (NixOS/nixpkgs#575989).
      "azure-cli"
      # nixpkgs builds it ad-hoc signed
      "bitwarden"

      "lzhgus/tap/capso"
      "google-drive"
      "granola"
      "mac-mouse-fix"
      "meetily"
      # nixpkgs lags, and Teams cannot update itself from the read-only store
      "microsoft-teams"
      "onlyoffice"
      # native macOS client that is not on nixpkgs
      "telegram"
      "tidal"
      "tinycast"
      "windows-app"
      "zen"
    ];
  };
}
