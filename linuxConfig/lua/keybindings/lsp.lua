-- lsp 回调函数快捷键设置
return function(mapbuf)
    local opt = { noremap = true, silent = true }
    local function bind(lhs, rhs, desc)
        mapbuf("n", lhs, rhs, vim.tbl_extend("force", { desc = desc }, opt))
    end
    bind("<leader>s", "<cmd>lua vim.lsp.buf.format {async = true}<CR>", "格式化")
    bind("<leader>cm", "<cmd>Lspsaga rename<CR>", "重命名")
    bind("<leader>ca", "<cmd>Lspsaga code_action<CR>", "代码操作")
    bind("gd", "<cmd>Lspsaga goto_definition<CR>", "跳转到定义")
    bind("gt", "<cmd>Lspsaga peek_definition<CR>", "预览定义")
    bind("gh", "<cmd>Lspsaga hover_doc<cr>", "悬停文档")
    bind("gr", "<cmd>Lspsaga lsp_finder<CR>", "查找引用")
    bind("gp", "<cmd>Lspsaga show_line_diagnostics<CR>", "显示当前行诊断")
    bind("gj", "<cmd>Lspsaga diagnostic_jump_next<CR>", "下一个诊断")
    bind("gk", "<cmd>Lspsaga diagnostic_jump_prev<CR>", "上一个诊断")
    bind("<F8>", "<cmd>Lspsaga outline<CR>", "大纲")
end
