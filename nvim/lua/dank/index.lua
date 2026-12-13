-- ═══════════════════════════════════════════════════════════════════════
--  全盘文件索引（"穷人版 Everything"）
--
--  为什么需要它：Neovim 插件无法直接读 NTFS 的 MFT 索引（要管理员权限打开
--  卷设备、还要解析 NTFS 结构），Everything 是一个以 SYSTEM 运行的常驻服务。
--  这里退一步：把文件清单**扫一次落盘**，之后从缓存里毫秒级查找。
--
--  三种建索引的方式（自动挑可用的）：
--    es.exe（Everything）→ 秒级，推荐
--    fd / rg --files     → 目录遍历，慢但不需要任何服务
--
--  缓存位置：stdpath("cache")/dank-index.txt
-- ═══════════════════════════════════════════════════════════════════════

local M = {}

local cache_file = vim.fn.stdpath("cache") .. "/dank-index.txt"

local function notify(msg, level)
  pcall(vim.notify, msg, level or vim.log.levels.INFO, { title = "索引" })
end

--- 建索引：扫 root 下的所有文件，写入缓存
--- @param root? string 默认 vim.g.dank_index_root 或 cwd
function M.build(root)
  root = root or vim.g.dank_index_root or vim.fn.getcwd()
  root = vim.fn.fnamemodify(root, ":p")
  if vim.fn.isdirectory(root) == 0 then
    notify("目录不存在: " .. root, vim.log.levels.ERROR)
    return
  end

  local search = require("dank.search")
  local cmd
  local backend

  local es = search.everything_exe()
  if es then
    -- Everything：不遍历目录，直接查它的索引
    cmd = { vim.g.dank_es_exe or es, "-path", root, "-n", "2000000" }
    backend = "Everything"
  elseif vim.fn.executable("fd") == 1 then
    cmd = { "fd", "--type", "f", "--hidden", "--absolute-path", ".", root }
    backend = "fd"
  elseif vim.fn.executable("rg") == 1 then
    cmd = { "rg", "--files", "--hidden", "--no-messages", root }
    backend = "rg"
  else
    notify("需要 Everything(es.exe)、fd 或 rg 之一才能建索引", vim.log.levels.WARN)
    return
  end

  local uv = vim.uv or vim.loop
  local t0 = uv.hrtime()
  local ok, out = pcall(vim.fn.systemlist, cmd)
  local ms = (uv.hrtime() - t0) / 1e6
  local code = vim.v.shell_error
  if not ok or code ~= 0 or type(out) ~= "table" or #out == 0 then
    notify(
      string.format("扫描失败（后端 %s，退出码 %d）\n%s", backend, code, tostring(out and out[1] or "")),
      vim.log.levels.ERROR
    )
    return
  end

  -- 统一成绝对路径（rg 给相对路径时补上 root）
  local function absolute(line)
    if line:match("^%a:[/\\]") or line:sub(1, 1) == "/" or line:sub(1, 1) == "\\" then
      return line
    end
    return root .. "/" .. (line:gsub("^%./", ""))
  end

  local lines = {}
  for _, line in ipairs(out) do
    line = vim.trim(line)
    if line ~= "" then
      lines[#lines + 1] = absolute(line)
    end
  end
  vim.fn.mkdir(vim.fn.fnamemodify(cache_file, ":h"), "p")
  local written = pcall(vim.fn.writefile, lines, cache_file)
  if not written then
    notify("写入缓存失败: " .. cache_file, vim.log.levels.ERROR)
    return
  end

  notify(
    string.format("%s 索引完成\n范围: %s\n后端: %s\n文件数: %d\n耗时: %.0f ms\n缓存: %s", "全盘", root, backend, #lines, ms, cache_file),
    vim.log.levels.INFO
  )
end

--- 已缓存的文件数；没有缓存返回 0
function M.count()
  if vim.fn.filereadable(cache_file) == 0 then
    return 0
  end
  return #vim.fn.readfile(cache_file)
end

--- 从缓存里找文件（毫秒级，无外部进程）
function M.find()
  if vim.fn.filereadable(cache_file) == 0 then
    notify("还没有索引。先跑 :DankIndexBuild（或 :DankIndexBuild D:/code）", vim.log.levels.WARN)
    return
  end

  local lines = vim.fn.readfile(cache_file)
  if #lines == 0 then
    notify("索引是空的，重新 :DankIndexBuild", vim.log.levels.WARN)
    return
  end

  local pickers = require("telescope.pickers")
  local finders = require("telescope.finders")
  local conf = require("telescope.config").values
  local actions = require("telescope.actions")
  local action_state = require("telescope.actions.state")

  pickers
    .new({}, {
      prompt_title = string.format("全盘文件（缓存 %d 条）", #lines),
      finder = finders.new_table({
        results = lines,
        entry_maker = function(entry)
          return { value = entry, display = entry, ordinal = entry, path = entry }
        end,
      }),
      sorter = conf.generic_sorter({}),
      previewer = conf.file_previewer({}),
      attach_mappings = function(prompt_bufnr)
        actions.select_default:replace(function()
          local entry = action_state.get_selected_entry()
          actions.close(prompt_bufnr)
          if entry then
            vim.cmd("edit " .. vim.fn.fnameescape(entry.value))
          end
        end)
        return true
      end,
    })
    :find()
end

function M.clear()
  if vim.fn.filereadable(cache_file) == 1 then
    vim.fn.delete(cache_file)
  end
  notify("索引缓存已清除")
end

function M.info()
  if vim.fn.filereadable(cache_file) == 0 then
    notify("没有索引缓存。用 :DankIndexBuild 建一个。", vim.log.levels.WARN)
    return
  end
  local stat = vim.uv.fs_stat(cache_file)
  local size = stat and math.floor(stat.size / 1024) or 0
  local mtime = stat and os.date("%Y-%m-%d %H:%M", stat.mtime.sec) or "?"
  notify(string.format("缓存: %s\n文件数: %d\n大小: %d KB\n生成时间: %s", cache_file, M.count(), size, mtime))
end

function M.setup_commands()
  vim.api.nvim_create_user_command("DankIndexBuild", function(args)
    M.build(args.args ~= "" and args.args or nil)
  end, { nargs = "?", desc = "扫描并缓存文件清单（支持指定根目录）" })

  vim.api.nvim_create_user_command("DankIndex", function()
    M.find()
  end, { desc = "从缓存里全盘找文件" })

  vim.api.nvim_create_user_command("DankIndexInfo", function()
    M.info()
  end, { desc = "查看索引缓存状态" })

  vim.api.nvim_create_user_command("DankIndexClear", function()
    M.clear()
  end, { desc = "清除索引缓存" })
end

return M
