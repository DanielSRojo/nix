{
  config,
  lib,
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

  config.xdg.configFile = lib.genAttrs [
    "fish/env.fish"
    "fish/conf.d/abbr.fish"
    "fish/conf.d/surround.fish"
    "fish/functions/__surround_with_parens.fish"
    "ghostty/config"
    "ghostty/themes"
    "mise"
    "nvim"
  ] live;
}
