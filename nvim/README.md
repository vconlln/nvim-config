# Dank Aurora

Neovide / Neovim 配置。配色取自 **NvChad 的 base46 主题 `onedark`**（`#1e222a`
底色 + One Dark 十六色），语法映射也照抄 base46 的 `syntax` / `treesitter`
映射，所以代码观感和 NvChad 一致。

## 目录结构

```
~/.config/nvim
├── init.lua                 入口，只做装配
├── colors/dankaurora.lua    配色本体（零依赖手写，含 treesitter / LSP / 各插件高亮）
├── README.md
└── lua
    ├── config
    │   ├── options.lua      编辑器选项
    │   ├── keymaps.lua      按键
    │   ├── autocmds.lua     自动命令（copy 高亮、IME 切换、markdown 拼写…）
    │   ├── neovide.lua      Neovide 专属：透明/毛玻璃/粒子/缩放
    │   └── lazy.lua         lazy.nvim 引导
    ├── dank
    │   ├── palette.lua      调色板（改这里 = 换整套配色）
    │   ├── dashboard.lua    启动屏（手写，不依赖 alpha）
    │   ├── layout.lua       IDE 三栏布局
    │   ├── run.lua          F5 运行当前文件
    │   └── startup.lua      上次目录 / 目录参数启动
    ├── lualine/themes/dankaurora.lua
    └── plugins/*.lua        lazy 规格，按主题拆分
```

## 常用按键（leader = 空格）

| 按键 | 功能 |
| --- | --- |
| `<C-p>` / `空格 f f` | 查找文件 |
| `空格 f g` | 全文搜索 |
| `空格 f r` | 最近打开 |
| `空格 f c` | 编辑本配置 |
| `空格 e` | 文件树开关 |
| `空格 i d e` | 重建 IDE 三栏布局 |
| `空格 t` / `空格 T` | 垂直终端 / 浮动终端 |
| `<C-\>` | 浮动终端开关 |
| `F5` | 运行当前文件（python/c/cpp/js/ts/go/rust/sh/lua） |
| `空格 h/j/k/l` / `<C-h/j/k/l>` | 窗口间跳转 |
| `<C-n>` | 文件树开关 |
| `空格 x` | 关闭当前缓冲区 |
| `空格 f m` | 格式化文件（conform，clang-format/gofmt/rustfmt） |
| `空格 c h` | 快捷键速查（telescope keymaps） |
| `空格 f z` | 在当前文件内搜索 |
| `空格 f a` | 搜索全部文件（含隐藏/被忽略） |
| `空格 g c` / `空格 g T` | Git 提交记录 / 状态 |
| `空格 w m` | 当前窗口最大化 |
| `空格 s` / `空格 v` | 水平 / 垂直分屏 |
| `<Tab>` / `<S-Tab>` | 下一个 / 上一个缓冲区 |
| `空格 d d` | 诊断详情 |
| `空格 g p` / `g s` / `g r` | 预览 / 暂存 / 还原改动块 |
| `空格 u t` | 通透模式（透明 + 模糊） |
| `空格 u c` | 当前行高亮开关（默认关，见下） |
| `<C-=>` / `<C-->` / `<C-0>` | 界面放大 / 缩小 / 复位 |
| `g s a` / `g s d` | mini.surround 加 / 删环绕 |
| `空格 L` / `空格 M` / `空格 H` | 插件管理 / LSP 安装器 / 体检 |

## 文件树为什么用 nvim-tree

左侧常驻文件树用的是 **nvim-tree.lua**。实测（headless，同一仓库，冷启动首次打开）：

| 插件 | 加载+setup | 首次打开可见 | 形态 |
| --- | --- | --- | --- |
| nvim-tree | 7–11 ms | **47–70 ms**（中位 ~56） | 常驻侧栏树 |
| oil.nvim | 9–10 ms | 27–33 ms（中位 ~32） | 把目录当缓冲区编辑 |
| mini.files | 13–19 ms | 25–39 ms（中位 ~31） | 同 oil，浮窗 |

- **启动开销 0**：nvim-tree 在 `VeryLazy` 才加载（UI 出来后），不进启动关键路径（整体启动 22–23 ms）。
- **为什么不直接用 `cmd` 懒加载**：那样第一次按 `空格 e` 要现场加载插件，配合 Neovide 的分屏位移动画会觉得"卡一下"。现在改为 UI 起来后预加载，首次开树 48 ms（含建窗+渲染），之后 8 ms。
- **它不是最快打开的**（oil / mini.files 快一倍），但它们不是"树"：没有常驻侧栏、没有图标/git/诊断标记。
- 常驻树 + 图标 + git 状态 + 诊断 + 右键菜单这套需求下，nvim-tree 是功能最全、生态最成熟的选择；neo-tree 架构更新但更重，冷启动更慢。
- 想要极致轻量时可以用已装好的 oil：`空格 o` 或 `-`。

## 启动行为

- **不带参数**：左侧打开文件树 + 启动屏（按剩余宽度居中）。
- **带目录参数**（`neovide ~/项目`）：`cd` 到该目录，并摆好三栏布局：
  `[文件树 | 代码 | 终端]`（终端浮动键 `<C-\>` / `空格 T` 照旧）。
- **带文件参数**：打开文件，同时在左侧打开文件树。
- 退出时记住当前目录，下次启动回到那里。

## 启动屏

- 字：figlet **ANSI Shadow** 风格（实心块 █ + 1px 描边投影 ╔╗╚╝═║），文案 `Vc0n1Ln`，
  以静态字符串存在 `lua/dank/dashboard.lua` 顶部的 `header` 表里。
- 比例：启动屏默认 **不缩放**（`DASHBOARD_SCALE = 1.0`），和「打开文件后」的
  字号、树宽、排版完全一致。想让启动屏更震撼可以改 `dashboard.lua` 里这一个
  常量（1.15~1.2）；树宽会按比例自动折算，占屏比例保持 14.2% 不变。
- 配色：蓝→紫渐变（One Dark 的函数/关键字主色）。
- 换文案：`pyfiglet -f "ANSI Shadow" "你的文字"` 的输出按行替换 `header`；
  别用「逐字符 ×2」的方式放大——会把 ╗║ 叠成双影。

## 换配色

1. 编辑 `lua/dank/palette.lua` 里的颜色；
2. 重启，或 `:so ~/.config/nvim/colors/dankaurora.lua`。

lualine 主题、插件高亮、终端 ANSI 色、启动屏渐变都会跟着变，不用改别处。

## Neovide 层设置

- GUI 层：`~/.config/neovide/config.toml`（目前只放 `frame = "none"`，交给 niri 平铺）
- 动效/透明/光标粒子：`lua/config/neovide.lua`
- 窗口模糊：niri 规则 `~/.config/niri/rules.kdl` 里的 neovide 段（背景模糊 + 圆角）
- 主色调（DMS）改变后如需同步：改 `palette.lua` 的绿色系即可，不会自动跟随壁纸。

## 借鉴 NvChad 的优化

| 改动 | 原因 |
| --- | --- |
| 关闭 node/python3/perl/ruby provider | 省掉启动时的探测（provider 基本用不上） |
| 把 `~/.local/share/nvim/mason/bin` 加进 PATH | **修 bug**：mason 装的 pyright 之前根本不在 PATH，LSP 从没启动过 |
| `cursorlineopt = "number"` | 只高亮行号列，不铺整行底色；整行高亮会让行号列错位 |
| `signcolumn = "yes"` | 1 列足够，gutter 更窄 |
| `shortmess += sI` | 不显示 Neovim 启动介绍 |
| `whichwrap += <>[]hl` | h/l 到行首行尾自动换行 |
| nvim-tree 改 `cmd` 懒加载 | 只在开文件树时才加载 |
| 加 conform.nvim + `空格 f m` | 手动格式化，LSP 兜底；保存时不偷偷改文件 |
| 补 `<C-h/j/k/l>`、`<C-n>`、`空格 x`、`空格 c h` | NvChad 的肌肉记忆，两套键位并存 |

启动耗时（`nvim --startuptime`，headless）：**25–30 ms**。

## 几个刻意的取舍（踩坑记录）

1. **字体栈顺序**：`JetBrainsMono Nerd Font, Noto Sans CJK SC, Noto Color Emoji,
   CaskaydiaCove Nerd Font`。CaskaydiaCove **必须放最后**：这个版本的
   JetBrainsMono Nerd Font 虽然有方框/方块字形，但 Neovide 对“模糊宽度”字符
   取列表靠后的字体，顺序放错会让 ASCII 艺术、边框、缩进线错位。
2. **不用 noice.nvim**：Neovide 接管 `ext_messages` / `ext_cmdline`，
   noice 会直接拒绝工作并刷错误。命令行交给 Neovide 自己渲染，消息走
   nvim-notify 浮窗。
3. **`cursorlineopt` 只开 `number`**：`cursorline` 是开着的，但只高亮行号列。
   如果改成 `"number,line"`，光标行的行号列会错开两格（像多出一个色块）。
4. **`treesitter-context` 已移除**：它在文件首行会误渲染根节点，顶部多出一条
   重复行。
5. **布局里 nvim-tree 用延迟回调打开**：它的建窗是异步的，同步调用会被吞掉。
6. **放大字模不能用字符复制**：ANSI Shadow 的角（╗╔╝╚）复制两遍会叠成双影，
   要放大只能换字体或整体缩放。
7. **treesitter 解析器按需安装**：启动时不批量装（Windows 上批量装很容易在
   `uv.fs_rename` 这步撞 EPERM，因为 Windows 的 rename 不能覆盖已存在的目录）。
   打开文件时才装对应的那一个；`:DankParsers` 一次装全；
   `vim.g.dank_parsers_autoinstall = false` 关闭自动安装。
8. **guicursor 的闪烁参数必须用 `-`**：写成 `a:blinkwait600:...` 会被当成
   高亮组名，启动时刷 36 条 E5248 并卡在「按 ENTER 继续」。

## 跨平台

Linux / macOS / Windows 都能用：

- **字体**：`options.lua` 会按平台选中文/emoji 回退字体——Windows 用
  「微软雅黑 + Segoe UI Emoji」，其它平台用 Noto。
- **mason 的 bin 路径**：Windows 用 `;` 分隔，已自动处理。
- **F5 运行**：`dank/run.lua` 按平台补 `.exe`、换引号写法。
- **目录选择器**：`dank/picker.lua` 优先用 `fd`，没有就退回 Lua 递归——
  Windows 上的 `find.exe` 是「查找字符串」的另一个程序，不能调用。
- **Neovide 窗口**：Windows 用 `neovide/config.windows.toml`（`frame = "full"`），
  Linux/macOS 用 `config.toml`（`frame = "none"`）。

安装步骤见仓库根目录的 [README.md](../README.md)，上手教程见 [TUTORIAL.md](../TUTORIAL.md)。
