-- The dark half of the pair picked in flexoki.lua. Lazy for the same reason as
-- flexoki, which also makes the README's `priority = 1000` unnecessary.
return {
  {
    "neanias/everforest-nvim",
    version = false,
    lazy = true,
    -- lazy.nvim cannot derive the module name from the repo name.
    main = "everforest",
    opts = {
      background = "hard", -- soft | medium | hard
      ui_contrast = "high", -- high | low
      italics = true,
      float_style = "dim", -- bright | dim
      diagnostic_virtual_text = "coloured",
    },
  },
}
