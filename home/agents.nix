{ llm-agents, overlay }:
{ pkgs, ... }:

let
  inherit (llm-agents.packages.${pkgs.stdenv.hostPlatform.system}) claude-code opencode;
  inherit (pkgs.extend overlay) herdr-app herdr-core omp;
in
{
  home.packages = with pkgs; [
    # --- Agents -------------------------------------------------------------
    claude-code
    opencode
    omp # oh-my-pi
    herdr-app
    herdr-core # hc
  ];
}
