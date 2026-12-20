{
  lib,
  pkgs,
  ...
}:

let
  normalExtraGroups = [
    "users"
    "wheel"
    "networkmanager"
    "video"
    "audio"
    "input"
    "docker"
    "gamemode"
    "games"
    "data"
  ];
in
{
  imports = [
    ./hardware-configuration.nix
    ../../profiles/nixos/desktop.nix
    ../../modules/nixos/hardware/amd-7600.nix
    ../../modules/nixos/hardware/bluetooth.nix
    ../../modules/nixos/hardware/general.nix
    ../../modules/nixos/hardware/peripherals.nix
    ../../modules/nixos/hardware/radeon-9070.nix
  ];

  nixpkgs = {
    overlays = [
      (final: prev: { unstable = final; })
      (import ../../overlays/kotlin-lsp.nix)
    ];
    config.allowUnfree = true;
  };

  nix = {
    optimise.automatic = true;
    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 7d";
    };
    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      trusted-users = [
        "root"
        "andrei"
      ];
    };
  };

  services.displayManager = {
    autoLogin.enable = true;
    autoLogin.user = "andrei";
  };

  # true — загрузка в Gaming Mode (Steam, Jovian), false — сразу в Plasma
  jovian.steam.autoStart = true;

  users = {
    groups.data = { };
    groups.games = { };
    users.andrei = {
      isNormalUser = true;
      extraGroups = normalExtraGroups ++ [ "plugdev" ];
      shell = pkgs.zsh;
    };
  };

  fileSystems."/mnt/data" = {
    device = "/dev/disk/by-uuid/53d4fc6f-11cd-4838-9e28-ac01b3688138";
    fsType = "ext4";
    options = [
      "defaults"
      "users"
      "nofail"
    ];
  };

  # swap
  swapDevices = [
    {
      device = "/var/lib/swapfile";
      size = 40 * 1024;
    }
  ];
  boot.kernel.sysctl = {
    "vm.swappiness" = 10;
    "vm.vfs_cache_pressure" = 50;
  };
  boot.kernelParams = [
    "resume=/dev/disk/by-uuid/3df3403c-506d-4252-aeb7-60ed88145741"
    "resume_offset=94552064"
    "mem_sleep_default=deep"
  ];
  boot.resumeDevice = "/dev/disk/by-uuid/3df3403c-506d-4252-aeb7-60ed88145741";

  # hibernate
  powerManagement.enable = true;
  # mkForce: Jovian отдаёт кнопку powerbuttond ("ignore"), оставляем гибернацию
  services.logind.settings.Login.HandlePowerKey = lib.mkForce "hibernate";
  services.logind.settings.Login.HandlePowerKeyLongPress = "poweroff";
  systemd.sleep.settings.Sleep = {
    HibernateDelaySec = "30m";
    SuspendState = "mem";
  };
  security.polkit.extraConfig = ''
    polkit.addRule(function(action, subject) {
      if (
        action.id == "org.freedesktop.login1.hibernate" ||
        action.id == "org.freedesktop.login1.hibernate-multiple-sessions" ||
        action.id == "org.freedesktop.login1.power-off-ignore-inhibit" ||
        action.id == "org.freedesktop.login1.reboot-ignore-inhibit"
      ) {
        if (subject.isInGroup("users")) {
          return polkit.Result.YES;
        }
      }
    });
  '';

  services.lan-power = {
    enable = true;
    iface = "enp11s0";
    wake.enable = true;
    hibernate.enable = true;
    shutdown.enable = true;
  };

  system.stateVersion = "25.05";
}
