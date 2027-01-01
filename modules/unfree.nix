{ lib, ... }:

{
  nixpkgs.config.allowUnfreePredicate =
    pkg:
    builtins.elem (lib.getName pkg) [
      "databricks-cli"
      "notion-app"
      "obsidian"
      "packer"
      "reaper"
      "slack"
      "steam"
      "steam-unwrapped"
      "the-unarchiver"
    ];
}
