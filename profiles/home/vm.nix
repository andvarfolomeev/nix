# Shell-окружение + Firefox для XFCE.
{
  imports = map (f: ../../modules/home/${f}) [
    "firefox.nix"
    "agents/claude.nix"
    "agents/codex.nix"
    "agents/cursor.nix"
    # "agents/hermes.nix"
    "agents/spec-kit.nix"
    "shell/devenv.nix"
    "shell/fzf.nix"
    "shell/git.nix"
    "shell/monitor.nix"
    "shell/nvim.nix"
    "shell/programming/c.nix"
    "shell/programming/java.nix"
    "shell/programming/javascript.nix"
    "shell/programming/kotlin.nix"
    "shell/programming/nix.nix"
    "shell/programming/rust.nix"
    "shell/tmux.nix"
    "shell/zsh.nix"
  ];
}
