{
  pkgs,
  ...
}:

{
  environment.systemPackages = with pkgs; [
    heroic
    protonup-qt
    steamtinkerlaunch
    goverlay
    vkbasalt
    mangohud
    vulkan-tools
    furmark
  ];
}
