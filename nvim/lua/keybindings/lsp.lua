-- lsp 回调函数快捷键设置
return function(mapbuf)
    local opt = { noremap = true, silent = true }
    local function bind(lhs, rhs, desc)
        mapbuf("n", lhs, rhs, vim.tbl_extend("force", { desc = desc }, opt))
    end
    -- 全部收进 <leader>l 前缀，把 gd / gt / gh / gr* / gp / gj / gk 还给 Neovim 内置
    bind("<leader>lf", "<cmd>lua vim.lsp.buf.format {async = true}<CR>", "格式化")
    bind("<leader>ln", "<cmd>Lspsaga rename<CR>", "重命名")
    bind("<leader>la", "<cmd>Lspsaga code_action<CR>", "代码操作")
    bind("<leader>ld", "<cmd>Lspsaga goto_definition<CR>", "跳转到定义")
    bind("<leader>lp", "<cmd>Lspsaga peek_definition<CR>", "预览定义")
    bind("<leader>lh", "<cmd>Lspsaga hover_doc<cr>", "悬停文档")
    bind("<leader>lr", "<cmd>Lspsaga lsp_finder<CR>", "查找引用")
    bind("<leader>lq", "<cmd>Lspsaga show_line_diagnostics<CR>", "显示当前行诊断")
    bind("<leader>lj", "<cmd>Lspsaga diagnostic_jump_next<CR>", "下一个诊断")
    bind("<leader>lk", "<cmd>Lspsaga diagnostic_jump_prev<CR>", "上一个诊断")
    bind("<F8>", "<cmd>Lspsaga outline<CR>", "大纲")
end
