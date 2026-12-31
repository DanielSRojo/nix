-- Available but not active; flexoki.lua picks the colorscheme. Lazy for the same
-- reason as flexoki.
return {
  {
    "projekt0n/github-nvim-theme",
    name = "github-theme",
    version = false,
    lazy = true,
    -- lazy.nvim cannot derive the module name from the repo name.
    main = "github-theme",
    opts = {},
  },
}
