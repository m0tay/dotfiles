{
  pkgs,
  config,
  ...
}: {
  programs.nixvim = {
    enable = true;
    defaultEditor = true;
    nixpkgs.useGlobalPackages = true;
    package = pkgs.neovim-unwrapped;

    globals = {
      mapleader = " ";
      netrw_banner = 0;
      netrw_liststyle = 1;
    };

    opts = {
      number = true;
      relativenumber = true;
      signcolumn = "yes:1";
      confirm = true;
      completeopt = [
        "menuone"
        "preselect"
        "popup"
        "nosort"
        "fuzzy"
      ];
      textwidth = 100;
      swapfile = false;
      wildoptions = ["fuzzy"];
      path = ["**"];
      smoothscroll = true;
      termguicolors = true;
      winborder = "rounded";
      pumborder = "rounded";
      cursorline = true;
      wrap = true;
      linebreak = true;
      conceallevel = 2;
      ignorecase = true;
      expandtab = true;
      shiftwidth = 4;
      tabstop = 4;
      scrolloff = 8;
      sidescrolloff = 16;
      smartindent = true;
      splitright = true;
      splitbelow = true;
      undofile = true;
      foldenable = true;
      foldlevel = 99;
      foldmethod = "marker";
      cmdheight = 0;
    };

    diagnostic = {
      settings = {
        virtual_text = true;
      };
    };

    colorschemes.vague = {
      enable = true;
      settings = {
        transparent = true;
      };
    };

    plugins = {
      web-devicons.enable = true;

      lualine = {
        enable = true;
        settings = {
          options = {
            theme = "auto";
            globalstatus = true;
            icons_enabled = true;
            component_separators = {
              left = "";
              right = "";
            };
            section_separators = {
              left = "";
              right = "";
            };
          };
          sections = {
            lualine_a = ["mode"];
            lualine_b = [
              "branch"
              "diff"
              "diagnostics"
            ];
            lualine_c = ["filename"];
            lualine_x = ["filetype"];
            lualine_y = ["progress"];
            lualine_z = ["location"];
          };
        };
      };

      treesitter = {
        enable = true;
        grammarPackages = pkgs.vimPlugins.nvim-treesitter.allGrammars;
        settings = {
          highlight.enable = true;
          indent.enable = true;
        };
      };

      neogit.enable = true;
      diffview.enable = true;
      lazydev.enable = true;

      cmp-nvim-lsp.enable = true;
      cmp-buffer.enable = true;
      cmp-path.enable = true;

      cmp = {
        enable = true;
        settings = {
          completion.autocomplete = false;
          snippet.expand = "function(args) vim.snippet.expand(args.body) end";
          sources = [
            {
              name = "lazydev";
              group_index = 0;
            }
            {name = "nvim_lsp";}
            {name = "buffer";}
            {name = "path";}
          ];
          mapping = {
            "<C-n>" = "cmp.mapping.select_next_item()";
            "<C-p>" = "cmp.mapping.select_prev_item()";
            "<C-b>" = "cmp.mapping.scroll_docs(-4)";
            "<C-f>" = "cmp.mapping.scroll_docs(4)";
            "<C-Space>" = "cmp.mapping.complete()";
            "<C-e>" = "cmp.mapping.abort()";
            "<CR>" = "cmp.mapping.confirm({ select = false })";
          };
        };
      };

      lsp = {
        enable = true;
        servers = {
          nixd = {
            enable = true;
            settings = {
              nixpkgs = {
                expr = "import (builtins.getFlake \"${config.home.homeDirectory}/.dotfiles/nix\").inputs.nixpkgs { }";
              };
              options = {
                darwin = {
                  expr = ''(builtins.getFlake "${config.home.homeDirectory}/.dotfiles/nix").darwinConfigurations."Douglass-MacBook-Pro".options'';
                };
                home_manager = {
                  expr = ''(builtins.getFlake "${config.home.homeDirectory}/.dotfiles/nix").darwinConfigurations."Douglass-MacBook-Pro".options.home-manager.users.value.douglaslobo'';
                };
              };
            };
          };

          gopls.enable = true;
          gopls.package = null;
          rust_analyzer = {
            enable = true;
            installCargo = false;
            installRustc = false;
          };
          tinymist.enable = true;
          pyright.enable = true;
          ruff.enable = true;
          lua_ls.enable = true;
          bashls = {
            enable = true;
            filetypes = [
              "sh"
              "bash"
              "zsh"
            ];
          };
          racket_langserver = {
            enable = true;
            package = null;
          };
        };
      };

      typst-preview.enable = true;
    };
    autoCmd = [
      {
        event = "TextYankPost";
        command = "silent! lua vim.highlight.on_yank()";
        desc = "highlight yanked text";
      }
      {
        event = "VimResized";
        command = "wincmd =";
        desc = "auto resize splits when window is resized";
      }
      {
        event = "FileType";
        pattern = "help";
        command = "wincmd L";
        desc = "open help in vertical split";
      }
      {
        event = "CompleteChanged";
        callback = {
          __raw = ''
            function()
              local max_width = 80
              local max_height = 15

              vim.schedule(function()
                -- Neovim returns preview_winid together with "selected".
                local info = vim.fn.complete_info({ "selected" })
                local win = tonumber(info.preview_winid) or 0

                if win ~= 0 and vim.api.nvim_win_is_valid(win) then
                  local config = vim.api.nvim_win_get_config(win)
                  pcall(function()
                    local width = math.min(config.width, max_width)
                    local height = 0
                    local buffer = vim.api.nvim_win_get_buf(win)

                    for _, line in ipairs(vim.api.nvim_buf_get_lines(buffer, 0, -1, false)) do
                      height = height + math.max(1, math.ceil(vim.fn.strdisplaywidth(line) / width))
                    end

                    vim.api.nvim_win_set_config(win, {
                      border = "rounded",
                      width = width,
                      height = math.min(height, max_height),
                    })
                  end)
                end
              end)
            end
          '';
        };
        desc = "style native completion info popup";
      }
    ];

    keymaps = [
      {
        mode = "n";
        key = "<leader><leader>";
        action = ":Ex<CR>";
        options.silent = true;
      }
      {
        mode = [
          "n"
          "v"
        ];
        key = "<leader>y";
        action = "\"+y";
      }
      {
        mode = [
          "n"
          "v"
        ];
        key = "<leader>p";
        action = "\"+p";
      }
      {
        mode = [
          "n"
          "v"
        ];
        key = "<leader>P";
        action = "\"+P";
      }
      {
        mode = "n";
        key = "n";
        action = "nzzzv";
        options.desc = "next search result (centered)";
      }
      {
        mode = "n";
        key = "N";
        action = "Nzzzv";
        options.desc = "previous search result (centered)";
      }
      {
        mode = "n";
        key = "<C-d>";
        action = "<C-d>zz";
        options.desc = "half page down (centered)";
      }
      {
        mode = "n";
        key = "<C-u>";
        action = "<C-u>zz";
        options.desc = "half page up (centered)";
      }
      {
        mode = "v";
        key = "<";
        action = "<gv";
        options.desc = "indent left and reselect";
      }
      {
        mode = "v";
        key = ">";
        action = ">gv";
        options.desc = "indent right and reselect";
      }
      {
        mode = "n";
        key = "<leader>z";
        action = "1z=";
      }
      {
        mode = "n";
        key = "<leader>g";
        action = "<cmd>Neogit<CR>";
        options.desc = "Open Neogit UI";
      }
      {
        mode = "n";
        key = "<leader>tv";
        action = "<cmd>lua vim.diagnostic.config({ virtual_text = not vim.diagnostic.config().virtual_text })<CR>";
        options.desc = "toggle diagnostic virtual text";
      }
      {
        mode = "n";
        key = "<leader>cfg";
        action = ":e ~/.dotfiles/nix/modules/home/nvim.nix<CR>";
        options.desc = "edit nixvim config";
      }
      # Neovide / macOS clipboard
      {
        mode = "v";
        key = "<D-c>";
        action = "\"+y";
        options.silent = true;
      }
      {
        mode = [
          "n"
          "v"
        ];
        key = "<D-v>";
        action = "\"+P";
        options.silent = true;
      }
      {
        mode = "i";
        key = "<D-v>";
        action = "<C-r><C-p>+";
        options.silent = true;
      }
      {
        mode = "c";
        key = "<D-v>";
        action = "<C-r>+";
        options.silent = true;
      }
    ];
  };
}
