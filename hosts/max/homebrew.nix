{ username, ... }:
{
  homebrew = {
    enable = true;
    user = username;

    onActivation = {
      autoUpdate = true;
      # Deliberately off. With upgrade = true every activation silently upgrades
      # every cask, so an unrelated config change could jump Slack or Arc a major
      # version, and `just brew-diff` (which only previews adds and zaps) would
      # not show it. Upgrade explicitly with `just brew-upgrade`.
      upgrade = false;
      cleanup = "zap";
    };

    taps = [
      "charliesbot/tap"
      "lzhgus/tap"
    ];

    brews = [
      # Not in nix: pulls python3.14-ecdsa, which nixpkgs marks insecure.
      "checkov"
      "droast"
      "charliesbot/tap/tingle"
    ];

    casks = [
      "anki"
      # Not in nix: depends on python3Packages.fabric, broken with invoke 3 (NixOS/nixpkgs#575989).
      "azure-cli"
      "bitwarden"
      "brave-browser"
      "caffeine"
      "lzhgus/tap/capso"
      "firefox"
      "ghostty"
      "google-drive"
      "granola"
      "mac-mouse-fix"
      "maccy"
      "meetily"
      "microsoft-teams"
      "obsidian"
      "onlyoffice"
      "slack"
      "telegram"
      "the-unarchiver"
      "tidal"
      "tinycast"
      "windows-app"
      "zen"
    ];
  };
}
