-- nvim-treesitter (main branch) only installs parsers and queries; Neovim does
-- the highlighting. Needs the `tree-sitter` CLI and a C compiler on PATH.
local ensure = {
  "bash", "c", "diff", "html", "javascript", "json", "lua", "luadoc", "markdown",
  "markdown_inline", "python", "query", "regex", "rust", "toml", "tsx",
  "typescript", "vim", "vimdoc", "yaml",
}

return {
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    config = function()
      local ts = require("nvim-treesitter")
      -- On Windows the tree-sitter CLI looks for MSVC's cl.exe. If only gcc
      -- (e.g. `scoop install gcc`) is present, point it there instead.
      if vim.fn.has("win32") == 1 and not vim.env.CC
        and vim.fn.executable("cl") == 0 and vim.fn.executable("gcc") == 1 then
        vim.env.CC = "gcc"
      end
      if vim.fn.executable("tree-sitter") == 1 then
        ts.install(ensure)
      else
        vim.notify_once("tree-sitter CLI not found: parsers won't be installed", vim.log.levels.WARN)
      end

      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("user_treesitter", { clear = true }),
        callback = function(ev)
          local lang = vim.treesitter.language.get_lang(ev.match)
          if not lang or not pcall(vim.treesitter.start, ev.buf, lang) then
            return
          end
          vim.wo[0][0].foldmethod = "expr"
          vim.wo[0][0].foldexpr = "v:lua.vim.treesitter.foldexpr()"
          if vim.treesitter.query.get(lang, "indents") then
            vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
          end
        end,
      })
    end,
  },
}
