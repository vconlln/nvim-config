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
  -- Windows / 大容量盘常见的大户
  "Windows",
  "Program Files",
  "Program Files (x86)",
  "ProgramData",
  "$RECYCLE.BIN",
  "System Volume Information",
  "OneDrive",
  "anaconda3",
  "miniconda3",
  ".conda",
  ".android",
  ".nuget",
  "Recovery",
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

--- 项目根目录：优先 git 根 / 常见工程标记，找不到就用 cwd
--- 目的：在 3TB 的 Windows 上，搜索范围别扩散到整个磁盘或家目录
--- @return string
function M.root()
  local markers = { ".git", "package.json", "Cargo.toml", "go.mod", "pyproject.toml", "Makefile", "CMakeLists.txt" }
  local from_buf = nil
  local bufname = vim.api.nvim_buf_get_name(0)
  if bufname ~= "" and vim.fn.filereadable(bufname) == 1 then
    from_buf = vim.fs.root(vim.fn.fnamemodify(bufname, ":h"), markers)
  end
  return from_buf or vim.fs.root(vim.fn.getcwd(), markers) or vim.fn.getcwd()
end

--- 打开 find_files，默认范围限定在项目根
--- @param opts? table
function M.find_files(opts)
  local root = M.root()
  local merged = vim.tbl_extend("force", { cwd = root }, opts or {})
  require("telescope.builtin").find_files(merged)
end

--- 搜“全部文件”（含 ignore / 隐藏）：仍然限制在项目根内
function M.find_all()
  M.find_files({ no_ignore = true, hidden = true })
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
    local root = M.root()

    -- 在项目根下跑一次枚举（跑完恢复原 cwd，别偷偷改用户目录）
    local old_cwd = vim.fn.getcwd()
    pcall(vim.cmd, "cd " .. vim.fn.fnameescape(root))
    local s = M.stats()
    pcall(vim.cmd, "cd " .. vim.fn.fnameescape(old_cwd))

    if not s.cmd then
      vim.notify(
        "没有找到 fd 或 rg，文件搜索会退回 find（很慢）。\n"
          .. "装一个即可：\n"
          .. "  Windows: winget install sharkdp.fd && winget install BurntSushi.ripgrep.MSVC\n"
          .. "  Arch:    sudo pacman -S fd ripgrep\n"
          .. "  macOS:   brew install fd ripgrep",
        vim.log.levels.WARN,
        { title = "搜索" }
      )
      return
    end

    vim.notify(
      string.format(
        "搜索范围（项目根）: %s\n后端: %s\n文件数: %d\n耗时: %.1f ms\n\n命令:\n%s",
        root,
        s.backend,
        s.count,
        s.ms,
        table.concat(s.cmd, " ")
      ),
      vim.log.levels.INFO,
      { title = "搜索" }
    )
  end, { desc = "检查文件搜索后端、范围与耗时" })
end

return M
