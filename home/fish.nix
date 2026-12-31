{ lib, pkgs, ... }:

{
  programs = {
    fish = {
      enable = true;

      plugins =
        map
          (name: {
            inherit name;
            inherit (pkgs.fishPlugins.${name}) src;
          })
          [
            "autopair"
            "bass"
            "colored-man-pages"
            "done"
            "fzf-fish"
            "plugin-git"
            "puffer"
            "sponge"
          ];

      # Hand-written settings live in home/config/fish, linked beside this config.
      # Sourced from here rather than conf.d so they run after nix-darwin's
      # /etc/fish/config.fish, which would otherwise override PATH and EDITOR.
      shellInit = ''
        if test -r $__fish_config_dir/env.fish
            source $__fish_config_dir/env.fish
        end

        # plugin-git only runs this itself under fisher.
        __git.init
      '';
    };

    atuin = {
      enable = true;
      # e2e_capture PTY test times out inside the darwin build sandbox.
      package = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin (
        pkgs.atuin.overrideAttrs (old: {
          checkFlags = (old.checkFlags or [ ]) ++ [ "--skip=filtered_commands_leave_no_captured_output" ];
        })
      );
    };

    zoxide.enable = true;

    starship.enableTransience = true;
  };
}
