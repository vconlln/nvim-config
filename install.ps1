#Requires -Version 5.1
<#
  把本仓库的配置装到 Windows 的 Neovim / Neovide 配置目录。
  已有的配置会先备份成 <目录>.bak-<时间戳>。

  用法（PowerShell，在仓库根目录）：
      .\install.ps1
  如果提示脚本被禁止运行：
      powershell -ExecutionPolicy Bypass -File .\install.ps1

  注意：本文件必须保存为 UTF-8 with BOM，否则 Windows PowerShell 5.1
  会按 GBK 解码，中文全部变成乱码。
#>

$ErrorActionPreference = "Stop"
$root  = Split-Path -Parent $MyInvocation.MyCommand.Path
$stamp = Get-Date -Format "yyyyMMdd-HHmmss"

Write-Host "仓库位置: $root"

# ── Neovim：%LOCALAPPDATA%\nvim ─────────────────────────────────────────
$nvimConfig = Join-Path $env:LOCALAPPDATA "nvim"
if (Test-Path -LiteralPath $nvimConfig) {
    $backup = "$nvimConfig.bak-$stamp"
    Move-Item -LiteralPath $nvimConfig -Destination $backup
    Write-Host "已备份: $nvimConfig -> $backup"
}
# 目录联接（Junction），不需要管理员权限，改配置等于改仓库
cmd /c mklink /J "$nvimConfig" "$root\nvim" | Out-Null
if ($LASTEXITCODE -ne 0) {
    Write-Host "创建目录联接失败，改为直接复制文件。" -ForegroundColor Yellow
    New-Item -ItemType Directory -Force -Path $nvimConfig | Out-Null
    Copy-Item "$root\nvim\*" $nvimConfig -Recurse -Force
}
Write-Host "已安装 Neovim 配置: $nvimConfig"

# ── Neovide：%APPDATA%\neovide\config.toml ─────────────────────────────
$neovideDir = Join-Path $env:APPDATA "neovide"
New-Item -ItemType Directory -Force -Path $neovideDir | Out-Null
Copy-Item "$root\neovide\config.windows.toml" (Join-Path $neovideDir "config.toml") -Force
Write-Host "已安装 Neovide 配置: $neovideDir\config.toml"

Write-Host ""
Write-Host "完成。首次启动 nvim / neovide 会自动安装 lazy.nvim 及插件。" -ForegroundColor Green
Write-Host "缺 ripgrep / fd / Node.js 等工具时，按 README 的「Windows 依赖」一节安装。"
Write-Host "搜索相关：进入 nvim 后跑 :DankSearch 检查后端是否就绪。"
