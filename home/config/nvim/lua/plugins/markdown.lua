-- Lint each markdown buffer with its own directory's rules. nvim-lint pipes over
-- stdin, so markdownlint-cli2 resolves config from the process cwd, and that
-- beats `--config`. So set cwd per run; with nothing up the tree (/tmp), the
-- `--config` default applies.
return {
  "mfussenegger/nvim-lint",
  optional = true,
  opts = function()
    local lint = require("lint")
    local base = lint.linters["markdownlint-cli2"]
    if type(base) == "function" then
      return
    end

    lint.linters["markdownlint-cli2"] = function()
      local linter = vim.deepcopy(base)
      linter.args = { "--config", vim.fn.expand("~/.markdownlint-cli2.yaml"), "-" }

      local fname = vim.api.nvim_buf_get_name(0)
      local dir = fname ~= "" and vim.fs.dirname(fname) or nil
      linter.cwd = (dir and vim.fn.isdirectory(dir) == 1) and dir or vim.fn.getcwd()

      return linter
    end
  end,
}
