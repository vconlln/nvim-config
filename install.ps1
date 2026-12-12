#Requires -Version 5.1
<#
  把本仓库的配置装到 Windows 的 Neovim / Neovide 配置目录。
  已有的配置会先备份成 <目录>.bak-<时间戳>。

  用法（PowerShell，在仓库根目录）：
      .\install.ps1
  如果提示脚本被禁止运行：
      powershell -ExecutionPolicy Bypass -File .\install.ps1
#>

$ErrorActionPreference = "Stop"
$root  = Split-Path -Parent $MyInvocation.MyCommand.Path
$stamp = Get-Date -Format "yyyyMMdd-HHmmss"

# ── Neovim：%LOCALAPPDATA%\nvim ─────────────────────────────────────────
$nvimConfig = Join-Path $env:LOCALAPPDATA "nvim"
if (Test-Path -LiteralPath $nvimConfig) {
    $backup = "$nvimConfig.bak-$stamp"
    Move-Item -LiteralPath $nvimConfig -Destination $backup
    Write-Host "已备份: $nvimConfig -> $backup"
}
# 目录联接（Junction），不需要管理员权限，改配置等于改仓库
cmd /c mklink /J "$nvimConfig" "$root\nvim" | Out-Null
Write-Host "已链接: $nvimConfig -> $root\nvim"

# ── Neovide：%APPDATA%\neovide\config.toml ─────────────────────────────
$neovideDir = Join-Path $env:APPDATA "neovide"
New-Item -ItemType Directory -Force -Path $neovideDir | Out-Null
Copy-Item "$root\neovide\config.windows.toml" (Join-Path $neovideDir "config.toml") -Force
Write-Host "已安装: $neovideDir\config.toml"

Write-Host ""
Write-Host "完成。首次启动 nvim / neovide 会自动安装 lazy.nvim 及插件。"
Write-Host "缺 ripgrep / fd / Node.js 等工具时，按 README 的「Windows 依赖」一节安装。"
