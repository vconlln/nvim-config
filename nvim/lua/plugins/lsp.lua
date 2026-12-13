-- ═══════════════════════════════════════════════════════════════════════
--  LSP / 补全
-- ═══════════════════════════════════════════════════════════════════════

return {
  -- ── mason：二进制安装器 ───────────────────────────────────────────────
  {
    "williamboman/mason.nvim",
    cmd = "Mason",
    config = function()
      require("mason").setup({
        ui = {
          border = "rounded",
          height = 0.8,
          width = 0.7,
          icons = {
            package_installed = "✓",
            package_pending = "➜",
            package_uninstalled = "✗",
          },
        },
      })

      -- 缺什么补什么（首次启动静默安装，不阻塞）
      local ok, registry = pcall(require, "mason-registry")
      if not ok then
        return
      end
      for _, name in ipairs({ "lua-language-server", "pyright", "clangd" }) do
        pcall(function()
          local pkg = registry.get_package(name)
          if not pkg:is_installed() then
            pkg:install()
          end
        end)
      end
    end,
  },

  -- ── LSP 本体 ─────────────────────────────────────────────────────────
  {
    "neovim/nvim-lspconfig",
    event = { "BufReadPre", "BufNewFile" },
    config = function()
      local ok_cmp, cmp_lsp = pcall(require, "cmp_nvim_lsp")
      local capabilities = ok_cmp and cmp_lsp.default_capabilities() or vim.lsp.protocol.make_client_capabilities()

      -- 统一能力 + 关掉语义高亮（避免盖掉 treesitter 的配色）
      vim.lsp.config("*", {
        capabilities = capabilities,
        on_attach = function(client, bufnr)
          client.server_capabilities.semanticTokensProvider = nil

          local map = function(keys, fn, desc, mode)
            vim.keymap.set(mode or "n", keys, fn, { buffer = bufnr, silent = true, desc = desc })
          end

          map("gd", vim.lsp.buf.definition, "跳转定义")
          map("gD", vim.lsp.buf.declaration, "跳转声明")
          map("grt", vim.lsp.buf.type_definition, "跳转类型定义")
          map("grr", vim.lsp.buf.references, "查找引用")
          map("gri", vim.lsp.buf.implementation, "查找实现")
          map("K", function()
            vim.lsp.buf.hover({ border = "rounded" })
          end, "悬停文档")
          map("<F2>", vim.lsp.buf.rename, "重命名")
          map("<leader>rn", vim.lsp.buf.rename, "重命名")
          map("<leader>ca", vim.lsp.buf.code_action, "代码操作", { "n", "v" })
          map("<leader>lh", function()
            local on = vim.lsp.inlay_hint.is_enabled({ bufnr = bufnr })
            vim.lsp.inlay_hint.enable(not on, { bufnr = bufnr })
          end, "开关内联提示")
        end,
      })

      vim.lsp.config("lua_ls", {
        settings = {
          Lua = {
            runtime = { version = "LuaJIT" },
            diagnostics = { globals = { "vim" } },
            workspace = {
              checkThirdParty = false,
              library = vim.api.nvim_get_runtime_file("", true),
            },
            telemetry = { enable = false },
            hint = { enable = true, arrayIndex = "Disable" },
          },
        },
      })

      vim.lsp.config("pyright", {
        settings = {
          python = {
            analysis = {
              typeCheckingMode = "basic",
              autoSearchPaths = true,
              useLibraryCodeForTypes = true,
              diagnosticMode = "openFilesOnly",
            },
          },
        },
      })

      vim.lsp.config("clangd", {
        cmd = { "clangd", "--background-index", "--clang-tidy", "--header-insertion=iwyu" },
      })

      vim.lsp.enable({ "lua_ls", "pyright", "clangd" })
    end,
  },

  -- ── 补全 ─────────────────────────────────────────────────────────────
  {
    "hrsh7th/nvim-cmp",
    event = "InsertEnter",
    dependencies = {
      "hrsh7th/cmp-nvim-lsp",
      "hrsh7th/cmp-buffer",
      "hrsh7th/cmp-path",
      "hrsh7th/cmp-cmdline",
      "L3MON4D3/LuaSnip",
      "saadparwaiz1/cmp_luasnip",
      "rafamadriz/friendly-snippets",
      "onsails/lspkind.nvim",
    },
    config = function()
      local cmp = require("cmp")
      local p = require("dank.palette")

      vim.api.nvim_set_hl(0, "CmpGhostText", { fg = p.comment, italic = true })
      vim.api.nvim_set_hl(0, "CmpBorder", { fg = p.border })
      vim.api.nvim_set_hl(0, "CmpDocBorder", { fg = p.border })

      local border = { "╭", "─", "╮", "│", "╰", "─", "╯", "│" }

      local format = nil
      local ok_lspkind, lspkind = pcall(require, "lspkind")
      if ok_lspkind and lspkind.cmp_format then
        format = lspkind.cmp_format({
          mode = "symbol_text",
          maxwidth = 50,
          ellipsis_char = "…",
          symbol_map = {
            Text = "󰉿",
            Method = "󰆧",
            Function = "󰊕",
            Constructor = "󰒓",
            Field = "󰜢",
            Variable = "󰀫",
            Class = "󰠱",
            Interface = "",
            Module = "",
            Property = "󰜢",
            Unit = "󰑭",
            Value = "󰎠",
            Enum = "",
            Keyword = "󰌋",
            Snippet = "",
            Color = "󰏘",
            File = "󰈙",
            Reference = "󰈇",
            Folder = "󰉋",
            EnumMember = "",
            Constant = "󰏿",
            Struct = "󰙅",
            Event = "",
            Operator = "󰆕",
            TypeParameter = "󰊄",
          },
        })
      end

      cmp.setup({
        snippet = {
          expand = function(args)
            require("luasnip").lsp_expand(args.body)
          end,
        },
        window = {
          completion = cmp.config.window.bordered({ border = border }),
          documentation = cmp.config.window.bordered({ border = border }),
        },
        formatting = {
          format = format,
          fields = { "kind", "abbr", "menu" },
        },
        mapping = cmp.mapping.preset.insert({
          ["<C-Space>"] = cmp.mapping.complete(),
          ["<CR>"] = cmp.mapping.confirm({ select = true }),
          ["<Tab>"] = cmp.mapping.select_next_item({ behavior = cmp.SelectBehavior.Insert }),
          ["<S-Tab>"] = cmp.mapping.select_prev_item({ behavior = cmp.SelectBehavior.Insert }),
          ["<C-e>"] = cmp.mapping.abort(),
          ["<C-b>"] = cmp.mapping.scroll_docs(-4),
          ["<C-f>"] = cmp.mapping.scroll_docs(4),
        }),
        sources = {
          { name = "nvim_lsp", priority = 1000 },
          { name = "luasnip", priority = 750 },
          { name = "buffer", priority = 500, keyword_length = 3 },
          { name = "path", priority = 250 },
        },
        experimental = {
          ghost_text = { hl_group = "CmpGhostText" },
        },
      })

      -- 命令行补全：输入 : 之后自动列出可用命令，不用手打全名
      local cmdline_map = cmp.mapping.preset.cmdline({
        ["<Tab>"] = { c = cmp.mapping.select_next_item({ behavior = cmp.SelectBehavior.Insert }) },
        ["<S-Tab>"] = { c = cmp.mapping.select_prev_item({ behavior = cmp.SelectBehavior.Insert }) },
        ["<C-n>"] = { c = cmp.mapping.select_next_item({ behavior = cmp.SelectBehavior.Insert }) },
        ["<C-p>"] = { c = cmp.mapping.select_prev_item({ behavior = cmp.SelectBehavior.Insert }) },
      })

      cmp.setup.cmdline(":", {
        mapping = cmdline_map,
        sources = cmp.config.sources({
          { name = "path" },
        }, {
          { name = "cmdline", keyword_length = 1 },
        }),
      })

      -- / 和 ? 搜索时，补全当前缓冲区里的内容
      cmp.setup.cmdline({ "/", "?" }, {
        mapping = cmp.mapping.preset.cmdline(),
        sources = { { name = "buffer" } },
      })

      pcall(function()
        require("luasnip.loaders.from_vscode").lazy_load()
      end)
    end,
  },
}
