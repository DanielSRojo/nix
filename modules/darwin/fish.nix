{ config, lib, ... }:

{
  options.local.fish.enable = lib.mkEnableOption "fish as a system shell";

  config = lib.mkIf config.local.fish.enable {
    programs.fish.enable = true;
  };
}
