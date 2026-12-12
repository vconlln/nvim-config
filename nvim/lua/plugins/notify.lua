-- ═══════════════════════════════════════════════════════════════════════
--  消息通知
--
--  注意：Neovide 会接管 ext_messages / ext_cmdline，noice.nvim 在这种
--  情况下直接拒绝工作并刷两条错误，所以这里不用它。命令行由 Neovide
--  自己渲染，消息走 nvim-notify 的浮动气泡。
-- ═══════════════════════════════════════════════════════════════════════

return {
  {
    "rcarriga/nvim-notify",
    lazy = false,
    config = function()
      local notify = require("notify")
      notify.setup({
        stages = "fade_in_slide_out",
        timeout = 2200,
        max_width = 54,
        render = "wrapped-compact",
        background_colour = "#0d130c",
        fps = 60,
        top_down = false,
      })
      vim.notify = notify

      vim.keymap.set("n", "<leader>nd", function()
        notify.dismiss({ pending = true, silent = true })
      end, { desc = "清除通知" })
    end,
  },
}
