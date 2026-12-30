{ config, lib, ... }:

let
  server = config.local.server;
  cfg = server.backup;
in
{
  options.local.server.backup = {
    enable = lib.mkEnableOption "nightly restic backup of the server data";

    repository = lib.mkOption {
      type = lib.types.str;
      example = "s3:s3.eu-central-003.backblazeb2.com/my-bucket";
      description = "restic repository: Backblaze B2, a Hetzner Storage Box (sftp:), or a local path.";
    };

    passwordFile = lib.mkOption {
      type = lib.types.path;
      example = "/root/secrets/restic-password";
      description = "File holding the repository password. Keep a copy off the machine.";
    };

    environmentFile = lib.mkOption {
      type = lib.types.nullOr lib.types.path;
      default = null;
      description = "File with backend credentials, e.g. B2_ACCOUNT_ID and B2_ACCOUNT_KEY.";
    };

    paths = lib.mkOption {
      type = lib.types.listOf lib.types.path;
      default = lib.optional server.immich.enable server.immich.mediaLocation;
      defaultText = lib.literalExpression "[ the Immich media location ]";
      description = ''
        What to back up. The Immich media location already contains its nightly
        database dumps, so photos and metadata are covered together. Music and
        films are left out by default: they can be re-ripped or re-downloaded.
      '';
    };

    schedule = lib.mkOption {
      type = lib.types.str;
      default = "03:30";
      description = "systemd OnCalendar expression.";
    };
  };

  config = lib.mkIf (server.enable && cfg.enable) {
    services.restic.backups.server = {
      inherit (cfg)
        repository
        passwordFile
        environmentFile
        paths
        ;
      initialize = true;
      timerConfig = {
        OnCalendar = cfg.schedule;
        Persistent = true;
        RandomizedDelaySec = "30m";
      };
      pruneOpts = [
        "--keep-daily 7"
        "--keep-weekly 4"
        "--keep-monthly 12"
      ];
    };
  };
}
