{ llm-agents, overlay }:
{ lib, pkgs, ... }:

let
  inherit (pkgs.stdenv.hostPlatform) isDarwin isLinux system;
  inherit (llm-agents.packages.${system}) claude-code open-code-review opencode;
  inherit (pkgs.extend overlay) omp;
in
{
  home.packages =
    with pkgs;
    [
      claude-code
      opencode
      openspec
    ]
    ++ lib.optionals isLinux [
      omp # oh-my-pi
      herdr-desktop
      herdr-core # hc
    ]
    ++ lib.optionals isDarwin [
      open-code-review
      fff-mcp
      rtk
    ];
}
