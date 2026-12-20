{
  pkgs,
  ...
}:

{
  imports = [
    ./hardware-configuration.nix
    ./disko.nix
    ../../profiles/nixos/vm.nix
  ];

  nixpkgs = {
    overlays = [
      (final: prev: { unstable = final; })
      (import ../../overlays/kotlin-lsp.nix)
    ];
    config.allowUnfree = true;
  };

  boot.loader = {
    systemd-boot.enable = true;
    efi.canTouchEfiVariables = true;
  };

  networking.hostName = "utm";
  time.timeZone = "Europe/Belgrade";
  i18n.defaultLocale = "en_US.UTF-8";

  swapDevices = [
    {
      device = "/var/lib/swapfile";
      size = 8 * 1024;
    }
  ];
  boot.kernel.sysctl."vm.swappiness" = 10;

  services.qemuGuest.enable = true;
  services.spice-vdagentd.enable = true;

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
  users.users.andrei = {
    isNormalUser = true;
    extraGroups = [ "wheel" ];
    # rootless docker живёт без сессии
    linger = true;
    shell = pkgs.zsh;
    # сменить после первого входа: passwd
    initialPassword = "nixos";
  };

  environment.systemPackages = with pkgs; [
    git
    curl
    vim
  ];

  system.stateVersion = "27.05";
}
