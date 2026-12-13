-- 自定义 toggleterm 3个不同类型的命令行窗口
-- <leader>tt 浮动
-- <leader>tb 右侧
-- <leader>tc 下方
-- 特殊lazygit 窗口，需要安装lazygit
-- <leader>tg lazygit
return function(toggleterm)
    vim.keymap.set({ "n", "t" }, "tt", toggleterm.toggleA)
    vim.keymap.set({ "n", "t" }, "tb", toggleterm.toggleB)
    vim.keymap.set({ "n", "t" }, "tc", toggleterm.toggleC)
    vim.keymap.set({ "n", "t" }, "tg", toggleterm.toggleG)
end
