return {
  -- snacks.nvim: picker, notifications, terminal (also used by claudecode.nvim).
  {
    "folke/snacks.nvim",
    lazy = false,
    priority = 900,
    init = function()
      -- <C-/> also hides the shell from inside it. Scoped to the shell terminal so
      -- the Claude terminal still receives the key.
      vim.api.nvim_create_autocmd("FileType", {
        pattern = "snacks_terminal",
        callback = function(ev)
          for _, lhs in ipairs({ "<C-/>", "<C-_>" }) do
            vim.keymap.set("t", lhs, function() Snacks.terminal() end, { buffer = ev.buf, desc = "Hide terminal" })
          end
        end,
      })
    end,
    opts = {
      bigfile = { enabled = true },
      quickfile = { enabled = true },
      notifier = { enabled = true },
      input = { enabled = true },
      indent = { enabled = true },
      words = { enabled = true },
      picker = {
        enabled = true,
        sources = {
          -- <leader>e sidebar: narrower than the default 40 columns.
          explorer = { layout = { layout = { width = 28, min_width = 20 } } },
        },
      },
    },
    keys = {
      { "<leader><space>", function() Snacks.picker.smart() end, desc = "Smart find files" },
      { "<leader>ff", function() Snacks.picker.files() end, desc = "Files" },
      { "<leader>fg", function() Snacks.picker.grep() end, desc = "Grep" },
      { "<leader>fw", function() Snacks.picker.grep_word() end, desc = "Grep word", mode = { "n", "x" } },
      { "<leader>fb", function() Snacks.picker.buffers() end, desc = "Buffers" },
      { "<leader>fr", function() Snacks.picker.recent() end, desc = "Recent files" },
      { "<leader>fh", function() Snacks.picker.help() end, desc = "Help" },
      { "<leader>fk", function() Snacks.picker.keymaps() end, desc = "Keymaps" },
      { "<leader>fd", function() Snacks.picker.diagnostics() end, desc = "Diagnostics" },
      { "<leader>fn", function() Snacks.picker.notifications() end, desc = "Notifications" },
      {
        "<leader>e",
        function()
          -- Open the explorer; if it's open, jump to it; if you're in it, close it.
          local explorer = Snacks.picker.get({ source = "explorer" })[1]
          if explorer and not explorer:is_focused() then
            explorer:focus()
          else
            Snacks.explorer()
          end
        end,
        desc = "Explorer",
      },
      { "<leader>gs", function() Snacks.picker.git_status() end, desc = "Git status" },
      { "<leader>gl", function() Snacks.picker.git_log() end, desc = "Git log" },
      { "<leader>gg", function() Snacks.lazygit() end, desc = "Lazygit" },
      -- Shell in a bottom split. Normal mode only: a <leader> map in terminal mode
      -- would hold back every Space typed into a terminal, including Claude's.
      { "<leader>tt", function() Snacks.terminal() end, desc = "Terminal" },
      { "<C-/>", function() Snacks.terminal() end, desc = "Terminal" },
      { "<C-_>", function() Snacks.terminal() end, desc = "which_key_ignore" }, -- what some terminals send for <C-/>
    },
  },

  -- Edit the filesystem like a buffer. <leader>as on a file adds it to Claude.
  {
    "stevearc/oil.nvim",
    lazy = false,
    dependencies = { "nvim-tree/nvim-web-devicons" },
    opts = { view_options = { show_hidden = true } },
    keys = { { "-", "<cmd>Oil<cr>", desc = "Open parent directory" } },
  },

  { "nvim-mini/mini.pairs", event = "InsertEnter", opts = {} },
  { "nvim-mini/mini.surround", event = "VeryLazy", opts = {} },
  { "nvim-mini/mini.ai", event = "VeryLazy", opts = {} },
}
