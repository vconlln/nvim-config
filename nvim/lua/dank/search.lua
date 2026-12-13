-- ═══════════════════════════════════════════════════════════════════════
--  文件搜索后端
--
--  telescope 的 find_files 默认逻辑是：有 fd 用 fd，否则退回 find。
--  find 在真实项目里非常慢（实测家目录 171 万文件要 11.7 秒），而
--  rg --files / fd 会走 .gitignore，快两个数量级（0.05 秒 / 10 万文件）。
--
--  这里统一成一个后端选择：fd → rg --files → 交给 telescope 自己兜底，
--  并排除 node_modules、AppData 这类体积大户（Windows 上尤其致命）。
-- ═══════════════════════════════════════════════════════════════════════

local M = {}

-- 搜索时忽略的目录：依赖、构建产物、缓存、Windows 的 AppData
local EXCLUDES = {
  ".git",
  "node_modules",
  "dist",
  "build",
  "target",
  "__pycache__",
  ".venv",
  "venv",
  "AppData",
  ".local",
  ".cache",
  ".cargo",
  ".rustup",
  ".npm",
  ".pnpm-store",
  ".gradle",
  ".m2",
  ".vscode",
}

--- 当前可用的最快后端
--- @return "fd"|"rg"|nil
function M.backend()
  if vim.fn.executable("fd") == 1 then
    return "fd"
  end
  if vim.fn.executable("rg") == 1 then
    return "rg"
  end
  return nil
end

--- 给 telescope 的 find_command
--- @return string[]|nil
function M.finder()
  local backend = M.backend()

  if backend == "fd" then
    local cmd = { "fd", "--type", "f", "--hidden", "--strip-cwd-prefix" }
    for _, dir in ipairs(EXCLUDES) do
      vim.list_extend(cmd, { "--exclude", dir })
    end
    return cmd
  end

  if backend == "rg" then
    local cmd = { "rg", "--files", "--hidden", "--color=never", "--no-messages" }
    for _, dir in ipairs(EXCLUDES) do
      vim.list_extend(cmd, { "-g", "!" .. dir .. "/" })
    end
    return cmd
  end

  return nil
end

--- 跑一次文件枚举，返回文件数与耗时（毫秒），用于 :DankSearch 自检
--- @return { backend: string, count: number, ms: number, cmd: string[]|nil }
function M.stats()
  local cmd = M.finder()
  local backend = M.backend() or "find"
  if not cmd then
    return { backend = backend, count = -1, ms = -1, cmd = nil }
  end

  local uv = vim.uv or vim.loop
  local t0 = uv.hrtime()
  local out = vim.fn.systemlist(cmd)
  local ms = (uv.hrtime() - t0) / 1e6
  return { backend = backend, count = #out, ms = ms, cmd = cmd }
end

function M.setup_commands()
  vim.api.nvim_create_user_command("DankSearch", function()
    local s = M.stats()
    if not s.cmd then
      vim.notify(
        "没有找到 fd 或 rg，文件搜索会退回 find（很慢）。\n"
          .. "装一个即可：Windows `winget install sharkdp.fd` / `winget install BurntSushi.ripgrep.MSVC`，"
          .. "Linux `pacman -S fd ripgrep`，macOS `brew install fd ripgrep`",
        vim.log.levels.WARN,
        { title = "搜索" }
      )
      return
    end
    vim.notify(
      string.format("后端: %s\n文件数: %d\n耗时: %.1f ms\n命令: %s", s.backend, s.count, s.ms, table.concat(s.cmd, " ")),
      vim.log.levels.INFO,
      { title = "搜索" }
    )
  end, { desc = "检查文件搜索后端与耗时" })
end

return M
