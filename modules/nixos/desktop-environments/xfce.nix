# XFCE без дисплейного менеджера: `startx`
{ lib, ... }:
{
  services.xserver = {
    enable = true;
    desktopManager.xfce.enable = true;
    displayManager.startx.enable = true;
  };
  # ssh-agent уже из base/shell.nix
  services.gnome.gcr-ssh-agent.enable = lib.mkForce false;
}
