{
  config,
  lib,
  pkgs,
  ...
}:

let
  inherit (config.local.dotfiles) checkout;

  # A string, not a path literal: a path would be copied into the store and
  # every edit would need a rebuild.
  live = path: {
    source = config.lib.file.mkOutOfStoreSymlink "${checkout}/home/config/${path}";
  };
in
{
  options.local.dotfiles.checkout = lib.mkOption {
    type = lib.types.str;
    default = "${config.home.homeDirectory}/code/github.com/danielsrojo/nix";
    defaultText = lib.literalExpression ''"''${config.home.homeDirectory}/code/github.com/danielsrojo/nix"'';
    description = "Clone of this flake that the files in home/config are linked from.";
  };

  config.xdg.configFile =
    lib.genAttrs [
      "fish/env.fish"
      "fish/conf.d/abbr.fish"
      "fish/conf.d/surround.fish"
      "fish/functions/__surround_with_parens.fish"
      "ghostty/config"
      "ghostty/themes"
      "mise"
      "nvim"
      "zellij"
    ] live
    // {
      # zellij can serialize a resurrection layout that has lost every terminal
      # pane. Resurrecting it exits with status 0 straight away and the window
      # vanishes at launch, on every launch, because nothing rewrites the file.
      # Status can't detect that, so a session that dies within 3s has its state
      # deleted and is retried once, then falls back to a shell.
      #
      # Ghostty runs this as `exec -l <command>`, so it must start with a
      # program. It inherits launchd's PATH, which has no nix profile.
      "ghostty/nix.conf".text = ''
        initial-command = ${lib.getExe pkgs.bash} --noprofile --norc -c 'PATH=${config.home.profileDirectory}/bin:$PATH; z=${lib.getExe pkgs.zellij}; t=$(date +%s); $z attach --create main; s=$?; [ $(($(date +%s)-t)) -lt 3 ] && { echo "zellij died in <3s (status $s); clearing stale session state"; $z delete-session main --force; t=$(date +%s); $z attach --create main; [ $(($(date +%s)-t)) -lt 3 ] && { echo "still dying immediately; dropping to a shell"; exec fish; }; }'
      '';
    };
}
