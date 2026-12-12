-- ═══════════════════════════════════════════════════════════════════════
--  F5 运行当前文件（浮动终端里）
-- ═══════════════════════════════════════════════════════════════════════

local M = {}

local commands = {
  python = function(f)
    return "python3 " .. f
  end,
  c = function(f, stem)
    return "gcc " .. f .. " -o " .. stem .. " && ./" .. stem
  end,
  cpp = function(f, stem)
    return "g++ " .. f .. " -std=c++17 -o " .. stem .. " && ./" .. stem
  end,
  javascript = function(f)
    return "node " .. f
  end,
  typescript = function(f)
    return "npx tsx " .. f
  end,
  go = function(f)
    return "go run " .. f
  end,
  rust = function()
    return "cargo run"
  end,
  sh = function(f)
    return "bash " .. f
  end,
  lua = function(f)
    return "lua " .. f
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
  local stem = vim.fn.expand("%:r")
  local cmd = build(vim.fn.fnameescape(file), vim.fn.fnameescape(stem))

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
