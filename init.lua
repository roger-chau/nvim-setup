-- Entry point. Leader must be set before lazy.nvim loads any plugin specs.
vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

if vim.fn.has("nvim-0.12") == 0 then
  vim.notify("This config needs Neovim 0.12 or newer", vim.log.levels.ERROR)
  return
end

require("config.options")
require("config.keymaps")
require("config.autocmds")
require("config.lazy")
