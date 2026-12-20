{ pkgs, ... }:
{
  imports = [
    ../../profiles/darwin/macbook.nix
  ];

  nixpkgs = {
    overlays = [
      (final: prev: { unstable = final; })
      (import ../../overlays/kotlin-lsp.nix)
    ];
    config.allowUnfree = true;
  };

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  system.primaryUser = "andrei";

  # second compinit in /etc/zshrc rebuilt compdump on every start (~1s)
  programs.zsh.enableCompletion = false;

  users.users.andrei = {
    name = "andrei";
    home = "/Users/andrei";
    shell = pkgs.zsh;
  };

  homebrew = {
    enable = true;
    enableZshIntegration = true;
    casks = [
      "ungoogled-chromium"
      "thunderbird"
      "visual-studio-code"
      "telegram-desktop"

      "claude"
      "localsend"
      "kitty"
      "keepassxc"
      "dbeaver-community"
      "postman"
      "obsidian"
      "ledger-wallet"
      "transmission"
      "steam"

      "cursor"
      "deltachat"
      "firefox"
      "google-chrome"
      "librewolf"
      "slack"
      "zed"
    ];
    brews = [
      "gnupg"
      "glab"
      "pinentry-mac"
      "terminal-notifier"
    ];
  };

  networking.hostName = "andreis-MacBook-Pro";
  networking.computerName = "Andrei's MacBook Pro";
  system.stateVersion = 5;
}
