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

-- Alt+h/j/k/l moves between windows from anywhere, including from inside the
-- Claude terminal. Ctrl+h/j/k/l can't do that: the Claude prompt uses those keys
-- (backspace, newline, kill line, clear).
for _, dir in ipairs({ "h", "j", "k", "l" }) do
  map({ "n", "t" }, "<M-" .. dir .. ">", [[<C-\><C-n><C-w>]] .. dir, { desc = "Window " .. dir })
end

-- Terminal: leave terminal mode with <C-\><C-n> (Neovim default) or <C-q>.
-- Plain <Esc> is deliberately left alone: the Claude CLI uses it to interrupt.
map("t", "<C-q>", [[<C-\><C-n>]], { desc = "Leave terminal mode" })
