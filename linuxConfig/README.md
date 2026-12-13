# Linux 版配置说明

本目录是与 `nvim/`（Windows 版）同步的 **Linux 版 Neovim 配置**，键位、插件、功能完全一致，差异仅在于平台适配：

## 与 Windows 版的差异

| 项 | Windows 版 | Linux 版 |
|---|---|---|
| 一键编译运行（autorun） | PowerShell 语法、外部 pwsh 窗口 | **bash 语法**、外部终端用 `x-terminal-emulator` |
| 调试适配器路径 | `mason/bin/OpenDebugAD7.cmd` | `mason/bin/OpenDebugAD7`（无 .cmd） |
| 调试程序路径 | `xxx.exe` | `xxx`（无扩展名） |
| 内置终端/toggleterm shell | pwsh | bash |
| 系统剪贴板 | win32yank | xclip / xsel |

其余全部相同（插件清单、键位、LSP 工厂、AI 配置、主题、状态栏等，随 Windows 版同步更新）。

## 安装（以 Ubuntu/Debian 为例）

1. 安装 Neovim 与工具链：

   ```bash
   sudo apt install neovim git gcc g++ gdb python3 python3-pip lua5.4 openjdk-17-jdk golang rustc \
        clang-format xclip ripgrep fd-find fzf bat tree-sitter-cli dotnet-sdk-8.0
   pip3 install pynvim black debugpy
   ```

2. 放置配置：

   ```bash
   mkdir -p ~/.config
   # 把本目录内容复制到 ~/.config/nvim（即 linuxConfig/* -> ~/.config/nvim/*）
   ```

3. 首次启动 `nvim`：lazy 自动安装插件（需连接 GitHub）；
4. `:Lazy sync` 补齐插件；
5. `:Mason` 手动安装 LSP（清单同 Windows 版：16 个语言服务端 + cpptools + nlua）；
6. 调试依赖：`mason` 里的 cpptools 适配器 + 系统 gdb ✓（自动解析 PATH）；
7. 外部运行窗口（F5）依赖 `x-terminal-emulator`（Debian/Ubuntu 默认有；其他发行版可把 autorun.lua 里的 `x-terminal-emulator` 换成 `gnome-terminal`/`konsole` 等）；
8. AI 功能：设置 `DEEPSEEK_API_KEY` 环境变量（可选）。

## 参考

- 完整安装指南与按键说明见仓库根目录 `README.md`、`个人按键说明.md`。
