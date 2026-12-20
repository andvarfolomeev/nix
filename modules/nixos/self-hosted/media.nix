{
  lib,
  pkgs,
  ...
}:

let
  mediaDir = "/srv/media";
in
{
  users.groups.media = { };
  users.users.andrei.extraGroups = [ "media" ];
  users.users.qbittorrent.extraGroups = [ "media" ];
  users.users.jellyfin.extraGroups = [ "media" ];

  systemd.tmpfiles.rules = [
    "d ${mediaDir} 2775 qbittorrent media -"
  ];

  services.qbittorrent = {
    enable = true;
    webuiPort = 8765;
    serverConfig = {
      LegalNotice.Accepted = true;
      BitTorrent.Session = {
        DefaultSavePath = mediaDir;
        TempPathEnabled = false;
      };
      Preferences = {
        General.Locale = "ru";
        WebUI = {
          LocalHostAuth = false;
          AuthSubnetWhitelistEnabled = true;
          AuthSubnetWhitelist = "192.168.0.0/24, 10.0.0.0/24";
          ReverseProxySupportEnabled = true;
          TrustedReverseProxiesList = "127.0.0.1";
          AlternativeUIEnabled = true;
          RootFolder = "${pkgs.vuetorrent}/share/vuetorrent";
        };
      };
    };
  };
  systemd.services.qbittorrent.serviceConfig = {
    UMask = "0002";
    TimeoutStopSec = lib.mkForce "1min";
  };

  services.jellyfin.enable = true;

  environment.systemPackages = [ pkgs.jellyfin-desktop ];
}
