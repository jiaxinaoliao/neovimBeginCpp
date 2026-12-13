# ============================================================
# PowerShell 配置文件（仓库模板版）
# 用法：复制本文件内容到 $PROFILE（notepad $PROFILE 打开）
# 通用配置直接生效；个人工具部分已注释，按需取消注释
# ============================================================

# 使用 UTF-8 编码（避免中文乱码）
$OutputEncoding = [console]::InputEncoding = [console]::OutputEncoding = New-Object System.Text.UTF8Encoding

# ------------------------------------------------------------
# 终端美化：oh-my-posh（kushal 主题）
# ------------------------------------------------------------
& ([ScriptBlock]::Create((oh-my-posh init pwsh --config "$env:POSH_THEMES_PATH\kushal.omp.json" --print) -join "`n"))

# starship 备选（二选一：注释上面 oh-my-posh 行，取消下面注释）
# Invoke-Expression (&starship init powershell)
# function Invoke-Starship-PreCommand {
#   $host.ui.Write("`e]0; PS> $env:USERNAME@$env:COMPUTERNAME`: $pwd `a")
#   $host.ui.Write("🚀 Jia")
# }

# ------------------------------------------------------------
# PSReadLine：历史补全 + Vi 模式 + 常用快捷键
# ------------------------------------------------------------
Import-Module PSReadLine

# 删除默认别名，腾出 ls 等名字给自定义函数
Remove-Alias sl -Force
Remove-Alias ls -Force

Set-PSReadLineOption -PredictionSource HistoryAndPlugin  # 历史+插件提示
Set-PSReadLineOption -EditMode Vi                        # Vi 编辑模式（Esc 后可用 vim 键位）
Set-PSReadlineKeyHandler -Key Tab -Function MenuComplete # Tab 菜单补全
Set-PSReadLineKeyHandler -Chord "Ctrl+RightArrow" -Function ForwardWord  # 按单词前进

# Ctrl+e：在 nvim 中打开当前目录
Set-PSReadlineKeyHandler -Chord "Ctrl+e" -ScriptBlock {
    [Microsoft.PowerShell.PSConsoleReadLine]::RevertLine()
    [Microsoft.PowerShell.PSConsoleReadLine]::Insert('nvim')
    [Microsoft.PowerShell.PSConsoleReadLine]::AcceptLine()
}

# Ctrl+f：fzf 选择文件并 cd 到其所在目录
Set-PSReadlineKeyHandler -Chord "Ctrl+f" -ScriptBlock {
    [Microsoft.PowerShell.PSConsoleReadLine]::RevertLine()
    [Microsoft.PowerShell.PSConsoleReadLine]::Insert('$sel = fzf; if ($sel) { Set-Location (Split-Path $sel) }')
    [Microsoft.PowerShell.PSConsoleReadLine]::AcceptLine()
}

# ------------------------------------------------------------
# 常用别名与函数
# ------------------------------------------------------------
Set-Alias vim nvim          # vim -> nvim
Set-Alias cc g++            # cc -> g++
Set-Alias touch New-Item    # touch 新建文件

function cj { cd .. }       # 返回上一级
function et { exit }        # 退出
function lt { tree /f /a }  # 树状目录

# cat 彩色输出（需要 scoop install lolcat）
# Set-Alias cat lolcat
# function dl { dir | lolcat }

# ------------------------------------------------------------
# fzf 终端配色与预览（需要 scoop install fzf bat）
# ------------------------------------------------------------
$ENV:FZF_DEFAULT_OPTS = @"
--layout=reverse
--preview 'bat --style=numbers --color=always --line-range :500 {}'
--color=bg+:#313244,spinner:#f5e0dc,hl:#f38ba8
--color=fg:#cdd6f4,header:#f38ba8,info:#cba6f7,pointer:#f5e0dc
--color=marker:#f5e0dc,fg+:#cdd6f4,prompt:#cba6f7,hl+:#f38ba8
"@

# ------------------------------------------------------------
# ls 彩色输出（Color-List）
# ------------------------------------------------------------
function Color-List($str) {
    $regex_opts = ([System.Text.RegularExpressions.RegexOptions]::IgnoreCase -bor [System.Text.RegularExpressions.RegexOptions]::Compiled)
    $fore = $Host.UI.RawUI.ForegroundColor
    $compressed = New-Object System.Text.RegularExpressions.Regex('\.(zip|tar|gz|rar|jar|war|7z)$', $regex_opts)
    $executable = New-Object System.Text.RegularExpressions.Regex('\.(exe|bat|cmd|py|ps1|psm1|vbs|rb|reg|sh|zsh)$', $regex_opts)
    $code_files = New-Object System.Text.RegularExpressions.Regex('\.(ini|csv|log|xml|yml|json|java|c|cpp|css|sass|js|ts|jsx|tsx|vue)$', $regex_opts)
    $head_files = New-Object System.Text.RegularExpressions.Regex('\.(h)$', $regex_opts)
    $mark_files = New-Object System.Text.RegularExpressions.Regex('\.(md)$', $regex_opts)
    $itemList = @()
    Invoke-Expression ("Get-ChildItem" + " " + $str) | ForEach-Object {
        $item = New-Object object
        if ($_.GetType().Name -eq 'DirectoryInfo') {
            $item | Add-Member NoteProperty name ("`e[34m" + $_.name) # 目录蓝色
        }
        elseif ($compressed.IsMatch($_.Name)) {
            $item | Add-Member NoteProperty name ("`e[31m" + $_.name) # 压缩文件红色
        }
        elseif ($executable.IsMatch($_.Name)) {
            $item | Add-Member NoteProperty name ("`e[36m" + $_.name) # 可执行文件青色
        }
        elseif ($code_files.IsMatch($_.Name)) {
            $item | Add-Member NoteProperty name ("`e[33m" + $_.name) # 代码文件黄色
        }
        elseif ($head_files.IsMatch($_.Name)) {
            $item | Add-Member NoteProperty name ("`e[32m" + $_.name) # 头文件绿色
        }
        elseif ($mark_files.IsMatch($_.Name)) {
            $item | Add-Member NoteProperty name ("`e[35m" + $_.name) # Markdown 紫色
        }
        else {
            $item | Add-Member NoteProperty name ("`e[37m" + $_.name)
        }
        $itemList += $item
    }
    echo $itemList | Format-Wide -AutoSize
}
function ls { Color-List "-Exclude .*" }
function ll { Color-List "$args" }

# ============================================================
# 个人工具（按需取消注释；均依赖额外安装的软件）
# ============================================================

# Ctrl+w：快速回到常用目录（改成你自己的目录）
# Set-PSReadlineKeyHandler -Chord "Ctrl+w" -ScriptBlock {
#     [Microsoft.PowerShell.PSConsoleReadLine]::RevertLine()
#     [Microsoft.PowerShell.PSConsoleReadLine]::Insert('Set-Location E:\')
#     [Microsoft.PowerShell.PSConsoleReadLine]::AcceptLine()
# }

# 音乐/打字/资讯等（scoop install musicfox typioca 等）
# Set-Alias wyy musicfox
# Set-Alias dazi typioca

# 系统信息/资源监控（scoop install fastfetch btop）
# function n { fastfetch }
# function top { btop }

# AI 命令行工具
# Set-Alias chat deepseek
# function ai { cline --tui }

# LeetCode（leetgo）
# Set-Alias lc leetgo
# function lci { leetgo init -t cn -l cpp }
# function lce { leetgo edit last }
# function lct { leetgo test last -L }
# function lcs { leetgo submit last }

# Hexo 博客
# function hpp { (hexo clean) -and (hexo generate) -and (hexo deploy) }
# function hss { hexo server }

# 代理开关（端口改成你自己的）
# function pro     { $env:HTTP_PROXY = "socks5://127.0.0.1:13140"; $env:HTTPS_PROXY = "socks5://127.0.0.1:13140" }
# function prohttp { $env:HTTP_PROXY = "http://127.0.0.1:13141";  $env:HTTPS_PROXY = "http://127.0.0.1:13141" }
# function unpro   { $env:HTTP_PROXY = ""; $env:HTTPS_PROXY = "" }
