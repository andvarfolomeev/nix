{
  pkgs,
  config,
  lib,
  ...
}:

{
  jovian.steam = {
    enable = true;
    user = "andrei";
    # без autoStart опция не действует и даёт warning
    desktopSession = lib.mkIf config.jovian.steam.autoStart "plasma";
  };

  # остальное из SteamOS рассчитано на Steam Deck
  jovian.steamos.useSteamOSConfig = false;

  # Decky Loader нужен CEF remote debugging:
  # ~/.local/share/Steam/.cef-enable-remote-debugging (или Developer → CEF Remote Debugging).
  jovian.decky-loader = {
    enable = true;
    user = "andrei";
    stateDir = "/home/andrei/homebrew";
  };
}
