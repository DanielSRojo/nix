-- Available but not active; flexoki.lua picks the colorscheme. `lazy = true` is
-- enough for `:colorscheme kanagawa` to load it on demand.
return {
  {
    "rebelot/kanagawa.nvim",
    lazy = true,
    opts = {
      theme = "wave", -- wave | dragon | lotus
    },
  },
}
