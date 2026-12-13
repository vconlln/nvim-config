# nvim-config

Neovide + Neovim 配置。配色取自 **NvChad base46 的 `onedark`**，启动屏是 figlet
**ANSI Shadow** 风格的 `Vc0n1Ln`，左侧常驻文件树，`[文件树 | 代码 | 终端]` 三栏布局。

- **Linux / macOS / Windows 三平台通用**
- 完整快捷键见下方 [快捷键总表](#快捷键总表)，从零上手请看 **[TUTORIAL.md](TUTORIAL.md)**

![启动屏](docs/dashboard.png)

![代码视图](docs/code.png)

![IDE 布局](docs/ide.png)

## 特性

| | |
| --- | --- |
| 配色 | One Dark（NvChad base46 的 `onedark`），语法映射逐条照抄 |
| 启动屏 | 手写，无插件依赖；字标高 6 行，窄窗口自动降级为一行文字 |
| 布局 | 左文件树 / 中代码 / 右终端；`空格 i d e` 随时重建 |
| 文件树 | nvim-tree，左侧，32 列，懒加载（不占启动时间） |
| LSP | lua_ls / pyright / clangd，mason 管理，自动补 PATH |
| 补全 | nvim-cmp + LuaSnip + lspkind；**命令行输入 `:` 自动列命令**（cmp-cmdline） |
| 格式化 | conform.nvim（clang-format / gofmt / rustfmt，LSP 兜底） |
| 启动耗时 | 约 22–25 ms（headless 实测） |
| 文件搜索 | 自动选 `fd` / `rg --files` 后端，项目内约 15 ms；`:DankSearch` 可自检 |
| 解析器 | 按需安装（打开文件时才装对应的那一个），不在启动时批量拉 25 个 |

## 依赖

### 通用

- **Neovim ≥ 0.11**（开发环境 0.12.6）
- [Neovide](https://neovide.dev)（可选，终端里也能跑）
- **Nerd Font**：`JetBrainsMono Nerd Font` + `CaskaydiaCove Nerd Font`
  （后者负责方框/方块字形，缺了边框、缩进线、启动屏会错位）
- 中文字体（可选）：Windows 用自带「微软雅黑」，Linux/macOS 建议 `Noto Sans CJK SC`
- `git`、`rg`（全文搜索）、`fd`（可选，目录枚举/文件查找更快）
- `tree-sitter` CLI + C 编译器（编译语法解析器；没有也能用，只是退回正则高亮）

### Windows 额外说明

- 剪贴板：Neovim 原生支持 Windows 剪贴板，**不需要** win32yank
- 终端：默认用 `cmd.exe`，想换 PowerShell 见 [Windows 小节](#windows)
- `frame = "none"` 在 Windows 下不可用（窗口会无法拖动），安装脚本会自动换成
  `frame = "full"` 的配置

## 安装

### Linux / macOS

```bash
git clone https://github.com/vconlln/nvim-config.git ~/nvim-config
cd ~/nvim-config && ./install.sh      # 会先备份已有的 ~/.config/nvim
```

手动安装等价于：

```bash
ln -s ~/nvim-config/nvim ~/.config/nvim
mkdir -p ~/.config/neovide && cp ~/nvim-config/neovide/config.toml ~/.config/neovide/
```

niri 用户可把 `niri/neovide-rule.kdl` 追加到 `~/.config/niri/rules.kdl`（无边框 + 背景模糊）。

### Windows

> 以下命令在 **PowerShell** 里执行。装好 `winget` 的 Win10/11 可直接用，或换 `scoop`。

**1. 装软件**

```powershell
winget install --id Neovim.Neovim -e
winget install --id Neovide.Neovide -e
winget install --id Git.Git -e
winget install --id BurntSushi.ripgrep.MSVC -e
winget install --id sharkdp.fd -e
winget install --id OpenJS.NodeJS.LTS -e   # pyright 需要 node
```

用 scoop 的话：

```powershell
scoop install neovim neovide git ripgrep fd nodejs
```

**2. 装字体（Nerd Font）**

```powershell
scoop bucket add nerd-fonts
scoop install JetBrainsMono-NF CaskaydiaCove-NF
```

或者去 <https://www.nerdfonts.com/font-downloads> 下载 `JetBrainsMono` 和
`CaskaydiaCove`，解压后全选 `.ttf` → 右键 →「安装」。

**3. 拉配置并安装**

```powershell
git clone https://github.com/vconlln/nvim-config.git "$HOME\nvim-config"
cd "$HOME\nvim-config"
.\install.ps1
```

如果提示「禁止运行脚本」：

```powershell
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

脚本做三件事（都可手动完成）：

| 动作 | 路径 |
| --- | --- |
| 备份旧配置并建立目录联接 | `%LOCALAPPDATA%\nvim` → `仓库\nvim` |
| 复制 Neovide 配置 | `%APPDATA%\neovide\config.toml`（用 `config.windows.toml`） |

#### 手动安装：哪个文件放到哪个目录

不想跑脚本的话，**只需要两个目标目录**：

| 平台位置 | 实际路径 | 放什么 |
| --- | --- | --- |
| Neovim 配置目录（`stdpath("config")`） | `%LOCALAPPDATA%\nvim`<br>例如 `C:\Users\你\AppData\Local\nvim` | 仓库里 `nvim\` 目录的**全部内容** |
| Neovide 配置目录 | `%APPDATA%\neovide\config.toml`<br>例如 `C:\Users\你\AppData\Roaming\neovide\config.toml` | `neovide\config.windows.toml`，**复制后改名为 `config.toml`** |

逐文件对照（左边是仓库里的路径，右边是复制到哪儿）：

| 仓库里的文件 / 目录 | 复制到 | 必须？ |
| --- | --- | --- |
| `nvim\init.lua` | `%LOCALAPPDATA%\nvim\init.lua` | ✅ |
| `nvim\lua\`（整个目录，含 `config/` `dank/` `plugins/` `lualine/`） | `%LOCALAPPDATA%\nvim\lua\` | ✅ |
| `nvim\colors\dankaurora.lua` | `%LOCALAPPDATA%\nvim\colors\dankaurora.lua` | ✅ |
| `nvim\lazy-lock.json` | `%LOCALAPPDATA%\nvim\lazy-lock.json` | ✅（锁定插件版本） |
| `nvim\README.md` | 不用拷 | — |
| `neovide\config.windows.toml` | `%APPDATA%\neovide\config.toml`（改名） | 用 Neovide 时 ✅ |
| `README.md`、`TUTORIAL.md`、`docs\`、`install.sh`、`install.ps1`、`niri\`、`neovide\config.toml`(Linux 版) | 不用拷 | — |

> ⚠️ 最容易踩的坑：**不要把整个仓库目录直接放进 `%LOCALAPPDATA%\nvim`**。
> 那样会变成 `...\nvim\nvim\init.lua`，Neovim 找不到 `init.lua` 就等于没配置。
> 复制的是 `nvim\` 这层目录**里面的内容**。

复制完的结构必须是这样（`init.lua` 直接躺在 `nvim\` 下）：

```text
%LOCALAPPDATA%\nvim\
├── init.lua
├── lazy-lock.json
├── colors\
│   └── dankaurora.lua
└── lua\
    ├── config\
    ├── dank\
    ├── lualine\
    └── plugins\
```

`AppData` 在资源管理器里默认隐藏：地址栏直接输入 `%LOCALAPPDATA%`（或 `shell:localappdata`）就能进去。

**用 PowerShell 手动复制（等价于脚本，但不建联接）：**

```powershell
$src = "$HOME\nvim-config"          # 仓库位置，按实际改
$dst = "$env:LOCALAPPDATA\nvim"     # Neovim 配置目录

# 1) 已有配置先备份
if (Test-Path $dst) {
    Move-Item $dst "$dst.bak-$(Get-Date -Format yyyyMMdd-HHmmss)"
}

# 2) 把仓库 nvim\ 里的「内容」复制过去（注意结尾的 \*）
New-Item -ItemType Directory -Force $dst | Out-Null
Copy-Item "$src\nvim\*" $dst -Recurse -Force

# 3) Neovide 配置（改名成 config.toml）
New-Item -ItemType Directory -Force "$env:APPDATA\neovide" | Out-Null
Copy-Item "$src\neovide\config.windows.toml" "$env:APPDATA\neovide\config.toml" -Force
```

**验证装对了：**

```powershell
nvim --headless -c 'echo stdpath("config")' -c 'qa'   # 应输出 ...\AppData\Local\nvim
ls "$env:LOCALAPPDATA\nvim\init.lua"                # 必须存在
ls "$env:APPDATA\neovide\config.toml"               # 用 Neovide 时必须存在
```

进 Neovim 后也可以 `:echo $MYVIMRC` 确认加载的是哪个文件。

首次启动会把插件下载到 `%LOCALAPPDATA%\nvim-data`（约 70 MB，1–2 分钟）；以后备份/迁移配置
只需管 `%LOCALAPPDATA%\nvim` 和 `%APPDATA%\neovide` 这两个目录。

> Neovide 还支持用环境变量 `NEOVIDE_CONFIG` 指向任意位置的 `config.toml`，不想放
> `%APPDATA%` 时可以设它。

**4. 首次启动**

```powershell
neovide        # 或 nvim
```

首次会自动安装 lazy.nvim 和全部插件；tree-sitter 解析器会在后台编译
（**需要 C 编译器 + tree-sitter CLI**）：

```powershell
scoop install llvm tree-sitter      # 或者
winget install --id Microsoft.VisualStudio.2022.BuildTools -e   # 勾选「C++ 桌面开发」
npm install -g tree-sitter-cli
```

没有编译器也不影响使用：配置里 `require("nvim-treesitter").install()` 有 `pcall`
保护，会退回正则语法高亮，只是颜色没那么细。

**5. 可选：把终端换成 PowerShell**

默认终端是 `cmd.exe`。想换 PowerShell，在
`%LOCALAPPDATA%\nvim\lua\config\options.lua` 末尾加：

```lua
if vim.fn.has("win32") == 1 then
  vim.o.shell = "powershell.exe"
  vim.o.shellcmdflag = "-NoLogo -NoProfile -ExecutionPolicy RemoteSigned -Command"
  vim.o.shellquote = ""
  vim.o.shellxquote = ""
end
```

（改的是仓库文件，因为 `%LOCALAPPDATA%\nvim` 是目录联接。）

**6. 可选：Git Bash / WSL**

`F5` 运行 `.sh` 文件需要 `bash`。装了 Git for Windows 后，
`bash` 在 `C:\Program Files\Git\bin\bash.exe`（加入 PATH 即可）；或者用 WSL。

## 快捷键总表

`<leader>` = **空格**。下表是这套配置里**全部自定义键 + 常用的插件默认键**。

### 基础编辑

| 按键 | 模式 | 功能 |
| --- | --- | --- |
| `<C-s>` | n / i / v | 保存 |
| `<C-z>` | n / v | 撤销 |
| `<C-z>` | i | 撤销（不退出插入模式） |
| `<C-S-z>` | n / v | 重做 |
| `<C-S-z>` | i | 重做（不退出插入模式） |
| `<C-/>` | n | 注释当前行 |
| `<C-/>` / `<leader>/` | v / x | 注释选区 |
| `<Esc>` | n | 清除搜索高亮 |
| `n` / `N` | n | 下一个/上一个匹配（自动居中并展开折叠） |
| `<leader>y` | n / v | 复制到系统剪贴板 |
| `<leader>p` / `<leader>P` | n | 从系统剪贴板粘贴（后 / 前） |
| `<A-j>` / `<A-k>` | n | 当前行下移 / 上移 |
| `J` / `K` | v / x | 选区下移 / 上移 |
| `<` / `>` | v / x | 缩进并保持选区 |
| `<C-h/j/k/l>` | i | 光标左/下/上/右移（插入模式下当方向键） |
| `Q` | n | 禁用（原本的 Ex 模式） |

### 窗口与布局

| 按键 | 功能 |
| --- | --- |
| `<C-h>` `<C-j>` `<C-k>` `<C-l>` | 切到左/下/上/右窗口 |
| `<leader>h` `<leader>j` `<leader>k` `<leader>l` | 同上（另一种习惯） |
| `<leader>←↓↑→` | 同上（方向键） |
| `<leader>s` / `<leader>v` | 水平 / 垂直分屏（新空白缓冲区） |
| `<leader>q` | 关闭当前窗口 |
| `<leader>Q` / `<leader>qq` | 退出全部（强制） |
| `<leader>w-` / `<leader>w+` | 窗口高度 −/+ |
| `<leader>w,` / `<leader>w.` | 窗口宽度 −/+ |
| `<leader>w=` | 均分窗口 |
| `<leader>wm` | 当前窗口最大化切换 |
| `<leader>ide` | 重建 `[文件树 \| 代码 \| 终端]` 三栏布局 |

### 文件树（左侧）

| 按键 | 功能 |
| --- | --- |
| `<leader>e` / `<C-n>` | 文件树开关 |
| `<leader>E` | 跳到文件树（开着则聚焦，关着则打开并聚焦） |
| `<leader>e`（在树里） | 关闭文件树 |
| `q` | 关闭文件树窗口 |
| `g?` | 树内快捷键帮助 |
| `<CR>` / `o` | 打开文件 |
| `<Tab>` | 预览（光标停着不动） |
| `<C-v>` / `<C-x>` / `<C-t>` | 垂直分屏 / 水平分屏 / 新标签打开 |
| `<C-]>` | 把当前目录设为根（进入） |
| `-` | 返回上级根目录 |
| `S` | **按名字搜索节点并跳过去** |
| `f` / `F` | 实时过滤 / 清除过滤 |
| `a` | 新建文件或目录 |
| `d` / `D` | 删除 / 移到回收站 |
| `r` | 重命名 |
| `y` / `x` / `p` | 复制 / 剪切 / 粘贴 |
| `c` | 复制节点 |
| `m` | 加入书签 |
| `H` / `I` | 显示/隐藏点文件 / git-ignored 文件 |
| `R` | 刷新 |
| `E` / `W` | 全部展开 / 全部折叠 |
| `右键` | 自定义菜单：新建文件 / 新建文件夹 / 重命名 / 删除 |

### 缓冲区

| 按键 | 功能 |
| --- | --- |
| `<Tab>` / `<S-Tab>` | 下一个 / 上一个缓冲区 |
| `<leader>x` / `<leader>bd` | 关闭当前缓冲区 |
| `<leader>bo` | 关闭其他缓冲区 |
| `<leader>bp` | 固定/取消固定当前标签 |
| `<leader>b1` … `<leader>b4` | 跳到第 1–4 个标签 |

### 查找与跳转（Telescope）

| 按键 | 功能 |
| --- | --- |
| `<C-p>` / `<leader>ff` | 查找文件 |
| `<leader>fg` | 全文搜索（live grep） |
| `<leader>fz` | 在当前文件内模糊搜索 |
| `<leader>fa` | 搜索全部文件（含隐藏/被忽略） |
| `<leader>fr` | 最近打开的文件 |
| `<leader>fb` | 缓冲区列表 |
| `<leader>fh` | 帮助文档 |
| `<leader>fk` / `<leader>ch` | 按键一览（速查表） |
| `<leader>fs` / `<leader>fS` | 文档符号 / 全局符号 |
| `<leader>fc` | 编辑本配置 |
| `<leader>ft` | 切换配色 |
| `<leader>fd` | **跳到指定目录**（模糊匹配项目内任意子目录） |
| `<leader>fD` | 输入绝对路径跳目录 |
| `<leader>fG` | **全盘找文件**（Windows + Everything，毫秒级） |
| `<leader>fi` | 全盘找文件（读本地索引缓存，不依赖 Everything） |
| `<leader>gc` / `<leader>gT` | Git 提交记录 / Git 状态 |

Telescope 里：`<C-j>`/`<C-k>` 上下移动、`<C-q>` 送入 quickfix、`<Esc>` 关闭、
`<C-d>`（buffers picker）删除缓冲区。

### LSP 与诊断

| 按键 | 功能 |
| --- | --- |
| `gd` / `gD` | 跳转定义 / 声明 |
| `grr` / `gri` / `grt` | 引用 / 实现 / 类型定义 |
| `K` | 悬停文档（圆角浮窗） |
| `F2` / `<leader>rn` | 重命名符号 |
| `<leader>ca` | 代码操作（Code Action，支持 visual） |
| `<leader>lh` | 开关内联提示（inlay hints） |
| `]d` / `[d` | 下一个 / 上一个诊断 |
| `<leader>dd` | 诊断详情浮窗 |
| `<leader>dn` / `<leader>dp` | 下一个 / 上一个诊断 |
| `<leader>dq` | 诊断送入 loclist |
| `<leader>dt` | 开关行内诊断显示 |

### Git（gitsigns）

| 按键 | 功能 |
| --- | --- |
| `]h` / `[h` | 下一个 / 上一个改动块 |
| `<leader>gp` | 预览改动块 |
| `<leader>gs` / `<leader>gr` | 暂存 / 还原改动块 |
| `<leader>gS` | 暂存整个文件 |
| `<leader>gb` | 查看当前行历史（blame） |
| `<leader>gt` | 开关行尾 blame |
| `<leader>gd` | 与工作区对比 |

### 终端与运行

| 按键 | 功能 |
| --- | --- |
| `<C-\>` | 浮动终端开关 |
| `<leader>t` | 垂直终端 |
| `<leader>T` | 浮动终端（新开） |
| `F5` | 运行当前文件（python / c / cpp / js / ts / go / rust / sh / lua） |
| `<C-x>`（终端里） | 回到普通模式 |
| `<Esc>`（终端里） | 回到普通模式 |
| `<C-h/j/k/l>`（终端里） | 直接切窗口 |

### 界面开关 / Neovide

| 按键 | 功能 |
| --- | --- |
| `<leader>un` / `<leader>ur` | 开关行号 / 相对行号 |
| `<leader>ul` / `<leader>uw` | 开关不可见字符 / 自动换行 |
| `<leader>us` / `<leader>uc` | 开关拼写 / 当前行高亮 |
| `<leader>ut` | 通透模式（透明 + 模糊） |
| `<C-=>` / `<C-->` / `<C-0>` | 界面放大 / 缩小 / 复位（Neovide） |
| `<leader>L` / `<leader>M` / `<leader>H` | 插件管理 / LSP 安装器 / 体检 |
| `<leader>cd` | 显示当前工作目录 |

### 其他插件内置

| 按键 | 插件 | 功能 |
| --- | --- | --- |
| `gcc` / `gbc` | Comment.nvim | 注释当前行 / 块 |
| `gc` + 动作、`gc`（可视） | Comment.nvim | 注释选区/动作范围 |
| `gsa` / `gsd` / `gsr` / `gsf` / `gsh` | mini.surround | 添加 / 删除 / 替换 / 查找 / 高亮环绕 |
| `ai` / `ii` / `an` / `in` / `al` / `il` | mini.ai | 文本对象（参数、括号、函数…） |
| `<C-Space>` | nvim-cmp | 触发补全 |
| `Tab` / `C-n`（命令行） | nvim-cmp | 命令、路径补全（输入 `:` 自动弹） |
| `<Tab>` / `<S-Tab>` | nvim-cmp | 选择下一个 / 上一个候选项 |
| `<CR>` | nvim-cmp | 确认选中项 |
| `<C-e>` | nvim-cmp | 取消补全 |
| `<C-b>` / `<C-f>` | nvim-cmp | 文档窗口滚动 |

## 配色

所有颜色集中在一个文件：`nvim/lua/dank/palette.lua`。改那里 = 换整套
（语法、lualine、补全、文件树、终端 ANSI 色、启动屏渐变全部跟随）。

想换 base46 的其它主题：把该主题 `base_30` / `base_16` 的数值填进
`palette.lua` 即可（`bg0`=black、`bg1`=statusline_bg、`fg`=base05、`red`=base08 …）。

启动屏的缩放/大小在 `nvim/lua/dank/dashboard.lua` 顶部的 `DASHBOARD_SCALE`
（默认 1.0 = 与打开文件后完全一致；调大会自动折算树宽）。

## 目录结构

```
nvim-config/
├── README.md                 本文件：安装 + 快捷键总表
├── TUTORIAL.md               Neovim 详细教程（从零到进阶）
├── install.sh                Linux / macOS 安装
├── install.ps1               Windows 安装（PowerShell）
├── nvim/                     → ~/.config/nvim
│   ├── init.lua              入口，只做装配
│   ├── colors/dankaurora.lua 配色本体
│   ├── lazy-lock.json        插件版本锁
│   └── lua/
│       ├── config/           options / keymaps / autocmds / neovide / lazy
│       ├── dank/             palette / dashboard / layout / run / picker / startup
│       ├── lualine/themes/
│       └── plugins/          按主题拆分的 lazy 规格
├── neovide/
│   ├── config.toml           Linux / macOS（frame = none）
│   └── config.windows.toml   Windows（frame = full）
├── niri/neovide-rule.kdl     niri 窗口规则（模糊 + 圆角）
└── docs/                     截图
```

## 插件管理（安装 / 更新 / 重装）

插件由 **lazy.nvim** 管，版本锁在 `nvim/lazy-lock.json`：

| 想做的事 | 命令 |
| --- | --- |
| 打开管理界面 | `:Lazy` |
| 安装缺失插件 | `:Lazy install`（界面里 `I`） |
| 更新全部 | `:Lazy update`（界面里 `U`），先 `:Lazy check` 可只看有无更新 |
| 一条龙（装+清+更新） | `:Lazy sync`（界面里 `S`） |
| **按 lock 还原版本** | `:Lazy restore`（界面里 `R`） |
| **只重装某一个** | `:Lazy` → 光标移到插件 → `x` 删除 → `i` 重装 |
| **彻底重装全部** | 删插件目录后重启：Linux/macOS `rm -rf ~/.local/share/nvim/lazy ~/.local/state/nvim/lazy`；Windows `Remove-Item "$env:LOCALAPPDATA\nvim-data\lazy" -Recurse -Force` |
| treesitter 解析器 | `:DankParsers`（全部）/ 打开文件自动装单个 |
| LSP 服务器 | `:Mason` → `U` 更新、`i` 安装 |

详细步骤（含界面键盘、排错、各平台目录）见 **[TUTORIAL.md 第 15 章](TUTORIAL.md#15-插件管理)**。

## 常见问题

**Q：启动后卡在「请按 ENTER 或其它命令继续」？**
多半是某条消息触发了 hit-enter。先看 `:messages`；历史上这套配置踩过的是
`guicursor` 的闪烁参数写成冒号（会刷 36 条 `E5248`）。

**Q：`E155: 未知的 sign: NvimTreeDiagnosticErrorIcon`？**
文件树的诊断图标不能留空：nvim-tree 的 `define_sign` 会先 undefine 再判空，
空字符串会把 sign 删掉且不重建。给四个 severity 配上真实字形即可。

**Q：LSP 不启动 / `pyright` 找不到？**
mason 装的服务器在 `~/.local/share/nvim/mason/bin`，配置已在启动时把它加进
PATH（Windows 用 `;` 分隔）。确认 `:Mason` 里 pyright 是 installed，再
`:LspInfo` / `:checkhealth lsp` 看状态。

**Q：Windows 上启动就报 `EPERM: operation not permitted`（nvim-treesitter 装解析器）？**

这是 nvim-treesitter 在 Windows 上的已知问题：它最后一步是
`uv.fs_rename(解压目录 → site/tree-sitter-<lang>)`，而 **Windows 的 rename 不能覆盖已存在的目录**。
前一次失败留下的残骸会让它每次都失败。处理：

```powershell
# 1) 清掉残留（临时解压目录 + 半成品）
Remove-Item "$env:LOCALAPPDATA\Temp\nvim\tree-sitter-*" -Recurse -Force -ErrorAction SilentlyContinue
Remove-Item "$env:LOCALAPPDATA\nvim-data\site\tree-sitter-*" -Recurse -Force -ErrorAction SilentlyContinue
```

```text
# 2) 杀毒软件排除（Defender 会占用刚写完的文件句柄）
#    设置 → 隐私和安全性 → Windows 安全中心 → 病毒和威胁防护 → 排除项
#    加入：%LOCALAPPDATA%\nvim-data   和   %LOCALAPPDATA%\Temp\nvim
```

然后重开 nvim。本配置已经**不在启动时批量装解析器**：只有你打开某种文件、且缺对应解析器时，
才装那一个（`lua/plugins/treesitter.lua`）。一次装全：`:DankParsers`。
彻底关掉自动安装：在 `init.lua` 里加 `vim.g.dank_parsers_autoinstall = false`。

顺带：Neovim 自带 c / lua / vim / markdown / query 的解析器，这些不装也能高亮。

**Q：文件查找（`<C-p>` / `空格 f f`）很慢？**

慢的根因一般是**没有 `fd` 或 `rg`，退回了 `find`**。实测同一台机器（家目录）：

| 方式 | 文件数 | 耗时 |
| --- | --- | --- |
| `find . -type f` | 171 万 | **11.7 s** |
| `rg --files` | 10 万 | **0.05 s** |

本配置现在会自动选后端：`fd` → `rg --files` → 兜底。想确认自己用的是哪个、有多快：

```vim
:DankSearch
```

会弹出「后端 / 文件数 / 耗时 / 完整命令」。如果提示没有 fd/rg，装一个即可：

```powershell
# Windows
winget install sharkdp.fd
winget install BurntSushi.ripgrep.MSVC
```

```bash
# Linux
sudo pacman -S fd ripgrep     # Arch
sudo apt install fd-find ripgrep
# macOS
brew install fd ripgrep
```

另外两件事：

- **搜索范围自动锁到「项目根」**：打开的文件在 git 仓库里就搜仓库根（认 `.git`、
  `package.json`、`go.mod`、`pyproject.toml`、`Cargo.toml`、`Makefile`、`CMakeLists.txt`），
  否则用当前目录。`<C-p>` / `空格 f f` / `空格 f a` 都走这个范围。
- **排除了大户**：`.git`、`.local`、`.cache`、`node_modules`、`dist`、`build`、`target`、
  `__pycache__`、`.venv`、`AppData`、`.cargo`、`.rustup`、`.npm`、`.gradle`、`.m2`，
  以及 Windows 的 `Windows`、`Program Files`、`Program Files (x86)`、`ProgramData`、
  `$RECYCLE.BIN`、`System Volume Information`、`OneDrive`、`anaconda3`、`.android` 等。

**Windows 全盘搜索（Everything）**

Neovim / Neovide **没有文件索引**——Everything 快是因为它直接读 NTFS 的 MFT/USN 索引，
这是操作系统层面的东西，编辑器不可能自带。想在 nvim 里获得同等速度，就接它的命令行
`es.exe`（Everything 安装包里自带）：

1. 装 [Everything](https://www.voidtools.com/)（`winget install voidtools.Everything`）；
2. 把安装目录里的 `es.exe` 加进 PATH，或者用
   `let g:dank_es_exe = "C:/Program Files/Everything/es.exe"` 指定；
3. 在 nvim 里用 `<leader>fG`（或 `:DankFindGlobal`）→ 全盘毫秒级找文件。

分工是刻意的：

| 场景 | 用什么 | 特点 |
| --- | --- | --- |
| 项目内找文件 `<C-p>` | `rg --files` | 尊重 `.gitignore`，干净、~15 ms |
| 全盘找文件 `<leader>fG` | Everything `es.exe` | 毫秒级，但不管 gitignore，靠内置过滤挡掉 node_modules/AppData 等 |

可选配置：

```lua
vim.g.dank_es_exe = "C:/Program Files/Everything/es.exe"  -- es.exe 不在 PATH 时
vim.g.dank_es_root = "D:/code"                             -- 只在某个根下搜
```

`:DankSearch` 会显示 Everything 是否可用。

**本地索引：不装 Everything 也能全盘毫秒级**

```vim
:DankIndexBuild D:/code    " 扫一次落盘（有 es.exe 走 Everything，否则用 fd/rg 遍历）
:DankIndexInfo             " 看缓存条数 / 大小 / 生成时间
:DankIndex        " 或 <leader>fi —— 从缓存里模糊搜，毫秒级
:DankIndexClear            " 清掉缓存
```

**为什么没有「直接读 MFT」的插件**：读 NTFS 的 MFT 需要以管理员权限打开卷设备
（`\\.\C:`）再解析 NTFS 二进制结构，Everything 正是把这件事做成了一个以 SYSTEM 运行的
常驻服务；Neovim 插件生态里没有也不现实做这个（LuaJIT FFI 理论可行，等于重写一遍
Everything 还要提权）。所以这里的做法是：**扫一次落盘，之后查缓存**——11k 条读入 5.6 ms。
索引不会自动跟随文件变化，新增文件后重跑 `:DankIndexBuild` 即可。

**大容量盘（几 TB）的实战建议**：

1. 用 `neovide D:\code\项目` 这样**按项目启动**，别在盘根或家目录开；
2. `:DankSearch` 会显示「搜索范围 / 后端 / 文件数 / 耗时」，范围不对就先 `空格 f d` 跳目录；
3. 给项目目录加 Windows Defender 排除项（实时扫描对大目录影响很大）；
4. 想全盘毫秒级搜索可以装 [Everything](https://www.voidtools.com/) + 它的 `es.exe`，
   但那会绕过项目范围，本项目默认不启用。

实测（含排除、锁项目根）：项目内 13–15 ms；家目录 36 万文件约 360 ms。

**Q：Windows 上字体/边框不对？**
`CaskaydiaCove Nerd Font` 必须装（它提供方框/方块字形），并且顺序要在字体栈
最后。缺了它，边框、缩进线、启动屏字标会错位。

**Q：Windows 上 `:terminal` 是 cmd，能用 bash 吗？**
装 Git for Windows 并把 `C:\Program Files\Git\bin` 加进 PATH，或用 WSL。F5 运行
`.sh` 也需要 `bash`。

**Q：想恢复成纯 Neovim（不用 Neovide）？**
直接 `nvim` 即可，`lua/config/neovide.lua` 里的设置只在 `g:neovide` 存在时生效。

## 教程

从零开始的操作教程（模式、移动、编辑、搜索、多文件、LSP、Git、宏、排错、7 天练习计划）：
**[TUTORIAL.md](TUTORIAL.md)**
