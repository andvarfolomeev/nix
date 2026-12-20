{
  config,
  pkgs,
  ...
}:

let
  tmux = "${config.programs.tmux.package}/bin/tmux";

  # move pane $2 to a window edge ($1 = move-pane flags)
  movePaneToEdge = pkgs.writeShellScript "tmux-move-pane-to-edge" ''
    other=$(${tmux} list-panes -t "$2" -F '#{pane_id}' | grep -vxF -- "$2" | head -n1)
    [ -n "$other" ] && ${tmux} move-pane $1 -s "$2" -t "$other"
  '';
in
{
  programs.tmux = {
    enable = true;
    shell = "${pkgs.zsh}/bin/zsh";
    terminal = "tmux-256color";
    historyLimit = 10000;
    escapeTime = 10; # default 500 lags Esc in nvim
    focusEvents = true;
    # prefix a = agent picker, prefix A = next agent waiting for input
    plugins = [ pkgs.tmuxPlugins.agent-status ];
    extraConfig = ''
      			#####################################################
      			# behavior options
      			#####################################################

            set -g detach-on-destroy off
            set -g mouse on
            set -g base-index 1
            set -g pane-base-index 1
            set -g renumber-windows on
            set -g visual-activity off
            set -g visual-bell off
            set -g visual-silence off
            setw -g monitor-activity off
            set -g bell-action none

            # strip nix's .<name>-wrapped
            set -g automatic-rename-format '#{s/^\.(.+)-wrapped$/\1/:#{?pane_in_mode,[tmux],#{pane_current_command}}}#{?pane_dead,[dead],}'

            # ctrl+shift+j etc. reach nvim as CSI u
            set -g extended-keys on
            set -g extended-keys-format csi-u
            set -as terminal-features 'xterm-kitty:extkeys'

            set -g status-style 'bg=terminal fg=brightblack'
            set -g status-left ""
            set -g status-right ""
            setw -g window-status-separator '  '
            setw -g window-status-style 'fg=colour240'
            setw -g window-status-format '#I #W#{E:@agent-status-marker}'
            setw -g window-status-current-style 'fg=colour255 bold'
            setw -g window-status-current-format '#I #W#{E:@agent-status-marker}'

      			#####################################################
      			# mapping/general
      			#####################################################

            unbind C-b
            set-option -g prefix C-a
            bind-key C-a send-prefix

            bind r source-file ~/.config/tmux/tmux.conf

            # C-\ toggles passing all keys to a nested tmux (ssh)
            bind -n 'C-\' {
              set prefix None
              set key-table off
              set status-style 'bg=colour238 fg=colour245'
              refresh-client -S
            }
            bind -T off 'C-\' {
              set -u prefix
              set -u key-table
              set -u status-style
              refresh-client -S
            }

      			#####################################################
      			# mapping/windows
      			#####################################################

            unbind '"'
            unbind %
            bind | split-window -h -c "#{pane_current_path}"
            bind - split-window -v -c "#{pane_current_path}"

      			#####################################################
      			# mapping/panes
      			#####################################################

            unbind f
            bind f resize-pane -Z

            bind x kill-pane

            bind b break-pane # work only marked pane with `prefix m`
            bind u join-pane -h -s '{marked}'

            bind h select-pane -L
            bind l select-pane -R
            bind k select-pane -U
            bind j select-pane -D

            # swap with the neighbour; at the edge move the pane to that side
            bind -r H if -F '#{pane_at_left}'   "run '${movePaneToEdge} -fhb #{pane_id}'" "swap-pane -d -t '{left-of}'"
            bind -r L if -F '#{pane_at_right}'  "run '${movePaneToEdge} -fh #{pane_id}'"  "swap-pane -d -t '{right-of}'"
            bind -r K if -F '#{pane_at_top}'    "run '${movePaneToEdge} -fvb #{pane_id}'" "swap-pane -d -t '{up-of}'"
            bind -r J if -F '#{pane_at_bottom}' "run '${movePaneToEdge} -fv #{pane_id}'"  "swap-pane -d -t '{down-of}'"

            bind -r C-h resize-pane -L 5
            bind -r C-l resize-pane -R 5
            bind -r C-k resize-pane -U 3
            bind -r C-j resize-pane -D 3

      			#####################################################
      			# mapping/window
      			#####################################################

            bind c new-window -a -c "#{pane_current_path}"

            bind -r < swap-window -d -t -1
            bind -r > swap-window -d -t +1

            bind -n M-1 select-window -t :=1
            bind -n M-2 select-window -t :=2
            bind -n M-3 select-window -t :=3
            bind -n M-4 select-window -t :=4
            bind -n M-5 select-window -t :=5
            bind -n M-6 select-window -t :=6
            bind -n M-7 select-window -t :=7
            bind -n M-8 select-window -t :=8
            bind -n M-9 select-window -t :=9

      			#####################################################
      			# mapping/pickers
      			#####################################################

            # window names only, without pane titles
            bind w choose-tree -Zw -F '#{?pane_format,#{pane_current_command},#{?window_format,#{window_name}#{window_flags},#{session_windows} windows#{?session_attached, (attached),}}}'
            bind S choose-tree -Zs

      			#####################################################
      			# mapping/popups
      			#####################################################
            bind 0 display-popup -E -w 95% -h 95% -d "#{pane_current_path}" lazygit
            bind t display-popup -E -w 80% -h 80% -d "#{pane_current_path}"

      			#####################################################
      			# mapping/history in neovim
      			#####################################################

            bind-key P run-shell 'f=$(mktemp "''${TMPDIR:-/tmp}/tmux-#{session_name}-#{window_index}.#{pane_index}-XXXXXX") && \
            	tmux capture-pane -p -S -10000 -t "#{pane_id}" > "$f" && \
            	tmux new-window "nvim $f"'

    '';
  };
}
