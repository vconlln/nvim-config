-- ═══════════════════════════════════════════════════════════════════════
--  调色板 · NvChad base46 / onedark
--
--  数值直接取自 NvChad 的 base46 主题 `onedark`（base_30 负责界面层次，
--  base_16 负责语法着色），保证代码的观感和 NvChad 一致。
--  想整套换色：只改这个文件即可。
-- ═══════════════════════════════════════════════════════════════════════

local M = {
  -- ── 画布（base_30 的暗色阶梯） ──────────────────────────────────────
  bg0 = "#1e222a", -- 主背景（base46 的 black）
  bg1 = "#22262e", -- 浮动窗口 / 侧栏（statusline_bg）
  bg2 = "#252931", -- 状态栏 / 补齐菜单（black2）
  bg3 = "#2d3139", -- 选中项（lightbg）
  bg4 = "#353b45", -- 悬停 / 强调块（one_bg2）
  border = "#31353d", -- 边框（base_30.line）
  muted = "#42464e", -- 极暗前景（base_30.grey）
  comment = "#565c64", -- 注释（base_30.grey_fg）
  fg_dim = "#6f737b", -- 次要前景（base_30.light_grey）
  fg = "#abb2bf", -- 主前景（base_16.base05）
  fg_bright = "#c8ccd4", -- 高亮前景（base_16.base07）

  -- ── 语法色（base_16） ──────────────────────────────────────────────
  red = "#e06c75", -- base08
  orange = "#d19a66", -- base09
  yellow = "#e5c07b", -- base0A
  green = "#98c379", -- base0B
  aqua = "#56b6c2", -- base0C 青
  blue = "#61afef", -- base0D
  purple = "#c678dd", -- base0E
  brown = "#be5046", -- base0F 括号/标点

  none = "NONE",
}

--- 把 #rrggbb 解析成 {r, g, b}
local function hex2rgb(hex)
  local r = tonumber(hex:sub(2, 3), 16)
  local g = tonumber(hex:sub(4, 5), 16)
  local b = tonumber(hex:sub(6, 7), 16)
  return r, g, b
end

local function rgb2hex(r, g, b)
  return string.format("#%02x%02x%02x", math.floor(r + 0.5), math.floor(g + 0.5), math.floor(b + 0.5))
end

--- 在 bg 上叠一层 alpha 强度的 fg，用来做"同一色系的浅底"
--- @param fg string 前景色 #rrggbb
--- @param bg string 背景色 #rrggbb
--- @param alpha number 0~1，fg 的占比
--- @return string #rrggbb
function M.blend(fg, bg, alpha)
  local fr, fg_, fb = hex2rgb(fg)
  local br, bg_, bb = hex2rgb(bg)
  return rgb2hex(
    fr * alpha + br * (1 - alpha),
    fg_ * alpha + bg_ * (1 - alpha),
    fb * alpha + bb * (1 - alpha)
  )
end

--- 按 t (0~1) 在两色之间线性渐变，用来给 ASCII 头部上色
function M.gradient(c1, c2, t)
  return M.blend(c2, c1, t)
end

return M
