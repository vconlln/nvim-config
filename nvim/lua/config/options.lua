-- ═══════════════════════════════════════════════════════════════════════
--  编辑器选项
-- ═══════════════════════════════════════════════════════════════════════

local opt = vim.opt

-- ── 平台判定 ────────────────────────────────────────────────────────────
local is_windows = vim.fn.has("win32") == 1
local path_sep = is_windows and ";" or ":"

-- ── 启动提速（参考 NvChad） ─────────────────────────────────────────────
-- 关掉用不到的 provider，省掉启动时的探测
vim.g.loaded_node_provider = 0
vim.g.loaded_python3_provider = 0
vim.g.loaded_perl_provider = 0
vim.g.loaded_ruby_provider = 0

-- mason 装的语言服务器不在 PATH 里，这里补上（否则 pyright 永远起不来）
-- Windows 的 PATH 分隔符是 ";"
vim.env.PATH = vim.fn.stdpath("data") .. "/mason/bin" .. path_sep .. vim.env.PATH

-- ── 命令行 / 补全 ───────────────────────────────────────────────────────
-- 输入 : 或用 Tab 补全时，用浮出菜单显示候选（配合 cmp 的命令行补全）
opt.wildmenu = true
opt.wildmode = "longest:full,full"
opt.wildoptions = "pum,fuzzy"
opt.wildignorecase = true
opt.pumheight = 12

-- ── 外观 ────────────────────────────────────────────────────────────────
opt.termguicolors = true
opt.background = "dark"
opt.number = true
opt.relativenumber = true
opt.numberwidth = 4
opt.signcolumn = "yes"
-- 当前行只高亮行号列，不铺整行底色（NvChad 的做法）。
-- 整行高亮在这个组合下会让行号列错位，空格 uc 可以切换回整行。
opt.cursorline = true
opt.cursorlineopt = "number"
opt.wrap = false
opt.linebreak = true
opt.scrolloff = 10
opt.sidescrolloff = 8
opt.splitkeep = "screen"
opt.splitright = true
opt.splitbelow = true
opt.showmode = false          -- 模式交给 lualine 显示
opt.laststatus = 3            -- 全局状态栏
opt.cmdheight = 0             -- noice 接管命令行
opt.ruler = false
opt.showcmd = false
opt.pumheight = 12
opt.pumwidth = 20
opt.pumblend = 0              -- 透明交给 neovide 的模糊
opt.winblend = 0
opt.helpheight = 20
opt.previewheight = 20

-- 所有浮动窗口统一圆角（Neovim 0.11+）
pcall(function()
  vim.o.winborder = "rounded"
end)

-- 隐藏 ~ 和折行符号，界面更干净
opt.fillchars = {
  eob = " ",
  fold = " ",
  foldopen = "▾",
  foldclose = "▸",
  foldsep = " ",
  diff = "╱",
  vert = "│",
  horiz = "─",
  msgsep = "─",
}
opt.listchars = {
  tab = "» ",
  trail = "·",
  nbsp = "␣",
  extends = "…",
  precedes = "…",
}
opt.list = false

-- ── 字体（仅 GUI 生效；等宽主字体 + 中文/emoji 回退） ───────────────────
if vim.g.neovide then
  -- 字体顺序有讲究：
  --   1. JetBrainsMono 负责代码
  --   2. Noto Sans CJK 负责中文
  --   3. Noto Color Emoji 负责 emoji
  --   4. CaskaydiaCove 必须放最后 —— 这个版本的 JetBrainsMono Nerd Font
  --      完全没有方框/方块字形（U+2500-259F），而 Neovide 对"模糊宽度"字符
  --      取字体列表靠后的那个。CaskaydiaCove 放最后，ASCII 艺术、边框、
  --      缩进线才会严丝合缝，放前面不生效。
  --
  -- Windows 上没有 Noto 的话用系统自带的微软雅黑 / Segoe UI Emoji 兜底。
  local stack = {
    "JetBrainsMono Nerd Font",
    is_windows and "Microsoft YaHei" or "Noto Sans CJK SC",
    is_windows and "Segoe UI Emoji" or "Noto Color Emoji",
    "CaskaydiaCove Nerd Font",
  }
  vim.o.guifont = table.concat(stack, ",") .. ":h14"
  -- linespace 保持 0：1.5 倍缩放下设 1 会让行高变成小数，
  -- 最后一行（状态栏）容易被挤出可视区。
  vim.opt.linespace = 0
  -- 注意：闪烁参数必须用 "-" 连接；写成 ":" 会被当成高亮组名，
  -- 启动时刷出 36 条 E5248 并卡在「按 ENTER 继续」。
  vim.opt.guicursor = {
    "n-v-c:block-blinkwait600-blinkon500-blinkoff400",
    "i-ci-ve:ver25-blinkwait600-blinkon500-blinkoff400",
    "r-cr:hor20",
    "o:hor50",
  }
end

-- ── 缩进（保持原来的 2 空格风格） ──────────────────────────────────────
opt.tabstop = 2
opt.shiftwidth = 2
opt.softtabstop = 2
opt.expandtab = true
opt.smartindent = true
opt.shiftround = true

-- ── 折叠：默认全展开 ────────────────────────────────────────────────────
opt.foldenable = false
opt.foldlevel = 99
opt.foldlevelstart = 99
opt.foldmethod = "expr"
opt.foldexpr = "v:lua.vim.treesitter.foldexpr()"
opt.foldtext = ""

-- ── 搜索 ────────────────────────────────────────────────────────────────
opt.ignorecase = true
opt.smartcase = true
opt.hlsearch = true
opt.incsearch = true
opt.inccommand = "split"

-- ── 编辑行为 ────────────────────────────────────────────────────────────
opt.mouse = "a"
opt.mousemoveevent = true
opt.clipboard = "unnamedplus"
opt.backspace = "indent,eol,start"
opt.undofile = true
opt.undolevels = 10000
opt.swapfile = false
opt.backup = false
opt.writebackup = false
opt.confirm = true
opt.autoread = true
opt.timeoutlen = 300
opt.updatetime = 200
opt.ttimeoutlen = 10
opt.completeopt = { "menuone", "noselect", "popup" }
opt.complete = ".,w,b,kspell"
opt.shortmess:append("cCISWsIt") -- sI: 不显示启动介绍；t: 长消息截断，不弹 hit-enter
opt.whichwrap:append("<>[]hl") -- h/l 到行首行尾自动换行
opt.formatoptions:remove("o")   -- 插入模式回车不要自动续注释
opt.virtualedit = "block"

-- ── 会话 / 撤销目录 ─────────────────────────────────────────────────────
local state = vim.fn.stdpath("state")
local cache = vim.fn.stdpath("cache")
vim.fn.mkdir(state .. "/undo", "p")
opt.undodir = state .. "/undo"

-- ── 诊断外观（更细的气泡、统一圆角） ────────────────────────────────────
vim.diagnostic.config({
  virtual_text = {
    spacing = 4,
    prefix = "●",
    source = "if_many",
  },
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = "󰅚 ",
      [vim.diagnostic.severity.WARN] = "󰀪 ",
      [vim.diagnostic.severity.INFO] = "󰋽 ",
      [vim.diagnostic.severity.HINT] = "󰌶 ",
    },
  },
  underline = true,
  update_in_insert = false,
  severity_sort = true,
  float = {
    border = "rounded",
    source = "if_many",
    header = "",
    prefix = "",
    focusable = false,
    style = "minimal",
  },
  jump = { float = true },
})

-- 撤销目录预留（undodir 已在上面设置）
_ = state
