---@type LazySpec
return {

  "xiyaowong/transparent.nvim",
  {
    "ray-x/lsp_signature.nvim",
    event = "BufRead",
    config = function() require("lsp_signature").setup() end,
  },

  {
    "AstroNvim/astrolsp",
    opts = function(_, opts) opts.formatting.format_on_save.enabled = false end,
  },

  {
    "AstroNvim/astrocore",
    opts = function(_, opts)
      local maps = opts.mappings

      local astro = require "astrocore"
      local is_available = astro.is_available

      -- better indenting
      vim.keymap.set("n", "<S-Tab>", "<<")
      vim.keymap.set("v", "<S-Tab>", "<gv")
      vim.keymap.set("n", "<Tab>", ">>")
      vim.keymap.set("v", "<Tab>", ">gv")

      -- Scroll faster
      vim.keymap.set("n", "<C-e>", "3<C-e>", { noremap = true, silent = true })
      vim.keymap.set("n", "<C-y>", "3<C-y>", { noremap = true, silent = true })

      -- Deal with other peoples code
      vim.keymap.set("n", "\\t", ":set ts=4 sts=4 sw=4 noet<CR>", { noremap = true, silent = true })
      vim.keymap.set("n", "\\s", ":set ts=4 sts=4 sw=4 et<CR>", { noremap = true, silent = true })

      -- Gitsigns
      if is_available "gitsigns.nvim" then
        maps.n["<Leader>gj"] = {
          function() require("gitsigns").nav_hunk "next" end,
          desc = "Next Git Hunk",
        }
        maps.n["<Leader>gk"] = {
          function() require("gitsigns").nav_hunk "prev" end,
          desc = "Previous Git Hunk",
        }
      end

      -- quickfix
      -- vim.keymap.del({ "n", "v" }, "<C-q>")
      maps.n["<C-Q>"] = nil
      if is_available "nvim-bqf" then
        vim.cmd [[
          function! QuickFixToggle()
            if empty(filter(getwininfo(), 'v:val.quickfix'))
              copen
            else
              cclose
            endif
          endfunction
        ]]
        vim.keymap.set({ "n", "v" }, "<C-Q>", ":call QuickFixToggle()<CR>")
      end

      maps.n["<Leader><"] = {
        function()
          local ok, indent = pcall(require, "snacks.indent")
          if not ok then
            vim.notify("snacks.indent not available", vim.log.levels.WARN)
            return
          end

          if vim.g.indent_enabled == nil then
            -- initialer Zustand: wir gehen davon aus, dass sie aktiviert sind
            vim.g.indent_enabled = true
          end

          if vim.g.indent_enabled then
            indent.disable()
          else
            indent.enable()
          end

          vim.g.indent_enabled = not vim.g.indent_enabled
        end,
        desc = "Toggle Indent Lines",
      }
      maps.n["<Leader>>"] = {
        ":set list!<CR>",
        desc = "Toggle Invisible Characters",
      }

      -- Quick access to the most used searches: intentional shortcuts for <Leader>ff, fb, fF and gt, keep them
      maps.n["<Leader>s"] = {
        function() require("fzf-lua").files() end,
        desc = "Find Files",
      }
      maps.n["<Leader>h"] = {
        function() require("fzf-lua").buffers() end,
        desc = "Find buffers",
      }
      maps.n["<Leader>a"] = {
        function()
          require("fzf-lua").files {
            fd_opts = "--color=never --type f --hidden --follow --no-ignore",
            rg_opts = "--color=never --files --hidden --follow --no-ignore",
          }
        end,
        desc = "Find All Files",
      }
      maps.n["<Leader>y"] = {
        function() require("fzf-lua").git_status() end,
        desc = "Find uncommitted files",
      }
      maps.n["<Leader>j"] = {
        function() require("fzf-lua").grep_project() end,
        desc = "Find Text",
      }
    end,
  },

  -- customize dashboard options
  {
    "folke/snacks.nvim",
    opts = function(_, opts)
      local get_icon = require("astroui").get_icon

      opts.dashboard.preset.header = table.concat({
        "NVIM",
        vim.fn.fnamemodify(vim.fn.getcwd(), ":~")
      }, "\n")

      local utils = require("user.utils")

      local function dirsession_exists()
        local resession = require("resession")
        local session_name = utils.escape_session_name(utils.get_session_name())
        local sessions = resession.list({ dir = "dirsession" })
        for _, name in ipairs(sessions) do
          if name == session_name then
            return true
          end
        end
        return false
      end

      if opts.dashboard and opts.dashboard.preset and opts.dashboard.preset.keys then
        for i, item in ipairs(opts.dashboard.preset.keys) do
          if item.key == "s" then
            opts.dashboard.preset.keys[i] = vim.tbl_extend("force", item, {
              icon = get_icon("Refresh", 0, true),
              desc = "Load Directory Session",
              action = function()
                require("resession").load(
                  utils.get_session_name(),
                  { dir = "dirsession", silence_errors = true }
                )
              end,
              enabled = dirsession_exists,
            })
            break
          end
        end
      end

      table.insert(opts.dashboard.preset.keys, {
        icon = " ",
        key = "q",
        desc = "Quit",
        action = ":qa",
      })
    end,
  },

  -- You can disable default plugins as follows:
  { "max397574/better-escape.nvim", enabled = false },

  -- You can also easily customize additional setup of plugins that is outside of the plugin's setup call
  {
    "L3MON4D3/LuaSnip",
    config = function(plugin, opts)
      require "astronvim.plugins.configs.luasnip"(plugin, opts) -- include the default astronvim config that calls the setup call
      -- add more custom luasnip configuration such as filetype extend or custom snippets
      local luasnip = require "luasnip"
      luasnip.filetype_extend("javascript", { "javascriptreact" })

      vim.tbl_map(
        function(type)
          require("luasnip.loaders.from_" .. type).lazy_load { paths = { vim.fn.stdpath "config" .. "/snippets" } }
        end,
        { "vscode", "snipmate", "lua" }
      )
    end,
  },

  {
    "windwp/nvim-autopairs",
    config = function(plugin, opts)
      require "astronvim.plugins.configs.nvim-autopairs"(plugin, opts) -- include the default astronvim config that calls the setup call
      -- add more custom autopairs configuration such as custom rules
      local npairs = require "nvim-autopairs"
      local Rule = require "nvim-autopairs.rule"
      local cond = require "nvim-autopairs.conds"
      npairs.add_rules(
        {
          Rule("$", "$", { "tex", "latex" })
            -- don't add a pair if the next character is %
            :with_pair(cond.not_after_regex "%%")
            -- don't add a pair if  the previous character is xxx
            :with_pair(
              cond.not_before_regex("xxx", 3)
            )
            -- don't move right when repeat character
            :with_move(cond.none())
            -- don't delete if the next character is xx
            :with_del(cond.not_after_regex "xx")
            -- disable adding a newline when you press <cr>
            :with_cr(cond.none()),
        },
        -- disable for .vim files, but it work for another filetypes
        Rule("a", "a", "-vim")
      )
    end,
  },

  { "tpope/vim-surround" },
  { "tpope/vim-abolish" },
  { "tpope/vim-repeat" },

  { "chrisbra/csv.vim" },
  {
    "folke/flash.nvim",
    -- event = "VeryLazy",
    opts = {
      modes = {
        search = {
          enabled = true,
        },
      },
    },
  },
  {
    "folke/todo-comments.nvim",
    -- event = "BufRead",
    config = function()
      require("todo-comments").setup {
        highlight = {
          before = "", -- "fg" or "bg" or empty
          keyword = "fg", -- "fg", "bg", "wide", "wide_bg", "wide_fg" or empty. (wide and wide_bg is the same as bg, but will also highlight surrounding characters, wide_fg acts accordingly but with fg)
          after = "", -- "fg" or "bg" or empty
          pattern = [[.*<(KEYWORDS)\s*:?]], -- pattern or table of patterns, used for highlightng (vim regex)
        },
        search = {
          command = "rg",
          args = {
            "--color=never",
            "--no-heading",
            "--with-filename",
            "--line-number",
            "--column",
          },
          -- regex that will be used to match keywords.
          -- don't replace the (KEYWORDS) placeholder
          -- pattern = [[\b(KEYWORDS):]], -- ripgrep regex
          pattern = [[\b(KEYWORDS)\b]], -- match without the extra colon. You'll likely get false positives
        },
      }
    end,
    enabled = true,
  },
  {
    -- Better quickfix
    "kevinhwang91/nvim-bqf",
    event = "BufRead",
  },
  {
    "lfv89/vim-interestingwords",
    config = function() vim.cmd "source ~/.config/nvim/vimscript/interestingwords.vim" end,
  },
  {
    "Wansmer/treesj",
    dependencies = { "nvim-treesitter" },
    config = function()
      local u = require "treesj.langs.utils"
      local langs = require "treesj.langs"
      langs = u._prepare_presets(langs.presets)

      local gql_options = {
        split = {
          separator = "\n", -- split into multiple lines
          recursive = true,
          indent = true,
        },
        join = {
          separator = ", ", -- join into one line
        },
      }

      langs["graphql"] = {
        variable_definitions = u.set_preset_for_args(gql_options),
        arguments = u.set_preset_for_args(gql_options),
        selection_set = u.set_preset_for_args(gql_options),
      }
      -- blade reuses the html node names (start_tag, element, ...); PHP in {{ }} / @directive(...)
      -- and Alpine JS are injected languages and get the php_only / javascript presets
      langs["blade"] = vim.tbl_deep_extend("force", langs["html"], {
        -- html preset joins to `<x-foo a="1"/>`, keep the space before `/>`
        self_closing_tag = { join = { space_in_brackets = true } },
      })
      require("treesj").setup {
        -- Use default keymaps
        -- (<space>m - toggle, <space>j - join, <space>s - split)
        use_default_keymaps = false,

        -- Node with syntax error will not be formatted
        check_syntax_error = true,

        -- If line after join will be longer than max value,
        -- node will not be formatted
        max_join_length = 120000,

        -- hold|start|end:
        -- hold - cursor follows the node/place on which it was called
        -- start - cursor jumps to the first symbol of the node being formatted
        -- end - cursor jumps to the last symbol of the node being formatted
        cursor_behavior = "hold",

        -- Notify about possible problems or not
        notify = true,
        langs = langs,

        -- Use `dot` for repeat action
        dot_repeat = true,
      }

      -- lvim.builtin.which_key.mappings["m"] = { ":TSJToggle<CR>", "Split/Join Block" }
    end,
  },
  {
    "klen/nvim-config-local",
    config = function()
      require("config-local").setup {
        -- Default options (optional)

        -- Config file patterns to load (lua supported)
        config_files = { ".nvim.lua", ".nvimrc", ".exrc", ".vimrc.lua", ".vimrc" },

        -- Where the plugin keeps files data
        hashfile = vim.fn.stdpath "data" .. "/config-local",

        autocommands_create = true, -- Create autocommands (VimEnter, DirectoryChanged)
        commands_create = true, -- Create commands (ConfigLocalSource, ConfigLocalEdit, ConfigLocalTrust, ConfigLocalIgnore)
        silent = false, -- Disable plugin messages (Config loaded/ignored)
        lookup_parents = false, -- Lookup config files in parent directories
      }
    end,
  },
  {
    "varnishcache-friends/vim-varnish",
    ft = "vcl",
  },
}
