{ config, lib, ... }:

let
  cfg = config.local.server;
in
{
  imports = [
    ./immich.nix
    ./navidrome.nix
    ./jellyfin.nix
    ./backup.nix
  ];

  options.local.server = {
    enable = lib.mkEnableOption "home server defaults";

    dataRoot = lib.mkOption {
      type = lib.types.path;
      default = "/srv";
      description = ''
        Where photos, music and films live. Point it at its own disk, apart
        from the games disk, so moving to another machine is a disk swap.
        Databases do not live here: Postgres stays on the local SSD.
      '';
    };

    lanInterfaces = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ "enp6s0" ];
      description = ''
        Interfaces the services are reachable on. Tailscale is already trusted
        in networking.nix, so remote access needs no entry here.
      '';
    };

    mediaGroup = lib.mkOption {
      type = lib.types.str;
      default = "media";
      description = "Group that can read the shared music and film folders.";
    };
  };

  config = lib.mkIf cfg.enable {
    users.groups.${cfg.mediaGroup} = { };

    systemd.targets = {
      sleep.enable = false;
      suspend.enable = false;
      hibernate.enable = false;
      hybrid-sleep.enable = false;
    };

    systemd.tmpfiles.rules = [
      "d ${cfg.dataRoot} 0755 root root - -"
      "d ${cfg.dataRoot}/music 2775 root ${cfg.mediaGroup} - -"
      "d ${cfg.dataRoot}/films 2775 root ${cfg.mediaGroup} - -"
    ];
  };
}
