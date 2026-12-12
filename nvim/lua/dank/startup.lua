-- ═══════════════════════════════════════════════════════════════════════
--  启动行为：记住上次目录 / 目录参数直接进 IDE 布局
-- ═══════════════════════════════════════════════════════════════════════

local M = {}

local state_file = vim.fn.stdpath("state") .. "/last_dir"

local function read_last_dir()
  local ok, lines = pcall(vim.fn.readfile, state_file)
  if not ok or not lines[1] or lines[1] == "" then
    return nil
  end
  local dir = vim.fn.expand(lines[1])
  if vim.fn.isdirectory(dir) == 1 then
    return dir
  end
  return nil
end

--- 启动时的目录参数（只认第一个）
function M.dir_arg()
  local argv = vim.fn.argv()
  local first = argv[1]
  if not first then
    return nil
  end
  local dir = vim.fn.fnamemodify(first, ":p")
  if vim.fn.isdirectory(dir) == 1 then
    return dir
  end
  return nil
end

function M.setup()
  -- 同步 cd：放在 init 阶段，别丢给 VimEnter（顺序不可控，终端会开在错目录）
  local dir = M.dir_arg() or read_last_dir()
  if dir then
    pcall(vim.cmd, "cd " .. vim.fn.fnameescape(dir))
  end

  vim.api.nvim_create_autocmd("VimLeavePre", {
    callback = function()
      pcall(vim.fn.writefile, { vim.fn.getcwd() }, state_file)
    end,
  })

  -- 带目录参数启动 → 直接摆好 IDE 布局（不显示启动屏）
  if M.dir_arg() then
    vim.api.nvim_create_autocmd("VimEnter", {
      once = true,
      callback = function()
        -- 必须等启动完全结束（vim.schedule 会在 VimEnter 里插队，
        -- 那时 nvim-tree 的异步建窗会被吞掉）
        vim.defer_fn(function()
          require("dank.layout").ide()
        end, 200)
      end,
    })
    return
  end

  -- 打开单个文件启动时，也把文件树开在左边
  if vim.fn.argc() > 0 then
    vim.api.nvim_create_autocmd("VimEnter", {
      once = true,
      callback = function()
        vim.defer_fn(function()
          for _, w in ipairs(vim.api.nvim_list_wins()) do
            if vim.bo[vim.api.nvim_win_get_buf(w)].filetype == "NvimTree" then
              return
            end
          end
          local prev = vim.api.nvim_get_current_win()
          pcall(vim.cmd, "NvimTreeOpen")
          if vim.api.nvim_win_is_valid(prev) then
            pcall(vim.api.nvim_set_current_win, prev)
          end
        end, 250)
      end,
    })
  end

  -- 否则升起启动屏
  vim.api.nvim_create_autocmd("VimEnter", {
    once = true,
    callback = function()
      vim.schedule(function()
        if vim.fn.argc() == 0 then
          pcall(function()
            require("dank.dashboard").open()
          end)
        end
      end)
    end,
  })
end


return M
