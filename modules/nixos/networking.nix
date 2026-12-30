{ lib, ... }:

let
  # LAN interfaces. enp6s0 is the onboard Ethernet port. wlp4s0f0u5 is a USB
  # Wi-Fi adapter, so its name follows the USB port: update it here if the
  # adapter moves or is replaced.
  lanInterfaces = [
    "enp6s0"
    "wlp4s0f0u5"
  ];

  lanRules = {
    # 22: SSH from the laptop on the local network.
    # 9090: Calibre wireless device connection, used by KOReader on the Kindle.
    # It is the fixed port set in calibre (Connect/share > wireless device
    # options); the UDP ports are calibre's fixed discovery ports, which
    # KOReader broadcasts to in order to find it on the LAN.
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
  networking.networkmanager.enable = true;
  # tailscale0 is fully trusted, so SSH over the tailnet needs no extra rule.
  networking.firewall.trustedInterfaces = [ "tailscale0" ];

  networking.firewall.interfaces = lib.genAttrs lanInterfaces (_: lanRules);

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
}
