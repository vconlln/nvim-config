-- ═══════════════════════════════════════════════════════════════════════
--  编辑增强：Git / 注释 / 配对 / 终端 / 文件操作
-- ═══════════════════════════════════════════════════════════════════════

return {
  -- ── 格式化（NvChad 同款：手动触发 + LSP 兜底） ───────────────────────
  {
    "stevearc/conform.nvim",
    cmd = "ConformInfo",
    keys = {
      {
        "<leader>fm",
        function()
          require("conform").format({ async = true, lsp_fallback = true })
        end,
        mode = { "n", "v" },
        desc = "格式化文件",
      },
    },
    opts = {
      formatters_by_ft = {
        c = { "clang_format" },
        cpp = { "clang_format" },
        go = { "gofmt" },
        rust = { "rustfmt" },
      },
      format_on_save = false, -- 手动触发，别在保存时偷偷改文件
    },
  },

  -- ── gitsigns ─────────────────────────────────────────────────────────
  {
    "lewis6991/gitsigns.nvim",
    event = { "BufReadPost", "BufNewFile" },
    opts = {
      signs = {
        add = { text = "▎" },
        change = { text = "▎" },
        delete = { text = "" },
        topdelete = { text = "" },
        changedelete = { text = "▎" },
        untracked = { text = "▎" },
      },
      signcolumn = true,
      numhl = false,
      linehl = false,
      word_diff = false,
      current_line_blame = false,
      current_line_blame_opts = { virt_text = true, virt_text_pos = "eol", delay = 400 },
      current_line_blame_formatter = "  <author> · <author_time:%R> · <summary>",
      preview_config = { border = "rounded", style = "minimal" },
      on_attach = function(bufnr)
        local gs = require("gitsigns")
        local map = function(keys, fn, desc)
          vim.keymap.set("n", keys, fn, { buffer = bufnr, silent = true, desc = desc })
        end

        map("]h", function()
          gs.nav_hunk("next")
        end, "下一个改动块")
        map("[h", function()
          gs.nav_hunk("prev")
        end, "上一个改动块")
        map("<leader>gs", gs.stage_hunk, "暂存改动块")
        map("<leader>gr", gs.reset_hunk, "还原改动块")
        map("<leader>gp", gs.preview_hunk, "预览改动块")
        map("<leader>gb", function()
          gs.blame_line({ full = true })
        end, "查看行历史")
        map("<leader>gt", gs.toggle_current_line_blame, "开关行尾 blame")
        map("<leader>gd", gs.diffthis, "对比工作区")
        map("<leader>gS", gs.stage_buffer, "暂存整个文件")
      end,
    },
  },

  -- ── 注释 ─────────────────────────────────────────────────────────────
  {
    "numToStr/Comment.nvim",
    event = { "BufReadPost", "BufNewFile" },
    opts = {},
  },

  -- ── 配对 / 环绕 / 文本对象 ───────────────────────────────────────────
  {
    "echasnovski/mini.nvim",
    version = false,
    event = { "BufReadPost", "BufNewFile", "InsertEnter" },
    config = function()
      local ok1, pairs = pcall(require, "mini.pairs")
      if ok1 then
        pairs.setup()
      end
      local ok2, surround = pcall(require, "mini.surround")
      if ok2 then
        surround.setup({
          mappings = {
            add = "gsa",
            delete = "gsd",
            find = "gsf",
            find_left = "gsF",
            highlight = "gsh",
            replace = "gsr",
            update_n_lines = "gsn",
          },
        })
      end
      local ok3, ai = pcall(require, "mini.ai")
      if ok3 then
        ai.setup({ n_lines = 500 })
      end
    end,
  },

  -- ── oil：像编辑文本一样管理文件 ───────────────────────────────────────
  {
    "stevearc/oil.nvim",
    cmd = "Oil",
    keys = {
      { "<leader>o", "<cmd>Oil<cr>", desc = "打开 oil 文件管理器" },
      { "-", "<cmd>Oil<cr>", desc = "打开 oil 文件管理器" },
    },
    opts = {
      columns = { "icon" },
      default_file_explorer = false,
      delete_to_trash = true,
      skip_confirm_for_simple_edits = true,
      view_options = { show_hidden = true, natural_order = "fast", is_always_hidden = function(name)
        return name == ".." or name == ".git"
      end },
      float = {
        padding = 2,
        max_width = 0,
        max_height = 0,
        border = "rounded",
        win_options = { winblend = 0 },
      },
      keymaps = {
        ["g?"] = { "actions.show_help", "帮助" },
        ["<CR>"] = "actions.select",
        ["-"] = { "actions.parent", "上一级" },
        ["_"] = { "actions.open_cwd", "打开当前目录" },
        ["gs"] = { "actions.change_sort", "切换排序" },
        ["gx"] = "actions.open_external",
        ["g."] = { "actions.toggle_hidden", "显示隐藏文件" },
      },
    },
  },

  -- ── 终端 ─────────────────────────────────────────────────────────────
  {
    "akinsho/toggleterm.nvim",
    version = "*",
    cmd = { "ToggleTerm", "TermExec" },
    keys = {
      { "<C-\\>", "<cmd>ToggleTerm<cr>", desc = "浮动终端" },
      { "<F5>", "<cmd>lua require('dank.run').run()<cr>", desc = "运行当前文件" },
    },
    opts = {
      size = 20,
      open_mapping = [[<c-\>]],
      direction = "float",
      close_on_exit = false,
      start_in_insert = true,
      persist_size = true,
      persist_mode = true,
      shade_terminals = true,
      shading_factor = 1,
      autochdir = false,
      float_opts = {
        border = "rounded",
        winblend = 0,
        title_pos = "center",
      },
    },
    config = function(_, opts)
      require("toggleterm").setup(opts)
      vim.api.nvim_set_hl(0, "ToggleTermNormal", { link = "NormalFloat" })
      vim.api.nvim_set_hl(0, "ToggleTermBorder", { link = "FloatBorder" })
    end,
  },

  -- ── 窗口最大化 ───────────────────────────────────────────────────────
  {
    "szw/vim-maximizer",
    keys = {
      { "<leader>wm", "<cmd>MaximizerToggle<cr>", desc = "窗口最大化" },
    },
  },
}
