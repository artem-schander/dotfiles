-- if true then return {} end -- WARN: REMOVE THIS LINE TO ACTIVATE THIS FILE

-- AstroCore provides a central place to modify mappings, vim options, autocommands, and more!
-- Configuration documentation can be found with `:h astrocore`
-- NOTE: We highly recommend setting up the Lua Language Server (`:LspInstall lua_ls`)
--       as this provides autocomplete and documentation while editing

---@type LazySpec
return {
  "AstroNvim/astrocore",
  ---@type AstroCoreOpts
  opts = {
    options = {
      opt = {
        showtabline = 0,
        inccommand = "split",
        iskeyword = "@,48-57,_,192-255,$",
        whichwrap = "b,s,<,>,[,],h,l",
        listchars = "tab:-->,space:⋅,eol:↴,trail:-,extends:❯,precedes:❮",
        showbreak = "↪",
      },
    },
    mappings = {
      n = {
        -- ["<Leader>k"] = {
        --   function() require("interestingwords").InterestingWord("n", false) end,
        --   desc = "Interesting Word",
        -- },
        ["<Leader>k"] = { ":call InterestingWords('n')<CR>", desc = "Interesting Word" },
        -- ["<Leader>K"] = {
        --   function() require("interestingwords").UncolorAllWords(false) end,
        --   desc = "Uninteresting All",
        -- },
        ["<Leader>K"] = { ":call UncolorAllWords()<CR>", desc = "Uninteresting All" },
        -- lvim.builtin.which_key.mappings["m"] = { ":TSJToggle<CR>", "Split/Join Block" }
        ["<Leader>m"] = { ":TSJToggle<CR>", desc = "Split/Join Block" },
        -- ["<Leader>."] = { ":b#<CR>", desc = "Previous buffer" },
        ["<Leader>."] = { "<c-^>", desc = "Previous buffer" },
        ["<Leader>bp"] = { ":e#<CR>", desc = "Previous buffer" },
      },
      v = {
        ["<Leader>k"] = { ":call InterestingWords('v')<CR>", desc = "Interesting Word" },
      },
    },
  },
}
