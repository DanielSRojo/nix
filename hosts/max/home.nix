{ inputs, pkgs, ... }:

let
  inherit (inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}) open-code-review;
in
{
  home.packages = with pkgs; [
    bottom
    # -prefixed, not plain coreutils: the nix profile comes before /usr/bin, so
    # unprefixed GNU ls/date/cp would shadow the BSD ones macOS scripts expect.
    # Gives gtimeout, gdate, gls, ...
    coreutils-prefixed
    curl
    pandoc
    taskwarrior3
    tuios
    unzip
    util-linux
    vivid
    watch
    wireguard-tools
    yazi
    yq

    nvd

    git-filter-repo
    gitui
    hunk
    lumen
    prek
    tuicr

    helix
    vim

    open-code-review
    fff-mcp
    rtk
  ];
}
