local utils = require("user.utils")

---@type LazySpec
return {
  {
    "stevearc/resession.nvim",
    opts = { autosave = { enabled = true, interval = 60, notify = false } },
  },
  {
    "AstroNvim/astrocore",
    ---@type AstroCoreOpts
    opts = {
      sessions = {
        -- disable the auto-saving of directory sessions
        autosave = { cwd = false },
      },
      mappings = {
        n = {
          -- update save dirsession mapping to get the correct session name
          ["<Leader>SS"] = {
            function()
              require("resession").save(
                utils.get_session_name(),
                { dir = "dirsession" }
              )
            end,
            desc = "Save this dirsession",
          },
          -- update load dirsession mapping to get the correct session name
          ["<Leader>S."] = {
            function()
              require("resession").load(
                utils.get_session_name(),
                { dir = "dirsession" }
              )
            end,
            desc = "Load current dirsession",
          },
        },
      },
      autocmds = {
        git_branch_sessions = {
          -- auto save directory sessions on every file write and on leaving, so a crash loses nothing
          {
            event = { "BufWritePre", "VimLeavePre" },
            desc = "Save git branch directory sessions on write and close",
            callback = vim.schedule_wrap(function()
              if require("astrocore.buffer").is_valid_session() then
                require("resession").save(
                  utils.get_session_name(),
                  { dir = "dirsession", notify = false }
                )
              end
            end),
          },
          -- no auto restore on start: the dashboard offers "Load Directory Session" (key s, plugins/user.lua)
        },
      },
    },
  },
}
