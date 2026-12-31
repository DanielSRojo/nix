{ llm-agents }:
{ pkgs, ... }:

let
  inherit (llm-agents.packages.${pkgs.stdenv.hostPlatform.system}) claude-code opencode;
in
{
  home.packages = with pkgs; [
    claude-code
    opencode
    openspec
  ];
}
