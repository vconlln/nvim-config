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
-- 用 pcall 包一层：只拷贝了部分文件时，缺一个模块不至于让后面的命令全都没有
for _, mod in ipairs({ "dank.search", "dank.index" }) do
  local ok, m = pcall(require, mod)
  if ok and type(m) == "table" and m.setup_commands then
    pcall(m.setup_commands)
  else
    vim.schedule(function()
      vim.notify(
        ("模块 %s 加载失败：%s\n（多半是配置没同步完整，重新拉取仓库或补齐 nvim/lua/dank/ 下的文件）"):format(
          mod,
          tostring(m)
        ),
        vim.log.levels.WARN,
        { title = "配置" }
      )
    end)
  end
end

require("config.lazy")




