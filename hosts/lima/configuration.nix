{
  lib,
  pkgs,
  ...
}:

{
  imports = [
    ../../profiles/nixos/vm.nix
  ];

  nixpkgs = {
    overlays = [
      (final: prev: { unstable = final; })
      (import ../../overlays/kotlin-lsp.nix)
    ];
    config.allowUnfree = true;
    hostPlatform = "aarch64-linux";
  };

  services.lima.enable = true;

  # как в образе nixos-lima
  boot.loader.grub = {
    device = "nodev";
    efiSupport = true;
    efiInstallAsRemovable = true;
  };
  fileSystems."/boot" = {
    device = lib.mkForce "/dev/vda1";
    fsType = "vfat";
  };
  fileSystems."/" = {
    device = "/dev/disk/by-label/nixos";
    autoResize = true;
    fsType = "ext4";
    options = [
      "noatime"
      "discard"
    ];
  };

  # lima-init пишет маунты в /etc/fstab, когда systemd его уже прочитал
  systemd.services.lima-mounts = {
    description = "Mount Lima shared directories from lima-init's fstab block";
    after = [ "lima-init.service" ];
    requires = [ "lima-init.service" ];
    wantedBy = [ "multi-user.target" ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
    };
    path = [
      pkgs.gawk
      pkgs.util-linux
    ];
    script = ''
      awk '/^#LIMA-START/ { f = 1; next } /^#LIMA-END/ { f = 0 } f' /etc/fstab |
        while IFS=$'\t' read -r dev dir type opts _; do
          [ -n "$dir" ] || continue
          mkdir -p "$dir"
          mountpoint -q "$dir" || mount -t "$type" -o "$opts" "$dev" "$dir" ||
            echo "failed to mount $dev on $dir" >&2
        done
    '';
  };

  # RDP: lima пробрасывает 3389 на localhost мака
  services.xrdp = {
    enable = true;
    defaultWindowManager = "xfce4-session";
  };

  networking.hostName = "lima";
  time.timeZone = "Europe/Belgrade";
  i18n.defaultLocale = "en_US.UTF-8";

  swapDevices = [
    {
      device = "/var/lib/swapfile";
      size = 8 * 1024;
    }
  ];
  boot.kernel.sysctl."vm.swappiness" = 10;

  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    trusted-users = [
      "root"
      "andrei"
    ];
  };

  programs.zsh.enable = true;
  # пользователя создаёт lima-init: без mutableUsers пересборка его перетрёт;
  # uid не задаём, isNormalUser запрещает < 1000 (у lima-init 501)
  users.mutableUsers = true;
  users.users.andrei = {
    isNormalUser = true;
    home = "/home/andrei";
    extraGroups = [ "wheel" ];
    linger = true;
    shell = pkgs.zsh;
  };
  # пароль для sudo задаёт install.sh

  environment.systemPackages = with pkgs; [
    git
    curl
    vim
  ];

  system.stateVersion = "27.05";
}
