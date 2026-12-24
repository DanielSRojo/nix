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
      # Prevent cloud misconfigurations during build-time for IaC tools.
      # Not in nix: pulls python3.14-ecdsa, which nixpkgs marks insecure.
      "checkov"
      # Opinionated Dockerfile linter
      "droast"
      # Orientation map for AI agents
      "charliesbot/tap/tingle"
    ];

    casks = [
      # Memory training application
      "anki"
      # Not in nix: depends on python3Packages.fabric, broken with invoke 3 (NixOS/nixpkgs#575989).
      "azure-cli"
      # Desktop password and login vault
      "bitwarden"
      # Web browser focusing on privacy
      "brave-browser"
      # Utility that prevents the system from going to sleep
      "caffeine"
      # Open-source screenshot and screen recording
      "lzhgus/tap/capso"
      # Web browser
      "firefox"
      # Terminal emulator that uses platform-native UI and GPU acceleration
      "ghostty"
      # Client for the Google Drive storage service
      "google-drive"
      # AI-powered notepad for meetings
      "granola"
      # Mouse utility to add gesture functions and smooth scrolling to 3rd party mice
      "mac-mouse-fix"
      # Clipboard manager
      "maccy"
      # Meet, chat, call, and collaborate in just one place
      "microsoft-teams"
      # Knowledge base that works on top of a local folder of plain text Markdown files
      "obsidian"
      # Document editor
      "onlyoffice"
      # Team communication and collaboration software
      "slack"
      # Messaging app with a focus on speed and security
      "telegram"
      # Unpacks archive files
      "the-unarchiver"
      # Music streaming service with high fidelity sound and hi-def video quality
      "tidal"
      # Tiny, fully native launcher, hotkeys, and clipboard history
      "tinycast"
      # Connect to Windows
      "windows-app"
      # Gecko based web browser
      "zen"
    ];
  };
}
