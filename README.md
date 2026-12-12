# nvim-config

Neovide + Neovim 配置。配色取自 **NvChad base46 的 `onedark`**，启动屏是 figlet
**ANSI Shadow** 风格的 `Vc0n1Ln`，左侧常驻文件树，启动屏之后自动三栏布局。

![启动屏](docs/dashboard.png)

![代码视图](docs/code.png)

![IDE 布局](docs/ide.png)

## 依赖

- Neovim ≥ 0.11（当前在 0.12.6 上开发）
- [Neovide](https://neovide.dev)（可选，非 GUI 也能跑）
- Nerd Font：`JetBrainsMono Nerd Font`、`CaskaydiaCove Nerd Font`、`Noto Sans CJK SC`
- `git`、`rg`（全文搜索）、`fd`（可选）、`tree-sitter` CLI + `gcc`（编译解析器）
- 语言服务器由 mason 自动安装（pyright / clangd / lua_ls）

## 安装

```bash
git clone https://github.com/vconlln/nvim-config.git ~/nvim-config

# 方式一：软链接（推荐，改配置直接改仓库）
ln -s ~/nvim-config/nvim ~/.config/nvim

# 方式二：直接拷贝
# cp -r ~/nvim-config/nvim ~/.config/nvim

mkdir -p ~/.config/neovide
cp ~/nvim-config/neovide/config.toml ~/.config/neovide/config.toml
```

或者直接跑 `./install.sh`（会先备份已有的 `~/.config/nvim`）。

首次启动会自动安装 lazy.nvim 及其插件；tree-sitter 解析器会在后台编译。

niri 用户可以把 `niri/neovide-rule.kdl` 追加到 `~/.config/niri/rules.kdl`，
得到无边框 + 背景模糊的毛玻璃窗口。

## 结构

```
nvim-config/
├── nvim/                     # → ~/.config/nvim
│   ├── init.lua              # 入口，只做装配
│   ├── colors/dankaurora.lua # 配色本体（语法映射照抄 base46）
│   ├── lazy-lock.json        # 插件版本锁
│   └── lua/
│       ├── config/           # options / keymaps / autocmds / neovide / lazy
│       ├── dank/             # palette / dashboard / layout / run / startup
│       ├── lualine/themes/
│       └── plugins/          # 按主题拆分的 lazy 规格
├── neovide/config.toml       # GUI 层设置（frame = none）
├── niri/neovide-rule.kdl     # 窗口规则（模糊 + 圆角）
└── docs/                     # 截图
```

## 按键速查（leader = 空格）

| 按键 | 功能 |
| --- | --- |
| `<C-p>` / `空格 f f` | 查找文件 |
| `空格 f g` | 全文搜索 |
| `空格 f z` / `空格 f a` | 当前文件内搜索 / 搜索全部文件 |
| `空格 e` / `<C-n>` | 文件树开关（左侧） |
| `空格 E` / `<C-h>` | 跳到文件树（开着则聚焦、关着则打开；`<C-h>` 是从代码窗往左切） |
| `空格 f d` | 跳到指定目录（模糊匹配任意子目录，回车 cd + 树根同步） |
| 树里 `S` / `f` / `<C-]>` / `-` | 按名搜索节点 / 实时过滤 / 设为根目录 / 返回上级 |
| `空格 i d e` | 重建三栏布局 `[树 \| 代码 \| 终端]` |
| `空格 c h` | 快捷键速查 |
| `空格 f m` | 格式化（conform，clang-format / gofmt / rustfmt） |
| `空格 x` | 关闭当前缓冲区 |
| `<Tab>` / `<S-Tab>` | 下一个 / 上一个缓冲区 |
| `<C-h/j/k/l>` 或 `空格 h/j/k/l` | 窗口间跳转 |
| `空格 u t` | 通透模式 |
| `<C-=>` / `<C-->` / `<C-0>` | 界面放大 / 缩小 / 复位 |

完整说明见 [nvim/README.md](nvim/README.md)。

## 换配色

所有颜色集中在一个文件：`nvim/lua/dank/palette.lua`。改那里 = 换整套
（语法、lualine、补全、文件树、终端 ANSI 色、启动屏渐变全部跟随）。

想换 base46 的其它主题：把该主题 `base_30` / `base_16` 的数值填进
`palette.lua` 即可。

## 几个坑（都踩过）

1. **字体栈顺序**：`JetBrainsMono Nerd Font, Noto Sans CJK SC, Noto Color Emoji,
   CaskaydiaCove Nerd Font`。CaskaydiaCove 必须放**最后**——Neovide 对"模糊宽度"
   字符取列表靠后的字体，顺序错了 ASCII 艺术/边框/缩进线会错位。
2. **`guicursor` 的闪烁参数必须用 `-`**：写成 `a:blinkwait600:...` 会被当成
   高亮组名，启动刷 36 条 `E5248` 并卡在「按 ENTER 继续」。
3. **mason 的 bin 要手动进 PATH**：否则 mason 装的 pyright 永远起不来。
4. **别用 noice.nvim**：Neovide 接管 `ext_messages` / `ext_cmdline`，noice 会直接罢工。
5. **放大 ANSI Shadow 不能用字符复制**：`╗╔╝╚` 复制两遍会叠成双影，
   启动屏是靠 `neovide_scale_factor` 整体放大（1.2），关闭时还原。
6. **文件树的诊断图标不能留空**：nvim-tree 的 `define_sign` 会先 `sign_undefine`
   再判断文本是否为空，空字符串会让 sign 被删掉，之后绘制就报
   `E155: 未知的 sign: NvimTreeDiagnosticErrorIcon`。给 error/warn/info/hint
   配上真实字形即可。
7. **左列别再塞终端**：nvim-tree 的窗口带 `winfixheight/winfixwidth`，
   同列分屏会被它顶回去，所以布局是 `[树 | 代码 | 终端]`。
