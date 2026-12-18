local group = vim.api.nvim_create_augroup("user_config", { clear = true })
local au = vim.api.nvim_create_autocmd

-- Pick up changes an agent wrote to disk. Neovim only checks on certain
-- events, so check whenever focus or buffer changes, and on idle.
au({ "FocusGained", "BufEnter", "CursorHold", "TermLeave", "TermClose" }, {
  group = group,
  callback = function()
    if vim.fn.mode() ~= "c" and vim.fn.getcmdwintype() == "" then
      vim.cmd("checktime")
    end
  end,
})

au("FileChangedShellPost", {
  group = group,
  callback = function(ev)
    vim.notify("Reloaded " .. vim.fn.fnamemodify(ev.file, ":~:."), vim.log.levels.INFO)
  end,
})

au("TextYankPost", {
  group = group,
  callback = function() vim.hl.on_yank() end,
})

-- Return to the last cursor position when reopening a file.
au("BufReadPost", {
  group = group,
  callback = function(ev)
    local mark = vim.api.nvim_buf_get_mark(ev.buf, '"')
    if mark[1] > 0 and mark[1] <= vim.api.nvim_buf_line_count(ev.buf) then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

-- Keep splits balanced when the terminal is resized.
au("VimResized", { group = group, command = "tabdo wincmd =" })
