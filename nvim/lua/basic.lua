-- utf8
vim.g.encoding = "UTF-8"
vim.o.fileencoding = "UTF-8"
-- jkhl 移动时光标周围保留8行
vim.o.scrolloff = 8
vim.o.sidescrolloff = 8
-- 使用相对行号
vim.wo.number = true
vim.wo.relativenumber = true
vim.wo.numberwidth = 1
-- 高亮所在行
vim.wo.cursorline = true
-- 显示左侧图标指示列
vim.wo.signcolumn = "number" -- 符号显示在行号位置（错误时行号被图标替换），不占单独一列
-- 右侧参考线，超过表示代码太长了，考虑换行
vim.opt.history = 200
-- 缩进2个空格等于一个Tab
vim.o.tabstop = 4
vim.opt.softtabstop = 4
vim.opt.shiftround = true
-- >> << 时移动长度
vim.o.shiftwidth = 4
-- 空格替代tab
vim.o.expandtab = true
-- 新行对齐当前行
vim.o.autoindent = true
vim.o.smartindent = true
-- 搜索大小写不敏感，除非包含大写
vim.opt.ignorecase = true
vim.opt.smartcase = true
-- 搜索不要高亮
vim.opt.hlsearch = true
-- 边输入边搜索
vim.opt.incsearch = true
-- 命令行高为2，提供足够的显示空间
vim.opt.cmdheight = 0
-- 当文件被外部程序修改时，自动加载
vim.opt.autoread = true
vim.bo.autoread = true
-- 禁止折行
vim.wo.wrap = true
-- 光标在行首尾时<Left><Right>可以跳到下一行
vim.opt.whichwrap = "<,>,[,]"
-- 允许隐藏被修改过的buffer
vim.opt.hidden = true
-- 鼠标支持
vim.opt.mouse = "a"
-- 禁止创建备份文件
vim.opt.backup = false
vim.opt.writebackup = false
vim.opt.swapfile = false
-- 持久化撤销（swapfile/backup 已关闭，崩溃/断电后靠它恢复编辑内容）
vim.opt.undofile = true
local undo_dir = vim.fn.stdpath("data") .. "/undo"
vim.opt.undodir = undo_dir
vim.fn.mkdir(undo_dir, "p")
-- smaller updatetime
vim.opt.updatetime = 200
-- 设置 timeoutlen 为等待键盘快捷键连击时间500毫秒，可根据需要设置
vim.opt.timeoutlen = 200
-- split window 从下边和右边出现
vim.opt.splitbelow = true
vim.opt.splitright = true
-- 自动补全不自动选中
vim.opt.completeopt = "menu,menuone,noselect"
-- 样式
vim.opt.termguicolors = true
vim.opt.termguicolors = true
-- 是否显示不可见字符
vim.opt.list = true
-- 不可见字符的显示，这里只把空格显示为一个点
-- 补全增强
vim.opt.wildmenu = true
-- Dont' pass messages to |ins-completin menu|
vim.opt.shortmess = vim.o.shortmess .. "c"
-- 补全最多显示10行
vim.opt.pumheight = 6
-- 永远显示 tabline 2 0 1  bufferline中
vim.opt.showtabline = 2
-- 使用增强状态栏插件后不再需要 vim 的模式提示
vim.opt.showmode = false
-- 配置剪切板
vim.opt.clipboard = "unnamedplus"
-- Windows 剪贴板依赖 win32yank，缺失时启动给出一次提示
if vim.fn.has("win32") == 1 and vim.fn.executable("win32yank") ~= 1 then
    vim.notify("未检测到 win32yank，系统剪贴板不可用（scoop install win32yank）", vim.log.levels.WARN)
end
-- 使用正斜杠路径：nvim-treesitter 等插件经 shell 执行命令时会把 / 转回 \，
-- 若为 false，cmd.exe 会把 D:/CppApp 里的 /C 误当开关导致 TSUpdate(Sync) 报错
vim.opt.shellslash = true
-- 自动跳转文件目录
vim.opt.autochdir = true
vim.opt.nrformats = "bin,hex,alpha"
