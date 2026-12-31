vim.api.nvim_create_autocmd({ "BufEnter", "BufWinEnter" }, {
  group = vim.api.nvim_create_augroup("KubectlEdit", { clear = true }),
  pattern = "*/kubectl-edit-*.yaml",
  callback = function()
    vim.schedule(function()
      vim.bo.filetype = "yaml"
      vim.bo.syntax = "yaml"
    end)
  end,
})
