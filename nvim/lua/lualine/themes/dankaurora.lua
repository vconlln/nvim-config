-- Dank Aurora · lualine 主题
local p = require("dank.palette")

local mode = function(color, b_bg, c_bg)
  return {
    a = { fg = p.bg0, bg = color, gui = "bold" },
    b = { fg = p.fg, bg = b_bg },
    c = { fg = p.fg_dim, bg = c_bg },
  }
end

return {
  normal = mode(p.green, p.bg3, p.bg2),
  insert = mode(p.aqua, p.bg3, p.bg2),
  visual = mode(p.purple, p.bg3, p.bg2),
  replace = mode(p.red, p.bg3, p.bg2),
  command = mode(p.yellow, p.bg3, p.bg2),
  terminal = mode(p.orange, p.bg3, p.bg2),
  inactive = {
    a = { fg = p.comment, bg = p.bg2, gui = "bold" },
    b = { fg = p.comment, bg = p.bg2 },
    c = { fg = p.muted, bg = p.bg1 },
  },
}
