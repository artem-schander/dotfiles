local utils = require("user.utils")

---@type LazySpec
return {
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
          -- auto save directory sessions on leaving
          {
            event = "VimLeavePre",
            desc = "Save git branch directory sessions on close",
            callback = vim.schedule_wrap(function()
              if require("astrocore.buffer").is_valid_session() then
                require("resession").save(
                  utils.get_session_name(),
                  { dir = "dirsession", notify = false }
                )
              end
            end),
          },
          -- restore the session of this directory and git branch when neovim was started without file arguments
          {
            event = "VimEnter",
            desc = "Restore the directory session of the current git branch",
            nested = true, -- trigger other autocommands as buffers open
            callback = function()
              if vim.fn.argc() ~= 0 then return end
              require("resession").load(
                utils.get_session_name(),
                { dir = "dirsession", silence_errors = true }
              )
            end,
          },
        },
      },
    },
  },
}
