# Neovim 上手教程

> 面向从 VS Code / 鼠标编辑器转过来的人。按键**以本仓库配置为准**，不是 Neovim 默认值。
> 仓库：<https://github.com/vconlln/nvim-config>

## 目录

- [1. Neovim 是什么](#1-neovim-是什么) · 和 Vim / Neovide 的关系、心智模型
- [2. 模式](#2-模式) · 怎么进怎么出，第一天只记 5 个键
- [3. 移动](#3-移动) · 光标怎么跑得比鼠标快
- [4. 编辑](#4-编辑) · operator + motion、text object、寄存器、撤销
- [5. 搜索与替换](#5-搜索与替换) · `/`、`*`、`:%s///g`、live_grep
- [6. 多文件与布局](#6-多文件与布局) · buffer / window / tab、三栏布局
- [7. 快捷键全解](#7-快捷键全解) · 按场景分组的完整键位表
- [8. 文件与搜索](#8-文件与搜索) · telescope、文件树、oil
- [9. 代码智能](#9-代码智能) · LSP、诊断、补全、格式化、mason
- [10. Git](#10-git) · gitsigns 与 Telescope
- [11. 终端与运行](#11-终端与运行) · 浮动终端、F5、退出终端模式
- [12. 启动与目录](#12-启动与目录) · 启动屏、三种启动方式、缩放
- [13. 改配置](#13-改配置) · 目录结构、换色、加插件、改键、版本锁
- [14. 排错](#14-排错) · checkhealth、E5248、E155、LSP 不启动
- [15. 插件管理](#15-插件管理) · 安装 / 更新 / 重装 / 回滚
- [16. 附录](#16-附录) · 命令速查、7 天练习计划

## 1. Neovim 是什么

**Neovim** 是 Vim 的现代分支：同一套模态编辑语法，配置语言换成 Lua，内嵌 LSP 客户端、
Treesitter 和异步任务，可以做成 IDE。

**Neovide** 是 Neovim 的 GUI 前端（Rust 写的），不是另一个编辑器。它启动真的 `nvim`
进程、用 msgpack RPC 通信，只负责画像素：光标动画、毛玻璃、字体、整体缩放。行为永远是
Neovim 的行为。配置里用 `vim.g.neovide` 区分 GUI，`lua/config/neovide.lua` 只在 Neovide 里生效。

三层：配置在 `nvim/`（软链到 `~/.config/nvim`），GUI 层只有 `~/.config/neovide/config.toml`
的 `frame = "none"`，窗口模糊/圆角交给 `~/.config/niri/rules.kdl`。约 30 个插件，全 Lua，
`25–30 ms` 冷启动，没有 vim-plug 也没有 vimscript。

### 1.1 心智模型（记住这 4 条）

1. **leader = 空格**：高级功能都是 `空格 + 一到两个字母`；按空格停 250 ms，which-key 弹出
   全部分组（`f` 查找、`b` buffer、`d` 诊断、`w` 窗口、`u` 界面、`i` IDE、`g` git）。
2. **编辑是"动词 + 名词"**：`d` 删、`w` 一个词，`dw` 删个词，`ci(` 改括号里。
3. **三种容器**：buffer 是内存里的文件实例，window 是看 buffer 的视口，tab 是布局集合；
   VS Code 的"标签页"≈ bufferline 上的 buffer。
4. **一切皆插件且懒加载**：功能改 `lua/plugins/*.lua`，键改 `lua/config/keymaps.lua`，
   色改 `lua/dank/palette.lua`。

### 1.2 装起来

```bash
git clone https://github.com/vconlln/nvim-config.git ~/nvim-config
cd ~/nvim-config && ./install.sh        # 备份旧 ~/.config/nvim，再软链到仓库
mkdir -p ~/.config/neovide && cp ~/nvim-config/neovide/config.toml ~/.config/neovide/config.toml
```

依赖：Neovim ≥ 0.11（在 0.12.6 上开发）、Nerd Font（`JetBrainsMono Nerd Font`、`CaskaydiaCove Nerd Font`）、
`git`、`rg`、`fd`（可选）、`gcc` + `tree-sitter` CLI；语言服务器由 mason 首次启动静默安装（lua-language-server / pyright / clangd）。

Windows：跑 `install.ps1`——备份 + 目录联接 `%LOCALAPPDATA%\nvim` + 复制 `neovide/config.windows.toml`；
Windows 下 Neovide 用 `frame = "full"`，`none` 会让窗口没法拖动。

## 2. 模式

Vim 把按键当命令，同一个字母在不同状态下意思不同——换来的是普通模式不需要 Ctrl/Alt 组合键，才有 `daw`、`ci"`、`5dd` 这种一个动作改一片的语法。

| 模式 | 进去 | 光标 | 干什么 |
| --- | --- | --- | --- |
| Normal | `Esc` | 方块 | 移动、删、复制、按快捷键 |
| Insert | `i` `a` `o` `O` `I` `A` | 竖线 | 打字 |
| Visual | `v` 字符 / `V` 行 / `<C-v>` 块 | 反色 | 选一批再操作 |
| Command-line | `:` `/` `?` | 底部 | Ex 命令、搜索 |
| Terminal | `<C-\>` 开终端后自动进入 | 终端光标 | 跑命令，不能编辑文件 |
| Operator-pending | 按了 `d`/`c`/`y` 之后 | 方块 | 等一个 motion，如 `dw` |

```text
Normal ──i / a / o──▶ Insert ──Esc──▶ Normal
Normal ──v / V / <C-v>──▶ Visual ──Esc──▶ Normal
Normal ──: / ?──▶ Command-line ──Esc──▶ Normal
```

- `Esc` 永远回普通模式；本配置在普通模式把 `Esc` 映射成"清搜索高亮"，多按几下没副作用。
- `q` 不是退出，普通模式下 `q` 开始录宏；退出用 `空格 Q`（全部退出，丢未保存）或 `:q`。`Q` 被禁用。

### 2.1 第一天只记这 5 个键

| 键 | 作用 |
| --- | --- |
| `i` | 进插入模式开始打字 |
| `Esc` | 回普通模式 |
| `<C-s>` | 保存（n / i / v 都能按，不用先退出） |
| `<C-z>` | 撤销，`<C-S-z>` 重做 |
| `空格` | 停 250 ms，which-key 弹出所有组合 |

保命的再加两个：`/` 搜索、`dd` 删整行。第一天别一次学十个。

### 2.2 VS Code 对照

| VS Code | 这里 |
| --- | --- |
| `Ctrl+S` / `Ctrl+Z` / `Ctrl+Shift+Z` | `<C-s>` / `<C-z>` / `<C-S-z>` |
| `Ctrl+P` / `Ctrl+Shift+F` / `Ctrl+F` | `<C-p>` / `空格 f g` / `空格 f z` |
| `Ctrl+B` 侧栏 / `Ctrl+/` 注释 | `<C-n>`（或 `空格 e`）/ `<C-/>` |
| `F12` / `Shift+F12` / `F2` / `Shift+Alt+F` | `gd` / `grr` / `空格 r n` / `空格 f m` |
| `Ctrl`+反引号 开终端 / `Ctrl`+反斜杠 分屏 | `<C-\>`（或 `空格 t`）/ `空格 v` |
| `Ctrl+Tab` 切标签 / 鼠标拖选、点击、右键 | `<Tab>` / `<S-Tab>`；鼠标直接可用（`mouse=a`） |

## 3. 移动

| 键 | 动作 | 记法 |
| --- | --- | --- |
| `h` `j` `k` `l` | 左 下 上 右 | 基准位上 `j` 像下箭头 |
| `w` / `W` / `b` / `B` | 下 / 上一个词首（大写跳过标点） | word / back |
| `e` / `E` | 当前或下一个词尾 | end |
| `0` / `^` / `$` | 行首 / 第一个非空字符 / 行尾 | `$` 在正则里也是行尾 |
| `gg` / `G` | 文件头 / 文件尾 | `5gg`、`:42` 也行 |
| `{` / `}` | 上 / 下一段 | 跳函数块 |
| `%` | 跳到匹配的括号 | 停在 `(` `{` `[` 上按 |
| `f x` / `F x` | 右 / 左跳到字符 `x` | find |
| `t x` / `T x` | 跳到 `x` 前一个字符 | till |
| `;` / `,` | 重复 `f`/`t`，同向 / 反向 | 比一直按 `l` 快 |
| `<C-d>` / `<C-u>` | 下半页 / 上半页 | down / up |
| `<C-f>` / `<C-b>` / `<C-e>` / `<C-y>` | 整页 / 滚一行 | 看上下文 |
| `zz` / `zt` / `zb` | 光标行居中 / 顶 / 底 | `n` 自带 `zz` |
| `ma` / `'a` | 打标记 / 跳回 | mark |

`f` / `t` 图解（光标在行首）：

```text
let value = compute(alpha, beta);   ← 光标在行首的 l 上
fa → 跳到 value 里的 a；t( → "(" 前一个字符；; 重复往右，, 反向
```

本配置额外给的移动能力：

| 能力 | 说明 |
| --- | --- |
| `n` / `N` | 映射成 `nzzzv` / `Nzzzv`：跳匹配后居中，并展开所在折叠 |
| 相对行号 | 左侧显示到光标的距离，`5j` / `3k` 看行号就行，不用数 |
| `scrolloff = 10` / `whichwrap += <>[]hl` | 光标离边留 10 行；行首 `h` 跳上一行行尾 |
| `<A-j>` / `<A-k>` | 当前行下移 / 上移（视觉模式 `J` / `K`） |
| `]d` `[d` / `]h` `[h` | 下 / 上一个诊断、git 改动块 |
| beacon.nvim | 跳转超过 8 行会闪一下，提示光标去哪了 |

## 4. 编辑

### 4.1 operator + motion

格式 `[次数] operator [次数] motion`；operator 连按两次 = 作用于整行。

| operator | 作用 |
| --- | --- |
| `d` / `c` / `y` | 删除 / 删除并插入 / 复制 |
| `>` `<` / `=` | 缩进 / 自动缩进 |
| `g~` `gu` `gU` | 大小写切换 / 转小写 / 转大写 |
| `gq` | 按 `textwidth` 重排（注释、Markdown 好用） |
| `gc` | 注释（`gcc` 整行，`gc{motion}` 一片，Comment.nvim） |

```vim
dw / d$ / dd / 3dd     " 删一个词 / 删到行尾 / 删整行 / 删三行
dG / dgg / >j / gcc    " 删到文件尾、文件头 / 缩进一行 / 注释当前行
ciw / yap              " 改掉光标下的词（最常用）/ 复制一整段（含空行）
```

### 4.2 text object

`i` = inner（不含边界），`a` = around（含边界或空格）。

| 对象 | 选中什么 | 例子 |
| --- | --- | --- |
| `iw` / `aw` | 一个词 / 词加空格 | `ciw` 改词 |
| `i(` `i)` `ib` / `i[` `i{` `i<` | 对应括号内部 | `ci(` `di{` |
| `i"` / `i'`（反引号同理） | 引号内部 | `ci"` 改字符串 |
| `ip` / `ap` / `it` / `at` | 段 / 段加空行 / 标签内部 / 整个标签 | `dap` `cit` |
| `ii` `ai` / `aa` `ia`（mini.ai） | 同缩进级别的块 / 函数参数 | `dii` `cia` |

可以自由组合：`di(`、`ca{`、`yi"`、`v2i{`、`daa`；视觉模式下也生效（`vi(` 选中再 `d`）。

### 4.3 可视、寄存器、撤销

| 键 | 作用 |
| --- | --- |
| `v` / `V` / `<C-v>` | 字符 / 整行 / 块选择，再按退出；`o` 换端点，`gv` 重选上次 |
| `>` `<` / `J` `K` | 缩进（保持选区）/ 选区整体下移、上移 |
| `<C-v>` 后 `I` / `A` | 多行同时插入 / 追加（块编辑） |

`clipboard = "unnamedplus"`，`y` 默认进系统剪贴板；`空格 y` / `空格 p` 显式走 `+` 寄存器。

| 寄存器 | 内容 |
| --- | --- |
| `""` / `"0` | 默认 / 最近一次 yank（`d` 不覆盖） |
| `"1`–`"9` / `"a`–`"z` | 删除历史 / 命名（`"A` 追加） |
| `"+` `"*` / `"_` | 系统剪贴板 / 黑洞 |

`"+yiw` 复制词到系统剪贴板、`"+p` 粘贴、`yyp` 复制本行到下面、`ddp` 交换两行、`"ayy` 进 a 寄存器。

| 键 | 作用 |
| --- | --- |
| `u` / `<C-z>` / `<C-r>` / `<C-S-z>` | 撤销 / 重做（`<C-z>` 是映射，n、v 都行） |
| `.` / `;` `,` / `&` / `@:` | 重复上次修改 / `f`、`t` / `:s` / Ex 命令 |
| `q a` … `q` / `@a` | 录宏 / 放宏 |

`undofile = true`，撤销历史写盘（`stdpath("state")/undo`），重启还能 `u`；`undolevels = 10000`，
没有 swapfile，崩溃不留 `.swp`。复制时 `TextYankPost` 会闪 160 ms 高亮，那是"拿到了"的确认。

小工具：`g s a` + motion/选区加环绕（`gsaiw"`）、`g s d` + 字符删（`gsd"`）、`g s r` 换
（`gsr")`）、`g s f` 跳过去；mini.pairs 自动补括号引号，回车不续注释（`formatoptions -= o`）。

## 5. 搜索与替换

| 键 / 命令 | 作用 |
| --- | --- |
| `/pattern` / `?pattern` | 向下 / 向上搜，回车跳第一个，`n` `N` 前后 |
| `*` / `#` | 搜光标下的词（向下 / 向上），不用打字 |
| `n` / `N` | `nzzzv` / `Nzzzv`：跳过去并居中 |
| `:%s/旧/新/g`（`gc` 逐个确认）/ `:'<,'>s/旧/新/g` | 全文件替换 / 只替换视觉选区 |

选项：`ignorecase` + `smartcase`（全小写不敏感，带大写就敏感）、`incsearch`（边输边跳）、
`hlsearch`（高亮全部）、`inccommand = "split"`（敲替换命令时实时分屏预览）。

| 正则写法 | 含义 |
| --- | --- |
| `\v` | very magic，后面 `()` `{}` `+` 都不用转义，推荐每个替换都加 |
| `\<` `\>` / `\d` `\w` `\s` | 词边界 / 数字、词字符、空白 |
| `\(` `\)` `\1` / `\{-}` / `\zs` `\ze` | 分组、反向引用 / 非贪婪 / 只替换中间那截 |

```vim
:%s/foo/bar/gc                 " 全文件，每次确认 y/n/a/q/l
:%s/\v(\w+)\.(\w+)/\2.\1/g     " a.b → b.a
```

跨文件三条路：`空格 f g`（live_grep，带 `--hidden --smart-case`，`<C-q>` 把结果塞进
quickfix）；`:vimgrep /\vpat/gj **/*.lua` 后 `:copen`，`:cn` / `:cp` 跳（`空格 d q` 的
loclist 用 `:lopen`）；`空格 f z` 只在当前 buffer 模糊搜。

## 6. 多文件与布局

| 概念 | 是什么 | 操作 |
| --- | --- | --- |
| buffer | 文件在内存里的实例，可以开几十个不显示 | `<Tab>` / `<S-Tab>`、`空格 f b` |
| window | 看某个 buffer 的视口，可多个并存 | `<C-h/j/k/l>`、`空格 s` / `空格 v` |
| tab / bufferline | tab 是一组 window 的布局；bufferline 是顶部标签栏 | `:tabnew` `gt` `gT` / 鼠标点、`空格 b p` |

`:ls` 列 buffer，`:b 名字`（Tab 补全）切，`空格 x` / `空格 b d` 关掉当前 buffer（文件还在磁盘），
`空格 b o` 只留当前，`<C-w>o` 只留当前窗口。关窗口 ≠ 关文件。

`空格 i d e` 重建三栏布局（带目录参数启动时自动摆好）：

```text
┌──────────────┬──────────────────────┬────────────┐
│   文件树     │        代码          │   终端     │
│  (nvim-tree) │     (当前 buffer)    │(:terminal) │
└──────────────┴──────────────────────┴────────────┘
     32 列              自适应               70 列
```

宽度在 `lua/dank/layout.lua` 顶部（`TREE_WIDTH` / `RIGHT_TERM_WIDTH`）。左列**不能**再塞
终端：nvim-tree 的窗口带 `winfixwidth`，同列分屏会被顶回去。重建前会检查未保存 buffer，
有就只弹提示。`空格 w m` 最大化当前窗口，`空格 w =` 均分，`空格 w -/+` 高度，`空格 w ,/.` 宽度。

## 7. 快捷键全解

`<leader>` = 空格。所有映射都带 `desc`，which-key 里能看到中文说明；`空格 c h` 随时弹完整
键位表。

### 7.1 文件与搜索

| 键 | 作用 |
| --- | --- |
| `<C-p>` / `空格 f f` | 查找文件（含隐藏） |
| `空格 f g` / `空格 f a` | 全文搜索 / 搜全部文件（含 gitignore、隐藏） |
| `空格 f r` / `空格 f b` | 最近打开 / buffer 列表（`<C-d>` 删） |
| `空格 f c` | 编辑本配置（在 `~/.config/nvim` 里找文件） |
| `空格 f h` / `空格 f k` | 帮助文档 / 按键一览 |
| `空格 f s` / `空格 f S` | 文档符号 / 全工程符号 |
| `空格 f t` / `空格 f z` | 切换配色（带预览）/ 当前文件内模糊搜索 |
| `空格 f d` / `空格 f D` | 跳目录：模糊选 / 输入路径 |
| `空格 f G` | 全盘找文件（Windows + Everything，毫秒级） |
| `空格 f i` | 全盘找文件（读本地索引缓存） |

### 7.2 窗口

| 键 | 作用 |
| --- | --- |
| `<C-h/j/k/l>` 或 `空格 h/j/k/l`（也可 `空格 <方向键>`） | 窗口间跳转 |
| `空格 s` / `空格 v` | 水平分屏（`:new`）/ 垂直分屏（`:vnew`） |
| `空格 w m` / `空格 w =` | 最大化切换 / 均分 |
| `空格 w -` `+` / `空格 w ,` `.` | 高度 ∓4 / 宽度 ∓4 |
| `空格 q` / `空格 Q`（或 `空格 q q`） | 关窗口 / 强制退出全部（丢未保存） |
| `空格 e` / `<C-n>` / `空格 E` | 文件树开关 / 同左 / 跳到文件树 |

### 7.3 缓冲区与编辑

| 键 | 作用 |
| --- | --- |
| `<Tab>` / `<S-Tab>` / `空格 b 1`–`4` | 下 / 上一个 buffer、跳到第 1–4 个标签 |
| `空格 x` / `空格 b d` / `空格 b o` / `空格 b p` | 关 buffer / 同上 / 关其他 / 固定标签 |
| `<C-s>` | 保存（n / i / v） |
| `<C-z>` / `<C-S-z>` | 撤销 / 重做 |
| `<C-/>` / `空格 /` | 注释当前行或选区 |
| `空格 y` / `空格 p` / `空格 P` | 复制到系统剪贴板 / 粘贴 / 前粘贴 |
| `<A-j>` / `<A-k>` | 当前行下移 / 上移 |
| `g s a` / `g s d` / `g s r` | 加 / 删 / 换环绕 |

### 7.4 代码智能

| 键 | 作用 |
| --- | --- |
| `g d` / `g D` | 跳定义 / 声明 |
| `g r t` / `g r r` / `g r i` | 类型定义 / 引用 / 实现 |
| `K` / `空格 l h` | 悬停文档 / inlay hint 开关 |
| `空格 r n` 或 `<F2>` / `空格 c a` | 重命名（跨文件）/ 代码操作（n、v） |
| `]d` `[d` / `空格 d n` `d p` | 下 / 上一个诊断 |
| `空格 d d` / `d q` / `d t` | 诊断详情 / 进 loclist / 开关行内文字 |
| `空格 f m` | 格式化（conform，n、v） |

### 7.5 Git 与终端

| 键 | 作用 |
| --- | --- |
| `]h` `[h` | 下 / 上一个改动块 |
| `空格 g s` / `g r` / `g p` | 暂存 / 还原 / 预览改动块 |
| `空格 g S` / `g d` | 暂存整个文件 / 与工作区 diff |
| `空格 g b` / `g t` | 当前行 blame / 行尾 blame 开关 |
| `空格 g c` / `g T` | 提交记录 / 状态（Telescope） |
| `<C-\>` / `空格 t` / `空格 T` | 浮动终端 / 垂直终端（宽 20）/ 浮动终端（`F5` 运行当前文件） |
| 终端里 `<C-x>` 或 `Esc` / `<C-h/j/k/l>` | 回普通模式 / 切窗口 |

### 7.6 界面与杂项

| 键 | 作用 |
| --- | --- |
| `空格 u n` / `u r` | 行号 / 相对行号 |
| `空格 u l` / `u w` | 不可见字符 / 自动换行 |
| `空格 u s` / `u c` | 拼写 / 当前行高亮 |
| `空格 u t` | 通透模式（透明 + 依赖 niri 的模糊） |
| `<C-=>` `<C-->` `<C-0>` | 放大 / 缩小 / 复位（0.5–2.5 倍） |
| `空格 c d` / `空格 n d` / `空格 L` / `空格 M` / `空格 H` | 当前目录 / 清通知 / Lazy / Mason / checkhealth |

### 7.7 命令行补全

输入 `:` 之后**不用手打全名**——开始打字就会弹出候选（nvim-cmp + cmp-cmdline）：

| 键 | 作用 |
| --- | --- |
| `<Tab>` / `<C-n>` | 下一个候选 |
| `<S-Tab>` / `<C-p>` | 上一个候选 |
| `<Enter>` | 直接执行你已输入的命令（不会替你选中候选） |
| `<C-e>` | 关掉补全 |

`/` 和 `?` 搜索时同样会补全**当前缓冲区里的内容**（cmp-buffer 源）。

命令行里 `Tab` 也保留了原生补全：`wildoptions=pum,fuzzy` —— 弹窗显示、模糊匹配、大小写不敏感。

## 8. 文件与搜索

Telescope 是主入口：打开后在 insert 模式，`<C-j>` / `<C-k>` 上下选，回车打开，`<Esc>` 关；
normal 模式下 `j` / `k` / `q` 也能用，`<C-q>` 把结果全送进 quickfix。

| picker | 键 | 说明 |
| --- | --- | --- |
| find_files | `空格 f f` | `hidden = true`，忽略 `.git`、`node_modules`、`target/` |
| live_grep | `空格 f g` | rg 全量搜，带 `--hidden --smart-case` |
| oldfiles / buffers | `空格 f r` / `空格 f b` | 最近打开（含本次会话）/ 按使用时间排序 |
| help_tags / keymaps | `空格 f h` / `空格 f k` | 下拉样式（dropdown） |
| document / workspace symbols | `空格 f s` / `空格 f S` | 当前文件大纲 / 全工程符号 |

`空格 f d` 优先用 `fd` 枚举子目录，没有就退回 Lua 递归（不用 `find`——Windows 的 `find.exe` 是
另一个程序），选中回车后 `cd` 过去、树根同步；`空格 f D` 是带目录补全的输入框，适合跳到项目外面。

文件树（nvim-tree）按键：

| 键 | 作用 |
| --- | --- |
| `<CR>` / `o` | 打开文件或展开目录 |
| `S` / `f` / `F` | 按名搜索节点 / 实时过滤 / 清空过滤 |
| `<C-]>` / `-` | 设为树根（cd 过去）/ 返回上一级 |
| `q` / `g?` | 关闭文件树 / 键位帮助（旧版是 `?`） |
| `a` / `d` / `r` / `c` `x` `p` / `R` | 新建 / 删除（进回收站）/ 重命名 / 复制剪切粘贴 / 刷新 |
| 右键 | 新建文件、新建文件夹、重命名、删除 菜单 |

树里还显示 git 状态（`✓` 已暂存、`✗` 未暂存、`★` 未跟踪）和 LSP 诊断图标，开着
`update_focused_file`，切 buffer 时自动定位。

oil 是另一种玩法：`-` 或 `空格 o` 打开，把目录渲染成 buffer，改文件名就是改文本，`:w` 生效，
批量重命名比树里快。里面 `<CR>` 进目录、`-` 上一级、`_` 当前目录、`g.` 显隐藏、`g?` 帮助。
注意 `-` 的两副身份：树窗口里是"上一级"，代码窗口里是打开 oil。

### 8.5 搜索太慢怎么办

`<C-p>` / `空格 f f` 走的是 telescope 的 `find_files`，底层命令由
`lua/dank/search.lua` 选：**fd → rg --files → 兜底**。

同一台机器实测（家目录，171 万文件）：

| 命令 | 耗时 | 说明 |
| --- | --- | --- |
| `find . -type f` | 11.7 s | 最慢，没有 fd/rg 时的兜底 |
| `rg --files` | 0.05 s | 走 .gitignore，只 10 万文件 |

自检：

```vim
:DankSearch
```

会显示后端、文件数、耗时和实际执行的命令。没有 fd/rg 就装：

```bash
# Arch / Debian / macOS / Windows
sudo pacman -S fd ripgrep
sudo apt install fd-find ripgrep
brew install fd ripgrep
winget install sharkdp.fd; winget install BurntSushi.ripgrep.MSVC
```

已经内置排除：`.git`、`.local`、`.cache`、`node_modules`、`dist`、`build`、`target`、
`__pycache__`、`.venv`、`AppData`、`.cargo`、`.rustup`、`.npm`、`.gradle`、`.m2`…（在
`dank/search.lua` 的 `EXCLUDES` 里加就行）。

**全盘搜索（Windows + Everything）**

编辑器和 Neovide 都**没有文件索引**；Everything 的速度来自 NTFS 的 MFT/USN 索引，属于
操作系统能力。在 nvim 里想有同样体验，就接它的命令行 `es.exe`：

1. 装 Everything：`winget install voidtools.Everything`
2. `es.exe` 在安装目录里（默认 `C:\Program Files\Everything\es.exe`），加进 PATH，
   或者配置 `vim.g.dank_es_exe = "完整路径"`
3. `空格 f G`（`:DankFindGlobal`）→ 全盘毫秒级找文件

两种搜索的分工：

| 场景 | 命令 | 说明 |
| --- | --- | --- |
| 项目内 | `rg --files` | 尊重 `.gitignore`，约 15 ms，结果干净 |
| 全盘 | `es.exe` | 毫秒级，但不认 gitignore，靠内置过滤挡 node_modules/AppData |

**本地索引（不装 Everything 也能全盘毫秒级）**

```vim
:DankIndexBuild D:/code    " 扫一次，把文件清单写进 stdpath("cache")/dank-index.txt
:DankIndexInfo             " 缓存条数 / 大小 / 生成时间
空格 f i 或 :DankIndex     " 从缓存里模糊搜
:DankIndexClear            " 清缓存
```

为什么不能像 Everything 那样「读索引」：读 NTFS 的 MFT 需要管理员权限打开卷设备
（`\\.\C:`）并解析 NTFS 的二进制结构（fixup、属性、runlist……），Everything 为此装了一个
SYSTEM 常驻服务；Neovim 插件做不到这件事，只能「扫一次 + 查缓存」。实测 11k 条读入 5.6 ms，
11 万条大约几十毫秒。缺点是不会自动跟随文件变化，新增文件后重跑 `:DankIndexBuild`。

**搜索范围现在自动锁到项目根**（认 `.git` / `package.json` / `go.mod` / `pyproject.toml` /
`Cargo.toml` / `Makefile` / `CMakeLists.txt`）：在 `proj/packages/foo` 里按 `<C-p>`，实际搜的是
`proj` 整个仓库，而不是你碰巧所在的子目录，更不是家目录。

已经排除的大户（在 `dank/search.lua` 的 `EXCLUDES` 里追加即可）：

```text
.git  .local  .cache  node_modules  dist  build  target  __pycache__
.venv  venv  AppData  .cargo  .rustup  .npm  .pnpm-store  .gradle  .m2  .vscode
Windows  Program Files  Program Files (x86)  ProgramData  $RECYCLE.BIN
System Volume Information  OneDrive  anaconda3  miniconda3  .conda  .android  .nuget
```

其它会让搜索变慢的因素：

1. **cwd 在家目录**：家目录几十万文件，正常项目只有几千；先在项目根目录再搜。
2. **Windows Defender**：对 `%USERPROFILE%` 做实时扫描会拖慢所有文件枚举，
   可以给项目目录加排除项。
3. **网络盘 / WSL 跨盘访问**：`\wsl$` 或映射盘上的文件遍历会非常慢，配置放本地。
4. **几 TB 的磁盘**：别在盘根/家目录开 neovide，用 `neovide D:\code\项目` 按项目启动；
   给项目目录加 Defender 排除项；需要全盘搜索时用 [Everything](https://www.voidtools.com/)
   （它的索引是 NTFS 层级的，毫秒级），本配置默认不接它，避免绕过项目范围。

## 9. 代码智能

**LSP** 是编辑器和独立语言服务器进程之间的协议：服务器读项目，提供定义跳转、引用、补全、
诊断、重命名。Neovim 0.11 起内置客户端，本配置用 `vim.lsp.config` + `vim.lsp.enable` 启用三个：

| 服务器 | 语言 | 配置要点 |
| --- | --- | --- |
| `lua_ls` | Lua | `LuaJIT` runtime、`vim` 全局、读 nvim 运行时做库 |
| `pyright` | Python | `typeCheckingMode = "basic"`，只诊断打开的文件 |
| `clangd` | C / C++ | `--background-index --clang-tidy --header-insertion=iwyu` |

三者由 mason 首次启动静默安装，`options.lua` 把 `~/.local/share/nvim/mason/bin` 加进了
PATH——不加的话 pyright 永远起不来（踩过的坑）。状态栏里显示当前 buffer 连上的服务器名
（lualine 的 `lsp_clients`），没有名字就是没连上，查 14.3。语义高亮被主动关掉
（`semanticTokensProvider = nil`），配色统一交给 Treesitter，避免两套打架。

键位在 7.4：`gd` / `gD` / `grt` / `grr` / `gri` 跳转，`K` 悬停文档，`空格 r n`（或 `<F2>`）重命名，
`空格 c a` 代码操作，`空格 l h` 开关 inlay hint。

诊断：signcolumn 图标（`󰅚` error、`󰀪` warn、`󰋽` info、`󰌶` hint）+ 行尾 `●` + 下划线。
`]d` / `[d` 跳诊断并弹浮窗，`空格 d d` 看详情，`空格 d q` 全进 loclist（`:lopen`），
`空格 d t` 开关行内文字。`update_in_insert = false`，打字时不刷新。

补全（nvim-cmp）：`<C-Space>` 手动触发、`<Tab>` / `<S-Tab>` 选候选（同时插入文本）、`<CR>` 确认、
`<C-e>` 取消、`<C-b>` / `<C-f>` 滚文档。

来源优先级：`nvim_lsp`(1000) → `luasnip`(750) → `buffer`(500，≥3 字符) → `path`(250)；
图标来自 lspkind，菜单和文档都是圆角，还有 ghost text，snippet 来自 friendly-snippets。

格式化：`空格 f m` 调 conform，按文件类型找 formatter（c/cpp `clang_format`、go `gofmt`、rust
`rustfmt`），没有就回退 LSP。`format_on_save = false`，保存不会偷偷改文件；没反应用
`:ConformInfo` 看命中了什么（多半是 formatter 二进制没装）。

Treesitter 负责高亮、缩进、折叠（`foldmethod = expr` + `foldexpr`），解析器清单在
`lua/plugins/treesitter.lua` 顶部（约 24 个语言），首次启动后台编译，`:TSUpdate` 手动更新。
mason 是二进制安装器：`空格 M` 打开面板，`i` 安装光标下的包。

## 10. Git

gitsigns 在 signcolumn 显示改动（`▎`），不抢行号列；映射都是 buffer-local，只在 git 仓库的文件上生效。

| 键 | 作用 |
| --- | --- |
| `]h` / `[h` | 下 / 上一个改动块 |
| `空格 g p` / `g s` / `g r` / `g S` / `g d` | 预览 / 暂存 / 还原 / 暂存整个文件 / 与工作区 diff |
| `空格 g b` / `g t` | 当前行完整 blame / 行尾 blame 开关 |
| `空格 g c` / `空格 g T` | 提交记录 / 状态（Telescope，回车看 diff） |

没有内置 lazygit，需要就自己加插件（见第 13 节）。

## 11. 终端与运行

终端由 toggleterm 提供，就是一个普通 buffer：能切窗口、滚动、复制。

| 键 | 作用 |
| --- | --- |
| `<C-\>` | 浮动终端开关（普通模式和终端模式都能按） |
| `空格 t` / `空格 T` | 垂直终端（宽 20，贴右）/ 浮动终端（自适应全屏） |
| `<C-x>` / `Esc` / `<C-h/j/k/l>`（终端里） | 回普通模式（映射成 `<C-\><C-n>`）/ 切窗口 |

`F5` 运行当前文件：先自动 `:write`，再在浮动终端里 `clear` + 执行，结束进插入模式。

| filetype | 命令 |
| --- | --- |
| python / javascript / typescript | `python3 <file>` / `node <file>` / `npx tsx <file>` |
| c / cpp | `gcc <file> -o <stem> && ./<stem>` / `g++ <file> -std=c++17 ...` |
| go / rust / sh / lua | `go run <file>` / `cargo run`（跑当前目录 Cargo 项目）/ `bash <file>` / `lua <file>` |

没保存成文件、或 filetype 不在表里，会弹通知说缺什么。命令用绝对路径，终端 cwd 不影响结果；Windows
上自动换成 `python`、编译产物带 `.exe`、路径带空格自动加引号。命令表在 `lua/dank/run.lua` 的
`commands` 里，加语言就往里加一条。

## 12. 启动与目录

| 启动方式 | 行为 |
| --- | --- |
| `neovide`（无参数） | 左侧文件树 + 启动屏；退出时记住当前目录 |
| `neovide ~/项目` | `cd` 过去，200 ms 后自动摆好三栏 IDE 布局，不显示启动屏 |
| `neovide file.py` | 打开文件，250 ms 后补上左侧文件树 |

上次目录存在 `stdpath("state")/last_dir`，退出时写入，下次 `cd` 回去（`lua/dank/startup.lua`）；`空格 c d` 随时看 workdir。

启动屏按键：`f` 查找文件、`r` 最近打开、`g` 全文搜索、`n` 新建、`e` 文件树、`c` 编辑配置、
`q` 退出、`L` Lazy、`?` 键位表、`<CR>` 等同 `f`。

- 文案是 figlet `ANSI Shadow` 的 `Vc0n1Ln`，在 `lua/dank/dashboard.lua` 顶部的 `header` 表里。换文案：
  `pyfiglet -f "ANSI Shadow" "你的字"` 按行替换；别用"逐字符复制两遍"放大，`╗╔╝╚` 会叠成双影。
- **缩放**在同一文件第 17 行 `local DASHBOARD_SCALE = 1.0`，改成 `1.15`–`1.2` 让启动屏更大（只影响
  Neovide，靠 `neovide_scale_factor` 整体放大，关闭时还原）；树宽 `TREE_COLS = 32` 会按比例折算，
  占屏比例不变。默认 1.0 是刻意的：和打开文件后的字号、树宽完全一致，切换不跳。

## 13. 改配置

```text
nvim/
├── init.lua                  入口，只做装配（leader、options、colorscheme、lazy）
├── colors/dankaurora.lua     配色本体（语法 / treesitter / LSP / 插件高亮）
├── lazy-lock.json            插件版本锁
└── lua/
    ├── config/               options / keymaps / autocmds / neovide / lazy
    ├── dank/                 palette / dashboard / layout / picker / run / startup
    └── plugins/*.lua         lazy 规格，按主题拆分
```

| 想改什么 | 改哪里 |
| --- | --- |
| 键位 | `lua/config/keymaps.lua`（`map()` 已封装 silent + desc） |
| 缩进、行号、搜索行为 | `lua/config/options.lua` |
| 颜色 | `lua/dank/palette.lua` |
| 插件增删 | `lua/plugins/*.lua`（新建文件也会被 `{ import = "plugins" }` 收） |
| 启动屏文案 / 缩放 / 三栏宽度 | `lua/dank/dashboard.lua` / `lua/dank/layout.lua` 顶部常量 |
| 语言服务器 / Neovide 动效 | `lua/plugins/lsp.lua` / `lua/config/neovide.lua` |

**换配色**：`palette.lua` 是一个 Lua table，`bg0`–`bg4`、`border`、`comment`、`fg*` 管界面
层次，`red`/`green`/`blue`/`purple`… 管语法（对应 base46 的 base_16）。改一个值（比如
`green = "#7fd88f"`），语法、lualine、补全菜单、文件树、终端 ANSI 色、启动屏渐变全部跟着变，
因为它们都从这张表读。改完 `:so ~/.config/nvim/colors/dankaurora.lua` 立即生效，或重启；
想换 base46 其它主题，把那个主题的 `base_30` / `base_16` 数值填进来即可。

**加插件**：在 `lua/plugins/` 新建文件，返回 lazy spec。能懒加载就懒加载（`cmd` / `event` /
`keys`），`desc` 一定写（which-key 靠它），优先 `opts`，需要额外高亮才写 `config`；加完
`空格 L` 按 `S` 同步。

```lua
-- lua/plugins/lazygit.lua
return { { "kdheepak/lazygit.nvim", cmd = "Lazygit",
  keys = { { "<leader>gg", "<cmd>Lazygit<cr>", desc = "lazygit" } } } }
```

**改键**：改 `lua/config/keymaps.lua`，改完重启。`vim.g.mapleader = " "` 必须写在任何映射
之前，所以它待在 `init.lua` 第一段。

```lua
vim.keymap.set("n", "<leader>tt", function() vim.notify("hello", vim.log.levels.INFO, { title = "测试" }) end,
  { silent = true, desc = "测试通知" })
```

**lazy-lock.json** 是版本锁：每个插件锁到一个 commit。作用是回滚（`:Lazy restore`）、复现（别人
clone 装出一模一样的环境）、审计（diff 里看得见升级）。`:Lazy update` 更新并改写它，提交它 = 记录
这次升级；`:Lazy sync` = install + update + clean；`checker.enabled = false`，不会自动提示更新。

## 14. 排错

按顺序查，90% 的问题三步定位：`空格 H`（`:checkhealth`）看红字 → `:messages` 看历史报错
（`:messages clear` 清屏）→ `空格 L`（`:Lazy`）看插件是否装全，`:Lazy log` 看日志、
`:Lazy profile` 看启动耗时。

### 14.1 E5248：启动刷一屏错误

报 `E5248: Invalid character in option`，只在 Neovide 里出现，是 `guicursor` 的闪烁参数写错了。
`options.lua` 里必须是 `n-v-c:block-blinkwait600-blinkon500-blinkoff400` 这种**用 `-` 连接**的
形式；写成 `a:blinkwait600:...` 会被当成高亮组名，刷 36 条 E5248 并卡在"按 ENTER 继续"。

### 14.2 E155：未知的 sign

报 `E155: Unknown sign: NvimTreeDiagnosticErrorIcon`，来自 nvim-tree 的 `diagnostics.icons`。
`define_sign` 会先 `sign_undefine` 再判空，图标**不能是空字符串**——空了 sign 就被删，下次绘制
直接报 E155。给 error/warn/info/hint 都配真实字形（本配置 `󰅚 󰀪 󰋽 󰌶`）。

### 14.3 LSP 不启动 / 没有补全

```vim
:checkhealth vim.lsp                     " 有没有 client、有没有报错
:lua =vim.lsp.get_clients({bufnr = 0})   " 当前 buffer 连了谁
:set filetype?                           " 识别错没（python3 要 ft=python）
:echo exepath('pyright-langserver')      " 空 = 不在 PATH
```

常见原因：① mason 的二进制不在 PATH（`options.lua` 已补，别删那行）；② 文件没保存或没有
项目根；③ 服务器还在下载，`空格 M` 看进度；④ `:Mason` 显示 installed 但 `exepath` 为空
→ 重启 Neovide 让 PATH 生效。

### 14.4 按键没反应 / 启动慢 / 配置改坏

```vim
:verbose nmap <leader>e   " 谁最后绑定的
:map <C-n>                " 三种模式下的绑定
```

多数"没反应"是 buffer-local 覆盖：终端、nvim-tree、Telescope 各有自己的映射，先 `Esc` 回
普通模式再按。启动慢用 `nvim --startuptime /tmp/st.log +q` 再 `sort -k2 -nr /tmp/st.log |
head -20`（正常 25–30 ms，变慢多半是插件没懒加载）。配置改坏了直接回滚，因为 `~/.config/nvim`
是软链：`git -C ~/nvim-config checkout -- nvim/lua/config/keymaps.lua`。`install.sh` 每次安装
会把旧配置备份成 `.bak-<时间戳>`；整体旧备份在 `~/.config/.neovide-rebuild-backup-<时间戳>/`。

- 中文/边框错位：`guifont` 里 `CaskaydiaCove` 必须放最后（Neovide 对"模糊宽度"字符取列表靠后的
  字体），`linespace` 保持 0；Windows 用 `Microsoft YaHei` / `Segoe UI Emoji` 兜底（见 `options.lua`）。
  顺序错了 ASCII 艺术、边框、缩进线会歪，状态栏会被挤出屏幕。

## 15. 插件管理

这套配置的插件由 **lazy.nvim** 管理：清单在 `nvim/lua/plugins/*.lua`，版本锁在
`nvim/lazy-lock.json`。日常只需要记一个命令：`:Lazy`。

### 15.1 管理界面

`:Lazy` 打开插件列表，界面里的键：

| 键 | 作用 |
| --- | --- |
| `I` / `i` | 安装所有缺失的插件 / 安装光标下的那个 |
| `U` / `u` | 更新全部 / 更新光标下的那个 |
| `S` | **sync**：安装 + 清理 + 更新，一条龙 |
| `C` / `c` | 检查更新（只 `git fetch`，不安装） |
| `X` / `x` | 清理不再需要的插件 / **删除光标下的插件** |
| `R` / `r` | 按 lock 文件还原全部 / 还原光标下的那个 |
| `L` / `gl` | 最近更新日志 |
| `P` | 性能分析：谁在拖慢启动 |
| `<CR>` | 插件详情（commit、依赖、加载耗时） |
| `K` | 悬浮说明 |
| `d` | diff：这个插件改了什么 |
| `q` / `?` | 关闭 / 界面内帮助 |

### 15.2 三种「重装」

**A. 只重装某一个插件**（最常用）

1. `:Lazy`
2. 光标移到目标插件
3. 按 `x` 删掉它（真的会删目录）
4. 按 `i` 重新装

**B. 按 lock 文件还原**（升级后崩了就用这个）

```vim
:Lazy restore
```

会把所有插件 checkout 到 `lazy-lock.json` 里的 commit。建议先 `git pull` 本仓库
（lock 可能已更新），再 restore。

**C. 彻底重装全部**

删掉插件目录和 lazy 的状态缓存，重启 nvim（会按 lock 重新下载）：

| 平台 | 命令 |
| --- | --- |
| Linux / macOS | `rm -rf ~/.local/share/nvim/lazy ~/.local/state/nvim/lazy` |
| Windows | `Remove-Item "$env:LOCALAPPDATA\nvim-data\lazy" -Recurse -Force` |

> 想连版本锁一起重置：把仓库里的 `nvim/lazy-lock.json` 删掉再重启，全部插件会取最新。

### 15.3 更新

1. `:Lazy check` 先看哪些有更新（只 fetch，安全）
2. `:Lazy update` 更新（会同时更新 `lazy-lock.json`）
3. 出问题：`:Lazy restore` 回滚；或 `git checkout -- nvim/lazy-lock.json` 回到仓库版本

自动更新不是默认行为——本项目锁版本，想升级必须手动触发（这也是配置能长期稳定的原因）。

### 15.4 插件之外还要更新的东西

| 组件 | 命令 | 位置 |
| --- | --- | --- |
| treesitter 解析器（全部） | `:DankParsers` | `.../site/parser` |
| treesitter 单个 | `:TSInstall python` / `:TSUpdate` | 同上 |
| LSP 服务器 | `:Mason` → `U` 更新 / `i` 安装 | `.../mason/bin` |
| 配色、高亮 | 不用重装 | 改 `palette.lua` 即可 |

本配置的 treesitter 是**按需安装**：打开某文件且缺解析器时才装那一个，不会启动时批量拉。

### 15.5 排错

| 症状 | 先做什么 |
| --- | --- |
| 启动报错但没看清 | `:messages` |
| 更新后某插件坏了 | `:Lazy log` 看动了谁 → `:Lazy restore` |
| 启动变慢 | `:Lazy profile` |
| lazy 本身异常 | `:checkhealth lazy` |
| Windows 删不掉插件目录 | 先完全退出 nvim，再删（文件被占用） |

### 15.6 目录速查

| 内容 | Linux / macOS | Windows |
| --- | --- | --- |
| 插件本体 | `~/.local/share/nvim/lazy` | `%LOCALAPPDATA%\nvim-data\lazy` |
| lazy 状态 | `~/.local/state/nvim/lazy` | 同 data 目录下的 `lazy` |
| treesitter 解析器 | `~/.local/share/nvim/site` | `%LOCALAPPDATA%\nvim-data\site` |
| LSP 服务器 | `~/.local/share/nvim/mason` | `%LOCALAPPDATA%\nvim-data\mason` |
| 下载 / 编译缓存 | `~/.cache/nvim` | `%LOCALAPPDATA%\Temp\nvim` |

## 16. 附录

### 16.1 命令速查

| 命令 | 作用 |
| --- | --- |
| `:w` / `:q` / `:wq` / `:qa!` | 保存 / 退出 / 保存退出 / 全强制退出 |
| `:e 文件` / `:cd 目录` / `:pwd` | 打开 / 切目录 / 看目录 |
| `:bd` / `:ls` / `:b 名字` | 关 buffer / 列 buffer / 切 buffer |
| `:sp` / `:vs` / `:only` | 水平 / 垂直分屏 / 只留当前窗口 |
| `:%s/a/b/g` / `:noh` | 全文替换 / 清搜索高亮 |
| `:copen` / `:cn` / `:cp` | 打开 quickfix / 下一项 / 上一项 |
| `:lopen` / `:lclose` | loclist（`空格 d q` 的结果在这） |
| `:Lazy` / `:Mason` / `:checkhealth` | 插件 / LSP 安装器 / 体检 |
| `:ConformInfo` / `:TSUpdate` | 当前 formatter / 更新解析器 |
| `:messages` / `:reg` / `:marks` | 消息 / 寄存器 / 标记 |
| `:help 关键字` | 官方文档，比任何教程准 |
| `:terminal` / `:ToggleTerm` | 开终端 / 开关 toggleterm |

### 16.2 7 天练习计划

| 天 | 目标 | 练什么 |
| --- | --- | --- |
| 1 | 活下来 | `i` `Esc` `<C-s>` `<C-z>` `空格`；只用 `hjkl`，禁用方向键 |
| 2 | 移动提速 | `w b e 0 $ gg G {}`；相对行号做 `5j`；`f` + `;` 行内跳 |
| 3 | 编辑语法 | `dw dd ciw yap`、`di(` `ci"` `vi{`；用 `.` 改十个变量 |
| 4 | 搜索替换 | `/` + `n` / `N`、`*`；`:s/\v.../.../g` 三次；`空格 f g` 跨文件 |
| 5 | 多文件 | `<Tab>` 切 buffer、`空格 x` 关、`空格 s` / `v` 分屏、`空格 i d e` |
| 6 | 代码智能 | `gd` `grr` `K` `空格 r n` `空格 c a`；`]d` 走一遍；`空格 f m` |
| 7 | 串起来 | `空格 f d` 跳目录、树里 `a/d/r`、`]h` + `空格 g s`、`F5` 运行 |

每天 20 分钟。第 4 天开始你会觉得"少按了点什么"，第 7 天之后可以把鼠标拔了试试。

---

全文共 594 行（`wc -l TUTORIAL.md`）。
