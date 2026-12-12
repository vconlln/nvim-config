-- ═══════════════════════════════════════════════════════════════════════
--  F5 运行当前文件（浮动终端里）
--  Windows / Linux / macOS 三平台通用：
--    可执行文件在 Windows 上带 .exe，路径分隔符也不同
-- ═══════════════════════════════════════════════════════════════════════

local M = {}

local is_windows = vim.fn.has("win32") == 1
local exe = is_windows and ".exe" or ""
local dot_slash = is_windows and "" or "./"

--- 把可能带空格的参数包一层引号（Windows 用双引号，其它平台用单引号）
local function q(path)
  if is_windows then
    return '"' .. path:gsub('"', '\\"') .. '"'
  end
  return "'" .. path:gsub("'", "'\\''") .. "'"
end

local commands = {
  python = function(f)
    -- Windows 的 Python 启动器一般叫 python，Linux/macOS 多数是 python3
    return (is_windows and "python " or "python3 ") .. q(f)
  end,
  c = function(f, stem)
    return "gcc "
      .. q(f)
      .. " -o "
      .. q(stem .. exe)
      .. " && "
      .. q(dot_slash .. stem .. exe)
  end,
  cpp = function(f, stem)
    return "g++ "
      .. q(f)
      .. " -std=c++17 -o "
      .. q(stem .. exe)
      .. " && "
      .. q(dot_slash .. stem .. exe)
  end,
  javascript = function(f)
    return "node " .. q(f)
  end,
  typescript = function(f)
    return "npx tsx " .. q(f)
  end,
  go = function(f)
    return "go run " .. q(f)
  end,
  rust = function()
    return "cargo run"
  end,
  sh = function(f)
    return (is_windows and "bash " or "bash ") .. q(f)
  end,
  lua = function(f)
    return "lua " .. q(f)
  end,
}

function M.run()
  local ft = vim.bo.filetype
  local file = vim.fn.expand("%")

  if file == "" then
    vim.notify("当前缓冲区还没有保存成文件", vim.log.levels.WARN, { title = "运行" })
    return
  end

  local build = commands[ft]
  if not build then
    vim.notify("还没有给 " .. ft .. " 配置运行命令", vim.log.levels.WARN, { title = "运行" })
    return
  end

  vim.cmd("write")
  -- 用绝对路径，终端 cwd 不影响结果
  local abs = vim.fn.expand("%:p")
  local stem = vim.fn.fnamemodify(abs, ":r")
  local cmd = build(abs, stem)

  local ok, Terminal = pcall(function()
    return require("toggleterm.terminal").Terminal
  end)
  if not ok then
    vim.cmd("botright 15split | terminal " .. cmd)
    return
  end

  local term = Terminal:new({ direction = "float", hidden = true })
  term:open()
  term:send("clear\n")
  term:send(cmd .. "\n")
  vim.schedule(function()
    vim.cmd("startinsert!")
  end)
end

return M
