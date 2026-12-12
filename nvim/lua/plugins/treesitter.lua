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
        pcall(ts.install, parsers)

        vim.api.nvim_create_autocmd("FileType", {
          callback = function(event)
            pcall(vim.treesitter.start, event.buf)
          end,
        })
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
