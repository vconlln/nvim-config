-- ═══════════════════════════════════════════════════════════════════════
--  界面：状态栏 / 标签栏 / 缩进线 / 提示 / 动效
-- ═══════════════════════════════════════════════════════════════════════

local p = require("dank.palette")

return {
  -- ── lualine ──────────────────────────────────────────────────────────
  {
    "nvim-lualine/lualine.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    event = "VeryLazy",
    config = function()
      local lsp_clients = function()
        local names = {}
        for _, c in ipairs(vim.lsp.get_clients({ bufnr = 0 })) do
          names[#names + 1] = c.name
        end
        if #names == 0 then
          return ""
        end
        return "  " .. table.concat(names, " ")
      end

      require("lualine").setup({
        options = {
          theme = "dankaurora",
          globalstatus = true,
          component_separators = { left = "", right = "" },
          section_separators = { left = "", right = "" },
          disabled_filetypes = {
            statusline = { "alpha", "dashboard", "NvimTree", "lazy", "mason", "help" },
            winbar = {},
          },
          always_divide_middle = true,
          refresh = { statusline = 120 },
          icons_enabled = true,
        },
        sections = {
          lualine_a = {
            {
              "mode",
              fmt = function(s)
                return s:sub(1, 1):upper() .. s:sub(2):lower()
              end,
              icons_enabled = false,
            },
          },
          lualine_b = {
            { "branch", icon = "", color = { fg = p.purple } },
            { "diff", symbols = { added = " ", modified = " ", removed = " " } },
            {
              "diagnostics",
              sources = { "nvim_diagnostic" },
              symbols = { error = " ", warn = " ", info = " ", hint = " " },
              colored = true,
              update_in_insert = false,
            },
          },
          lualine_c = {
            { "filetype", icon_only = true, separator = "", padding = { left = 1, right = 0 } },
            {
              "filename",
              path = 1,
              symbols = {
                modified = " ●",
                readonly = " ",
                unnamed = "[未命名]",
                newfile = "[新文件]",
              },
            },
            { lsp_clients, color = { fg = p.comment } },
          },
          lualine_x = {
            { "encoding", color = { fg = p.fg_dim } },
            { "fileformat", color = { fg = p.fg_dim } },
          },
          -- 不显示 progress：整屏可见时它只会显示 "Top"，没信息量
          lualine_y = {},
          lualine_z = {
            -- z 段用的是主题的 A 色（绿底），文字压深才有对比
            { "location", color = { fg = p.bg0, bg = p.green, gui = "bold" } },
          },
        },
        inactive_sections = {
          lualine_c = { { "filename", path = 1 } },
          lualine_x = { "location" },
        },
        extensions = { "lazy", "mason", "quickfix", "toggleterm" },
      })
    end,
  },

  -- ── bufferline ───────────────────────────────────────────────────────
  {
    "akinsho/bufferline.nvim",
    dependencies = "nvim-tree/nvim-web-devicons",
    event = { "BufReadPost", "BufNewFile" },
    keys = {
      { "<leader>bp", "<cmd>BufferLineTogglePin<cr>", desc = "固定标签" },
      { "<leader>b1", "<cmd>BufferLineGoToBuffer 1<cr>", desc = "第 1 个标签" },
      { "<leader>b2", "<cmd>BufferLineGoToBuffer 2<cr>", desc = "第 2 个标签" },
      { "<leader>b3", "<cmd>BufferLineGoToBuffer 3<cr>", desc = "第 3 个标签" },
      { "<leader>b4", "<cmd>BufferLineGoToBuffer 4<cr>", desc = "第 4 个标签" },
    },
    config = function()
      local bufferline = require("bufferline")
      bufferline.setup({
        options = {
          mode = "buffers",
          style_preset = bufferline.style_preset.no_italic,
          numbers = "none",
          close_command = "bdelete! %d",
          right_mouse_command = "bdelete! %d",
          left_mouse_command = "buffer %d",
          middle_mouse_command = nil,
          indicator = { icon = "▎", style = "icon" },
          buffer_close_icon = "",
          modified_icon = "●",
          close_icon = "",
          left_trunc_marker = "",
          right_trunc_marker = "",
          max_name_length = 24,
          max_prefix_length = 15,
          truncate_names = true,
          tab_size = 18,
          diagnostics = "nvim_lsp",
          diagnostics_update_in_insert = false,
          diagnostics_indicator = function(count, level)
            local icon = level:match("error") and " " or " "
            return " " .. icon .. count
          end,
          offsets = {},
          color_icons = true,
          show_buffer_icons = true,
          show_buffer_close_icons = true,
          show_close_icon = false,
          show_tab_indicators = true,
          persist_buffer_sort = true,
          separator_style = "thin",
          enforce_regular_tabs = false,
          always_show_bufferline = false,
          hover = { enabled = true, delay = 200, reveal = { "close" } },
          sort_by = "insert_at_end",
        },
      })
    end,
  },

  -- ── 缩进参考线 ───────────────────────────────────────────────────────
  {
    "lukas-reineke/indent-blankline.nvim",
    main = "ibl",
    event = { "BufReadPost", "BufNewFile" },
    opts = {
      indent = {
        char = "▏",
        tab_char = "▏",
        highlight = { "IblIndent" },
        priority = 1,
      },
      scope = {
        enabled = true,
        char = "▎",
        show_start = false,
        show_end = false,
        injected_languages = true,
        highlight = { "IblScope" },
        priority = 200,
      },
      whitespace = {
        remove_blankline_trail = true,
      },
      exclude = {
        filetypes = {
          "alpha",
          "dashboard",
          "lazy",
          "mason",
          "NvimTree",
          "help",
          "TelescopePrompt",
          "TelescopeResults",
          "toggleterm",
          "markdown",
        },
        buftypes = { "terminal", "nofile", "prompt", "quickfix" },
      },
    },
  },

  -- ── which-key ────────────────────────────────────────────────────────
  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    config = function()
      local ok, wk = pcall(require, "which-key")
      if not ok then
        return
      end
      wk.setup({
        preset = "modern",
        delay = 250,
        icons = { breadcrumb = "»", separator = "→", group = "+", mappings = true },
        win = {
          border = "rounded",
          padding = { 1, 2 },
          wo = { winblend = 0 },
        },
        layout = { width = { min = 22, max = 48 }, spacing = 4, align = "left" },
        show_help = true,
        show_keys = true,
        spec = {
          { "<leader>f", group = "查找" },
          { "<leader>b", group = "缓冲区" },
          { "<leader>d", group = "诊断" },
          { "<leader>w", group = "窗口" },
          { "<leader>u", group = "界面开关" },
          { "<leader>i", group = "IDE" },
        },
      })
    end,
  },

  -- ── 彩虹括号 ─────────────────────────────────────────────────────────
  {
    "hiphish/rainbow-delimiters.nvim",
    event = { "BufReadPost", "BufNewFile" },
    config = function()
      local ok, rd = pcall(require, "rainbow-delimiters.setup")
      if not ok then
        return
      end
      rd.setup({
        highlight = {
          "RainbowDelimiterRed",
          "RainbowDelimiterYellow",
          "RainbowDelimiterBlue",
          "RainbowDelimiterOrange",
          "RainbowDelimiterGreen",
          "RainbowDelimiterViolet",
          "RainbowDelimiterCyan",
        },
      })
    end,
  },


  -- ── 跳转闪光 ─────────────────────────────────────────────────────────
  {
    "DanilaMihailov/beacon.nvim",
    event = { "BufReadPost", "BufNewFile" },
    config = function()
      local ok, beacon = pcall(require, "beacon")
      if not ok then
        return
      end
      beacon.setup({
        enabled = true,
        speed = 12,
        width = 1,
        winblend = 0,
        fps = 60,
        minimal_jump = 8,
        size = 140,
        fade = true,
        ignore_filetypes = { "alpha", "NvimTree", "toggleterm", "TelescopePrompt" },
        ignore_buftypes = { "terminal", "nofile" },
      })
    end,
  },
}
