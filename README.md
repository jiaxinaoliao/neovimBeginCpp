# Neovim 配置（Windows 11）快速安装指南

> 本仓库是完整的 Neovim 开发环境配置：**换一台全新 Windows 11 电脑，照本指南操作即可还原与本机完全一致的环境**（Windows 10 同样适用）。
>
> 最新动态与细节说明见博客：<https://516518.xyz/2023/12/07/neovim%E5%BF%AB%E9%80%9F%E9%85%8D%E7%BD%AE/>
>
> **最后更新**：2026-12-16（v1.7.0：`nvim/` 已与当前本机配置完全同步；F5 支持 Ctrl+滚轮缩放、Python 调试改用 dapui 集成终端；键位变化见 `nvim/doc/个人按键说明.md` 变更记录）

## 环境能力一览

- **17 个 LSP 服务端**：clangd、pyright、lua_ls、jdtls、rust-analyzer、gopls、ts_ls、asm_lsp 等（补全、跳转、诊断、重命名、格式化全部启用）
- **9 种语言一键编译运行**（按文件类型自动绑定 F4/F5/Ctrl+Alt+l）：C、C++、Python、Lua、Java、Go、Rust、C#、汇编（x86-64 GAS）
- **调试**：nvim-dap + vscode-cpptools / debugpy 适配器 + mingw gdb（适配器缺失时由 Mason 自动安装；首次按调试键自动加载）；Python 调试在 dapui 右侧 Console 集成终端中运行，支持输入输出
- **AI**：DeepSeek 行内补全（minuet-ai）+ AI 对话（codecompanion，`Space+i`）
- **跳转**：flash.nvim（`,w` 词首标签跳转；`f`/`t` 保持 Neovim 原生）
- **语法高亮 / 折叠 / 缩进**：nvim-treesitter main 分支（17 个 parser）+ Neovim 原生 API；增量选择 `<C-space>`（flash）
- **格式化**：`Ctrl+s` = 保存 + 格式化（外部 formatter 优先，缺工具时回落 LSP）；`,lf` = 纯 LSP 格式化
- **多光标**：vim-visual-multi（`Ctrl+n` 起手，`\\A` 全选同词）
- **主题**：catppuccin（mocha）+ 透明背景；状态栏纯文字透明化
- 文件树、模糊搜索、git 集成、Markdown 渲染、十六进制查看（`Space+x`）等

---

## 仓库目录结构

| 目录 / 文件 | 用途 |
|---|---|
| `nvim/` | Neovim 配置（本仓库核心，安装指南见下文） |
| `nvim/doc/个人按键说明.md` | 完整按键速查表（nvim 内按 `,?` 浮窗查看） |
| `字体/` | Nerd Font 字体文件（推荐 ComicShannsMono） |
| `wt+pwsh配置文件/` | Windows Terminal / PowerShell / starship / lazygit / leetgo 配置模板 |
| `小工具/` | 配套小工具（codesnap、lolcat 等，说明见 `小工具/README.md`） |
| `clang-format配置说明/` | clang-format 规则参考文档（生效配置在 `nvim/.clang-format`） |
| `vscconfig/` | VSCode 键位与设置（非本配置必需） |
| `linuxConfig/` | Linux 环境相关配置（供 Linux 用户参考，与 Windows 指南无关） |
| `docs/` | 归档区：`lldb和gdb快速使用.md` 调试速查、`小记.md` 随笔、历史截图，以及配置改造记录（`待改清单.md`、`方案讨论-C2-C3-B8.md`、`方案-换flash与多光标.md`） |

---

## 1. 环境准备（一次性，约 15 分钟）

### 1.1 终端与字体

1. 微软商店安装 **Windows Terminal** 与 **PowerShell 7**（可选：oh-my-posh / starship 美化）；
2. 安装 Nerd Font 字体（仓库 `字体/` 文件夹内，**推荐 ComicShannsMono Nerd Font Mono**，当前配置即用此字体）：
   `ComicShannsMonoNerdFontMono-Regular.otf`，双击安装；也可以去 <https://www.nerdfonts.com/> 自选。

### 1.2 安装 Scoop 与软件

1. 允许执行脚本：

   ```powershell
   Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
   ```

2. 自定义 Scoop 安装目录（可选，默认装 C 盘）：

   ```powershell
   $env:SCOOP='D:\ScoopApp\Scoop'
   [Environment]::SetEnvironmentVariable('SCOOP', $env:SCOOP, 'User')
   ```

3. 安装 Scoop：

   ```powershell
   iwr -useb get.scoop.sh | iex
   ```

4. 添加常用 bucket：

   ```powershell
   scoop bucket add extras
   scoop bucket add java
   ```

5. 一次性安装全部依赖软件：

   ```powershell
   scoop install aria2 7zip git neovim mingw python lua go rust dotnet-sdk win32yank
   scoop install stylua ripgrep fd fzf bat lazygit nodejs tree-sitter llvm
   scoop install openjdk   # 来自 java bucket（jdtls 需要 JDK）
   ```

   > 说明：`mingw` 提供 gcc/g++/gdb；`llvm` 提供 clang-format；`tree-sitter` 是 **nvim-treesitter main 分支的必需依赖**（需 ≥ 0.26.1，scoop 装的是 0.27.x）；`nodejs` 可选。

6. Python 的 pip 包（LSP 集成、格式化所需；调试适配器 `debugpy` 由 Mason 自动安装）：

   ```powershell
   python -m pip install pynvim black
   ```

7. 系统 UTF-8（避免中文乱码）：设置 → 时间和语言 → 语言 → 管理语言设置 → 更改系统区域设置 → 勾选 **"Beta: 使用 Unicode UTF-8 提供全球语言支持"** → 重启电脑。

### 1.3 环境变量

| 变量 | 值（示例，可换成任意磁盘路径） | 级别 | 用途 |
|---|---|---|---|
| `XDG_CONFIG_HOME` | `D:\CppApp\neovim` | 系统级 | nvim 配置目录所在父目录（配置将放在 `D:\CppApp\neovim\nvim`） |
| `XDG_DATA_HOME` | `D:\CppApp\neovim` | 系统级 | 插件/LSP/撤销数据目录（`D:\CppApp\neovim\nvim-data`） |
| `DEEPSEEK_API_KEY` | `sk-...`（DeepSeek 开放平台申请） | 系统级 | AI 补全与对话（不使用 AI 可不设） |

> 设置方法：Win+i → 系统 → 高级系统设置 → 环境变量 → 系统变量 → 新建。设置后**重开终端**生效。

---

## 2. 安装配置

1. **获取仓库**（二选一）：

   ```powershell
   git clone https://github.com/jiaxinaoliao/neovimBeginCpp.git
   ```

   或下载 zip 解压（打不开 GitHub 用 fastgithub 或代理加速）。

2. **放置配置**：把仓库里的 `nvim` 文件夹放到 `%XDG_CONFIG_HOME%\nvim`（按上文示例即 `D:\CppApp\neovim\nvim`）。目录结构应为：

   ```text
   D:\CppApp\neovim\
   ├── nvim\        ← 配置（init.lua、lua\...）
   └── nvim-data\   ← 首次启动后自动生成（插件与数据）
   ```

3. **首次启动**：在 Windows Terminal 里执行 `nvim` —— 会自动安装 lazy.nvim 并克隆全部插件（需连接 GitHub；失败用 fastgithub/代理后重试）。

4. **同步与更新插件**：

   ```vim
   :Lazy sync     " 补齐缺失插件
   :Lazy update   " 更新插件
   ```

5. **LSP 服务端**：配置里已声明 `ensure_installed`（17 个），**首次启动会自动安装缺失的服务端**（需要网络）；也可以在 `:Mason` 里手动补装：

   ```vim
   :Mason
   ```

   自动安装的 17 个语言服务端：

   ```text
   lua_ls, clangd, csharp_ls, pyright, bashls, html, cssls, emmet_ls,
   jsonls, ts_ls, rust_analyzer, yamlls, marksman, jdtls, cmake, gopls, asm_lsp
   ```

   调试适配器 `cpptools`（C/C++，配合 gdb）和 `debugpy`（Python）也会在首次启动时由配置自动补装；也可以在 `:Mason` 中手动安装或查看。

6. 验证：`nvim` 打开一个 `.cpp` 文件，等 clangd 附着后应有补全与诊断；`:checkhealth` 检查环境。

---

## 3. 使用速览

### 3.1 一键编译运行（按文件类型自动绑定）

| 按键 | 功能 |
|---|---|
| `F4` | 编译（C/C++/Java/Go/Rust/汇编） |
| `Ctrl+F4` | 调试编译（加 `-g`，**仅 C/C++**） |
| `F5` | 外部 pwsh 窗口编译运行（结束按任意键退出，单独修饰键不会误关；支持 `Ctrl+滚轮` 缩放） |
| `Ctrl+Alt+l` | 浮动终端编译运行 |
| `Ctrl+Alt+a` | 新建源文件（提示输入文件名，**C/C++/Python**） |
| `Ctrl+Alt+h` | 新建头文件（**仅 C/C++**，自动放入 include 目录） |
| `Ctrl+Alt+s` | 同时新建 .cpp+.h / `Ctrl+Alt+c` 新建 .c+.h |
| `Shift+F4` | 计时运行（**仅 C++**，输出到 b.txt） |

支持语言与命令：C/C++（g++/gcc，自动探测 `../include` 与 `./include`）、Python、Lua、Java（javac）、Go（go run/build）、Rust（rustc）、C#（dotnet run，需 .NET SDK）、汇编（gcc -x assembler）。

### 3.2 调试（nvim-dap + gdb / debugpy）

首次按以下任意键会自动加载调试模块；C/C++ 使用 `cpptools` 适配器 + mingw gdb（gdb 自动从 PATH 解析），Python 使用 Mason 中的 `debugpy` 适配器：

| 按键 | 功能 |
|---|---|
| `F6` | 打断点 |
| `Ctrl+F5` | 开始/继续调试 |
| `Shift+F5` | 停止调试 |
| `F12` / `F7` / `Shift+F7` | 单步跳过 / 进入 / 跳出 |
| `Shift+F12` | 查看表达式 |
| `F10` | 重启调试 |

> 调试时输入 gdb 命令需加前缀 `-exec`，如 `dap> -exec b hello.cpp:6`。Python 文件使用同一组 DAP 按键；Python 调试使用集成终端，在 dapui 右侧 Console 面板中完成输出与 `input()` 输入，不额外弹出窗口。

### 3.3 常用键位与 AI

- `Space` 弹出 which-key 中文菜单（文件树、Telescope、LSP、Trouble、Diffview 等分组）；
- `,` 是 leader 键：`,s` 保存、`,w` flash 跳词、`,ld` 跳定义、`,lf` LSP 格式化、`,zc`/`,zo` 折叠；`,?` 浮窗查看完整按键说明（LSP 键位见 `nvim/doc/个人按键说明.md` 2.7）；
- `Ctrl+s` = 保存 + 格式化（外部 formatter 优先，缺工具回落 LSP）；
- 多光标：光标放在词上按 `Ctrl+n`，再 `n`/`q` 增减，`I`/`A`/`c` 编辑，`Esc` 退出；
- 十六进制查看：`Space+x`（HexToggle）；
- **AI 补全**（DeepSeek）：`Alt+l` 接受整段、`Alt+a` 接受单行、`Alt+[`/`Alt+]` 上/下一个建议、`Alt+e` 取消；
- **AI 对话**：`Space+i` 打开对话窗口（回复区 Markdown 渲染，`Ctrl+s` 发送）；
- 完整键位见 **`nvim/doc/个人按键说明.md`**，或在 nvim 里按 `,?` 浮窗查看。

---

## 4. 自定义

| 想改什么 | 位置 |
|---|---|
| 主题 | `nvim/lua/colorscheme.lua` 末尾 `local colorscheme = "catppuccin"`（可选：catppuccin/gruvbox/onedark/vscode） |
| C/C++ 格式化风格 | `nvim/.clang-format`（已内置，开箱即用，无需改路径） |
| 全局键位 | `nvim/lua/keybindings/`（base.lua 基础键位，其余按插件分文件） |
| 一键编译运行 | `nvim/lua/autorun.lua`（各语言编译命令，带注释） |
| 开机界面 | `nvim/lua/plugin/dashboard.lua` |
| 状态栏 | `nvim/lua/plugin/lualine.lua` |
| 文件树 | `nvim/lua/plugin/nvim-tree.lua` |

---

## 5. 常见问题

- **插件克隆失败**：GitHub 网络问题，用 fastgithub/代理，然后 `:Lazy sync` 重试；
- **剪贴板**：配置不再启动报警；未装 `win32yank` 时 Neovim 会回退到 `clip` + `powershell`（可用但每次粘贴会起 powershell，较慢），建议 `scoop install win32yank`；
- **`clangd` 报找不到头文件**：小项目根目录放一个 `.clangd` 文件（示例见仓库，内容为 `-Iinclude -I../include -std=c++20`）；CMake 项目会自动生成 compile_commands；
- **treesitter 解析器**：main 分支用 `tree-sitter` CLI 编译，升级插件后需要 `:TSUpdate` 同步版本（lazy 的 `build` 会自动执行）；新增语言改 `nvim/lua/plugin/nvim-treesitter.lua` 里的 `ensure` 列表；
- **环境问题排查**：nvim 内 `:checkhealth`。

---

## 6. 可选工具

- **终端配置模板**：仓库 `wt+pwsh配置文件/` 目录提供 PowerShell 配置文件模板（oh-my-posh、PSReadLine Vi 模式、fzf 快捷键、ls 彩色输出等，个人工具已注释）、Windows Terminal 完整 settings.json、starship/lazygit 配置；
- **lf**（终端文件管理器）：`scoop install lf`；
- **fzf 终端用法**（pwsh）：

  ```powershell
  nvim (fzf)            # 模糊搜索打开文件
  Set-Location (fzf)    # 跳转目录（选中文件夹）
  ```

  预览需 bat：`$env:FZF_DEFAULT_OPTS = "--layout=reverse --preview 'bat --style=numbers --color=always --line-range :500 {}'"`；
- **starship / oh-my-posh**：终端美化（非必须），配置方法见各自官网；
- **WSL/Linux**：本配置以 Windows 为主，Linux 下主要差异是剪贴板与路径分隔符，小改即可。

---

## 附：参考资料

- 完整按键说明：[nvim/doc/个人按键说明.md](./nvim/doc/个人按键说明.md)
- 博客教程：<https://516518.xyz/2023/12/07/neovim%E5%BF%AB%E9%80%9F%E9%85%8D%E7%BD%AE/>
- Vim 入门：[精通 VIM，此文就够了 - 知乎](https://zhuanlan.zhihu.com/p/68111471)

---

## 更新记录

### 2026-12-16（v1.7）

- 同步本机配置：F5 外部 pwsh 窗口的退出等待忽略单独 Ctrl/Shift/Alt/Win，Ctrl+滚轮缩放时不会误退出
- Python DAP 启用 `console = "integratedTerminal"`，在 dapui 右侧 Console 面板中运行调试程序，支持输入输出且不再弹出额外终端
- noice 关闭 LSP 进度弹窗（pyright 分析完成提示不再弹出）
- `nvim/doc/个人按键说明.md` 更新至 v1.7

### 2026-12-16

- `nvim/` 与当前本机配置完全同步（71 个文件）；移除不再使用的 Lua DAP 配置 `nvim/lua/dap/nvim-dap/lua.lua`
- LSP：键位改由全局 `LspAttach` 统一绑定，保留 server 默认 `on_attach`；主补全启用 lspkind；Lspsaga、Trouble v3、Telescope 诊断与 `vim.diagnostic.jump()` 命令适配新版插件
- Mason：关闭 `automatic_enable`，只启用显式列出的 17 个服务端；`cpptools` / `debugpy` 缺失时自动安装
- 状态栏移除 `lualine-lsp-progress`，改为仅保留模式、文件大小与自定义进度百分比的纯文字布局
- 其他配置：gitsigns 增加 `cmd = "Gitsigns"` 懒加载入口；未使用配色改为按需加载；cmake-tools 的 `compile_commands.json` 改为复制到项目根；formatter 的 clang-format 路径按 shell 规则转义
- 构建与 treesitter：C/C++ 构建命令仅在编译成功后运行/退出；treesitter 折叠与缩进只作用于对应窗口并检查 indents 查询；flash 承接 `<C-space>` 选段
- 键位修复：`Shift+Alt+z` 在全局状态栏与隐藏间切换（3↔0）；`xc` 在最后一个窗口时不再报错；jdtls 修复 `java` 路径为空时的回退
- P3 清理：移除无效/冗余 option，补充加载顺序与 lualine 内部 API 注释，nvim-tree git 状态父目录传播补丁做等价性能优化
- `nvim/doc/个人按键说明.md` 更新至 v1.6

### 2026-12-14

- `nvim/` 与当前本机配置完全同步（70 个文件）
- LSP 注册迁移到 Neovim 0.11+ 原生 `vim.lsp.config` / `vim.lsp.enable`；LSP 键位收进 `,l*`
- 保存 `w` → `,s`；折叠 `zz`/`Z` → `,zc`/`,zo`；`Ctrl+s` 改为"保存 + 格式化"（外部优先、LSP 兜底）
- hop → flash.nvim（`f`/`t` 原生，`,w` 词首跳转）
- 终端目录跟随当前文件；Mason `ensure_installed` 首次启动自动安装缺失服务端（含 `asm_lsp`）
- 清理：删掉 249MB 的 `lsp.log` 与各插件残留；catppuccin 插件目录/锁文件改名为 `catppuccin`
- nvim-treesitter 迁移到 `main` 分支（2.0 重写版）：高亮/折叠/缩进改用 Neovim 原生 API，17 个 parser 装到 `nvim-data/site`；增量选择 `<CR>` → `<C-space>`（flash）
- 清理配置里的注释代码与冗余注释（不影响功能）；清理 `nvim-data` 日志、残留 swap、旧插件缓存与 jdtls 工作区（约 133MB）
- 方案/改造文档移入 `docs/`
- 按键说明移入 `nvim/doc/`，新增 `,?` 浮窗查看（markdown 渲染、只读、`q`/`<Esc>` 关闭）
