-- Claude Code inside Neovim.
--
-- claudecode.nvim runs a WebSocket server that speaks the same protocol as the
-- official VS Code extension. The `claude` CLI connects to it and can then:
--   * see the current file and visual selection as context,
--   * receive files/ranges you send with @-mentions,
--   * open proposed edits as native Neovim diffs you accept (:w / <leader>aa)
--     or reject (:q / <leader>ad),
--   * read LSP diagnostics from your buffers.
--
-- Claude runs in a right-hand split by default. You can also run `claude` in
-- any terminal from the same project and type /ide to attach it to this Neovim.
return {
  {
    "coder/claudecode.nvim",
    dependencies = { "folke/snacks.nvim" },
    cmd = {
      "ClaudeCode", "ClaudeCodeFocus", "ClaudeCodeSelectModel", "ClaudeCodeAdd",
      "ClaudeCodeSend", "ClaudeCodeTreeAdd", "ClaudeCodeStatus", "ClaudeCodeStart",
      "ClaudeCodeStop", "ClaudeCodeOpen", "ClaudeCodeClose", "ClaudeCodeDiffAccept",
      "ClaudeCodeDiffDeny", "ClaudeCodeCloseAllDiffs",
    },
    opts = {
      -- Override with CLAUDE_CMD if `claude` is not on Neovim's PATH,
      -- e.g. a local install at ~/.claude/local/claude.
      terminal_cmd = vim.env.CLAUDE_CMD,
      focus_after_send = true,
      terminal = {
        split_side = "right",
        split_width_percentage = 0.30, -- share of the screen width
        diff_split_width_percentage = 0.22, -- give the diff more room while reviewing
        provider = "snacks",
      },
      diff_opts = {
        layout = "vertical",
        open_in_new_tab = false,
      },
    },
    keys = {
      { "<leader>a", nil, desc = "AI / Claude Code" },
      { "<leader>ac", "<cmd>ClaudeCode<cr>", desc = "Toggle Claude" },
      { "<leader>af", "<cmd>ClaudeCodeFocus<cr>", desc = "Focus Claude" },
      { "<leader>ar", "<cmd>ClaudeCode --resume<cr>", desc = "Resume a session" },
      { "<leader>aC", "<cmd>ClaudeCode --continue<cr>", desc = "Continue last session" },
      { "<leader>am", "<cmd>ClaudeCodeSelectModel<cr>", desc = "Select model" },
      { "<leader>ab", "<cmd>ClaudeCodeAdd %<cr>", desc = "Add buffer to context" },
      { "<leader>as", "<cmd>ClaudeCodeSend<cr>", mode = "v", desc = "Send selection" },
      {
        "<leader>as",
        "<cmd>ClaudeCodeTreeAdd<cr>",
        desc = "Add file to context",
        ft = { "oil", "snacks_picker_list", "netrw" },
      },
      { "<leader>aa", "<cmd>ClaudeCodeDiffAccept<cr>", desc = "Accept diff" },
      { "<leader>ad", "<cmd>ClaudeCodeDiffDeny<cr>", desc = "Reject diff" },
      { "<leader>aD", "<cmd>ClaudeCodeCloseAllDiffs<cr>", desc = "Close all diffs" },
      { "<leader>aS", "<cmd>ClaudeCodeStatus<cr>", desc = "Connection status" },
    },
  },
}
