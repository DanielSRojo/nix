{
  pkgs,
  config,
  inputs,
  self,
  username,
  ...
}:

let
  # Homebrew (6.0.22 at time of writing) crashes with `nil.to_sym` when a
  # cask's arch depends_on has no :type key. Use safe navigation (&.) until
  # upstream fixes it. --replace-fail so the build breaks loudly once
  # upstream lands a guard, instead of silently carrying a dead patch.
  patchedBrewSrc = pkgs.runCommand "brew-nil-fix" { } ''
    cp -r ${inputs.nix-homebrew.inputs.brew-src} $out
    chmod -R u+w $out/Library/Homebrew/api
    substituteInPlace $out/Library/Homebrew/api/cask/cask_struct_generator.rb \
      --replace-fail '.first[:type].to_sym ==' '.first[:type]&.to_sym =='
  '';
in
{
  imports = [
    ./packages.nix
    ./homebrew.nix
  ];

  nixpkgs = {
    config = {
      allowUnfree = true;
    };
    hostPlatform = "aarch64-darwin";
  };

  fonts.packages = with pkgs; [
    nerd-fonts.fira-code
    nerd-fonts.monaspace
  ];

  # Determinate manages the Nix installation, so disable nix-darwin's management.
  nix.enable = false;

  environment.systemPath = [
    "/run/current-system/sw/bin"
    "/opt/homebrew/bin"
    "/opt/homebrew/sbin"
    # The ghostty cask ships no `binary` stanza, so expose the CLI from the app bundle.
    "/Applications/Ghostty.app/Contents/MacOS"
  ];

  system = {
    primaryUser = username;
    stateVersion = 6;
    configurationRevision = self.rev or self.dirtyRev or null; # Set Git commit hash for darwin-version
    activationScripts.applications.text =
      let
        env = pkgs.buildEnv {
          name = "system-applications";
          paths = config.environment.systemPackages;
          pathsToLink = [ "/Applications" ];
        };
      in
      pkgs.lib.mkForce ''
        echo "setting up /Applications..." >&2
        rm -rf /Applications/Nix\ Apps
        mkdir -p /Applications/Nix\ Apps
        find ${env}/Applications -maxdepth 1 -type l -exec readlink '{}' + |
        while read -r src; do
          app_name=$(basename "$src")
          echo "copying $src" >&2
          ${pkgs.mkalias}/bin/mkalias "$src" "/Applications/Nix Apps/$app_name"
        done
      '';
    defaults.CustomUserPreferences = {
      "com.tinyspeck.slackmacgap" = {
        SlackNoAutoUpdates = true;
        SUEnableAutomaticChecks = 0;
      };
    };
  };

  # `just switch` runs darwin-rebuild under sudo; authenticate with Touch ID
  # rather than typing the password on every activation.
  security.pam.services.sudo_local.touchIdAuth = true;

  programs = {
    fish = {
      enable = true;
      shellInit = ''
        fish_add_path /opt/homebrew/bin
        set -a fish_function_path /etc/profiles/per-user/${username}/share/fish/vendor_functions.d /run/current-system/sw/share/fish/vendor_functions.d /opt/homebrew/share/fish/vendor_functions.d
        set -a fish_complete_path /etc/profiles/per-user/${username}/share/fish/vendor_completions.d /run/current-system/sw/share/fish/vendor_completions.d /opt/homebrew/share/fish/vendor_completions.d
        set -a fish_vendor_conf_path /etc/profiles/per-user/${username}/share/fish/vendor_conf.d /run/current-system/sw/share/fish/vendor_conf.d
        __git.init
      '';
    };
  };

  launchd.user.agents.syncthing = {
    serviceConfig = {
      ProgramArguments = [
        "${pkgs.syncthing}/bin/syncthing"
        "--no-browser"
        "--no-restart"
      ];
      KeepAlive = true;
      RunAtLoad = true;
      StandardOutPath = "/tmp/syncthing.log";
      StandardErrorPath = "/tmp/syncthing.log";
    };
  };

  nix-homebrew = {
    enable = true;
    enableRosetta = true;
    user = username;
    autoMigrate = true;
    package = patchedBrewSrc;
  };
}
