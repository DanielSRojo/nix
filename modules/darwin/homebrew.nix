{ brewSrc }:
{
  config,
  lib,
  pkgs,
  ...
}:

let
  # Homebrew (6.0.22 at time of writing) crashes with `nil.to_sym` when a
  # cask's arch depends_on has no :type key. Use safe navigation (&.) until
  # upstream fixes it. --replace-fail so the build breaks loudly once
  # upstream lands a guard, instead of silently carrying a dead patch.
  patchedBrewSrc = pkgs.runCommand "brew-nil-fix" { } ''
    cp -r ${brewSrc} $out
    chmod -R u+w $out/Library/Homebrew/api
    substituteInPlace $out/Library/Homebrew/api/cask/cask_struct_generator.rb \
      --replace-fail '.first[:type].to_sym ==' '.first[:type]&.to_sym =='
  '';

  user = config.system.primaryUser;
in
{
  options.local.homebrew.enable = lib.mkEnableOption "Homebrew, installed by nix-homebrew and limited to the declared packages";

  config = lib.mkIf config.local.homebrew.enable {
    nix-homebrew = {
      enable = true;
      enableRosetta = lib.mkDefault true;
      inherit user;
      package = patchedBrewSrc;

      # `brew shellenv` moves Homebrew ahead of the Nix profiles on PATH.
      enableBashIntegration = lib.mkDefault false;
      enableFishIntegration = lib.mkDefault false;
      enableZshIntegration = lib.mkDefault false;
    };

    homebrew = {
      enable = true;
      inherit user;

      onActivation = {
        autoUpdate = lib.mkDefault false;
        # Deliberately off. With upgrade = true every activation silently upgrades
        # every cask, so an unrelated config change could jump Slack or Arc a major
        # version, and `just brew-diff` (which only previews adds and zaps) would
        # not show it. Upgrade explicitly with `just brew-upgrade`.
        upgrade = lib.mkDefault false;
      };
    };

    environment = {
      systemPath = lib.mkOrder 1001 [
        "/opt/homebrew/bin"
        "/opt/homebrew/sbin"
      ];
      variables.HOMEBREW_PREFIX = "/opt/homebrew";
    };

    programs.fish.shellInit = ''
      set -a fish_complete_path /opt/homebrew/share/fish/vendor_completions.d
    '';
  };
}
