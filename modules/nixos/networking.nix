{ config, lib, ... }:

let
  lanRules = {
    # 22: SSH from the laptop.
    # 9090: calibre wireless device connection for KOReader on the Kindle, set as a
    # fixed port in calibre. The UDP ports are calibre's discovery ports.
    allowedTCPPorts = [
      22
      9090
    ];
    allowedUDPPorts = [
      54982
      48123
      39001
      44044
      59678
    ];
  };
in
{
  options.local.network.lanInterfaces = lib.mkOption {
    type = lib.types.listOf lib.types.str;
    default = [ ];
    description = "Interfaces to open SSH and calibre's ports on.";
  };

  config = {
    networking.networkmanager.enable = true;
    # tailscale0 is fully trusted, so SSH over the tailnet needs no extra rule.
    networking.firewall.trustedInterfaces = [ "tailscale0" ];

    networking.firewall.interfaces = lib.genAttrs config.local.network.lanInterfaces (_: lanRules);

    services.tailscale.enable = true;

    # Key-only SSH, open on the LAN interface and tailscale0 only (see the
    # firewall rules above) instead of on every interface.
    services.openssh = {
      enable = true;
      openFirewall = false;
      settings = {
        PermitRootLogin = "no";
        PasswordAuthentication = false;
        KbdInteractiveAuthentication = false;
      };
    };

    services = {
      printing.enable = true;
      avahi = {
        enable = true;
        nssmdns4 = true;
        openFirewall = true; # mDNS is UDP 5353 -- without this, discovery finds nothing
      };
    };
  };
}
