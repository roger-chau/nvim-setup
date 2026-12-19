# nvim-setup

A small Neovim config built around [Claude Code](https://docs.anthropic.com/en/docs/claude-code).
It uses [claudecode.nvim](https://github.com/coder/claudecode.nvim), which speaks
the same protocol as the official VS Code extension. Claude runs in a split next
to your code. It sees what you are looking at, and its edits open as native Neovim
diffs that you accept or reject.

## Requirements

- Neovim **0.12+**
- `git`, `rg` (ripgrep), a C compiler
- [`tree-sitter` CLI](https://github.com/tree-sitter/tree-sitter/blob/master/crates/cli/README.md)
  0.26.1+, from your package manager (not npm). The current nvim-treesitter needs it.
- The Claude Code CLI: `npm install -g @anthropic-ai/claude-code`
- Optional: `fd`, `lazygit`, `node`, `unzip`, a [Nerd Font](https://www.nerdfonts.com/)

## Install

```bash
git clone https://github.com/roger-chau/nvim-setup ~/src/nvim-setup
```

```bash
~/src/nvim-setup/install.sh
```

The script checks dependencies, moves any existing `~/.config/nvim` to a
timestamped `.bak` folder, symlinks this repo there, and installs plugins.
Run `./install.sh --check` to only check dependencies.

To try it without replacing your current config, use a separate app name:

```bash
NVIM_APPNAME=nvim-agent ~/src/nvim-setup/install.sh
```

```bash
NVIM_APPNAME=nvim-agent nvim
```

## Install on Windows (native)

The bash installer is for Linux, macOS and WSL. On Windows, use PowerShell and
[Scoop](https://scoop.sh), which has every dependency:

```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
Invoke-RestMethod -Uri https://get.scoop.sh | Invoke-Expression
```

```powershell
scoop bucket add extras
scoop install neovim git ripgrep fd tree-sitter gcc nodejs lazygit
```

```powershell
irm https://claude.ai/install.ps1 | iex
```

```powershell
git clone https://github.com/roger-chau/nvim-setup $HOME\src\nvim-setup
& $HOME\src\nvim-setup\install.ps1
```

`install.ps1` checks dependencies, moves any existing `%LOCALAPPDATA%\nvim` to a
`.bak` folder, links this repo there with a junction (no admin rights needed), and
installs plugins. `-Check` only checks.

Notes:
- Run `claude` once in a terminal to sign in before using it from Neovim. If it
  can't find Git Bash, set `CLAUDE_CODE_GIT_BASH_PATH` to
  `%USERPROFILE%\scoop\apps\git\current\bin\bash.exe`.
- Syntax parsers are compiled with `gcc` when Microsoft's `cl.exe` isn't
  installed. If `:checkhealth nvim-treesitter` still reports build errors, install
  the Visual Studio Build Tools with the "Desktop development with C++" workload.
- The `Ctrl+/` terminal opens `cmd.exe`, Neovim's default shell on Windows.
- WSL and Windows each need their own clone; don't point one at the other's files.

## The agent workflow

Leader is `<space>`. Press `<space>` and wait to see every mapping (which-key).

| Keys | What it does |
| --- | --- |
| `<leader>ac` | Toggle the Claude split |
| `<leader>af` | Jump to the Claude split |
| `<leader>aC` / `<leader>ar` | Continue the last session / pick one to resume |
| `<leader>ab` | Add the current file to Claude's context |
| `<leader>as` (visual) | Send the selected lines to Claude |
| `<leader>as` (in oil / explorer) | Add the file under the cursor |
| `<leader>aa` / `<leader>ad` | Accept / reject the proposed diff |
| `<leader>aD` | Close all open diffs |
| `<leader>am` | Pick the model |
| `<C-q>` then `<C-h>` | From Claude, back to your code |
| `<C-l>` | From your code into Claude (typing mode starts automatically) |
| `<C-q>` (in terminal) | Leave terminal mode. `<Esc>` is left for Claude, which uses it to interrupt |

A typical loop:

1. `<leader>ac` opens Claude on the right. It already knows your current file and selection.
2. Select code and press `<leader>as` to point Claude at it, then describe the change.
3. When Claude proposes an edit, a diff opens. Accept with `:w` or `<leader>aa`, reject with `:q` or `<leader>ad`.
4. Review everything it changed with `<leader>gd` (diffview), or walk hunks with `]h` / `[h`,
   `<leader>hp` to preview and `<leader>hr` to undo one.

If you let Claude edit files directly (auto-accept mode), buffers reload from
disk on their own, with a notification for each file.

Claude also reads LSP diagnostics from your open buffers, so "fix the errors in
this file" works without pasting anything.

**Using an external terminal:** run `claude` in the same project directory and
type `/ide` to attach it to this Neovim. The statusline shows `󰚩 Claude` while
a CLI is connected.

If `claude` isn't on Neovim's `PATH` (for example a local install at
`~/.claude/local/claude`), set `CLAUDE_CMD` to its full path.

## Everything else

| Keys | What it does |
| --- | --- |
| `<leader><space>` / `<leader>ff` / `<leader>fg` | Smart find / files / grep |
| `<leader>fb` `<leader>fr` `<leader>fd` | Buffers / recent files / diagnostics |
| `<leader>e`, `-` | File explorer (opens it, jumps back to it, or closes it if you are in it) / oil in the parent directory |
| `gd` `gy` `K` `grn` `gra` `grr` | Definition / type / hover / rename / code action / references |
| `<leader>cf` | Format (also runs on save) |
| `<Tab>` / `<S-Tab>`, then `<CR>` | Completion: move through suggestions, accept with Enter (`<C-e>` closes the list) |
| `<leader>gg` `<leader>gs` `<leader>gl` | Lazygit / git status / git log |
| `<C-/>` or `<leader>tt` | Shell terminal at the bottom (`<C-/>` again hides it) |
| `<leader>Q` | Quit everything, closing Claude and terminals (asks about unsaved files) |
| `<leader>ut` | Toggle the transparent background |

## Layout

```
init.lua                  leader, version check, loads the modules below
lua/config/options.lua    editor options (autoread on for agent edits)
lua/config/keymaps.lua    general keymaps
lua/config/autocmds.lua   reload files changed on disk, yank highlight, ...
lua/config/lazy.lua       bootstraps lazy.nvim
lua/plugins/claude.lua    claudecode.nvim: the agent bridge
lua/plugins/editor.lua    snacks (picker, terminal, notifier), oil, mini.*
lua/plugins/lsp.lua       mason, LSP servers, conform formatting
lua/plugins/completion.lua blink.cmp
lua/plugins/treesitter.lua parsers, highlighting, folds
lua/plugins/git.lua       gitsigns, diffview
lua/plugins/ui.lua        catppuccin, lualine, which-key
lazy-lock.json            pinned plugin versions
```

The background is transparent, so your terminal's own background shows through. For
see-through windows, turn on opacity or acrylic in your terminal (in Windows Terminal:
Settings → your profile → Appearance → Transparency). The Claude split's width is
`split_width_percentage` in `lua/plugins/claude.lua`.

Lua and Bash (bash-language-server with ShellCheck, formatted by shfmt) are set up
out of the box; Mason installs them on first start. Add language servers to `servers` at the top of `lua/plugins/lsp.lua`, or install
them with `:Mason`. Any server Mason installs is enabled automatically. Add
parsers to `ensure` in `lua/plugins/treesitter.lua`.
