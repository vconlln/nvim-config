-- ═══════════════════════════════════════════════════════════════════════
--  启动屏（手写，不依赖 alpha）
--
--  为什么不用 alpha-nvim：它居中时按字节长度算，中文和方块字符行会被
--  错切；并且会把光标强行跳到第一个按钮上。这里显示宽度和字节列自己算。
-- ═══════════════════════════════════════════════════════════════════════

local M = {}

local p = require("dank.palette")
local ns = vim.api.nvim_create_namespace("dank-dashboard")

-- 启动屏的缩放倍数。
-- 1.0 = 和「打开文件后」完全一致（字号、树宽、排版一模一样），推荐。
-- 想让启动屏更震撼可以调到 1.15~1.2，树的列宽会自动按比例折算，
-- 保证占屏比例不变。
local DASHBOARD_SCALE = 1.0
local TREE_COLS = 32 -- 与 nvim-tree 的 view.width、layout 的 TREE_WIDTH 保持一致

local function tree_window()
  for _, win in ipairs(vim.api.nvim_list_wins()) do
    if vim.bo[vim.api.nvim_win_get_buf(win)].filetype == "NvimTree" then
      return win
    end
  end
  return nil
end

--- 改树宽（nvim-tree 的窗口带 winfixwidth，要临时解掉）
local function set_tree_width(cols)
  local win = tree_window()
  if not win then
    return
  end
  local fixw, fixh = vim.wo[win].winfixwidth, vim.wo[win].winfixheight
  vim.wo[win].winfixwidth = false
  vim.wo[win].winfixheight = false
  pcall(vim.api.nvim_win_set_width, win, cols)
  vim.wo[win].winfixwidth = fixw
  vim.wo[win].winfixheight = fixh
end

-- 字形来自 figlet 字体 ANSI Shadow（实心块 + 1px 描边投影）。
-- 换文案：figlet -f "ANSI Shadow" 生成后替换下面几行即可。
local header = {
  "██╗   ██╗ ██████╗ ██████╗ ███╗   ██╗ ██╗██╗     ███╗   ██╗",
  "██║   ██║██╔════╝██╔═████╗████╗  ██║███║██║     ████╗  ██║",
  "██║   ██║██║     ██║██╔██║██╔██╗ ██║╚██║██║     ██╔██╗ ██║",
  "╚██╗ ██╔╝██║     ████╔╝██║██║╚██╗██║ ██║██║     ██║╚██╗██║",
  " ╚████╔╝ ╚██████╗╚██████╔╝██║ ╚████║ ██║███████╗██║ ╚████║",
  "  ╚═══╝   ╚═════╝ ╚═════╝ ╚═╝  ╚═══╝ ╚═╝╚══════╝╚═╝  ╚═══╝",
}

local buttons = {
  { key = "f", icon = "󰈞", label = "查找文件", run = function()
    require("telescope.builtin").find_files()
  end },
  { key = "r", icon = "󰋚", label = "最近打开", run = function()
    require("telescope.builtin").oldfiles()
  end },
  { key = "g", icon = "󰱼", label = "全文搜索", run = function()
    require("telescope.builtin").live_grep()
  end },
  { key = "n", icon = "󰝒", label = "新建文件", run = function()
    vim.cmd("enew")
  end },
  { key = "e", icon = "󰙅", label = "文件树", run = function()
    vim.cmd("NvimTreeOpen")
  end },
  { key = "c", icon = "󰒓", label = "编辑配置", run = function()
    require("telescope.builtin").find_files({ cwd = vim.fn.expand("~/.config/nvim") })
  end },
  { key = "q", icon = "󰗼", label = "退出", run = function()
    vim.cmd("qa")
  end },
}

local function setup_highlights()
  for i = 1, #header do
    vim.api.nvim_set_hl(0, "DankHeader" .. i, {
      -- 蓝→紫：和 One Dark 的函数/关键字主色呼应
      fg = p.gradient(p.blue, p.purple, (i - 1) / (#header - 1)),
      bold = true,
    })
  end
  vim.api.nvim_set_hl(0, "DankKey", { fg = p.aqua, bold = true })
  vim.api.nvim_set_hl(0, "DankIcon", { fg = p.blue })
  vim.api.nvim_set_hl(0, "DankLabel", { fg = p.fg })
  vim.api.nvim_set_hl(0, "DankFooter", { fg = p.comment })
end

--- 一行由若干 (文本, 高亮组) 段组成
local function row(segments)
  local parts, spans = {}, {}
  local byte, disp = 0, 0
  for _, seg in ipairs(segments) do
    local text, group = seg[1], seg[2]
    if group then
      spans[#spans + 1] = { byte, byte + #text, group }
    end
    parts[#parts + 1] = text
    byte = byte + #text
    disp = disp + vim.fn.strdisplaywidth(text)
  end
  return { text = table.concat(parts), spans = spans, disp = disp }
end

--- 一组行按自身最大显示宽度居中，追加进 lines / hl
local function push_group(lines, hl, rows, win_width)
  local widest = 0
  for _, r in ipairs(rows) do
    widest = math.max(widest, r.disp)
  end
  local left = math.max(0, math.floor((win_width - widest) / 2))
  for _, r in ipairs(rows) do
    local index = #lines
    lines[index + 1] = string.rep(" ", left) .. r.text
    for _, span in ipairs(r.spans) do
      hl[#hl + 1] = { index, left + span[1], left + span[2], span[3] }
    end
  end
end


function M.render()
  local buf = vim.api.nvim_get_current_buf()
  local win = vim.api.nvim_get_current_win()
  local width = vim.api.nvim_win_get_width(win)
  local height = vim.api.nvim_win_get_height(win)

  local lines, hl = {}, {}

  -- 头部：窗口太窄时降级成单行文字，避免被裁
  local header_rows = {}
  local art_width = vim.fn.strdisplaywidth(header[1])
  if width < art_width + 6 then
    header_rows[1] = row({ { "Vc0n1Ln", "DankHeader1" } })
  else
    for i, line in ipairs(header) do
      header_rows[i] = row({ { line, "DankHeader" .. i } })
    end
  end
  push_group(lines, hl, header_rows, width)
  lines[#lines + 1] = ""

  lines[#lines + 1] = ""
  lines[#lines + 1] = ""

  -- 菜单：键 / 图标 / 文字
  local button_rows = {}
  for i, b in ipairs(buttons) do
    button_rows[i] = row({
      { b.key, "DankKey" },
      { "   ", nil },
      { b.icon, "DankIcon" },
      { "   ", nil },
      { b.label, "DankLabel" },
    })
  end
  push_group(lines, hl, button_rows, width)
  lines[#lines + 1] = ""
  lines[#lines + 1] = ""

  -- 页脚
  local v = vim.version()
  local plugin_count = vim.tbl_count(require("lazy.core.config").plugins)
  local footer = string.format(
    "neovim %d.%d.%d   ·   %d 个插件   ·   空格 唤出快捷键菜单",
    v.major,
    v.minor,
    v.patch,
    plugin_count
  )
  push_group(lines, hl, { row({ { footer, "DankFooter" } }) }, width)

  -- 垂直居中
  local top = math.max(0, math.floor((height - #lines) / 2))
  local padded = {}
  for _ = 1, top do
    padded[#padded + 1] = ""
  end
  for _, line in ipairs(lines) do
    padded[#padded + 1] = line
  end

  vim.bo[buf].modifiable = true
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, padded)
  vim.bo[buf].modifiable = false
  vim.bo[buf].filetype = "dashboard"

  vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)
  for _, item in ipairs(hl) do
    vim.api.nvim_buf_add_highlight(buf, ns, item[4], item[1] + top, item[2], item[3])
  end
end

local function is_dashboard(buf)
  return vim.bo[buf].filetype == "dashboard" and vim.b[buf].dank_dashboard == true
end

function M.open()
  -- 只在空缓冲区上升起
  local buf = vim.api.nvim_get_current_buf()
  if vim.api.nvim_buf_get_name(buf) ~= "" or vim.bo[buf].modified then
    return
  end

  vim.bo[buf].buftype = "nofile"
  vim.bo[buf].bufhidden = "wipe"
  vim.bo[buf].swapfile = false
  vim.bo[buf].undolevels = -1
  vim.b[buf].dank_dashboard = true
  vim.b[buf].minicursorline_disable = true

  local win = vim.api.nvim_get_current_win()
  vim.wo[win].number = false
  vim.wo[win].relativenumber = false
  vim.wo[win].cursorline = false
  vim.wo[win].signcolumn = "no"
  vim.wo[win].foldcolumn = "0"
  vim.wo[win].spell = false
  vim.wo[win].list = false

  -- 隐藏状态栏，让启动屏是完整一屏
  vim.b[buf].dank_laststatus = vim.o.laststatus
  vim.o.laststatus = 0

  -- 启动屏整体放大：字模只有 1×，靠 Neovide 的缩放在大屏上撑起比例
  local prev_scale = vim.g.neovide_scale_factor
  if vim.g.neovide then
    vim.g.neovide_scale_factor = DASHBOARD_SCALE
  end

  setup_highlights()
  M.render()

  local function map(lhs, fn)
    vim.keymap.set("n", lhs, fn, { buffer = buf, silent = true, nowait = true })
  end

  for _, b in ipairs(buttons) do
    map(b.key, b.run)
  end
  map("<CR>", buttons[1].run)
  map("L", function()
    vim.cmd("Lazy")
  end)
  map("?", function()
    vim.cmd("Telescope keymaps")
  end)

  vim.api.nvim_create_autocmd("BufWipeout", {
    buffer = buf,
    once = true,
    callback = function()
      vim.o.laststatus = vim.b[buf].dank_laststatus or 3
      if vim.g.neovide then
        vim.g.neovide_scale_factor = prev_scale or 1.0
      end
      -- 缩放还原了，树宽也还原
      set_tree_width(TREE_COLS)
    end,
  })

  vim.api.nvim_create_autocmd("WinResized", {
    callback = function()
      local cur = vim.api.nvim_get_current_buf()
      if is_dashboard(cur) then
        pcall(M.render)
      end
    end,
  })

  -- 启动默认打开左侧文件树；开完把焦点还给启动屏，并按剩余宽度重新居中
  vim.defer_fn(function()
    if not vim.api.nvim_buf_is_valid(buf) then
      return
    end
    pcall(vim.cmd, "NvimTreeOpen")
    vim.defer_fn(function()
      if not vim.api.nvim_buf_is_valid(buf) then
        return
      end
      -- 按缩放比例折算，让树的物理宽度和另外两种启动方式一致
      if vim.g.neovide then
        set_tree_width(math.floor(TREE_COLS / DASHBOARD_SCALE + 0.5))
      end
      if vim.api.nvim_win_is_valid(win) then
        pcall(vim.api.nvim_set_current_win, win)
        pcall(M.render)
      end
    end, 160)
  end, 80)
end

return M
