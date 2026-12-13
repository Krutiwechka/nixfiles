{ pkgs, inputs, ... }:
{
  programs.nixvim = {
    enable = true;
    nixpkgs.source = pkgs.path;
    colorschemes.dracula.enable = true;

    globals.mapleader = " ";
    opts = {
      number = true;
      relativenumber = true;
      termguicolors = true;
      signcolumn = "yes";

      # case-insensitive search until the pattern has an uppercase letter
      ignorecase = true;
      smartcase = true;
      # undo history survives restarts, browse it with <leader>u
      undofile = true;
      splitright = true;
      splitbelow = true;
      scrolloff = 8;
      cursorline = true;
      # live preview of :s/// while typing
      inccommand = "split";
      # :q with unsaved changes asks instead of failing
      confirm = true;
      updatetime = 250;

      # indentation: 4 spaces everywhere
      shiftwidth = 4;
      tabstop = 4;
      softtabstop = 4;
      expandtab = true;
    };

    # the full diagnostic text under the cursor line, not only a sign
    diagnostic.settings = {
      virtual_lines.current_line = true;
      severity_sort = true;
    };

    plugins.lsp = {
      enable = true;
      # types and parameter names rendered by the server
      inlayHints = true;
      servers = {
        nil_ls.enable = true;
        # CSS: properties, values, units, colors, media queries
        cssls.enable = true;
        # HTML: tags, attributes, events, linked CSS/JS
        html.enable = true;
        # Emmet: abbreviation expansion in HTML/CSS/JSX
        emmet_language_server.enable = true;
        # Tailwind CSS: class completion, hover preview, linting
        tailwindcss.enable = true;
        # Stylelint: CSS/SCSS/Less linting (needs .stylelintrc)
        stylelint_lsp.enable = true;
      };
    };

    lsp.keymaps = [
      # grn, gra, grr, gri, K and friends are neovim defaults
      { key = "gd"; action.__raw = "require('telescope.builtin').lsp_definitions"; }
      { key = "<leader>rn"; lspBufAction = "rename"; }
      { key = "<leader>ca"; lspBufAction = "code_action"; }
    ];

    plugins.rustaceanvim = {
      enable = true;
      settings = {
        server = {
          default_settings."rust-analyzer" = {
            check.command = "clippy";
            cargo.allFeatures = true;
          };
        };
      };
    };

    # versions, completion, hover and code actions for Cargo.toml
    plugins.crates = {
      enable = true;
      settings.lsp = {
        enabled = true;
        actions = true;
        completion = true;
        hover = true;
      };
    };

    extraPlugins = [
      (pkgs.vimUtils.buildVimPlugin {
        pname = "nvimcord";
        version = "unstable";
        src = inputs.nvimcord;
      })
    ];
    extraConfigLua = ''
      -- text objects are set up here, their keys live in `keymaps`
      require('nvim-treesitter-textobjects').setup({
        select = {
          lookahead = true,
          -- whole lines, so daf and dac leave no indentation behind
          selection_modes = {
            ['@function.outer'] = 'V',
            ['@class.outer'] = 'V',
          },
        },
        move = { set_jumps = true },
      })

      -- open the debug UI with the session and close it when the session ends
      local dap = require('dap')
      dap.listeners.before.attach.dapui_config = function() require('dapui').open() end
      dap.listeners.before.launch.dapui_config = function() require('dapui').open() end
      dap.listeners.before.event_terminated.dapui_config = function() require('dapui').close() end
      dap.listeners.before.event_exited.dapui_config = function() require('dapui').close() end

      require('nvimcord').setup({
        autostart = true,
      })
    '';

    plugins.treesitter = {
      enable = true;
      settings = {
        highlight.enable = true;
        indent.enable = true;
      };
      # only the languages in use instead of all grammars
      grammarPackages = with pkgs.vimPlugins.nvim-treesitter.builtGrammars; [
        rust nix toml lua luadoc vim vimdoc json yaml markdown markdown_inline
        bash regex c cpp python javascript typescript tsx html css
        gitcommit gitignore diff hyprlang
      ];
    };
    plugins.treesitter-textobjects.enable = true;
    plugins.treesitter-context.enable = true;
    plugins.rainbow-delimiters.enable = true;

    plugins.friendly-snippets.enable = true;
    plugins.blink-cmp = {
      enable = true;
      settings = {
        sources.default = [ "lsp" "path" "buffer" "snippets" ];
        # Tab accepts the selected entry and jumps through snippets
        keymap.preset = "super-tab";
        # also accept with Ctrl+y like the default preset
        keymap."<C-y>" = [ "select_and_accept" "fallback" ];
        # function arguments while typing, docs for the selected entry
        signature.enabled = true;
        completion.documentation.auto_show = true;
        # while a snippet is active Tab jumps to its next placeholder
        # instead of accepting a completion
        completion.list.selection = {
          preselect.__raw = "function(ctx) return not require('blink.cmp').snippet_active({ direction = 1 }) end";
          auto_insert = true;
        };
      };
    };

    plugins.dap = {
      enable = true;
      adapters.executables.codelldb = {
        command = "${pkgs.vscode-extensions.vadimcn.vscode-lldb}/adapter/codelldb";
      };
    };
    plugins.dap-ui.enable = true;
    plugins.dap-virtual-text.enable = true;

    plugins.telescope = {
      enable = true;
      extensions.fzf-native.enable = true;
      keymaps = {
        "<leader>ff" = "find_files";
        "<leader>fg" = "live_grep";
        "<leader>fb" = "buffers";
        "<leader>fs" = "lsp_document_symbols";
        "<leader>fr" = "oldfiles";
        "<leader>fd" = "diagnostics";
        "<leader>fh" = "help_tags";
      };
    };

    plugins.gitsigns.enable = true;

    plugins.lualine = {
      enable = true;
      settings.options.globalstatus = true;
    };
    plugins.bufferline.enable = true;
    plugins.which-key.enable = true;
    plugins.trouble.enable = true;
    plugins.nvim-autopairs.enable = true;
    plugins.indent-blankline.enable = true;

    # file icons for bufferline, lualine and telescope
    plugins.web-devicons.enable = true;
    # CSS color highlighting (#RRGGBB, rgb(), hsl(), etc.)
    plugins.colorizer.enable = true;
    # LSP progress in the corner
    plugins.fidget.enable = true;
    # yazi in a floating window
    plugins.yazi.enable = true;
    # ys / cs / ds add, change and delete surrounding pairs
    plugins.nvim-surround.enable = true;
    # tabs or spaces according to the file being opened
    plugins.guess-indent.enable = true;
    plugins.todo-comments.enable = true;
    # reopen files where the cursor was
    plugins.lastplace.enable = true;

    # faster startup
    luaLoader.enable = true;
    performance.byteCompileLua.enable = true;

    autoGroups.format_on_save.clear = true;

    autoCmd = [
      # rustfmt on save, when an attached server can format
      {
        event = "BufWritePre";
        group = "format_on_save";
        pattern = "*.rs";
        callback.__raw = ''
          function(args)
            local clients = vim.lsp.get_clients({ bufnr = args.buf, method = "textDocument/formatting" })
            if #clients == 0 then
              return
            end
            vim.lsp.buf.format({ bufnr = args.buf, async = false, timeout_ms = 2000 })
          end
        '';
      }
      # flash what was just yanked
      {
        event = "TextYankPost";
        callback.__raw = "function() vim.hl.on_yank() end";
      }
    ];

    keymaps = [
      { mode = "n"; key = "<leader>xx"; action = "<cmd>Trouble diagnostics toggle<CR>"; }
      { mode = "n"; key = "<leader>rr"; action = "<cmd>RustLsp runnables<CR>"; }
      { mode = "n"; key = "<leader>rt"; action = "<cmd>RustLsp testables<CR>"; }
      { mode = "n"; key = "<leader>rd"; action = "<cmd>RustLsp debuggables<CR>"; }
      { mode = "n"; key = "<leader>re"; action = "<cmd>RustLsp explainError<CR>"; options.desc = "Rust: explain error"; }
      { mode = "n"; key = "<leader>ro"; action = "<cmd>RustLsp openDocs<CR>"; options.desc = "Rust: docs.rs for symbol"; }
      { mode = "n"; key = "<leader>rm"; action = "<cmd>RustLsp expandMacro<CR>"; options.desc = "Rust: expand macro"; }
      { mode = "n"; key = "<leader>rc"; action = "<cmd>RustLsp openCargo<CR>"; options.desc = "Rust: open Cargo.toml"; }

      # Cargo.toml (crates.nvim)
      { mode = "n"; key = "<leader>cv"; action.__raw = "function() require('crates').show_versions_popup() end"; options.desc = "Crate versions"; }
      { mode = "n"; key = "<leader>cu"; action.__raw = "function() require('crates').upgrade_crate() end"; options.desc = "Crate: upgrade"; }
      { mode = "v"; key = "<leader>cU"; action.__raw = "function() require('crates').upgrade_crates() end"; options.desc = "Crates: upgrade selected"; }
      { mode = "n"; key = "<leader>cA"; action.__raw = "function() require('crates').upgrade_all_crates() end"; options.desc = "Crates: upgrade all"; }

      # debug: F5 picks a target when no session runs, then continues
      {
        mode = "n";
        key = "<F5>";
        action.__raw = ''
          function()
            local dap = require('dap')
            if dap.session() then
              dap.continue()
            elseif vim.bo.filetype == 'rust' then
              vim.cmd.RustLsp('debuggables')
            else
              dap.continue()
            end
          end
        '';
        options.desc = "Debug: start / continue";
      }
      { mode = "n"; key = "<F10>"; action.__raw = "function() require('dap').step_over() end"; options.desc = "Debug: step over"; }
      { mode = "n"; key = "<F11>"; action.__raw = "function() require('dap').step_into() end"; options.desc = "Debug: step into"; }
      { mode = "n"; key = "<F12>"; action.__raw = "function() require('dap').step_out() end"; options.desc = "Debug: step out"; }
      { mode = "n"; key = "<leader>b"; action.__raw = "function() require('dap').toggle_breakpoint() end"; options.desc = "Debug: toggle breakpoint"; }

      # file manager
      { mode = "n"; key = "<leader>e"; action = "<cmd>Yazi<CR>"; options.desc = "Yazi"; }

      # clear search highlight
      { mode = "n"; key = "<Esc>"; action = "<cmd>nohlsearch<CR>"; }

      # undo tree built into neovim
      { mode = "n"; key = "<leader>u"; action.__raw = "function() vim.cmd.packadd('nvim.undotree'); vim.cmd.Undotree() end"; options.desc = "Undo tree"; }

      { mode = "i"; key = "jj"; action = "<Esc>"; }

      { mode = "n"; key = "<leader>w"; action = "<cmd>w<CR>"; }
      { mode = "n"; key = "<leader>q"; action = "<cmd>q<CR>"; }

      { mode = "n"; key = "x"; action = "\"_x"; }
      { mode = "n"; key = "<leader>d"; action = "\"_d"; }
      { mode = "v"; key = "<leader>d"; action = "\"_d"; }

      { mode = "n"; key = "<leader>y"; action = "\"+y"; }
      { mode = "v"; key = "<leader>y"; action = "\"+y"; }
      { mode = "n"; key = "<leader>p"; action = "\"+p"; }
      { mode = "v"; key = "<leader>p"; action = "\"+p"; }

      # git hunks
      { mode = "n"; key = "]c"; action.__raw = "function() if vim.wo.diff then vim.cmd.normal({ ']c', bang = true }) else require('gitsigns').nav_hunk('next') end end"; options.desc = "Next hunk"; }
      { mode = "n"; key = "[c"; action.__raw = "function() if vim.wo.diff then vim.cmd.normal({ '[c', bang = true }) else require('gitsigns').nav_hunk('prev') end end"; options.desc = "Previous hunk"; }
      { mode = "n"; key = "<leader>hs"; action.__raw = "function() require('gitsigns').stage_hunk() end"; options.desc = "Stage hunk"; }
      { mode = "n"; key = "<leader>hr"; action.__raw = "function() require('gitsigns').reset_hunk() end"; options.desc = "Reset hunk"; }
      { mode = "n"; key = "<leader>hp"; action.__raw = "function() require('gitsigns').preview_hunk() end"; options.desc = "Preview hunk"; }

      # treesitter text objects
      { mode = [ "x" "o" ]; key = "af"; action.__raw = "function() require('nvim-treesitter-textobjects.select').select_textobject('@function.outer', 'textobjects') end"; options.desc = "Around function"; }
      { mode = [ "x" "o" ]; key = "if"; action.__raw = "function() require('nvim-treesitter-textobjects.select').select_textobject('@function.inner', 'textobjects') end"; options.desc = "Inside function"; }
      { mode = [ "x" "o" ]; key = "ac"; action.__raw = "function() require('nvim-treesitter-textobjects.select').select_textobject('@class.outer', 'textobjects') end"; options.desc = "Around struct/enum/impl"; }
      { mode = [ "x" "o" ]; key = "ic"; action.__raw = "function() require('nvim-treesitter-textobjects.select').select_textobject('@class.inner', 'textobjects') end"; options.desc = "Inside struct/enum/impl"; }
      { mode = [ "x" "o" ]; key = "aa"; action.__raw = "function() require('nvim-treesitter-textobjects.select').select_textobject('@parameter.outer', 'textobjects') end"; options.desc = "Around argument"; }
      { mode = [ "x" "o" ]; key = "ia"; action.__raw = "function() require('nvim-treesitter-textobjects.select').select_textobject('@parameter.inner', 'textobjects') end"; options.desc = "Inside argument"; }
      { mode = [ "n" "x" "o" ]; key = "]m"; action.__raw = "function() require('nvim-treesitter-textobjects.move').goto_next_start('@function.outer', 'textobjects') end"; options.desc = "Next function"; }
      { mode = [ "n" "x" "o" ]; key = "[m"; action.__raw = "function() require('nvim-treesitter-textobjects.move').goto_previous_start('@function.outer', 'textobjects') end"; options.desc = "Previous function"; }
    ];
  };
}
