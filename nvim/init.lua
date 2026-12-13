-- ═══════════════════════════════════════════════════════════════════════
--  Dank Aurora · Neovim / Neovide
--  结构说明见 README.md
-- ═══════════════════════════════════════════════════════════════════════

-- leader 必须是全局变量，且要在任何映射之前设置
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Lua 模块加载缓存（启动提速）
vim.loader.enable()

require("config.options")

-- 配色要在 termguicolors 之后、插件之前加载
vim.cmd.colorscheme("dankaurora")

require("config.neovide")
require("config.autocmds")
require("config.keymaps")

-- 记住上次目录 / 目录参数进 IDE 布局 / 启动屏
require("dank.startup").setup()

-- 文件搜索后端自检（:DankSearch）与全盘索引（:DankIndexBuild / :DankIndex）
require("dank.search").setup_commands()
require("dank.index").setup_commands()

require("config.lazy")




