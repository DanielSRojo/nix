vim.keymap.set("n", "<leader>uy", function()
  vim.bo.syntax = "log"
end, { desc = "Set syntax to log" })
