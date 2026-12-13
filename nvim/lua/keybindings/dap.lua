-- nvim-dap
return function()
    local map = vim.api.nvim_set_keymap
    local opt = { noremap = true, silent = true }
    -- 结束
    map(
        "n",
        "<S-F5>",
        ":lua require'dap'.terminate()<CR>"
            .. ":lua require'dap'.disconnect()<CR>"
            .. ":lua require'dap'.close()<CR>"
            .. ":lua require'dap.repl'.close()<CR>"
            .. ":lua require'dapui'.close()<CR>"
            .. ":lua require('dap').clear_breakpoints()<CR>"
            .. "<C-w>o",
        opt
    )
    -- 开始/继续
    map("n", "<C-F5>", ":lua require'dap'.continue()<CR>", opt)
    -- 设置断点
    map("n", "<F6>", ":lua require'dap'.toggle_breakpoint()<CR>", opt)
    map("n", "<S-F6>", ":lua require'dap'.clear_breakpoints()<CR>", opt)
    --  stepOver, stepOut, stepInto
    map("n", "<F12>", ":lua require'dap'.step_over()<CR>", opt)
    map("n", "<S-F7>", ":lua require'dap'.step_out()<CR>", opt)
    map("n", "<F7>", ":lua require'dap'.step_into()<CR>", opt)
    -- 弹窗
    map("n", "<S-F12>", ":lua require'dapui'.eval()<CR>", opt)
    -- 重启
    map("n", "<F10>", ":lua require'dap'.restart()<CR>", opt)
    map("n", "<S-F10>", ":lua require'dap'.terminate()<CR>", opt)
end
