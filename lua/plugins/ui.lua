return {
  {
    "catppuccin/nvim",
    name = "catppuccin",
    lazy = false,
    priority = 1000,
    opts = {
      flavour = "mocha", -- latte (light), frappe, macchiato, mocha (darkest)
      -- Let the terminal's background (and its opacity/blur) show through.
      -- Toggle at runtime with <leader>ut.
      transparent_background = true,
      float = { transparent = true },
      -- Themes installed plugins (snacks, blink, gitsigns, which-key, diffview, ...)
      -- by detecting them through lazy.nvim.
      auto_integrations = true,
    },
    config = function(_, opts)
      require("catppuccin").setup(opts)
      vim.cmd.colorscheme("catppuccin")
    end,
    keys = {
      {
        "<leader>ut",
        function()
          local opts = require("lazy.core.config").plugins["catppuccin"].opts
          opts.transparent_background = not opts.transparent_background
          opts.float.transparent = opts.transparent_background
          require("catppuccin").setup(opts)
          vim.cmd.colorscheme("catppuccin")
        end,
        desc = "Toggle transparency",
      },
    },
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
        color = { fg = "#fab387" },
      }
      return {
        options = { globalstatus = true, theme = "auto" },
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
        { "<leader>u", group = "ui" },
        { "<leader>x", group = "diagnostics" },
      },
    },
  },
}
