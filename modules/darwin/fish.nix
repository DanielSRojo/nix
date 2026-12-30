{
  config,
  lib,
  pkgs,
  ...
}:

let
  vendorDirs =
    kind:
    lib.concatStringsSep " " (
      [
        "/etc/profiles/per-user/${config.system.primaryUser}/share/fish/vendor_${kind}.d"
        "/run/current-system/sw/share/fish/vendor_${kind}.d"
      ]
      ++ lib.optional (
        config.local.homebrew.enable && kind != "conf"
      ) "/opt/homebrew/share/fish/vendor_${kind}.d"
    );
in
{
  options.local.fish.enable = lib.mkEnableOption "fish as a system shell, with its plugins";

  config = lib.mkIf config.local.fish.enable {
    environment.systemPackages = with pkgs.fishPlugins; [
      autopair
      bass
      colored-man-pages
      done
      fzf
      plugin-git
      puffer
      sponge
    ];

    programs.fish = {
      enable = true;
      shellInit = ''
        ${lib.optionalString config.local.homebrew.enable "fish_add_path /opt/homebrew/bin"}
        set -a fish_function_path ${vendorDirs "functions"}
        set -a fish_complete_path ${vendorDirs "completions"}
        set -a fish_vendor_conf_path ${vendorDirs "conf"}
        __git.init
      '';
    };
  };
}
