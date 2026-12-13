-- ═══════════════════════════════════════════════════════════════════════
--  按键映射（leader = 空格）
-- ═══════════════════════════════════════════════════════════════════════

local map = vim.keymap.set
local p = require("dank.palette")

local function cmd(keys, rhs, desc, mode)
  map(mode or "n", keys, rhs, { silent = true, desc = desc })
end

-- ── 保存 / 撤销 / 复制 ──────────────────────────────────────────────────
map({ "n", "i", "v" }, "<C-s>", function()
  if vim.bo.modifiable then
    vim.cmd("write")
  end
end, { silent = true, desc = "保存文件" })

map({ "n", "v" }, "<C-z>", "u", { noremap = true, silent = true, desc = "撤销" })
map("i", "<C-z>", "<C-o>u", { noremap = true, silent = true, desc = "撤销（插入模式）" })
map({ "n", "v" }, "<C-S-z>", "<C-r>", { noremap = true, silent = true, desc = "重做" })
map("i", "<C-S-z>", "<C-o><C-r>", { noremap = true, silent = true, desc = "重做（插入模式）" })

map("n", "<C-/>", "gcc", { remap = true, silent = true, desc = "注释当前行" })
map("v", "<C-/>", "gc", { remap = true, silent = true, desc = "注释选区" })
map("v", "<leader>/", "gc", { remap = true, silent = true, desc = "注释选区" })

-- ── 搜索高亮 ────────────────────────────────────────────────────────────
cmd("<Esc>", "<cmd>nohlsearch<cr>", "清除搜索高亮")

-- ── 窗口（C-h/j/k/l 与 leader+h/j/k/l 并存） ───────────────────────────
cmd("<C-h>", "<C-w>h", "切到左窗口")
cmd("<C-j>", "<C-w>j", "切到下窗口")
cmd("<C-k>", "<C-w>k", "切到上窗口")
cmd("<C-l>", "<C-w>l", "切到右窗口")

-- 插入模式用 C-h/j/k/l 当方向键（GUI 下不会和终端冲突）
map("i", "<C-h>", "<Left>", { silent = true, desc = "向左" })
map("i", "<C-l>", "<Right>", { silent = true, desc = "向右" })
map("i", "<C-j>", "<Down>", { silent = true, desc = "向下" })
map("i", "<C-k>", "<Up>", { silent = true, desc = "向上" })

cmd("<leader>s", "<cmd>new<cr>", "水平分屏")
cmd("<leader>v", "<cmd>vnew<cr>", "垂直分屏")
cmd("<leader>q", "<cmd>close<cr>", "关闭窗口")
cmd("<leader>Q", "<cmd>qa!<cr>", "退出全部")
cmd("<leader>qq", "<cmd>qa!<cr>", "强制退出")

cmd("<leader>h", "<C-w>h", "切到左窗口")
cmd("<leader>j", "<C-w>j", "切到下窗口")
cmd("<leader>k", "<C-w>k", "切到上窗口")
cmd("<leader>l", "<C-w>l", "切到右窗口")
cmd("<leader><Left>", "<C-w>h", "切到左窗口")
cmd("<leader><Down>", "<C-w>j", "切到下窗口")
cmd("<leader><Up>", "<C-w>k", "切到上窗口")
cmd("<leader><Right>", "<C-w>l", "切到右窗口")

cmd("<leader>w-", "<cmd>resize -4<cr>", "降低窗口高度")
cmd("<leader>w+", "<cmd>resize +4<cr>", "增加窗口高度")
cmd("<leader>w,", "<cmd>vertical resize -4<cr>", "收窄窗口")
cmd("<leader>w.", "<cmd>vertical resize +4<cr>", "加宽窗口")
cmd("<leader>wm", "<cmd>MaximizerToggle<cr>", "窗口最大化切换")
cmd("<leader>w=", "<C-w>=", "均分窗口")

-- ── 文件树 / 布局 / 终端 ────────────────────────────────────────────────
cmd("<leader>e", "<cmd>NvimTreeToggle<cr>", "文件树")
cmd("<leader>fi", function()
  require("dank.index").find()
end, "全盘找文件（本地索引缓存）")
cmd("<leader>fG", function()
  require("dank.search").global_files()
end, "全盘找文件（Everything）")
cmd("<leader>fd", function()
  require("dank.picker").dirs()
end, "跳到指定目录（模糊选）")
cmd("<leader>fD", function()
  require("dank.picker").input_dir()
end, "输入绝对路径跳目录")
cmd("<C-n>", "<cmd>NvimTreeToggle<cr>", "文件树")
-- 树开着就聚焦、没开就打开并聚焦（纯「跳过去」语义）
cmd("<leader>E", "<cmd>NvimTreeFocus<cr>", "跳到文件树")
cmd("<leader>x", "<cmd>bdelete<cr>", "关闭当前缓冲区")
cmd("<leader>ch", "<cmd>Telescope keymaps<cr>", "快捷键速查")
cmd("<leader>ide", function()
  require("dank.layout").ide()
end, "重建 IDE 布局")
cmd("<leader>t", function()
  require("toggleterm").toggle(20, nil, nil, "vertical")
end, "垂直终端")
cmd("<leader>T", function()
  require("toggleterm").toggle(0, nil, nil, "float")
end, "浮动终端")

-- 终端模式：C-x 回到普通模式（NvChad 习惯），Esc 也保留
map("t", "<C-x>", [[<C-\><C-n>]], { silent = true, desc = "终端回到普通模式" })

-- 终端模式里也能切窗口
for _, k in ipairs({ "h", "j", "k", "l" }) do
  map("t", "<C-" .. k .. ">", [[<C-\><C-n><C-w>]] .. k, { silent = true, desc = "终端切窗口" })
end

-- ── 查找（Telescope） ──────────────────────────────────────────────────
map("n", "<C-p>", function()
  require("dank.search").find_files()
end, { silent = true, desc = "查找文件（锁定项目根）" })
cmd("<leader>ff", function()
  require("dank.search").find_files()
end, "查找文件（锁定项目根）")
cmd("<leader>fg", "<cmd>Telescope live_grep<cr>", "全文搜索")
cmd("<leader>fr", "<cmd>Telescope oldfiles<cr>", "最近打开")
cmd("<leader>fb", "<cmd>Telescope buffers<cr>", "缓冲区列表")
cmd("<leader>fc", "<cmd>Telescope find_files cwd=~/.config/nvim<cr>", "编辑本配置")
cmd("<leader>fh", "<cmd>Telescope help_tags<cr>", "帮助文档")
cmd("<leader>fk", "<cmd>Telescope keymaps<cr>", "按键一览")
cmd("<leader>fs", "<cmd>Telescope lsp_document_symbols<cr>", "文档符号")
cmd("<leader>fS", "<cmd>Telescope lsp_dynamic_workspace_symbols<cr>", "全局符号")
cmd("<leader>ft", "<cmd>Telescope colorscheme<cr>", "切换配色")
cmd("<leader>fz", "<cmd>Telescope current_buffer_fuzzy_find<cr>", "在当前文件内搜索")
cmd("<leader>fa", function()
  require("dank.search").find_all()
end, "搜索全部文件（仍限项目根）")
cmd("<leader>gc", "<cmd>Telescope git_commits<cr>", "Git 提交记录")
cmd("<leader>gT", "<cmd>Telescope git_status<cr>", "Git 状态")

-- ── 缓冲区 ──────────────────────────────────────────────────────────────
map("n", "<Tab>", "<cmd>bnext<cr>", { silent = true, desc = "下一个缓冲区" })
map("n", "<S-Tab>", "<cmd>bprevious<cr>", { silent = true, desc = "上一个缓冲区" })
cmd("<leader>bd", "<cmd>bdelete<cr>", "关闭缓冲区")
cmd("<leader>bo", "<cmd>BufferLineCloseOthers<cr>", "关闭其他缓冲区")

-- ── 诊断 ────────────────────────────────────────────────────────────────
cmd("<leader>dd", function()
  vim.diagnostic.open_float({ border = "rounded", max_width = 60 })
end, "诊断详情")
cmd("<leader>dn", function()
  vim.diagnostic.jump({ count = 1, float = true })
end, "下一个诊断")
cmd("<leader>dp", function()
  vim.diagnostic.jump({ count = -1, float = true })
end, "上一个诊断")
cmd("<leader>dq", vim.diagnostic.setloclist, "诊断到 loclist")
cmd("<leader>dt", function()
  local on = vim.diagnostic.config().virtual_text
  vim.diagnostic.config({ virtual_text = not on })
end, "开关行内诊断")

map("n", "]d", function()
  vim.diagnostic.jump({ count = 1, float = true })
end, { silent = true, desc = "下一个诊断" })
map("n", "[d", function()
  vim.diagnostic.jump({ count = -1, float = true })
end, { silent = true, desc = "上一个诊断" })

-- ── 移动 / 编辑小工具 ───────────────────────────────────────────────────
map("n", "n", "nzzzv", { desc = "下一个匹配并居中" })
map("n", "N", "Nzzzv", { desc = "上一个匹配并居中" })
map("n", "Q", "<nop>", { desc = "禁用 Ex 模式" })

map("x", "J", ":m '>+1<cr>gv=gv", { silent = true, desc = "选区下移" })
map("x", "K", ":m '<-2<cr>gv=gv", { silent = true, desc = "选区上移" })
map("n", "<A-j>", ":m .+1<cr>==", { silent = true, desc = "当前行下移" })
map("n", "<A-k>", ":m .-2<cr>==", { silent = true, desc = "当前行上移" })
map("x", "<", "<gv", { silent = true, desc = "缩进保持选区" })
map("x", ">", ">gv", { silent = true, desc = "缩进保持选区" })

cmd("<leader>y", '"+y', "复制到系统剪贴板", { "n", "v" })
cmd("<leader>p", '"+p', "从系统剪贴板粘贴")
cmd("<leader>P", '"+P', "从系统剪贴板粘贴（前）")

-- ── 界面开关 ────────────────────────────────────────────────────────────
local function toggle(option, name)
  return function()
    vim.o[option] = not vim.o[option]
    vim.notify(name .. (vim.o[option] and " 开" or " 关"), vim.log.levels.INFO, { title = "界面" })
  end
end

cmd("<leader>un", toggle("number", "行号"), "开关行号")
cmd("<leader>ur", toggle("relativenumber", "相对行号"), "开关相对行号")
cmd("<leader>ul", toggle("list", "不可见字符"), "开关不可见字符")
cmd("<leader>uw", toggle("wrap", "换行"), "开关换行")
cmd("<leader>us", toggle("spell", "拼写检查"), "开关拼写")
cmd("<leader>uc", toggle("cursorline", "当前行高亮"), "开关当前行高亮")
cmd("<leader>ut", function()
  local on = not vim.g._transparent_toggle
  vim.g._transparent_toggle = on
  vim.api.nvim_set_hl(0, "Normal", { bg = on and p.none or p.bg0 })
  vim.g.neovide_opacity = on and 0.82 or 0.94
end, "通透模式")

-- ── 其他 ────────────────────────────────────────────────────────────────
cmd("<leader>cd", function()
  vim.notify(vim.fn.getcwd(), vim.log.levels.INFO, { title = "当前目录" })
end, "显示当前目录")
cmd("<leader>L", "<cmd>Lazy<cr>", "插件管理")
cmd("<leader>M", "<cmd>Mason<cr>", "LSP 安装器")
cmd("<leader>H", "<cmd>checkhealth<cr>", "体检")
