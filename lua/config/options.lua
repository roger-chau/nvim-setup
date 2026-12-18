local opt = vim.opt

opt.number = true
opt.relativenumber = true
opt.signcolumn = "yes"
opt.cursorline = true
opt.termguicolors = true
opt.scrolloff = 8
opt.wrap = false
opt.splitright = true
opt.splitbelow = true
opt.mouse = "a"
opt.clipboard = "unnamedplus"
opt.undofile = true
opt.ignorecase = true
opt.smartcase = true
opt.updatetime = 250
opt.timeoutlen = 400
opt.expandtab = true
opt.shiftwidth = 2
opt.tabstop = 2
opt.confirm = true
opt.laststatus = 3 -- one statusline, so the Claude split doesn't get its own
opt.completeopt = { "menu", "menuone", "noselect" }
opt.foldlevelstart = 99

-- Agents edit files on disk behind Neovim's back. Reload them automatically
-- (see the checktime autocmd in autocmds.lua) instead of prompting.
opt.autoread = true
