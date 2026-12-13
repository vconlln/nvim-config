-- ═══════════════════════════════════════════════════════════════════════
--  查找器
-- ═══════════════════════════════════════════════════════════════════════

return {
  {
    "nvim-telescope/telescope.nvim",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-tree/nvim-web-devicons",
      "nvim-telescope/telescope-ui-select.nvim",
    },
    cmd = "Telescope",
    keys = {
      { "<C-p>", "<cmd>Telescope find_files<cr>", desc = "查找文件" },
    },
    config = function()
      local telescope = require("telescope")
      local actions = require("telescope.actions")
      local themes = require("telescope.themes")

      telescope.setup({
        defaults = {
          prompt_prefix = "   ",
          selection_caret = " ",
          entry_prefix = "  ",
          multi_icon = " ",
          initial_mode = "insert",
          selection_strategy = "reset",
          sorting_strategy = "ascending",
          layout_strategy = "horizontal",
          layout_config = {
            horizontal = {
              prompt_position = "top",
              preview_width = 0.52,
              results_width = 0.4,
            },
            width = 0.88,
            height = 0.85,
            preview_cutoff = 60,
          },
          border = true,
          borderchars = { "─", "│", "─", "│", "╭", "╮", "╯", "╰" },
          color_devicons = true,
          path_display = { "smart" },
          winblend = 0,
          preview = {
            treesitter = true,
            filesize_limit = 5,
            timeout = 200,
          },
          file_ignore_patterns = {
            "^.git/",
            "node_modules/",
            "__pycache__/",
            "%.o$",
            "%.a$",
            "target/",
          },
          mappings = {
            i = {
              ["<C-j>"] = actions.move_selection_next,
              ["<C-k>"] = actions.move_selection_previous,
              ["<C-q>"] = actions.smart_send_to_qflist + actions.open_qflist,
              ["<Esc>"] = actions.close,
            },
            n = {
              ["j"] = actions.move_selection_next,
              ["k"] = actions.move_selection_previous,
              ["q"] = actions.close,
            },
          },
        },
        pickers = {
          find_files = {
            -- fd / rg --files：比 find 快两个数量级，并排除 node_modules、AppData 等
            find_command = require("dank.search").finder(),
            hidden = true,
          },
          oldfiles = { include_current_session = true },
          buffers = {
            sort_lastused = true,
            show_all_buffers = true,
            mappings = { i = { ["<C-d>"] = actions.delete_buffer } },
          },
          colorscheme = { enable_preview = true },
          live_grep = {
            additional_args = {
              "--hidden",
              "--smart-case",
              "-g", "!.git/",
              "-g", "!node_modules/",
              "-g", "!AppData/",
            },
          },
          help_tags = { theme = "dropdown" },
          keymaps = { theme = "dropdown" },
        },
        extensions = {
          ["ui-select"] = themes.get_dropdown({ previewer = false, width = 0.5 }),
        },
      })

      pcall(telescope.load_extension, "ui-select")
    end,
  },
}
