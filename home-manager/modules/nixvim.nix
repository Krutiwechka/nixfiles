{ pkgs, inputs, ... }:
let
  map = mode: key: action: desc: {
    inherit mode key action;
    options.desc = desc;
  };
  luaFn = code: { __raw = "function() ${code} end"; };
  textobject = key: query: desc:
    map [ "x" "o" ] key
      (luaFn "require('nvim-treesitter-textobjects.select').select_textobject('${query}', 'textobjects')")
      desc;
  motion = key: fn: desc:
    map [ "n" "x" "o" ] key
      (luaFn "require('nvim-treesitter-textobjects.move').${fn}('@function.outer', 'textobjects')")
      desc;
  hunk = key: direction: desc:
    map "n" key
      (luaFn "if vim.wo.diff then vim.cmd.normal({ '${key}', bang = true }) else require('gitsigns').nav_hunk('${direction}') end")
      desc;
in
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
      highlight.enable = true;
      indent.enable = true;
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
      # general
      (map "i" "jj" "<Esc>" "Leave insert mode")
      (map "n" "<Esc>" "<cmd>nohlsearch<CR>" "Clear search highlight")
      (map "n" "<leader>w" "<cmd>w<CR>" "Write")
      (map "n" "<leader>q" "<cmd>q<CR>" "Quit")
      (map "n" "<leader>e" "<cmd>Yazi<CR>" "Yazi")
      (map "n" "<leader>xx" "<cmd>Trouble diagnostics toggle<CR>" "Diagnostics list")
      # undo tree built into neovim
      (map "n" "<leader>u" (luaFn "vim.cmd.packadd('nvim.undotree'); vim.cmd.Undotree()") "Undo tree")

      # registers and clipboard ("x" mode, so snippet placeholders still accept a space)
      (map "n" "x" "\"_x" "Delete char without yanking")
      (map [ "n" "x" ] "<leader>d" "\"_d" "Delete without yanking")
      (map [ "n" "x" ] "<leader>y" "\"+y" "Yank to clipboard")
      (map [ "n" "x" ] "<leader>p" "\"+p" "Paste from clipboard")

      # Rust (rustaceanvim)
      (map "n" "<leader>rr" "<cmd>RustLsp runnables<CR>" "Rust: runnables")
      (map "n" "<leader>rt" "<cmd>RustLsp testables<CR>" "Rust: testables")
      (map "n" "<leader>rd" "<cmd>RustLsp debuggables<CR>" "Rust: debuggables")
      (map "n" "<leader>re" "<cmd>RustLsp explainError<CR>" "Rust: explain error")
      (map "n" "<leader>ro" "<cmd>RustLsp openDocs<CR>" "Rust: docs.rs for symbol")
      (map "n" "<leader>rm" "<cmd>RustLsp expandMacro<CR>" "Rust: expand macro")
      (map "n" "<leader>rc" "<cmd>RustLsp openCargo<CR>" "Rust: open Cargo.toml")

      # Cargo.toml (crates.nvim)
      (map "n" "<leader>cv" (luaFn "require('crates').show_versions_popup()") "Crate versions")
      (map "n" "<leader>cu" (luaFn "require('crates').upgrade_crate()") "Crate: upgrade")
      (map "x" "<leader>cU" (luaFn "require('crates').upgrade_crates()") "Crates: upgrade selected")
      (map "n" "<leader>cA" (luaFn "require('crates').upgrade_all_crates()") "Crates: upgrade all")

      # debug: in Rust F5 picks a target when no session runs, otherwise continues
      (map "n" "<F5>" (luaFn "if vim.bo.filetype == 'rust' and not require('dap').session() then vim.cmd.RustLsp('debuggables') else require('dap').continue() end") "Debug: start / continue")
      (map "n" "<F10>" (luaFn "require('dap').step_over()") "Debug: step over")
      (map "n" "<F11>" (luaFn "require('dap').step_into()") "Debug: step into")
      (map "n" "<F12>" (luaFn "require('dap').step_out()") "Debug: step out")
      (map "n" "<leader>b" (luaFn "require('dap').toggle_breakpoint()") "Debug: toggle breakpoint")

      # git hunks
      (hunk "]c" "next" "Next hunk")
      (hunk "[c" "prev" "Previous hunk")
      (map "n" "<leader>hs" (luaFn "require('gitsigns').stage_hunk()") "Stage hunk")
      (map "n" "<leader>hr" (luaFn "require('gitsigns').reset_hunk()") "Reset hunk")
      (map "n" "<leader>hp" (luaFn "require('gitsigns').preview_hunk()") "Preview hunk")

      # treesitter text objects and motions
      (textobject "af" "@function.outer" "Around function")
      (textobject "if" "@function.inner" "Inside function")
      (textobject "ac" "@class.outer" "Around struct/enum/impl")
      (textobject "ic" "@class.inner" "Inside struct/enum/impl")
      (textobject "aa" "@parameter.outer" "Around argument")
      (textobject "ia" "@parameter.inner" "Inside argument")
      (motion "]m" "goto_next_start" "Next function")
      (motion "[m" "goto_previous_start" "Previous function")
    ];
  };
}
