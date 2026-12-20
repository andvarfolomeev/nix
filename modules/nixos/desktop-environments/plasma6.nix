{
  pkgs,
  ...
}:

{
  programs.xwayland.enable = true;

  # RX 9070: kwin виснет на pageflip-timeout (optc401) с atomic modesetting
  environment.sessionVariables.KWIN_DRM_NO_AMS = "1";
  # без atomic Sunshine не видит cursor plane: курсор рисует композитор
  environment.sessionVariables.KWIN_FORCE_SW_CURSOR = "1";
  services.displayManager.sddm.enable = true;
  services.desktopManager.plasma6 = {
    enable = true;
    enableQt5Integration = true;
  };
  # speech-dispatcher тянет ~1.6 GiB голосов; orca форсится вместе с ним
  services.orca.enable = false;
  services.speechd.enable = false;

  security = {
    polkit.enable = true;
    rtkit.enable = true;
    pam.services = {
      login.enableKwallet = true;
      sddm.enableKwallet = true;
    };
  };

  xdg.portal = {
    enable = true;
    wlr.enable = false;
    config.common.default = [
      "kde"
      "gtk"
    ];
    extraPortals = with pkgs; [
      xdg-desktop-portal-gtk
      kdePackages.xdg-desktop-portal-kde
    ];
  };

  environment.systemPackages = with pkgs.kdePackages; [
    xdg-desktop-portal-kde
    kpipewire
    partitionmanager
  ];

  environment.plasma6.excludePackages = with pkgs.kdePackages; [
    konsole
    kate
    ktexteditor
  ];
}
