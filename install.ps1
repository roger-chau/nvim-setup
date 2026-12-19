# Windows installer: links this repo to %LOCALAPPDATA%\nvim (or $env:NVIM_APPNAME)
# and checks dependencies.
#   .\install.ps1           install
#   .\install.ps1 -Check    only check dependencies
param([switch]$Check)
$ErrorActionPreference = "Stop"

$RepoDir = $PSScriptRoot
$AppName = if ($env:NVIM_APPNAME) { $env:NVIM_APPNAME } else { "nvim" }
$Target = Join-Path $env:LOCALAPPDATA $AppName

$script:MissingRequired = $false

function Test-Tool([string[]]$Names, [string]$Kind, [string]$Why) {
  foreach ($n in $Names) {
    if (Get-Command $n -ErrorAction SilentlyContinue) {
      Write-Host "  ok       $n" -ForegroundColor Green
      return
    }
  }
  $label = $Names -join " / "
  if ($Kind -eq "required") {
    Write-Host "  missing  $label  ($Why)" -ForegroundColor Red
    $script:MissingRequired = $true
  } else {
    Write-Host "  missing  $label  (optional: $Why)" -ForegroundColor Yellow
  }
}

Write-Host "Checking dependencies:"
if (Get-Command nvim -ErrorAction SilentlyContinue) {
  $line = (& nvim --version | Select-Object -First 1)
  if ($line -match '(\d+)\.(\d+)') {
    $ver = "$($Matches[1]).$($Matches[2])"
    if ([int]$Matches[1] -gt 0 -or [int]$Matches[2] -ge 12) {
      Write-Host "  ok       nvim $ver" -ForegroundColor Green
    } else {
      Write-Host "  too old  nvim $ver  (need 0.12+)" -ForegroundColor Red
      $script:MissingRequired = $true
    }
  }
} else {
  Write-Host "  missing  nvim  (need 0.12+)" -ForegroundColor Red
  $script:MissingRequired = $true
}
Test-Tool @("git") required "plugin manager; Claude Code also needs its Git Bash"
Test-Tool @("claude") required "Claude Code CLI: irm https://claude.ai/install.ps1 | iex"
Test-Tool @("rg") required "grep picker"
Test-Tool @("gcc", "cl", "clang", "zig") required "C compiler, builds treesitter parsers"
Test-Tool @("tree-sitter") required "treesitter parser builds"
Test-Tool @("fd") optional "faster file picker"
Test-Tool @("lazygit") optional "<leader>gg"
Test-Tool @("node") optional "many language servers"

if ($Check) { exit [int]$script:MissingRequired }

Write-Host ""
$existing = Get-Item -LiteralPath $Target -Force -ErrorAction SilentlyContinue
if ($existing -and $existing.LinkType -and ($existing.Target -eq $RepoDir -or $existing.Target -contains $RepoDir)) {
  Write-Host "$Target already links to this repo." -ForegroundColor Green
} else {
  if ($existing) {
    $backup = "$Target.bak.$(Get-Date -Format yyyyMMddHHmmss)"
    Write-Host "Moving existing $Target to $backup" -ForegroundColor Yellow
    Move-Item -LiteralPath $Target -Destination $backup
  }
  # A junction needs no admin rights or Developer Mode, unlike a symlink.
  New-Item -ItemType Junction -Path $Target -Target $RepoDir | Out-Null
  Write-Host "Linked $Target -> $RepoDir" -ForegroundColor Green
}

if ($script:MissingRequired) {
  Write-Host ""
  Write-Host "Some required tools are missing (above). Install them, then start nvim." -ForegroundColor Yellow
  exit 0
}

Write-Host "Installing plugins (headless)..."
& nvim --headless "+Lazy! sync" +qa
Write-Host "Done. Start nvim and press <space>ac to open Claude." -ForegroundColor Green
