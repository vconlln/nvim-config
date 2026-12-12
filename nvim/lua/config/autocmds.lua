-- ═══════════════════════════════════════════════════════════════════════
--  自动命令
-- ═══════════════════════════════════════════════════════════════════════

local augroup = vim.api.nvim_create_augroup("DankConfig", { clear = true })

-- 复制时闪一下高亮，确认"拿到了"
vim.api.nvim_create_autocmd("TextYankPost", {
  group = augroup,
  callback = function()
    vim.hl.on_yank({ higroup = "Visual", timeout = 160 })
  end,
})

-- 回到文件上次编辑的位置
vim.api.nvim_create_autocmd("BufReadPost", {
  group = augroup,
  callback = function(event)
    local mark = vim.api.nvim_buf_get_mark(event.buf, '"')
    local lcount = vim.api.nvim_buf_line_count(event.buf)
    if mark[1] > 0 and mark[1] <= lcount then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

-- 窗口大小变化时均分（避免手动 :resize）
vim.api.nvim_create_autocmd("VimResized", {
  group = augroup,
  callback = function()
    vim.cmd("tabdo wincmd =")
  end,
})

-- 文件被外部修改时提示并自动重载
vim.api.nvim_create_autocmd("FocusGained", {
  group = augroup,
  command = "checktime",
})

-- Markdown / 文本里默认打开拼写
vim.api.nvim_create_autocmd("FileType", {
  group = augroup,
  pattern = { "markdown", "text", "gitcommit" },
  callback = function()
    vim.opt_local.spell = true
    vim.opt_local.spelllang = { "en", "cjk" }
    vim.opt_local.wrap = true
    vim.opt_local.linebreak = true
  end,
})

-- 终端里用 q 回到 normal 模式的替代方案：Esc 直接退出插入态
vim.api.nvim_create_autocmd("TermOpen", {
  group = augroup,
  callback = function()
    vim.keymap.set("t", "<Esc>", [[<C-\><C-n>]], { buffer = true, desc = "终端回到普通模式" })
  end,
})

-- 中文用户友好：普通模式关掉 Neovide 的 IME，进插入/搜索再打开
if vim.g.neovide then
  local ime = vim.api.nvim_create_augroup("DankIme", { clear = true })
  local function set_ime(on)
    vim.g.neovide_input_ime = on
  end
  vim.api.nvim_create_autocmd({ "InsertEnter", "CmdlineEnter" }, {
    group = ime,
    pattern = { "*" },
    callback = function()
      set_ime(true)
    end,
  })
  vim.api.nvim_create_autocmd({ "InsertLeave", "CmdlineLeave" }, {
    group = ime,
    pattern = { "*" },
    callback = function()
      set_ime(false)
    end,
  })
end
