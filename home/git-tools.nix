{ lib, pkgs, ... }:

let
  inherit (pkgs.stdenv.hostPlatform) isDarwin isLinux;
in
{
  home.packages =
    with pkgs;
    [
      delta
      gh
    ]
    ++ lib.optionals isLinux [
      difftastic
    ]
    ++ lib.optionals isDarwin [
      git-filter-repo
      gitui
      hunk
      lumen
      prek
      tuicr
    ];
}
