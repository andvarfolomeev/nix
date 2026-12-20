{
  pkgs,
  ...
}:

{
  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    sessionVariables = {
      COLORTERM = "truecolor";
    };
    shellAliases = {
      lg = "lazygit";
      ld = "lazydocker";
      t = "tmux";
      c = "claude";
    };
    initContent = ''
      export PATH="$HOME/bin:$PATH"
      ${pkgs.any-nix-shell}/bin/any-nix-shell zsh | source /dev/stdin
    '';
  };
}
