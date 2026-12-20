# unlock-first preset; C-\\ instead of C-g, which opens the editor in AI agents
{ lib, ... }:
{
  programs.zellij = {
    enable = true;
    extraConfig = ''
      keybinds preset="unlock-first" unlock="Ctrl a" {
        // M-1..M-9 switch tabs in every mode, locked included
        shared {
          ${lib.concatMapStrings (n: ''
            bind "Alt ${toString n}" { GoToTab ${toString n}; }
          '') (lib.range 1 9)}
        }
      }
    '';
  };
}
