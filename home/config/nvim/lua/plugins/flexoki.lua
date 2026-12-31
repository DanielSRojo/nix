-- `lazy = true` overrides `defaults.lazy = false` because LazyVim loads the
-- colorscheme itself, so eager loading only costs startup time.
--
-- The colorscheme follows 'background', and so ghostty's light/dark switch.
-- lua/config/local.lua can pin one instead (see the README).
local ok, machine = pcall(require, "config.local")
local pinned = ok and type(machine) == "table" and machine.colorscheme
local by_background = { light = "flexoki-light", dark = "everforest" }

-- Not `g:colors_name`: flexoki names both variants `flexoki`. Set before loading,
-- because loading sets 'background' again and re-enters `apply`.
local applied

local function apply()
  local name = pinned or by_background[vim.o.background]
  if applied ~= name then
    applied = name
    vim.cmd.colorscheme(name)
  end
end

return {
  {
    "kepano/flexoki-neovim",
    name = "flexoki",
    version = false,
    lazy = true,
    -- `init` runs even for a lazy plugin, early enough for the terminal's first
    -- answer, which can land after the colorscheme loads. `nested` lets
    -- `:colorscheme` fire the events lazy.nvim and other plugins rely on.
    init = function()
      vim.api.nvim_create_autocmd("OptionSet", {
        pattern = "background",
        nested = true,
        callback = apply,
      })
    end,
  },
  { "LazyVim/LazyVim", opts = { colorscheme = apply } },
}
