{
  pkgs,
  ...
}:

{
  environment.systemPackages = with pkgs; [
    jetbrains-mono
    nerd-fonts.jetbrains-mono
  ];

  stylix = {
    targets.console.colors.enable = false;
    cursor = {
      package = pkgs.bibata-cursors;
      name = "Bibata-Modern-Ice";
      size = 24;
    };
    icons = {
      enable = true;
      light = "Papirus-Light";
      dark = "Papirus-Dark";
      package = pkgs.papirus-icon-theme;
    };
  };
}
