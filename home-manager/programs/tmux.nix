{ ... }:
let
  p = import ../palette.nix;
in
{
  programs.tmux = {
    enable = true;
    keyMode = "vi";
    prefix = "C-Space";
    terminal = "tmux-256color";
    historyLimit = 20000;
    baseIndex = 1;
    escapeTime = 0;
    aggressiveResize = true;
    # off makes Ghostty turn wheel/touchpad scroll into Up/Down keys (alternate-screen
    # scrolling), which pages through shell history; on scrolls tmux's own scrollback
    mouse = true;
    extraConfig = ''
      bind-key -N 'Windows: last window' u last-window
      bind-key -N 'Misc: send the prefix key' e send-prefix

      set -as terminal-overrides ',xterm*:Tc:sitm=\E[3m'
      set -as terminal-overrides ",*:RGB"

      set -g renumber-windows on

      # nvim reloads files edited by Claude Code on FocusGained
      set -g focus-events on
      # pass modified keys (e.g. shift-enter for a newline in Claude Code) through to apps
      set -s extended-keys on
      set -as terminal-features 'xterm*:extkeys'

      bind -N 'Panes: move down / up' j select-pane -D
      bind -N 'Panes: move down / up' k select-pane -U
      # prefix h/l switch workspaces (tmux-agents.nix)
      bind -N 'Misc: reload config' r source-file ~/.config/tmux/tmux.conf

      bind -N 'Panes: resize by 3 cells' C-j resize-pane -D 3
      bind -N 'Panes: resize by 3 cells' C-k resize-pane -U 3
      bind -N 'Panes: resize by 3 cells' C-l resize-pane -R 3
      bind -N 'Panes: resize by 3 cells' C-h resize-pane -L 3

      # previous/next window without the prefix
      bind -N 'Windows: previous / next window' -n M-h previous-window
      bind -N 'Windows: previous / next window' -n M-l next-window

      bind -N 'Panes: split top / bottom' '"' split-window -c "#{pane_current_path}"
      bind -N 'Panes: split side by side' % split-window -h -c "#{pane_current_path}"
      bind -N 'Windows: new window' c new-window -c "#{pane_current_path}"

      bind-key -N 'Copy mode: start selection' -T copy-mode-vi 'v' send -X begin-selection
      bind-key -N 'Copy mode: copy to clipboard' -T copy-mode-vi 'y' send -X copy-pipe-and-cancel "pbcopy"

      # -N without a command only labels a stock binding, for the prefix-? cheat sheet
      bind -N 'Copy mode: search down / up' -T copy-mode-vi /
      bind -N 'Copy mode: search down / up' -T copy-mode-vi ?
      bind -N 'Copy mode: previous / next match' -T copy-mode-vi n
      bind -N 'Copy mode: previous / next match' -T copy-mode-vi N
      bind -N 'Copy mode: bottom / top of history' -T copy-mode-vi g
      bind -N 'Copy mode: bottom / top of history' -T copy-mode-vi G
      bind -N 'Copy mode: half a page down / up' -T copy-mode-vi C-u
      bind -N 'Copy mode: half a page down / up' -T copy-mode-vi C-d
      bind -N 'Copy mode: word back / end / forward' -T copy-mode-vi w
      bind -N 'Copy mode: word back / end / forward' -T copy-mode-vi b
      bind -N 'Copy mode: word back / end / forward' -T copy-mode-vi e
      bind -N 'Copy mode: select whole lines' -T copy-mode-vi V
      bind -N 'Copy mode: jump to other end of selection' -T copy-mode-vi o
      bind -N 'Copy mode: copy to tmux buffer only' -T copy-mode-vi Enter
      bind -N 'Copy mode: clear selection' -T copy-mode-vi Escape
      bind -N 'Copy mode: exit' -T copy-mode-vi q
      bind -N 'Mouse: scroll back (enters copy mode)' -n WheelUpPane
      bind -N 'Mouse: select and copy' -n MouseDrag1Pane
      bind -N 'Mouse: copy word' -n DoubleClick1Pane
      bind -N 'Mouse: copy line' -n TripleClick1Pane
      bind -N 'Mouse: resize pane' -n MouseDrag1Border
      bind -N 'Mouse: pane menu' -n MouseDown3Pane
      bind -N 'Mouse: switch to window' -n MouseDown1Status

      set -g status-position bottom
      # colours must be quoted: an unquoted #rrggbb starts a tmux comment
      set -g status-style 'bg=${p.bg-raised},fg=${p.fg}'
      setw -g window-status-current-style 'bg=${p.selection}'
      # git branch of the workspace folder (● = uncommitted changes), refreshed every 5s
      set -g status-interval 5
      set -g status-right '#{E:@ws-list}#[default]#(~/.config/tmux/bin/tmux-agent git "#{session_path}")#[default] #[bg=${p.selection},fg=${p.blue},bold] %d/%m #[default] #[bg=${p.selection},fg=${p.cyan},bold] %H:%M:%S '
      set -g status-right-length 160
      # @ws-list (workspaces) and window formats live in tmux-agents.nix (Claude markers)
    '';
  };
}
