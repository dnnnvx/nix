{ inputs, ... }:
let
  p = import ../palette.nix;
in
{
  imports = [ inputs.nixvim.homeModules.nixvim ];

  programs.nixvim = {
    enable = true;
    defaultEditor = true;
    viAlias = true;
    vimAlias = true;
    # flake.nix makes nixvim follow our nixpkgs, explicitly silences its warning
    nixpkgs.source = inputs.nixpkgs;

    globals = {
      mapleader = " ";
      maplocalleader = " ";
    };

    opts = {
      number = true;
      relativenumber = false;
      signcolumn = "yes";
      cursorline = true;
      scrolloff = 8;
      wrap = false;
      expandtab = true;
      shiftwidth = 2;
      tabstop = 2;
      ignorecase = true;
      smartcase = true;
      splitright = true;
      splitbelow = true;
      undofile = true;
      updatetime = 250;
      autoread = true;
      clipboard = "unnamedplus"; # share the macOS clipboard
      # block in every mode; the highlight group after `-` colors it per mode (see highlightOverride)
      guicursor = "n-c-sm:block-nCursor,i-ci-ve:block-iCursor,v:block-vCursor,r-cr-o:block-rCursor,t:block-TermCursor";
    };

    # applied after the colorscheme, so it doesn't wipe them; colors from ../palette.nix
    highlightOverride = {
      nCursor.bg = p.blue; # normal
      iCursor.bg = p.green; # insert
      vCursor.bg = p.purple; # visual
      rCursor.bg = p.orange; # replace / operator-pending
    };

    # code colors stay GitHub Dark Dimmed (same as Zed); only the surfaces are swapped for
    # ../palette.nix's radium ones. Spec names in the plugin's palette/github_dark_dimmed.lua
    colorschemes.github-theme = {
      enable = true;
      settings = {
        options.transparent = false;
        specs.github_dark_dimmed = {
          bg0 = p.bg-inset; # floats, popups
          bg1 = p.bg; # editor
          bg2 = p.bg-raised; # colorcolumn, folds
          sel0 = p.selection; # visual selection
        };
      };
    };
    colorscheme = "github_dark_dimmed";

    # Reload buffers changed outside nvim
    autoCmd = [
      {
        event = [
          "FocusGained"
          "BufEnter"
          "CursorHold"
          "TermLeave"
        ];
        command = "if mode() != 'c' | checktime | endif";
      }
    ];

    plugins = {
      # Fuzzy picker, file-tree sidebar and lazygit popup
      snacks = {
        enable = true;
        settings = {
          picker.enabled = true;
          # Show dotfiles in the sidebar only; H toggles them, I toggles gitignored files
          picker.sources.explorer.hidden = true;
          explorer.enabled = true;
          lazygit.enabled = true;
          indent.enabled = true;
          notifier.enabled = true;
        };
      };
      mini-icons = {
        enable = true;
        mockDevIcons = true;
      };
      # Edit the filesystem as a buffer: rename/delete/move lines, then `=` to review and apply
      mini-files.enable = true;
      mini-ai.enable = true; # extra text objects: a( q (quotes) f (call) a (argument), plus n/l for next/last
      mini-surround.enable = true; # sa/sd/sr add, delete, replace surroundings

      which-key.enable = true; # shows available keys after <leader>
      lualine.enable = true;
      gitsigns.enable = true;

      treesitter = {
        enable = true;
        settings = {
          highlight.enable = true;
          indent.enable = true;
        };
      };
      # Node-level editing: `vaf` selects a function, `cia` changes an argument, `]f` jumps to next function
      treesitter-textobjects = {
        enable = true;
        settings = {
          select = {
            enable = true;
            lookahead = true;
            keymaps = {
              af = "@function.outer";
              "if" = "@function.inner";
              ac = "@class.outer";
              ic = "@class.inner";
              aa = "@parameter.outer";
              ia = "@parameter.inner";
            };
          };
          move = {
            enable = true;
            set_jumps = true;
            goto_next_start."]f" = "@function.outer";
            goto_previous_start."[f" = "@function.outer";
          };
        };
      };

      lsp = {
        enable = true;
        servers = {
          nixd.enable = true;
          rust_analyzer = {
            enable = true;
            package = null; # from rustup
            installCargo = false;
            installRustc = false;
          };
        };
        keymaps.lspBuf = {
          gd = "definition";
          gr = "references";
          K = "hover";
          "<leader>ca" = "code_action";
          "<leader>rn" = "rename";
        };
      };
      blink-cmp.enable = true;

      # Bridge to a `claude` running in tmux: in Claude run `/ide` to connect.
      # Claude then sees the current file/selection and opens its diffs here to accept/reject.
      claudecode = {
        enable = true;
        settings.terminal.provider = "none";
      };
    };
    dependencies.claude-code.enable = false; # comes from Homebrew

    keymaps =
      let
        lua = key: action: desc: {
          mode = "n";
          inherit key;
          action.__raw = "function() ${action} end";
          options.desc = desc;
        };
      in
      [
        (lua "<leader><space>" "Snacks.picker.smart()" "Find files (smart)")
        (lua "<leader>ff" "Snacks.picker.files()" "Find files")
        (lua "<leader>fg" "Snacks.picker.grep()" "Grep project")
        (lua "<leader>fb" "Snacks.picker.buffers()" "Open buffers")
        (lua "<leader>fr" "Snacks.picker.recent()" "Recent files")
        # The current file if it exists on disk, else cwd (new or unnamed buffers)
        (lua "<leader>e"
          "local p = vim.api.nvim_buf_get_name(0); MiniFiles.open(vim.uv.fs_stat(p) and p or nil)"
          "File explorer"
        )
        (lua "<leader>t" "Snacks.explorer()" "File tree sidebar")
        (lua "<leader>gg" "Snacks.lazygit()" "Lazygit")
        (lua "<leader>gd" "Snacks.picker.git_diff()" "Git diff hunks")
        (lua "<leader>k" "Snacks.terminal('lfk', { win = { position = 'float', width = 0.9, height = 0.9, border = 'rounded' } })" "Kubernetes (lfk)")
        (lua "<leader>?" "Snacks.win({ file = '${../config/nvim/cheatsheet.md}', width = 0.7, height = 0.85, border = 'rounded', bo = { modifiable = false }, wo = { conceallevel = 0, wrap = false } })" "Cheatsheet")
        (lua "<leader>n" "vim.wo.relativenumber = not vim.wo.relativenumber" "Toggle relative numbers")
        {
          mode = "n";
          key = "<leader>as";
          action = "<cmd>ClaudeCodeAdd %<cr>";
          options.desc = "Send file to Claude";
        }
        {
          mode = "v";
          key = "<leader>as";
          action = "<cmd>ClaudeCodeSend<cr>";
          options.desc = "Send selection to Claude";
        }
        {
          mode = "n";
          key = "<leader>aa";
          action = "<cmd>ClaudeCodeDiffAccept<cr>";
          options.desc = "Accept Claude diff";
        }
        {
          mode = "n";
          key = "<leader>ad";
          action = "<cmd>ClaudeCodeDiffDeny<cr>";
          options.desc = "Reject Claude diff";
        }
        {
          mode = "n";
          key = "<Esc>";
          action = "<cmd>nohlsearch<cr>";
        }
        # Built-in multicursor (:h multicursor), VS Code style: drop a cursor here, then move on.
        # `1Q` forces "add" (plain Q toggles, so revisiting a spot would remove its cursor).
        # Option-arrows, not Cmd/Ctrl: tmux can't forward Cmd, macOS keeps Ctrl-arrows for Spaces.
        {
          mode = "n";
          key = "<M-Up>";
          action = "1Qk";
          options.desc = "Add cursor, move up";
        }
        {
          mode = "n";
          key = "<M-Down>";
          action = "1Qj";
          options.desc = "Add cursor, move down";
        }
        {
          mode = "n";
          key = "<C-n>";
          action = "1Q*";
          options.desc = "Add cursor, jump to next match of word";
        }
      ];
  };
}
