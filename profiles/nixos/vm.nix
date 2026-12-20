{ lib, pkgs, ... }:
{
  imports = [
    ../../modules/common/stylix.nix
  ]
  ++ builtins.map (f: ../../modules/nixos/${f}) [
    "base/keyboard.nix"
    "base/shell.nix"
    "base/ssh.nix"
    "desktop-environments/xfce.nix"
    "jetbrains/remote.nix"
    "virtualisation/docker.nix"
  ];

  # ssh из kitty и др.: TERM=xterm-kitty
  environment.enableAllTerminfo = true;

  stylix.targets.qt.enable = false;
  # по SSH нужен терминальный pinentry
  programs.gnupg.agent.pinentryPackage = lib.mkForce pkgs.pinentry-curses;

  # rootless; docker.nix оставляет клиентские пакеты
  virtualisation.docker.enable = lib.mkForce false;
  virtualisation.docker.rootless = {
    enable = true;
    setSocketVariable = true;
  };
}
