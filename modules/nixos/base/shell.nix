{
  pkgs,
  ...
}:

{
  programs.zsh = {
    enable = true;
    # home-manager runs compinit in ~/.zshrc; skip the second one in /etc/zshrc
    enableGlobalCompInit = false;
  };
  programs.ssh.startAgent = true;
  programs.gnupg.agent = {
    enable = true;
    enableSSHSupport = false;
    pinentryPackage = pkgs.pinentry-qt;
  };
  environment.systemPackages = with pkgs; [
    curl
    wget
    nix-tree
    lm_sensors
  ];
}
