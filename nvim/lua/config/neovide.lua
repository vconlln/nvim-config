-- ═══════════════════════════════════════════════════════════════════════
--  Neovide 专属设置（g:neovide 只存在于 Neovide 里）
-- ═══════════════════════════════════════════════════════════════════════

if not vim.g.neovide then
  return
end

local function g(name, value)
  vim.g[name] = value
end

-- 启动时先关 IME：普通模式不该有输入法状态条飘在屏幕上
g("neovide_input_ime", false)

-- ── 窗口 ────────────────────────────────────────────────────────────────
g("neovide_theme", "dark")
g("neovide_opacity", 0.94)
g("neovide_normal_opacity", 1.0) -- 正文保持不透明，只有边缘露出壁纸
g("neovide_remember_window_size", true)
g("neovide_confirm_quit", true)
g("neovide_fullscreen", false)
g("neovide_hide_mouse_when_typing", true)
g("neovide_padding_top", 6)
g("neovide_padding_bottom", 6)
g("neovide_padding_left", 8)
g("neovide_padding_right", 8)
g("neovide_fill_bottom_background", false)

-- ── 渲染 / 性能（显示器 60Hz） ───────────────────────────────────────────
g("neovide_refresh_rate", 60)
g("neovide_refresh_rate_idle", 10)
g("neovide_no_idle", false)
g("neovide_underline_stroke_scale", 0.7)
g("neovide_pixel_geometry", "RGBH")

-- ── 滚动 / 布局动画 ─────────────────────────────────────────────────────
g("neovide_scroll_animation_length", 0.25)
g("neovide_scroll_animation_far_lines", 8)
-- 分屏/开侧栏时的位移过渡：太长会让人觉得"开个树卡一下"
g("neovide_position_animation_length", 0.06)

-- ── 光标 ────────────────────────────────────────────────────────────────
g("neovide_cursor_animation_length", 0.14)
g("neovide_cursor_short_animation_length", 0.04)
g("neovide_cursor_trail_size", 0.85)
g("neovide_cursor_antialiasing", true)
g("neovide_cursor_animate_in_insert_mode", true)
g("neovide_cursor_animate_command_line", true)
g("neovide_cursor_smooth_blink", true)
g("neovide_cursor_unfocused_outline_width", 0.08)
g("neovide_cursor_cell_color_fallback", true)
g("neovide_cursor_hack", true)

-- 光标粒子：railgun，但比默认收敛，不糊视线
g("neovide_cursor_vfx_mode", "railgun")
g("neovide_cursor_vfx_opacity", 130.0)
g("neovide_cursor_vfx_particle_lifetime", 0.5)
g("neovide_cursor_vfx_particle_highlight_lifetime", 0.4)
g("neovide_cursor_vfx_particle_density", 0.6)
g("neovide_cursor_vfx_particle_speed", 12.0)
g("neovide_cursor_vfx_particle_phase", 1.5)
g("neovide_cursor_vfx_particle_curl", 1.0)

-- ── 浮动窗口：真·毛玻璃 ─────────────────────────────────────────────────
g("neovide_floating_blur_amount_x", 10.0)
g("neovide_floating_blur_amount_y", 10.0)
g("neovide_floating_shadow", true)
g("neovide_floating_z_height", 8)
g("neovide_light_angle_degrees", 45)
g("neovide_light_radius", 6)
g("neovide_floating_corner_radius", 0.25)
g("neovide_unlink_border_highlights", false)

-- ── LSP 进度条（顶部细线） ──────────────────────────────────────────────
g("neovide_progress_bar_enabled", true)
g("neovide_progress_bar_height", 3.0)
g("neovide_progress_bar_animation_speed", 200.0)
g("neovide_progress_bar_hide_delay", 0.25)

-- ── 缩放快捷键 ──────────────────────────────────────────────────────────
local function scale(delta)
  local current = vim.g.neovide_scale_factor or 1.0
  local target = current + delta
  target = math.max(0.5, math.min(2.5, target))
  vim.g.neovide_scale_factor = target
end

vim.keymap.set("n", "<C-=>", function()
  scale(0.05)
end, { desc = "放大界面" })
vim.keymap.set("n", "<C-->", function()
  scale(-0.05)
end, { desc = "缩小界面" })
vim.keymap.set("n", "<C-0>", function()
  vim.g.neovide_scale_factor = 1.0
end, { desc = "重置缩放" })
