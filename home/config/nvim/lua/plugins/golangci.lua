return {
  "mfussenegger/nvim-lint",
  opts = function()
    local linter = require("lint").linters.golangcilint
    linter.cmd = function()
      local root = vim.fs.root(0, "go.mod")
      local local_bin = root and (root .. "/bin/golangci-lint")
      if local_bin and vim.uv.fs_stat(local_bin) then
        return local_bin
      end
      return "golangci-lint"
    end
  end,
}
