#!/usr/bin/env bash
# 把本仓库的配置装到 ~/.config（已有的会先备份）
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TS="$(date +%Y%m%d-%H%M%S)"

backup() {
  local target="$1"
  if [ -e "$target" ] || [ -L "$target" ]; then
    mv "$target" "$target.bak-$TS"
    echo "已备份: $target -> $target.bak-$TS"
  fi
}

mkdir -p "$HOME/.config"
backup "$HOME/.config/nvim"
ln -s "$ROOT/nvim" "$HOME/.config/nvim"
echo "已链接: $HOME/.config/nvim -> $ROOT/nvim"

mkdir -p "$HOME/.config/neovide"
backup "$HOME/.config/neovide/config.toml"
cp "$ROOT/neovide/config.toml" "$HOME/.config/neovide/config.toml"
echo "已安装: $HOME/.config/neovide/config.toml"

if [ -f "$HOME/.config/niri/rules.kdl" ]; then
  echo
  echo "niri 用户可选：把下面的窗口规则追加到 ~/.config/niri/rules.kdl"
  echo "  cat \"$ROOT/niri/neovide-rule.kdl\" >> ~/.config/niri/rules.kdl"
fi

echo
echo "完成。首次启动 neovide/nvim 会自动安装插件。"
