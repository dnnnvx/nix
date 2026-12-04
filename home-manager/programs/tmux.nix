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
      bind-key u last-window
      bind-key e send-prefix

      set -as terminal-overrides ',xterm*:Tc:sitm=\E[3m'
      set -as terminal-overrides ",*:RGB"

      set -g renumber-windows on

      # nvim reloads files edited by Claude Code on FocusGained
      set -g focus-events on
      # pass modified keys (e.g. shift-enter for a newline in Claude Code) through to apps
      set -s extended-keys on
      set -as terminal-features 'xterm*:extkeys'

      bind j select-pane -D
      bind k select-pane -U
      # prefix h/l switch workspaces (tmux-agents.nix)
      bind r source-file ~/.config/tmux/tmux.conf

      bind C-j resize-pane -D 3
      bind C-k resize-pane -U 3
      bind C-l resize-pane -R 3
      bind C-h resize-pane -L 3

      # previous/next window without the prefix
      bind -n M-h previous-window
      bind -n M-l next-window

      bind '"' split-window -c "#{pane_current_path}"
      bind % split-window -h -c "#{pane_current_path}"
      bind c new-window -c "#{pane_current_path}"

      bind-key -T copy-mode-vi 'v' send -X begin-selection
      bind-key -T copy-mode-vi 'y' send -X copy-pipe-and-cancel "pbcopy"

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
