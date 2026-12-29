{ config, pkgs, lib, ... }:

{
  imports = [
    ./cfg.nix
  ];

  options = {
    customizations.git.email = lib.mkOption {
      type = lib.types.str;
      default = "git.tim.armstrong@gmail.com";
      description = "Git user email address";
    };

    customizations.git.signingKey = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      description = "GPG signing key for git commits";
    };

    customizations.fish.interactiveShellInit = lib.mkOption {
      type = lib.types.lines;
      default = "";
      description = "Extra interactive shell initialization commands for fish shell (config.fish)";
    };

    customizations.fish.shellInit = lib.mkOption {
      type = lib.types.lines;
      default = "";
      description = "Extra shell initialization commands for fish shell (config.fish)";
    };

    customizations.fish.loginShellInit = lib.mkOption {
      type = lib.types.lines;
      default = "";
      description = "Extra login shell initialization commands for fish shell (config.fish)";
    };

    customizations.fish.shellAliases = lib.mkOption {
      type = lib.types.attrsOf lib.types.str;
      default = { };
      description = "Extra shell aliases for fish shell";
    };

  };

  config = {
    nixpkgs.config.allowUnfreePredicate = pkg: builtins.elem (lib.getName pkg) [
    ];
    # This value determines the Home Manager release that your configuration is
    # compatible with. This helps avoid breakage when a new Home Manager release
    # introduces backwards incompatible changes.
  #
  # You should not change this value, even if you update Home Manager. If you do
  # want to update the value, then make sure to first check the Home Manager
  # release notes.
  home.stateVersion = "26.05"; # Please read the comment before changing.

  # The home.packages option allows you to install Nix packages into your
  # environment.
  home.packages = [
    pkgs.htop
    pkgs.fd
    pkgs.ripgrep
    pkgs.jq
    pkgs.fzf
    pkgs.eza
    pkgs.gh
    pkgs.pyright
    pkgs.nil
    pkgs.taplo
    pkgs.yaml-language-server
    pkgs.rustc
    pkgs.cargo
    pkgs.rust-analyzer


    # # It is sometimes useful to fine-tune packages, for example, by applying
    # # overrides. You can do that directly here, just don't forget the
    # # parentheses. Maybe you want to install Nerd Fonts with a limited number of
    # # fonts?
    # (pkgs.nerdfonts.override { fonts = [ "FantasqueSansMono" ]; })

    # # You can also create simple shell scripts directly inside your
    # # configuration. For example, this adds a command 'my-hello' to your
    # # environment:
    # (pkgs.writeShellScriptBin "my-hello" ''
    #   echo "Hello, ${config.home.username}!"
    # '')
  ];

  # Home Manager is pretty good at managing dotfiles. The primary way to manage
  # plain files is through 'home.file'.
  home.file = {
    ".config/nvim/lua/plugins.lua".text = ''
      -- Managed by Home Manager. Plugins are managed and loaded via Nix.
    '';

    ".config/nvim/lua/lsp.lua".text = ''
      -- autocomplete
      vim.o.completeopt = 'menuone,noselect'
      local cmp = require('cmp')
      local luasnip = require('luasnip')

      cmp.setup({
        snippet = {
          expand = function(args)
            require('luasnip').lsp_expand(args.body)
          end,
        },
        mapping = cmp.mapping.preset.insert({
          ['<C-p>'] = cmp.mapping.select_prev_item(),
          ['<C-n>'] = cmp.mapping.select_next_item(),
          ['<Down>'] = cmp.mapping(function(fallback)
            if cmp.visible() then
              cmp.select_next_item()
            else
              fallback()
            end
          end, { 'i', 's' }),
          ['<Up>'] = cmp.mapping(function(fallback)
            if cmp.visible() then
              cmp.select_prev_item()
            else
              fallback()
            end
          end, { 'i', 's' }),
          ['<C-d>'] = cmp.mapping.scroll_docs(-4),
          ['<C-f>'] = cmp.mapping.scroll_docs(4),
          ['<C-Space>'] = cmp.mapping.complete(),
          ['<C-e>'] = cmp.mapping.close(),
          ['<CR>'] = cmp.mapping.confirm {
            behavior = cmp.ConfirmBehavior.Replace,
            select = true,
          },
          ['<Tab>'] = function(fallback)
            if vim.fn.pumvisible() == 1 then
              vim.fn.feedkeys(vim.api.nvim_replace_termcodes('<C-n>', true, true, true), 'n')
            else
              fallback()
            end
          end,
          ['<S-Tab>'] = function(fallback)
            if vim.fn.pumvisible() == 1 then
              vim.fn.feedkeys(vim.api.nvim_replace_termcodes('<C-p>', true, true, true), 'n')
            elseif luasnip.jumpable(-1) then
              vim.fn.feedkeys(vim.api.nvim_replace_termcodes('<Plug>luasnip-jump-prev', true, true, true), "")
            else
              fallback()
            end
          end,
        }),
        sources = {
          { name = 'nvim_lsp' },
          { name = 'luasnip' },
        },
      })

      -- Configure diagnostics globally (replaces deprecated vim.lsp.with)
      vim.diagnostic.config({
        update_in_insert = false,
        virtual_text = true,
        virtual_lines = { current_line = true },
      })

      -- Handle keymaps and settings on LSP attachment
      vim.api.nvim_create_autocmd('LspAttach', {
        callback = function(args)
          local bufnr = args.buf
          vim.api.nvim_buf_set_option(bufnr, 'omnifunc', 'v:lua.vim.lsp.omnifunc')

          local opts = { noremap = true, silent = true }
          vim.api.nvim_buf_set_keymap(bufnr, 'n', 'gD', '<Cmd>lua vim.lsp.buf.declaration()<CR>', opts)
          vim.api.nvim_buf_set_keymap(bufnr, 'n', 'gd', '<Cmd>lua vim.lsp.buf.definition()<CR>', opts)
          vim.api.nvim_buf_set_keymap(bufnr, 'n', 'K', '<Cmd>lua vim.lsp.buf.hover()<CR>', opts)
          vim.api.nvim_buf_set_keymap(bufnr, 'n', 'gi', '<cmd>lua vim.lsp.buf.implementation()<CR>', opts)
          vim.api.nvim_buf_set_keymap(bufnr, 'n', '<C-k>', '<cmd>lua vim.lsp.buf.signature_help()<CR>', opts)
          vim.api.nvim_buf_set_keymap(bufnr, 'n', '<leader>wa', '<cmd>lua vim.lsp.buf.add_workspace_folder()<CR>', opts)
          vim.api.nvim_buf_set_keymap(bufnr, 'n', '<leader>wr', '<cmd>lua vim.lsp.buf.remove_workspace_folder()<CR>', opts)
          vim.api.nvim_buf_set_keymap(bufnr, 'n', '<leader>wl', '<cmd>lua print(vim.inspect(vim.lsp.buf.list_workspace_folders()))<CR>', opts)
          vim.api.nvim_buf_set_keymap(bufnr, 'n', '<leader>D', '<cmd>lua vim.lsp.buf.type_definition()<CR>', opts)
          vim.api.nvim_buf_set_keymap(bufnr, 'n', '<leader>rn', '<cmd>lua vim.lsp.buf.rename()<CR>', opts)
          vim.api.nvim_buf_set_keymap(bufnr, 'n', 'gr', '<cmd>lua vim.lsp.buf.references()<CR>', opts)
          vim.api.nvim_buf_set_keymap(bufnr, 'n', '<leader>ca', '<cmd>lua vim.lsp.buf.code_action()<CR>', opts)
          vim.api.nvim_buf_set_keymap(bufnr, 'n', '<leader>e', '<cmd>lua vim.lsp.diagnostic.show_line_diagnostics()<CR>', opts)
          vim.api.nvim_buf_set_keymap(bufnr, 'n', '[d', '<cmd>lua vim.lsp.diagnostic.goto_prev()<CR>', opts)
          vim.api.nvim_buf_set_keymap(bufnr, 'n', ']d', '<cmd>lua vim.lsp.diagnostic.goto_next()<CR>', opts)
          vim.api.nvim_buf_set_keymap(bufnr, 'n', '<leader>q', '<cmd>lua vim.lsp.diagnostic.set_loclist()<CR>', opts)
          vim.api.nvim_buf_set_keymap(bufnr, 'n', '<leader>so', [[<cmd>lua require('telescope.builtin').lsp_document_symbols()<CR>]], opts)
          vim.cmd [[ command! Format execute 'lua vim.lsp.buf.formatting()' ]]
        end,
      })

      -- Configure capabilities globally for all LSP servers (Neovim 0.11+)
      vim.lsp.config('*', {
        capabilities = require('cmp_nvim_lsp').default_capabilities(),
      })

      -- Enable servers dynamically (replaces deprecated tsserver with ts_ls)
      local servers = { 'rust_analyzer', 'pyright', 'terraformls', 'html', 'ts_ls', 'nil_ls', 'taplo', 'yamlls' }
      for _, lsp in ipairs(servers) do
        vim.lsp.enable(lsp)
      end
    '';

    "${config.programs.pi-coding-agent.configDir}/mcp.json".text = builtins.toJSON {
      "$schema" = "https://pi.dev/schemas/mcp.schema.json";
      mcpServers = {
        playwright = {
          command = "playwright-mcp";
          args = [ "--headless" ];
          description = "Browser automation via Playwright";
          exposure = "deferred";
        };
      };
    };
  };

  # Home Manager can also manage your environment variables through
  # 'home.sessionVariables'. These will be explicitly sourced when using a
  # shell provided by Home Manager. If you don't want to manage your shell
  # through Home Manager then you have to manually source 'hm-session-vars.sh'
  # located at either
  #
  #  ~/.nix-profile/etc/profile.d/hm-session-vars.sh
  #
  # or
  #
  #  ~/.local/state/nix/profiles/profile/etc/profile.d/hm-session-vars.sh
  #
  # or
  #
  #  /etc/profiles/per-user/tim/etc/profile.d/hm-session-vars.sh
  #
  # home.sessionVariables = {
  #   EDITOR = "vim";
  # };

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;

  programs.cargo.enable = true;

  programs.uv.enable = true;

  programs.ghostty = {
    enable = true;
    package = null;
    systemd.enable = false;
    settings = {
      "command" = "${pkgs.fish}/bin/fish -l -i";
      "shell-integration" = "fish";
    };
  };

  programs.fish = {
    enable = true;
    generateCompletions = false;
    interactiveShellInit = ''
      ${config.customizations.fish.interactiveShellInit}

      set -gx GPG_TTY (tty)

      if not string match -q "*nix-profile*" $PATH
        if test -e /etc/profile.d/nix-daemon.fish
          source /etc/profile.d/nix-daemon.fish
        end
      end
    '';
    shellInit = config.customizations.fish.shellInit;
    loginShellInit = config.customizations.fish.loginShellInit;
    shellAbbrs = {
      grep = "rg";
      ls = "eza";
      vim = "nvim";
    };
    shellAliases = config.customizations.fish.shellAliases;
  };

  programs.bash = {
    enable = true;
    initExtra = ''
      if [[ $- == *i* ]]; then
        exec ${pkgs.fish}/bin/fish
      fi
    '';
  };
  programs.git = {
    enable = true;
    settings = {
      user = {
        name  = "Tim Armstrong";
        email = config.customizations.git.email;
      } // (lib.optionalAttrs (config.customizations.git.signingKey != null) {
        signingkey = config.customizations.git.signingKey;
      });
      branch = {
        sort = "-committerdate";
      };
      commit = {
        gpgsign = config.customizations.git.signingKey != null;
        verbose = true;
      };
      column = {
        ui = "auto";
      };
      diff = {
        algorithm = "histogram";
        colorMoved = "plain";
        mnemonicPrefix = true;
        renames = true;
      };
      fetch = {
        prune = true;
        pruneTags = true;
        all = true;
      };
      help = {
        autocorrect = "prompt";
      };
      push = {
        default = "simple";
        autoSetupRemote = true;
        followTags = true;
      };
      init.defaultBranch = "main";
      tag = {
        sort = "version:refname";
      };
    };
  };
  programs.pi-coding-agent = {
      enable = true;

      # Supply runtime dependencies required for npm/npx-based extensions
      extraPackages = with pkgs; [
        nodejs
        playwright-mcp
      ];

      # Settings declared here are serialized to ~/.pi/agent/settings.json
      settings = {
        extensions = [
          "builtin:mcp"
        ];
        packages = [
          "npm:pi-subagents"
          "npm:@juicesharp/rpiv-ask-user-question"
        ];
      };
    };
  programs.neovim = {
    enable = true;
    defaultEditor = true;
    plugins = with pkgs.vimPlugins; [
      nvim-lspconfig
      cmp-nvim-lsp
      cmp_luasnip
      luasnip
      rust-vim
      nvim-cmp
      cmp-buffer
      gitsigns-nvim
      plenary-nvim
      telescope-nvim
      fzf-lua
      nvim-web-devicons
    ];
    initLua = ''
      require('plugins')

      require('lsp')

      local opt = vim.opt

      opt.background = 'dark'
      opt.termguicolors = true

      opt.spelllang = 'en'

      opt.colorcolumn = '120'
      opt.cursorline = true
      opt.number = true

      opt.ignorecase = true

      opt.copyindent = true
      opt.expandtab = true
      opt.shiftwidth=2
      opt.smartindent = true
      opt.tabstop = 2
      opt.wrap = true

      vim.g.mapleader = [[ ]]
      vim.g.maplocalleader = [[,]]

      -- git
      require('gitsigns').setup()

      -- fzf-lua
      require('fzf-lua').setup({})
      -- Insert relative file or folder path at cursor
      vim.keymap.set({ "n", "v", "i" }, "<C-x><C-f>", function()
        require("fzf-lua").complete_path()
      end, { silent = true, desc = "Fuzzy complete path" })
    '';
  };
  };
}
