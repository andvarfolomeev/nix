{
  pkgs,
  config,
  ...
}:

{
  home.packages = with pkgs; [
    nodejs_26
    bun
    pnpm
    typescript-language-server
    prettierd
  ];

  home.sessionVariables = {
    PNPM_HOME = "${config.home.homeDirectory}/.local/share/pnpm";
  };
  home.sessionPath = [ "$HOME/.local/share/pnpm" ];
}
