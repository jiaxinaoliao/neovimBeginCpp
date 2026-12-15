-- leader key 为,
vim.g.mapleader = ","
vim.g.maplocalleader = ","

local opt = {
    noremap = true,
    silent = true,
}

local map = vim.api.nvim_set_keymap

-- $跳到行尾不带空格 (交换$ 和 g_)
map("v", "$", "g_", opt)
map("v", "g_", "$", opt)
map("n", "$", "g_", opt)
map("n", "g_", "$", opt)

-- 命令行下 Ctrl+j/k  上一个下一个
map("c", "<C-j>", "<C-n>", { noremap = false })
map("c", "<C-k>", "<C-p>", { noremap = false })

-- fix :set wrap
vim.keymap.set("n", "j", "v:count == 0 ? 'gj' : 'j'", { expr = true, silent = true })
vim.keymap.set("n", "k", "v:count == 0 ? 'gk' : 'k'", { expr = true, silent = true })

-- 上下滚动浏览
map("n", "<C-j>", "5j", opt)
map("n", "<C-k>", "5k", opt)
map("v", "<C-j>", "5j", opt)
map("v", "<C-k>", "5k", opt)

-- magic search
map("n", "?", "/\\v", { noremap = true, silent = false })
map("v", "?", "/\\v", { noremap = true, silent = false })

-- visual模式下缩进代码
map("v", "<", "<gv", opt)
map("v", ">", ">gv", opt)
-- 上下移动选中文本
map("v", "J", ":move '>+1<CR>gv=gv", opt)
map("v", "K", ":move '<-2<CR>gv=gv", opt)

-- 在visual mode 里粘贴不要复制
map("v", "p", '"_dP', opt)

-- 保存（w 保持原生词移动；跳词在 <leader>w）
map("n", "<leader>s", "<cmd>w<CR>", opt)
-- 退出
map("n", "<leader>q", "<cmd>q<CR>", opt)
map("i", "jj", "<ESC>", opt)

-- insert 模式下，跳到行首行尾
map("i", "<C-h>", "<ESC>I", opt)
map("i", "<C-l>", "<ESC>A", opt)
map("i", "<C-j>", "<ESC>ja", opt)
map("i", "<C-k>", "<ESC>ka", opt)

------------------------------------------------------------------
-- windows 分屏快捷键
------------------------------------------------------------------
-- 取消 s 默认功能
map("n", "s", "", opt)
map("n", "sv", ":vsp<CR>", opt)
map("n", "sb", ":sp<CR>", opt)
-- 关闭当前
map("n", "sc", "<C-w>c", opt)
-- 关闭其他
map("n", "so", "<C-w>o", opt)
-- ctrl + hjkl  窗口之间跳转
map("n", "H", "<C-w>h", opt)
map("n", "J", "<C-w>j", opt)
map("n", "K", "<C-w>k", opt)
map("n", "L", "<C-w>l", opt)
-- <leader> + hjkl 窗口之间跳转
map("n", "<leader>h", "<C-w>h", opt)
map("n", "<leader>j", "<C-w>j", opt)
map("n", "<leader>k", "<C-w>k", opt)
map("n", "<leader>l", "<C-w>l", opt)
-- 左右比例控制
map("n", "<C-Right>", ":vertical resize -5<CR>", opt)
map("n", "<C-Left>", ":vertical resize +5<CR>", opt)
map("n", "s,", ":vertical resize +1<CR>", opt)
map("n", "s.", ":vertical resize -1<CR>", opt)
-- 上下比例
map("n", "sj", ":resize -1<CR>", opt)
map("n", "sk", ":resize +1<CR>", opt)
map("n", "<C-Down>", ":resize -5<CR>", opt)
map("n", "<C-Up>", ":resize +5<CR>", opt)
-- 相等比例
map("n", "s=", "<C-w>=", opt)
-- tab 隐藏
map("n", "<CA-z>", ":let &showtabline = (&showtabline == 2 ? 0 : 2)<CR>", opt)
map("n", "<SA-z>", ":let &laststatus = (&laststatus == 3 ? 0 : 3)<CR>", opt)

-- Terminal相关
map("n", "stb", ":sp | terminal pwsh -nologo<CR>", opt)
map("n", "stv", ":vsp | terminal pwsh -nologo<CR>", opt)
map("n", "ss", ":terminal pwsh -nologo<CR>", opt)
-- Esc 回 Normal 模式
map("t", "jj", "<C-\\><C-n>", opt)
map("t", "<C-h>", [[<C-\><C-N><C-w>h]], opt)
map("t", "<C-j>", [[<C-\><C-N><C-w>j]], opt)
map("t", "<C-k>", [[<C-\><C-N><C-w>k]], opt)
map("t", "<C-l>", [[<C-\><C-N><C-w>l]], opt)
map("t", "<leader>h", [[<C-\><C-N><C-w>h]], opt)
map("t", "<leader>j", [[<C-\><C-N><C-w>j]], opt)
map("t", "<leader>k", [[<C-\><C-N><C-w>k]], opt)
map("t", "<leader>l", [[<C-\><C-N><C-w>l]], opt)

map("n", "tbn", "<cmd>tabnew<CR>", opt)
map("n", "tbx", "<cmd>tabnext<CR>", opt)
map("n", "tbc", "<cmd>tabclose<CR>", opt)
--------------------------------------------------------------------
-- 插件快捷键
-- treesitter 折叠（挪到 <leader>z 前缀，恢复 zz 居中与 Z 的原生用法）
map("n", "<leader>zc", ":foldclose<CR>", opt)
map("n", "<leader>zo", ":foldopen<CR>", opt)
-- 跳词：<leader>w（flash）；f/F/t/T 保持原生
-- nvim-tree
map("n", "<A-m>", ":NvimTreeToggle<CR>", opt)
-- 左右Tab切换
map("n", "<A-h>", ":BufferLineCyclePrev<CR>", opt)
map("n", "<A-l>", ":BufferLineCycleNext<CR>", opt)
-- 关闭当前 buffer
map("n", "xx", ":bdelete!<CR>", opt)
vim.keymap.set("n", "xc", function()
    vim.cmd("bdelete!")
    if #vim.api.nvim_list_wins() > 1 then
        vim.cmd("close")
    end
end, { silent = true })
-- 关闭左/右侧标签页
map("n", "<leader>xh", ":BufferLineCloseLeft<CR>", opt)
map("n", "<leader>xl", ":BufferLineCloseRight<CR>", opt)
-- 关闭其他标签页
map("n", "<leader>xo", ":BufferLineCloseOthers<CR>", opt)
-- 关闭选中标签页
map("n", "<leader>xp", ":BufferLinePickClose<CR>", opt)

-- 翻译
map("n", "<leader>fy", ":Translate<CR>", opt)

-- 浮窗查看按键说明（q / <Esc> 关闭）
map("n", "<leader>?", ":lua require('mapdoc').open()<CR>", opt)

-- Telescope
map("n", "<C-f>", ":Telescope find_files<CR>", opt)
map("n", "<C-p>", ":Telescope live_grep<CR>", opt)
map("n", "<C-b>", ":Telescope buffers<CR>", opt)

-- ctrl + / 注释
map("n", "<C-/>", "gcc", { noremap = false })
map("v", "<C-/>", "gc", { noremap = false })

-- ctrl + s 保存 + 格式化（外部工具优先，没有则 LSP 兜底，结果会落盘）
map("n", "<C-s>", ":lua require('lsp.formatter').save_and_format()<CR>", opt)

map("n", "cam", ":CellularAutomaton make_it_rain<CR>", opt)
map("n", "cag", ":CellularAutomaton game_of_life<CR>", opt)
