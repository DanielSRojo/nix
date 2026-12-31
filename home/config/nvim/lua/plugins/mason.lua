-- Mason is disabled: tools come from home/editor.nix, pinned by flake.lock.
-- Enabled, it downloads unpinned copies and puts them ahead of the nix ones on
-- nvim's PATH.
--
-- Use the `mason-org/*` names. LazyVim maps the older `williamboman/*` onto them,
-- so disabling those silently does nothing.
return {
  { "mason-org/mason.nvim", enabled = false },
  { "mason-org/mason-lspconfig.nvim", enabled = false },
  { "jay-babu/mason-nvim-dap.nvim", enabled = false },
}
