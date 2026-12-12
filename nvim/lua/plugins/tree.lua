-- ═══════════════════════════════════════════════════════════════════════
--  文件树（右侧），保留原来的右键菜单
-- ═══════════════════════════════════════════════════════════════════════

return {
  {
    "nvim-tree/nvim-tree.lua",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    -- 启动后再加载：首次按 <leader>e 时插件已经就绪，不会有"懒加载卡一下"；
    -- 同时保留 cmd 触发器，万一在 VeryLazy 之前就按也不会报错。
    event = "VeryLazy",
    cmd = { "NvimTreeToggle", "NvimTreeFocus", "NvimTreeOpen" },
    config = function()
      --- 右键菜单：新建文件 / 新建文件夹 / 删除
      local function on_attach(bufnr)
        local api = require("nvim-tree.api")
        api.config.mappings.default_on_attach(bufnr)

        local function opts(desc)
          return {
            desc = "nvim-tree: " .. desc,
            buffer = bufnr,
            noremap = true,
            silent = true,
            nowait = true,
          }
        end

        vim.keymap.set("n", "<RightMouse>", function()
          local node = api.tree.get_node_under_cursor()
          if not node then
            return
          end

          local actions = {
            { label = " 新建文件", id = "new_file" },
            { label = " 新建文件夹", id = "new_dir" },
            { label = " 重命名", id = "rename" },
            { label = " 删除", id = "delete" },
          }

          vim.ui.select(actions, {
            prompt = "文件操作",
            format_item = function(item)
              return item.label
            end,
          }, function(choice)
            if not choice then
              return
            end

            if choice.id == "new_file" then
              api.fs.create()
            elseif choice.id == "new_dir" then
              local base = node.absolute_path
              if node.type ~= "directory" then
                base = vim.fn.fnamemodify(base, ":h")
              end
              vim.ui.input({ prompt = "新建文件夹名: " }, function(name)
                if not name or name == "" then
                  return
                end
                vim.fn.mkdir(base .. "/" .. name, "p")
                api.tree.reload()
              end)
            elseif choice.id == "rename" then
              api.fs.rename()
            elseif choice.id == "delete" then
              api.fs.remove()
            end
          end)
        end, opts("文件操作菜单"))
      end

      require("nvim-tree").setup({
        on_attach = on_attach,
        disable_netrw = true,
        hijack_netrw = true,
        hijack_cursor = true,
        sync_root_with_cwd = true,
        view = {
          width = 40,
          side = "left",
          preserve_window_proportions = false,
          number = false,
          relativenumber = false,
          signcolumn = "yes",
        },
        renderer = {
          add_trailing = false,
          group_empty = false,
          highlight_git = "all",
          highlight_opened_files = "name",
          indent_markers = {
            enable = true,
            inline_arrows = true,
            icons = { corner = "└", edge = "│", item = "│", bottom = "─", none = " " },
          },
          icons = {
            show = { file = true, folder = true, folder_arrow = true, git = true },
            glyphs = {
              folder = { arrow_closed = "", arrow_open = "" },
              git = {
                unstaged = "✗",
                staged = "✓",
                unmerged = "",
                renamed = "➜",
                untracked = "★",
                deleted = "✗",
                ignored = "◌",
              },
            },
          },
        },
        filters = { dotfiles = false, custom = {}, exclude = { ".git" } },
        git = { enable = true, ignore = false, timeout = 400 },
        diagnostics = {
          enable = true,
          show_on_dirs = true,
          -- 图标不能留空：nvim-tree 的 define_sign 会先 undefine 再判空，
          -- 空字符串会让 sign 被删掉，下次绘制就报 E155（未知的 sign）
          icons = { hint = "󰌶", info = "󰋽", warning = "󰀪", error = "󰅚" },
        },
        update_focused_file = { enable = true, update_root = false },
        actions = {
          open_file = { quit_on_open = false, resize_window = false },
          change_dir = { enable = true, global = false },
        },
        ui = {
          confirm = { remove = true, trash = true },
        },
      })

      vim.api.nvim_create_autocmd("BufEnter", {
        pattern = "NvimTree_*",
        callback = function()
          vim.opt_local.cursorline = true
        end,
      })
    end,
  },
}
