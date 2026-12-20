{ ... }:
{
  services.syncthing = {
    enable = true;
    user = "andrei";
    overrideDevices = false;
    overrideFolders = false;
    configDir = "/home/andrei/.config/syncthing";
  };
  networking.firewall.allowedTCPPorts = [
    8384
    22000
  ];
  networking.firewall.allowedUDPPorts = [
    22000
    21027
  ];
}
