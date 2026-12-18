-- Language servers. Neovim 0.11+ ships the LSP client and default keymaps:
--   K hover, grn rename, gra code action, grr references, gri implementation,
--   gO document symbols, <C-s> signature help (insert).
-- Diagnostics from these servers are also what Claude sees through the IDE bridge.
local servers = { "lua_ls" } -- add more: "pyright", "ts_ls", "rust_analyzer", "gopls", ...

return {
  { "mason-org/mason.nvim", cmd = "Mason", opts = {} },

  {
    "mason-org/mason-lspconfig.nvim",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = { "mason-org/mason.nvim", "neovim/nvim-lspconfig", "saghen/blink.cmp" },
    config = function()
      vim.lsp.config("*", {
        capabilities = require("blink.cmp").get_lsp_capabilities(),
      })
      vim.lsp.config("lua_ls", {
        settings = { Lua = { workspace = { checkThirdParty = false } } },
      })
      -- Installs the servers above and enables every Mason-installed server.
      require("mason-lspconfig").setup({ ensure_installed = servers })
    end,
  },

  -- Proper completion and types for Neovim's Lua API when editing this config.
  { "folke/lazydev.nvim", ft = "lua", opts = {} },

  {
    "neovim/nvim-lspconfig",
    lazy = true,
    init = function()
      vim.diagnostic.config({
        severity_sort = true,
        virtual_text = { spacing = 2, prefix = "●" },
        float = { border = "rounded", source = true },
      })
      vim.api.nvim_create_autocmd("LspAttach", {
        group = vim.api.nvim_create_augroup("user_lsp", { clear = true }),
        callback = function(ev)
          local function map(lhs, rhs, desc)
            vim.keymap.set("n", lhs, rhs, { buffer = ev.buf, desc = desc })
          end
          map("gd", function() Snacks.picker.lsp_definitions() end, "Goto definition")
          map("gD", vim.lsp.buf.declaration, "Goto declaration")
          map("gy", function() Snacks.picker.lsp_type_definitions() end, "Goto type definition")
          map("<leader>cs", function() Snacks.picker.lsp_symbols() end, "Document symbols")
          map("<leader>cS", function() Snacks.picker.lsp_workspace_symbols() end, "Workspace symbols")
          map("<leader>ch", function()
            vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = ev.buf }), { bufnr = ev.buf })
          end, "Toggle inlay hints")
        end,
      })
    end,
  },

  -- Formatting on save. Add formatters per filetype as you need them.
  {
    "stevearc/conform.nvim",
    event = "BufWritePre",
    cmd = "ConformInfo",
    keys = {
      { "<leader>cf", function() require("conform").format({ async = true }) end, desc = "Format buffer" },
    },
    opts = {
      formatters_by_ft = {
        lua = { "stylua" },
        -- python = { "ruff_format" },
        -- javascript = { "prettierd", "prettier", stop_after_first = true },
      },
      format_on_save = { timeout_ms = 1000, lsp_format = "fallback" },
    },
  },
}
