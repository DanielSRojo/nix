{ torlink }:
{ lib, pkgs, ... }:

let
  inherit (pkgs.stdenv.hostPlatform) isDarwin isLinux system;
in
{
  home.packages =
    with pkgs;
    lib.optionals isLinux [
      dua
      dust
      sd

      yq-go

      whois
      socat
      torlink.packages.${system}.default # torlnk, from its own flake input

      qrencode
      yt-dlp
      hyperfine
    ]
    ++ lib.optionals isDarwin [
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
    ];
}
