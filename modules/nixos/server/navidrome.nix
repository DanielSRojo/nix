{ config, lib, ... }:

let
  server = config.local.server;
  cfg = server.navidrome;
in
{
  options.local.server.navidrome = {
    enable = lib.mkEnableOption "Navidrome, streaming for your own music files";

    musicFolder = lib.mkOption {
      type = lib.types.path;
      default = "${server.dataRoot}/music";
      defaultText = lib.literalExpression ''"''${config.local.server.dataRoot}/music"'';
      description = "Folder Navidrome scans for music.";
    };

    port = lib.mkOption {
      type = lib.types.port;
      default = 4533;
      description = "Web and Subsonic API port.";
    };
  };

  config = lib.mkIf (server.enable && cfg.enable) {
    services.navidrome = {
      enable = true;
      group = server.mediaGroup;
      settings = {
        Address = "0.0.0.0";
        Port = cfg.port;
        MusicFolder = cfg.musicFolder;
      };
    };

    networking.firewall.interfaces = lib.genAttrs server.lanInterfaces (_: {
      allowedTCPPorts = [ cfg.port ];
    });
  };
}
