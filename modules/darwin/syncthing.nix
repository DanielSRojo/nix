{
  config,
  lib,
  pkgs,
  ...
}:

{
  options.local.syncthing.enable = lib.mkEnableOption "Syncthing as a launchd user agent";

  config = lib.mkIf config.local.syncthing.enable {
    launchd.user.agents.syncthing.serviceConfig = {
      ProgramArguments = [
        "${pkgs.syncthing}/bin/syncthing"
        "--no-browser"
        "--no-restart"
      ];
      KeepAlive = true;
      RunAtLoad = true;
      StandardOutPath = "/tmp/syncthing.log";
      StandardErrorPath = "/tmp/syncthing.log";
    };
  };
}
