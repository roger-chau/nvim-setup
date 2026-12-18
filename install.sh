#!/usr/bin/env bash
# Links this repo to ~/.config/nvim (or $NVIM_APPNAME) and checks dependencies.
#   ./install.sh            install
#   ./install.sh --check    only check dependencies
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
TARGET="$CONFIG_HOME/${NVIM_APPNAME:-nvim}"

red() { printf '\033[31m%s\033[0m\n' "$*"; }
green() { printf '\033[32m%s\033[0m\n' "$*"; }
yellow() { printf '\033[33m%s\033[0m\n' "$*"; }

missing_required=0

check() { # check <cmd> <required|optional> <why>
  if command -v "$1" >/dev/null 2>&1; then
    green "  ok       $1"
  elif [ "$2" = required ]; then
    red "  missing  $1  ($3)"
    missing_required=1
  else
    yellow "  missing  $1  (optional: $3)"
  fi
}

echo "Checking dependencies:"
if command -v nvim >/dev/null 2>&1; then
  ver="$(nvim --version | head -1 | grep -oE '[0-9]+\.[0-9]+(\.[0-9]+)?' | head -1)"
  major="${ver%%.*}"; minor="$(echo "$ver" | cut -d. -f2)"
  if [ "$major" -gt 0 ] || [ "$minor" -ge 12 ]; then
    green "  ok       nvim $ver"
  else
    red "  too old  nvim $ver  (need 0.12+)"
    missing_required=1
  fi
else
  red "  missing  nvim  (need 0.12+)"
  missing_required=1
fi
check git required "plugin manager"
check claude required "Claude Code CLI: npm install -g @anthropic-ai/claude-code"
check rg required "grep picker"
check cc required "C compiler, builds treesitter parsers"
check tree-sitter required "treesitter parser builds; install tree-sitter-cli from your package manager"
check fd optional "faster file picker"
check lazygit optional "<leader>gg"
check node optional "many language servers"
check unzip optional "Mason installs"

if [ "${1:-}" = "--check" ]; then
  exit "$missing_required"
fi

echo
if [ -L "$TARGET" ] && [ "$(readlink -f "$TARGET")" = "$REPO_DIR" ]; then
  green "$TARGET already links to this repo."
else
  if [ -e "$TARGET" ] || [ -L "$TARGET" ]; then
    backup="$TARGET.bak.$(date +%Y%m%d%H%M%S)"
    yellow "Moving existing $TARGET to $backup"
    mv "$TARGET" "$backup"
  fi
  mkdir -p "$CONFIG_HOME"
  ln -s "$REPO_DIR" "$TARGET"
  green "Linked $TARGET -> $REPO_DIR"
fi

if [ "$missing_required" -ne 0 ]; then
  echo
  yellow "Some required tools are missing (above). Install them, then start nvim."
  exit 0
fi

if command -v nvim >/dev/null 2>&1; then
  echo "Installing plugins (headless)..."
  nvim --headless "+Lazy! sync" +qa
  green "Done. Start nvim and press <space>ac to open Claude."
fi
