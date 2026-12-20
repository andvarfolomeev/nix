{
  pkgs,
  ...
}:

{
  programs.git = {
    enable = true;
    lfs.enable = true;
    settings = {
      alias = {
        lg = "log --graph";
        ds = "diff --staged";
        lo = "log --pretty=format:'%C(Yellow)%h  %C(reset)%ad (%C(Green)%cr%C(reset))%x09 %C(Cyan)%an: %C(reset)%s'";
        ch = "checkout";
        s = "status";
      };
      init.defaultBranch = "main";
      include.path = "~/.gituser";
      push.autoSetupRemote = true;
    };
  };

  # inside nvim ($NVIM) open in that nvim and hide the lazygit float
  programs.lazygit = {
    enable = true;
    settings.os =
      let
        remote = ''nvim --server "$NVIM" --remote-expr "v:lua.require'features.lazygit'.hide()" >/dev/null && nvim --server "$NVIM" --remote {{filename}}'';
      in
      {
        edit = ''if [ -n "$NVIM" ]; then ${remote}; else nvim -- {{filename}}; fi'';
        editAtLine = ''if [ -n "$NVIM" ]; then ${remote} && nvim --server "$NVIM" --remote-send ':{{line}}<CR>'; else nvim +{{line}} -- {{filename}}; fi'';
        editAtLineAndWait = "nvim +{{line}} -- {{filename}}";
        editInTerminal = true;
      };
  };
}
