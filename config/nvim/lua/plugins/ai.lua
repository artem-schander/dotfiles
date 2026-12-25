return {
  {
    "coder/claudecode.nvim",
    dependencies = {
      "folke/snacks.nvim",
      {
        "AstroNvim/astrocore",
        opts = function(_, opts)
          opts.mappings.n["<leader>i"] = { name = "󱙺 Claude Code" }
        end,
      },
    },
    config = function()
      local utils = require("user.utils")
      local orientation = utils.get_viewport_orientation()
      require("claudecode").setup({
        auto_start = true,
        terminal = {
          provider = "snacks",
          split_side = "right",
          snacks_win_opts = orientation == "portrait" and { position = "bottom", height = 0.4 } or nil,
        },
      })
    end,
    keys = {
      { "<leader>i", nil, desc = " Claude Code" },
      { "<leader>ic", "<cmd>ClaudeCode<cr>", desc = "Toggle Claude" },
      { "<leader>if", "<cmd>ClaudeCodeFocus<cr>", desc = "Focus Claude" },
      { "<leader>ir", "<cmd>ClaudeCode --resume<cr>", desc = "Resume session" },
      { "<leader>iC", "<cmd>ClaudeCode --continue<cr>", desc = "Continue session" },
      { "<leader>im", "<cmd>ClaudeCodeSelectModel<cr>", desc = "Select model" },
      { "<leader>ib", "<cmd>ClaudeCodeAdd %<cr>", desc = "Add buffer to context" },
      { "<leader>is", "<cmd>ClaudeCodeSend<cr>", mode = "v", desc = "Send selection" },
      { "<leader>ia", "<cmd>ClaudeCodeDiffAccept<cr>", desc = "Accept diff" },
      { "<leader>id", "<cmd>ClaudeCodeDiffDeny<cr>", desc = "Reject diff" },
    },
  },
  {
    "MeanderingProgrammer/render-markdown.nvim",
    ft = { "markdown" }
  },
}
