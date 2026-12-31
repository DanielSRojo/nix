-- LazyVim's lang.nix configures nil_ls, but home/editor.nix installs nixd, so
-- without this .nix files silently get no LSP. nixd is preferred because it
-- evaluates the flake and understands NixOS and home-manager options.
return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        nil_ls = { enabled = false },
        nixd = {},
      },
    },
  },
}
