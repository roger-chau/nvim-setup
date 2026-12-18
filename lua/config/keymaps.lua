local map = vim.keymap.set

map("n", "<Esc>", "<cmd>nohlsearch<cr>")
map("n", "<leader>w", "<cmd>write<cr>", { desc = "Write" })
map("n", "<leader>q", "<cmd>quit<cr>", { desc = "Quit window" })
map("n", "<leader>Q", function()
  -- Ask about unsaved files before touching anything, so Cancel leaves Claude running.
  local unsaved = vim.tbl_filter(function(b)
    return b.name ~= "" and vim.bo[b.bufnr].buftype == "" -- real files, not terminals
  end, vim.fn.getbufinfo({ bufmodified = 1 }))
  if #unsaved > 0 then
    local choice = vim.fn.confirm(#unsaved .. " unsaved file(s). Quit anyway?", "&Save all\n&Discard\n&Cancel", 3)
    if choice == 1 then
      for _, b in ipairs(unsaved) do
        vim.api.nvim_buf_call(b.bufnr, function() vim.cmd("silent write") end)
      end
    elseif choice ~= 2 then
      return
    end
  end
  -- Close terminals (Claude, shells) first: snacks.nvim closes its terminal
  -- windows as Neovim starts to exit, which cancels a plain :qa the first time.
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if vim.bo[buf].buftype == "terminal" then
      pcall(vim.api.nvim_buf_delete, buf, { force = true })
    end
  end
  vim.cmd("qall!")
end, { desc = "Quit all" })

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
