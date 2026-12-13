-- gitsigns查看更改记录
return function(bufnr)
    local gs = package.loaded.gitsigns

    local function map(mode, l, r, opts)
        opts = opts or {}
        opts.buffer = bufnr
        vim.keymap.set(mode, l, r, opts)
    end

    -- Navigation
    map("n", "<leader>gj", function()
        if vim.wo.diff then
            return "]c"
        end
        vim.schedule(function()
            gs.next_hunk()
        end)
        return "<Ignore>"
    end, { expr = true, desc = "下一个改动块" })

    map("n", "<leader>gk", function()
        if vim.wo.diff then
            return "[c"
        end
        vim.schedule(function()
            gs.prev_hunk()
        end)
        return "<Ignore>"
    end, { expr = true, desc = "上一个改动块" })

    map({ "n", "v" }, "<leader>gs", ":Gitsigns stage_hunk<CR>", { desc = "暂存改动块" })
    map("n", "<leader>gS", gs.stage_buffer, { desc = "暂存整个缓冲区" })
    map("n", "<leader>gu", gs.undo_stage_hunk, { desc = "取消暂存" })
    map({ "n", "v" }, "<leader>gr", ":Gitsigns reset_hunk<CR>", { desc = "重置改动块" })
    map("n", "<leader>gR", gs.reset_buffer, { desc = "重置缓冲区" })
    map("n", "<leader>gp", gs.preview_hunk, { desc = "预览改动" })
    map("n", "<leader>gb", function()
        gs.blame_line({ full = true })
    end, { desc = "行归属" })
    map("n", "<leader>gd", gs.diffthis, { desc = "查看差异" })
    map("n", "<leader>gD", function()
        gs.diffthis("~")
    end, { desc = "对比 ~ 版本" })
    -- toggle
    map("n", "<leader>gtd", gs.toggle_deleted, { desc = "切换显示删除行" })
    map("n", "<leader>gtb", gs.toggle_current_line_blame, { desc = "切换行归属" })
    -- Text object
    map({ "o", "x" }, "ig", ":<C-U>Gitsigns select_hunk<CR>", { desc = "选中改动块" })
end
