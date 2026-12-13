-- ═══════════════════════════════════════════════════════════════════════
--  Treesitter：语法高亮 / 折叠 / 上下文
--  兼容新旧分支（main 用 install()，master 用 configs.setup）
-- ═══════════════════════════════════════════════════════════════════════

local parsers = {
  "bash",
  "c",
  "cpp",
  "css",
  "diff",
  "gitcommit",
  "go",
  "html",
  "javascript",
  "json",
  "lua",
  "luadoc",
  "markdown",
  "markdown_inline",
  "python",
  "query",
  "regex",
  "rust",
  "toml",
  "tsx",
  "typescript",
  "vim",
  "vimdoc",
  "yaml",
}

return {
  {
    "nvim-treesitter/nvim-treesitter",
    build = function()
      pcall(vim.cmd, "TSUpdate")
    end,
    config = function()
      local ok, ts = pcall(require, "nvim-treesitter")

      -- 新分支（main）：自带安装器，高亮要自己启动
      if ok and type(ts.install) == "function" then
        -- 不在启动时批量装 25 个解析器：
        --   1. 拖慢首次启动（每个都要下载 + 编译）；
        --   2. Windows 上批量安装很容易撞 EPERM —— nvim-treesitter 最后一步是
        --      uv.fs_rename(解压目录 -> site/tree-sitter-<lang>)，而 Windows 的
        --      rename 不能覆盖已存在的目录，前一次失败留下的残骸会让它一直报错。
        -- 现在改成：打开某种文件且缺解析器时，才装那一个。
        local attempted = {}

        local function try_start(buf, left)
          if not vim.api.nvim_buf_is_valid(buf) then
            return
          end
          local started = pcall(vim.treesitter.start, buf)
          if not started and (left or 0) > 0 then
            -- 解析器还在后台装，过一秒再试
            vim.defer_fn(function()
              try_start(buf, left - 1)
            end, 1000)
          end
        end

        local function ensure_parser(buf)
          if vim.g.dank_parsers_autoinstall == false then
            return
          end
          local ft = vim.bo[buf].filetype
          if ft == "" then
            return
          end
          local lang = vim.treesitter.language.get_lang(ft) or ft
          if attempted[lang] then
            return
          end
          local has = pcall(vim.treesitter.language.add, lang)
          if has then
            return
          end
          -- 每种语言只尝试装一次，失败不要反复刷错误
          attempted[lang] = true
          pcall(ts.install, { lang })
          try_start(buf, 20)
        end

        vim.api.nvim_create_autocmd("FileType", {
          callback = function(event)
            ensure_parser(event.buf)
            pcall(vim.treesitter.start, event.buf)
          end,
        })

        vim.api.nvim_create_user_command("DankParsers", function()
          pcall(ts.install, parsers)
          vim.notify("开始安装全部解析器（后台进行）", vim.log.levels.INFO, { title = "treesitter" })
        end, { desc = "安装全部语法解析器" })
        return
      end

      -- 旧分支（master）
      local ok_old, configs = pcall(require, "nvim-treesitter.configs")
      if ok_old then
        configs.setup({
          ensure_installed = parsers,
          auto_install = false,
          highlight = {
            enable = true,
            additional_vim_regex_highlighting = false,
            disable = function(_, buf)
              return vim.api.nvim_buf_line_count(buf) > 20000
            end,
          },
          indent = { enable = true },
          incremental_selection = { enable = true },
        })
      end
    end,
  },
}
