{
  config,
  lib,
  pkgs,
  ...
}:

let
  server = config.local.server;
  cfg = server.jellyfin;
in
{
  options.local.server.jellyfin = {
    enable = lib.mkEnableOption "Jellyfin, films and series";

    vaapi = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = ''
        Give Jellyfin the GPU for hardware transcoding. Enable VAAPI in
        Dashboard > Playback afterwards; the device is /dev/dri/renderD128.
      '';
    };

    port = lib.mkOption {
      type = lib.types.port;
      default = 8096;
      description = "HTTP port. Jellyfin has no option for it, so this only opens the firewall.";
    };
  };

  config = lib.mkIf (server.enable && cfg.enable) {
    services.jellyfin = {
      enable = true;
      group = server.mediaGroup;
    };

    hardware.graphics = lib.mkIf cfg.vaapi {
      enable = true;
      extraPackages = [ pkgs.libva ];
    };
    users.users.${config.services.jellyfin.user}.extraGroups = lib.mkIf cfg.vaapi [
      "render"
      "video"
    ];

    networking.firewall.interfaces = lib.genAttrs server.lanInterfaces (_: {
      allowedTCPPorts = [ cfg.port ];
    });
  };
}
