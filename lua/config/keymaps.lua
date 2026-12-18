local map = vim.keymap.set

map("n", "<Esc>", "<cmd>nohlsearch<cr>")
map("n", "<leader>w", "<cmd>write<cr>", { desc = "Write" })
map("n", "<leader>q", "<cmd>quit<cr>", { desc = "Quit window" })

-- Windows
map("n", "<C-h>", "<C-w>h", { desc = "Window left" })
map("n", "<C-j>", "<C-w>j", { desc = "Window down" })
map("n", "<C-k>", "<C-w>k", { desc = "Window up" })
map("n", "<C-l>", "<C-w>l", { desc = "Window right" })

-- Move selected lines
map("v", "J", ":m '>+1<cr>gv=gv", { desc = "Move selection down", silent = true })
map("v", "K", ":m '<-2<cr>gv=gv", { desc = "Move selection up", silent = true })

-- Diagnostics
map("n", "<leader>xd", vim.diagnostic.open_float, { desc = "Line diagnostics" })
map("n", "<leader>xq", vim.diagnostic.setqflist, { desc = "Diagnostics to quickfix" })

-- Terminal: leave terminal mode with <C-q> (or Neovim's <C-\><C-n>), then use
-- <C-h>/<C-l> to change window. The window keys can't be mapped in terminal mode
-- directly: the Claude prompt uses Ctrl+h/j/k/l (backspace, newline, kill line,
-- clear), and Alt is left free for tiling window managers such as GlazeWM.
-- Plain <Esc> is deliberately left alone: the Claude CLI uses it to interrupt.
map("t", "<C-q>", [[<C-\><C-n>]], { desc = "Leave terminal mode" })
