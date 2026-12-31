return {
  {
    "folke/zen-mode.nvim",
    opts = {
      window = {
        options = {
          -- Without wrap, long lines run off the narrowed zen window.
          wrap = true,
          linebreak = true, -- break at whitespace, not mid-word
          breakindent = true, -- keep the continuation aligned with the indent
          showbreak = "↳ ", -- mark continuations so they aren't read as new lines
        },
      },
    },
  },
}
