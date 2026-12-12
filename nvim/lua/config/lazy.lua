-- ═══════════════════════════════════════════════════════════════════════
--  lazy.nvim 引导
-- ═══════════════════════════════════════════════════════════════════════

local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"

if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local repo = "https://github.com/folke/lazy.nvim.git"
  vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", repo, lazypath })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({
      { "lazy.nvim 安装失败，请检查网络 / git", "ErrorMsg" },
    }, true, {})
    return
  end
end

vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
  spec = { { import = "plugins" } },
  defaults = {
    version = false, -- 跟最新，不锁 tag
  },
  install = {
    colorscheme = { "dankaurora" },
  },
  checker = { enabled = false },
  change_detection = { notify = false },
  performance = {
    cache = { enabled = true },
    rtp = {
      disabled_plugins = {
        "gzip",
        "tarPlugin",
        "tohtml",
        "tutor",
        "zipPlugin",
        "netrwPlugin",
        "matchit",
        "matchparen",
      },
    },
  },
  ui = {
    border = "rounded",
    backdrop = 70,
    title = " 插件 ",
  },
  rocks = { enabled = false },
})
