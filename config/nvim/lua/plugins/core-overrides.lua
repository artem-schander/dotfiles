return {
  -- AstroNvim ships nvim-ts-autotag, which breaks dot repeat
  -- (see https://github.com/windwp/nvim-ts-autotag/issues/166)
  { "windwp/nvim-ts-autotag", enabled = false },
  -- replacement: does not remap `>`, so dot repeat keeps working
  {
    "tronikelis/ts-autotag.nvim",
    lazy = false, -- self lazy-loads; lazy loading it breaks its init order
    opts = {
      filetypes = {
        "typescript",
        "javascript",
        "typescriptreact",
        "javascriptreact",
        "xml",
        "html",
        "templ",
        "php",
        "blade",
        "vue",
      },
    },
  },
}
