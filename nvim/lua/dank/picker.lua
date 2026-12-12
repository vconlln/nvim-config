-- ═══════════════════════════════════════════════════════════════════════
--  目录选择器：输入几个字就能跳到任意子目录，不用在树里翻
--
--  nvim-tree 自带的两种「不滑动」跳转（在树窗口里）：
--    S  按名字搜索节点并跳过去
--    f  实时过滤（F 清空）
--  这个选择器解决的是另一种场景：直接跳到当前项目里的任意深层目录，
--  选完会 cd 过去并把文件树的根同步到那里。
-- ═══════════════════════════════════════════════════════════════════════

local M = {}

--- 收集当前工作目录下的所有子目录
--- 优先用 fd（快），没有就退回 Lua 递归。
--- 注意不能调用 find：Windows 上的 find.exe 是「查找字符串」的另一个程序。
local function collect_dirs()
  local dirs, seen = {}, {}

  if vim.fn.executable("fd") == 1 then
    local out = vim.fn.systemlist({
      "fd",
      "--type",
      "d",
      "--hidden",
      "--exclude",
      ".git",
      "--exclude",
      "node_modules",
      "--strip-cwd-prefix",
    })
    for _, line in ipairs(out) do
      line = vim.trim(line)
      if line ~= "" and not seen[line] then
        seen[line] = true
        dirs[#dirs + 1] = line
      end
    end
    if #dirs > 0 then
      return dirs
    end
  end

  local skip = {
    [".git"] = true,
    ["node_modules"] = true,
    ["dist"] = true,
    ["target"] = true,
    [".cache"] = true,
  }
  local function walk(dir, depth)
    if depth > 8 then
      return
    end
    local ok, iter = pcall(vim.fs.dir, dir)
    if not ok then
      return
    end
    for name, kind in iter do
      if kind == nil then
        kind = vim.fn.isdirectory((dir == "." and "" or (dir .. "/")) .. name) == 1 and "directory" or "file"
      end
      if kind == "directory" and not skip[name] then
        local rel = dir == "." and name or (dir .. "/" .. name)
        if not seen[rel] then
          seen[rel] = true
          dirs[#dirs + 1] = rel
        end
        walk(rel, depth + 1)
      end
    end
  end
  walk(".", 1)
  table.sort(dirs)
  return dirs
end

--- 跳到选中的目录：cd + 同步文件树根
function M.jump(dir)
  dir = vim.fn.fnamemodify(dir, ":p")
  if vim.fn.isdirectory(dir) == 0 then
    return
  end
  pcall(vim.cmd, "cd " .. vim.fn.fnameescape(dir))
  local ok, api = pcall(require, "nvim-tree.api")
  if ok then
    pcall(api.tree.change_root, vim.fn.getcwd())
  end
  pcall(vim.notify, "已跳转到 " .. vim.fn.getcwd(), vim.log.levels.INFO, { title = "目录" })
end

--- 直接输入路径（带目录补全），适合跳项目外的地方
function M.input_dir()
  local start = vim.fn.getcwd() .. "/"
  require("dank.picker")
  vim.ui.input({ prompt = "跳到目录: ", default = start, completion = "dir" }, function(input)
    if input and input ~= "" then
      M.jump(input)
    end
  end)
end

function M.dirs()
  local ok, pickers = pcall(require, "telescope.pickers")
  if not ok then
    -- 没有 telescope 就退化成输入框
    vim.ui.input({ prompt = "目录: ", default = vim.fn.getcwd() .. "/", completion = "dir" }, function(input)
      if input and input ~= "" then
        M.jump(input)
      end
    end)
    return
  end

  local finders = require("telescope.finders")
  local conf = require("telescope.config").values
  local actions = require("telescope.actions")
  local action_state = require("telescope.actions.state")

  local dirs = collect_dirs()
  if #dirs == 0 then
    pcall(vim.notify, "当前目录下没有子目录", vim.log.levels.WARN, { title = "目录" })
    return
  end

  pickers
    .new({}, {
      prompt_title = "跳到目录（回车确认）",
      finder = finders.new_table({
        results = dirs,
        entry_maker = function(entry)
          return { value = entry, display = entry, ordinal = entry }
        end,
      }),
      sorter = conf.generic_sorter({}),
      previewer = false,
      attach_mappings = function(prompt_bufnr)
        actions.select_default:replace(function()
          local entry = action_state.get_selected_entry()
          actions.close(prompt_bufnr)
          if entry then
            M.jump(entry.value)
          end
        end)
        return true
      end,
    })
    :find()
end

return M
