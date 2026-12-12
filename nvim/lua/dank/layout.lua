-- ═══════════════════════════════════════════════════════════════════════
--  IDE 布局（手动 <leader>ide，或带目录参数启动时自动）
--
--  ┌──────────────┬──────────────────────┬──────────────┐
--  │              │                      │              │
--  │   文件树     │        代码          │    终端      │
--  │              │                      │              │
--  └──────────────┴──────────────────────┴──────────────┘
-- ═══════════════════════════════════════════════════════════════════════

local M = {}

local TREE_WIDTH = 42
local RIGHT_TERM_WIDTH = 70

local function have_unsaved()
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if vim.api.nvim_buf_is_loaded(buf) and vim.bo[buf].modified then
      return true
    end
  end
  return false
end

--- nvim-tree 的窗口（按 filetype 找，比记 win id 稳）
local function find_tree_win()
  for _, win in ipairs(vim.api.nvim_list_wins()) do
    local buf = vim.api.nvim_win_get_buf(win)
    if vim.bo[buf].filetype == "NvimTree" then
      return win
    end
  end
  return nil
end

function M.ide()
  if have_unsaved() then
    pcall(vim.notify, "有未保存的缓冲区，先保存再重建布局", vim.log.levels.WARN, { title = "布局" })
    return
  end

  vim.cmd("silent! only")
  vim.cmd("enew")
  local code = vim.api.nvim_get_current_win()

  -- 右列：终端
  vim.cmd("botright vsplit")
  vim.cmd("terminal")
  local right_term = vim.api.nvim_get_current_win()
  pcall(vim.api.nvim_win_set_width, right_term, RIGHT_TERM_WIDTH)
  vim.api.nvim_set_current_win(code)

  -- 左列：文件树（nvim-tree 异步建窗，延迟调用才能等到窗口）
  vim.defer_fn(function()
    pcall(vim.cmd, "NvimTreeOpen")
    vim.defer_fn(function()
      local tree_win = find_tree_win()

      -- nvim-tree 的窗口带 winfixwidth，不临时解掉就调不动宽度
      local function arrange()
        if vim.api.nvim_win_is_valid(right_term) then
          pcall(vim.api.nvim_win_set_width, right_term, RIGHT_TERM_WIDTH)
        end
        tree_win = find_tree_win()
        if tree_win then
          local fixw, fixh = vim.wo[tree_win].winfixwidth, vim.wo[tree_win].winfixheight
          vim.wo[tree_win].winfixwidth = false
          vim.wo[tree_win].winfixheight = false
          pcall(vim.api.nvim_win_set_width, tree_win, TREE_WIDTH)
          vim.wo[tree_win].winfixwidth = fixw
          vim.wo[tree_win].winfixheight = fixh
        end
      end

      arrange()
      for _, delay in ipairs({ 150, 500, 900 }) do
        vim.defer_fn(arrange, delay)
      end

      if vim.api.nvim_win_is_valid(code) then
        vim.api.nvim_set_current_win(code)
      end
      pcall(vim.notify, "IDE 布局就绪 · 空格 + h/j/k/l 切窗口", vim.log.levels.INFO, { title = "布局" })
    end, 180)
  end, 60)
end

return M
