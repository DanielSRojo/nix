{
  config,
  lib,
  ...
}:

{
  options.local.fish.enable = lib.mkEnableOption "fish as a system shell";

  config = lib.mkIf config.local.fish.enable {
    programs.fish = {
      enable = true;
      shellInit = lib.optionalString (config.local.homebrew.enable or false) ''
        fish_add_path /opt/homebrew/bin
        set -a fish_complete_path /opt/homebrew/share/fish/vendor_completions.d
      '';
    };
  };
}
