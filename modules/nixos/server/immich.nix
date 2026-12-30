{ config, lib, ... }:

let
  server = config.local.server;
  cfg = server.immich;
in
{
  options.local.server.immich = {
    enable = lib.mkEnableOption "Immich, the Google Photos replacement";

    mediaLocation = lib.mkOption {
      type = lib.types.path;
      default = "${server.dataRoot}/photos";
      defaultText = lib.literalExpression ''"''${config.local.server.dataRoot}/photos"'';
      description = ''
        Originals, thumbnails and Immich's own nightly database dumps. Safe on
        a USB or SATA disk. The Postgres data directory is separate and stays
        on the system SSD: never put it on a network share.
      '';
    };

    port = lib.mkOption {
      type = lib.types.port;
      default = 2283;
      description = "Web and API port.";
    };

    lowPriority = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = ''
        Run Immich at the lowest CPU and IO weight so the first library scan
        does not stutter games on a shared desktop.
      '';
    };
  };

  config = lib.mkIf (server.enable && cfg.enable) {
    services.immich = {
      enable = true;
      host = "0.0.0.0";
      inherit (cfg) port mediaLocation;
    };

    systemd.tmpfiles.rules = [
      "d ${cfg.mediaLocation} 0750 ${config.services.immich.user} ${config.services.immich.group} - -"
    ];

    systemd.services = lib.mkIf cfg.lowPriority (
      lib.genAttrs [ "immich-server" "immich-machine-learning" ] (_: {
        serviceConfig = {
          Nice = 19;
          CPUWeight = 10;
          IOWeight = 10;
          CPUSchedulingPolicy = "idle";
        };
      })
    );

    networking.firewall.interfaces = lib.genAttrs server.lanInterfaces (_: {
      allowedTCPPorts = [ cfg.port ];
    });
  };
}
