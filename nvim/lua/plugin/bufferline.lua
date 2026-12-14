local bufferline = require("utils").safe_require("bufferline")
if not bufferline then
    return
end

-- https://github.com/akinsho/bufferline.nvim#configuration
bufferline.setup({
    options = {
        numbers = "ordinal",

        -- 关闭 Tab 的命令
        close_command = "bdelete! %d",
        right_mouse_command = "bdelete! %d",

        hover = {
            enabled = true,
            delay = 200,
            reveal = { "close" },
        },
        -- 侧边栏配置
        -- 左侧让出 nvim-tree 的位置，显示文字 File Explorer
        offsets = {
            {
                filetype = "NvimTree",
                text = "File Explorer",
                highlight = "Directory",
                text_align = "left",
            },
        },
        -- 使用 nvim 内置 LSP 诊断
        diagnostics = "nvim_lsp",
        ---@diagnostic disable-next-line: unused-local
        diagnostics_indicator = function(count, level, diagnostics_dict, context)
            local s = " "
            for e, n in pairs(diagnostics_dict) do
                local sym = e == "error" and "" or (e == "warning" and "" or "")
                s = s .. n .. sym
            end
            return s
        end,
    },
})
