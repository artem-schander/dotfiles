---@type LazySpec
return {
  {
    "ibhagwan/fzf-lua",
    event = "VeryLazy",
    dependencies = {
      {
        "junegunn/fzf",
        lazy = true,
        build = "./install --bin",
      },
      {
        "AstroNvim/astrocore",
        opts = function(_, opts)
          local maps = opts.mappings
          local function fzf(name, options)
            return function() require("fzf-lua")[name](options) end
          end
          local all_files = {
            fd_opts = "--color=never --type f --hidden --follow --no-ignore",
            rg_opts = "--color=never --files --hidden --follow --no-ignore",
          }

          -- same keys and descriptions as AstroNvim's Snacks pickers, all on fzf-lua
          maps.n["<Leader>f"] = vim.tbl_get(opts, "_map_sections", "f")
          maps.n["<Leader>f'"] = { fzf "marks", desc = "Find marks" }
          maps.n["<Leader>f/"] = { fzf "lgrep_curbuf", desc = "Find words in current buffer" }
          maps.n["<Leader>fa"] = { fzf("files", { cwd = "~/.config" }), desc = "Find AstroNvim config files" }
          maps.n["<Leader>fb"] = { fzf "buffers", desc = "Find buffers" }
          maps.n["<Leader>fc"] = { fzf "grep_cword", desc = "Find word under cursor" }
          maps.n["<Leader>fC"] = { fzf "commands", desc = "Find commands" }
          maps.n["<Leader>ff"] = { fzf "files", desc = "Find files" }
          maps.n["<Leader>fF"] = { fzf("files", all_files), desc = "Find all files" }
          maps.n["<Leader>fh"] = { fzf "helptags", desc = "Find help" }
          maps.n["<Leader>fk"] = { fzf "keymaps", desc = "Find keymaps" }
          maps.n["<Leader>fl"] = { fzf "blines", desc = "Find lines" }
          maps.n["<Leader>fm"] = { fzf "manpages", desc = "Find man" }
          maps.n["<Leader>fo"] = { fzf "oldfiles", desc = "Find old files" }
          maps.n["<Leader>fO"] = { fzf("oldfiles", { cwd_only = true }), desc = "Find old files (cwd)" }
          maps.n["<Leader>fr"] = { fzf "registers", desc = "Find registers" }
          maps.n["<Leader>fs"] = {
            fzf("combine", { pickers = "buffers;oldfiles;files" }),
            desc = "Find buffers/recent/files",
          }
          maps.n["<Leader>ft"] = { fzf("colorschemes", { winopts = { height = 0.33, width = 0.33 } }), desc = "Find themes" }
          maps.n["<Leader>fT"] = { "<Cmd>TodoFzfLua<CR>", desc = "Find TODOs" }
          -- no fzf-lua picker exists for notifications, projects and undo history:
          -- <Leader>fn, <Leader>fp and <Leader>fu stay on AstroNvim's Snacks pickers

          if vim.fn.executable "git" == 1 then
            maps.n["<Leader>fg"] = { fzf "git_files", desc = "Find git files" }
          end
          if vim.fn.executable "rg" == 1 then
            if vim.fn.executable "git" == 1 then
              maps.n["<Leader>fw"] = {
                fzf("live_grep", { cmd = "git grep --line-number --column --color=always" }),
                desc = "Find words",
              }
              maps.n["<Leader>fW"] = { fzf "live_grep", desc = "Find words in all files" }
            else
              maps.n["<Leader>fw"] = { fzf "live_grep", desc = "Find words in all files" }
            end
          end
          maps.n["<Leader>f<CR>"] = { fzf "live_grep_resume", desc = "Resume previous search" }

          if vim.fn.executable "git" == 1 then
            maps.n["<Leader>g"] = vim.tbl_get(opts, "_map_sections", "g")
            maps.n["<Leader>gb"] = { fzf "git_branches", desc = "Git branches" }
            maps.n["<Leader>gc"] = { fzf "git_commits", desc = "Git commits (repository)" }
            maps.n["<Leader>gC"] = { fzf "git_bcommits", desc = "Git commits (current file)" }
            maps.n["<Leader>gt"] = { fzf "git_status", desc = "Git status" }
            maps.n["<Leader>gT"] = { fzf "git_stash", desc = "Git stash" }
          end

          maps.n["<Leader>ls"] = { fzf "lsp_document_symbols", desc = "Search symbols" }
          maps.n["<Leader>lD"] = { fzf "diagnostics_workspace", desc = "Search diagnostics" }
        end,
      },
      {
        "AstroNvim/astrolsp",
        opts = function(_, opts)
          local maps = opts.mappings

          maps.n["<Leader>r"] = {
            function() require("fzf-lua").lsp_document_symbols() end,
            desc = "Find document symbols",
            cond = "textDocument/definition",
          }

          maps.n["<Leader>lG"] = nil
          maps.n["<Leader>ls"] = {
            function() require("fzf-lua").lsp_live_workspace_symbols() end,
            desc = "Search workspace symbols",
            cond = "workspace/symbol",
          }
        end,
      },
    },
    opts = {
      previewers = {
        builtin = {
          -- Snacks-Image-Integration deaktivieren
          snacks_image = {
            -- enabled = false,
            render_inline = false,
          },
        },
      },

      -- fzf_bin = 'sk',            -- use skim instead of fzf?
      -- https://github.com/lotabout/skim
      global_resume = true, -- enable global `resume`?
      -- can also be sent individually:
      -- `<any_function>.({ gl ... })`
      global_resume_query = true, -- include typed query in `resume`?
      winopts = {
        -- split         = "belowright new",-- open in a split instead?
        -- "belowright new"  : split below
        -- "aboveleft new"   : split above
        -- "belowright vnew" : split right
        -- "aboveleft vnew   : split left
        -- Only valid when using a float window
        -- (i.e. when 'split' is not defined, default)
        height = 0.85, -- window height
        width = 0.80, -- window width
        row = 0.35, -- window row position (0=top, 1=bottom)
        col = 0.50, -- window col position (0=left, 1=right)
        -- border argument passthrough to nvim_open_win(), also used
        -- to manually draw the border characters around the preview
        -- window, can be set to 'false' to remove all borders or to
        -- 'none', 'single', 'double', 'thicc' or 'rounded' (default)
        border = { "╭", "─", "╮", "│", "╯", "─", "╰", "│" },
        fullscreen = false, -- start fullscreen?
        -- highlights should optimally be set by the colorscheme using
        -- FzfLuaXXX highlights. If your colorscheme doesn't set these
        -- or you wish to override its defaults use these:
        -- hl = {
        --   normal = 'Normal', -- window normal color (fg+bg)
        --   border = 'FloatBorder', -- border color
        --   help_normal = 'Normal', -- <F1> window normal
        --   help_border = 'FloatBorder', -- <F1> window border
        --   -- Only used with the builtin previewer:
        --   cursor = 'Cursor', -- cursor highlight (grep/LSP matches)
        --   cursorline = 'CursorLine', -- cursor line
        --   cursorlinenr = 'CursorLineNr', -- cursor line number
        --   search = 'IncSearch', -- search matches (ctags|help)
        --   title = 'Normal', -- preview border title (file/buffer)
        --   -- Only used with 'winopts.preview.scrollbar = 'float'
        --   scrollfloat_e = 'PmenuSbar', -- scrollbar "empty" section highlight
        --   scrollfloat_f = 'PmenuThumb', -- scrollbar "full" section highlight
        --   -- Only used with 'winopts.preview.scrollbar = 'border'
        --   scrollborder_e = 'FloatBorder', -- scrollbar "empty" section highlight
        --   scrollborder_f = 'FloatBorder', -- scrollbar "full" section highlight
        -- },
        preview = {
          -- default     = 'bat',           -- override the default previewer?
          -- default uses the 'builtin' previewer
          border = "border", -- border|noborder, applies only to
          -- native fzf previewers (bat/cat/git/etc)
          wrap = "nowrap", -- wrap|nowrap
          hidden = "nohidden", -- hidden|nohidden
          vertical = "up:60%", -- up|down:size
          horizontal = "right:60%", -- right|left:size
          layout = "flex", -- horizontal|vertical|flex
          flip_columns = 180, -- #cols to switch to horizontal on flex
          -- Only used with the builtin previewer:
          title = true, -- preview border title (file/buf)?
          title_pos = "left", -- left|center|right, title alignment
          scrollbar = "float", -- `false` or string:'float|border'
          -- float:  in-window floating border
          -- border: in-border chars (see below)
          scrolloff = "-2", -- float scrollbar offset from right
          -- applies only when scrollbar = 'float'
          scrollchars = { "█", "" }, -- scrollbar chars ({ <full>, <empty> }
          -- applies only when scrollbar = 'border'
          delay = 100, -- delay(ms) displaying the preview
          -- prevents lag on fast scrolling
          winopts = { -- builtin previewer window options
            number = true,
            relativenumber = false,
            cursorline = true,
            cursorlineopt = "both",
            cursorcolumn = false,
            signcolumn = "no",
            list = false,
            foldenable = false,
            foldmethod = "manual",
          },
        },
        on_create = function()
          -- called once upon creation of the fzf main window
          -- can be used to add custom fzf-lua mappings, e.g:
          --   vim.api.nvim_buf_set_keymap(0, "t", "<C-j>", "<Down>",
          --     { silent = true, noremap = true })
        end,
      },
      fzf_opts = {
        -- options are sent as `<left>=<right>`
        -- set to `false` to remove a flag
        -- set to '' for a non-value flag
        -- for raw args use `fzf_args` instead
        ["--ansi"] = "",
        ["--info"] = "inline",
        ["--height"] = "100%",
        -- ['--layout'] = 'default',
        ["--layout"] = "reverse",
        ["--border"] = "none",
      },
    },
  },
}
