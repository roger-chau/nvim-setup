return {
  {
    "folke/tokyonight.nvim",
    lazy = false,
    priority = 1000,
    opts = { style = "night" },
    config = function(_, opts)
      require("tokyonight").setup(opts)
      vim.cmd.colorscheme("tokyonight")
    end,
  },

  {
    "nvim-lualine/lualine.nvim",
    event = "VeryLazy",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    opts = function()
      -- Shows whether a Claude CLI is attached to this Neovim.
      local claude = {
        function() return "󰚩 Claude" end,
        cond = function()
          local ok, cc = pcall(require, "claudecode")
          return ok and cc.is_claude_connected and cc.is_claude_connected()
        end,
        color = { fg = "#d97757" },
      }
      return {
        options = { globalstatus = true, theme = "tokyonight" },
        sections = {
          lualine_c = { { "filename", path = 1 } },
          lualine_x = { claude, "diagnostics", "filetype" },
        },
      }
    end,
  },

  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = {
      preset = "helix",
      spec = {
        { "<leader>a", group = "ai (claude)" },
        { "<leader>f", group = "find" },
        { "<leader>g", group = "git" },
        { "<leader>h", group = "hunks" },
        { "<leader>c", group = "code" },
        { "<leader>x", group = "diagnostics" },
      },
    },
  },
}
