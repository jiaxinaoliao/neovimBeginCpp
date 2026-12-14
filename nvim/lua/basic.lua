vim.g.encoding = "UTF-8"
vim.o.fileencoding = "UTF-8"

vim.o.scrolloff = 8
vim.o.sidescrolloff = 8

vim.wo.number = true
vim.wo.relativenumber = true
vim.wo.numberwidth = 1
vim.wo.cursorline = true
-- 符号画在行号位置，不单独占一列
vim.wo.signcolumn = "number"
vim.opt.history = 200

vim.o.tabstop = 4
vim.opt.softtabstop = 4
vim.opt.shiftround = true
vim.o.shiftwidth = 4
vim.o.expandtab = true
vim.o.autoindent = true
vim.o.smartindent = true

vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.hlsearch = true
vim.opt.incsearch = true

vim.opt.cmdheight = 0
vim.opt.autoread = true
vim.bo.autoread = true
vim.wo.wrap = true
-- 光标在行首/行尾时 <Left>/<Right> 可以跳到下一行
vim.opt.whichwrap = "<,>,[,]"
vim.opt.hidden = true
vim.opt.mouse = "a"

vim.opt.backup = false
vim.opt.writebackup = false
vim.opt.swapfile = false
-- 持久化撤销：swapfile/backup 关闭后，崩溃或断电靠它恢复编辑内容
vim.opt.undofile = true
local undo_dir = vim.fn.stdpath("data") .. "/undo"
vim.opt.undodir = undo_dir
vim.fn.mkdir(undo_dir, "p")

vim.opt.updatetime = 200
vim.opt.timeoutlen = 200

vim.opt.splitbelow = true
vim.opt.splitright = true

vim.opt.completeopt = "menu,menuone,noselect"
vim.opt.termguicolors = true
vim.opt.list = true
vim.opt.wildmenu = true
-- 不把消息写进 insert-completion 菜单
vim.opt.shortmess = vim.o.shortmess .. "c"
vim.opt.pumheight = 6
vim.opt.showtabline = 2
-- 已用 lualine 显示模式，关掉 vim 自带提示
vim.opt.showmode = false
vim.opt.clipboard = "unnamedplus"

-- 必须用正斜杠路径：nvim-treesitter 经 shell 执行命令时会把 / 转回 \，
-- 若为 false，cmd.exe 会把 D:/CppApp 里的 /C 当成开关，导致 TSUpdate 报错
vim.opt.shellslash = true

-- 切换 buffer 时 cwd 跟随文件（文件树/终端跟随当前文件）
vim.opt.autochdir = true
vim.opt.nrformats = "bin,hex,alpha"
