local status, lualine = pcall(require, "lualine")
if not status then
    vim.notify("没有找到 lualine")
    return
end

lualine.setup({
    options = {
        -- 全透明文字化状态栏：所有区块无背景，模式用文字颜色区分（catppuccin 原色）
        theme = {
            normal = {
                a = { fg = "#a5adce", bg = "NONE", gui = "bold" },
                b = { fg = "#a5adce", bg = "NONE" },
                c = { fg = "#a5adce", bg = "NONE" },
            },
            insert = {
                a = { fg = "#a6e3a1", bg = "NONE", gui = "bold" },
                b = { fg = "#a5adce", bg = "NONE" },
                c = { fg = "#a5adce", bg = "NONE" },
            },
            visual = {
                a = { fg = "#cba6f7", bg = "NONE", gui = "bold" },
                b = { fg = "#a5adce", bg = "NONE" },
                c = { fg = "#a5adce", bg = "NONE" },
            },
            replace = {
                a = { fg = "#f38ba8", bg = "NONE", gui = "bold" },
                b = { fg = "#a5adce", bg = "NONE" },
                c = { fg = "#a5adce", bg = "NONE" },
            },
            command = {
                a = { fg = "#f9e2af", bg = "NONE", gui = "bold" },
                b = { fg = "#a5adce", bg = "NONE" },
                c = { fg = "#a5adce", bg = "NONE" },
            },
            inactive = {
                a = { fg = "#6c7086", bg = "NONE" },
                b = { fg = "#6c7086", bg = "NONE" },
                c = { fg = "#6c7086", bg = "NONE" },
            },
        },
        -- 分割线
        component_separators = {
            left = "", --" or | or "
            right = "", --" or | or "
        },
        section_separators = {
            left = "", --"  or  or "
            right = "", --" or  or "
        },
        globalstatus = true,
        -- 组件默认左右各 1 格 padding：分隔符留空时组件间正好 2 格，间距适中
        padding = 1,
    },
    extensions = { "nvim-tree" },
    sections = {
        lualine_a = {
            {
                "mode",
                right_padding = 2,
            },
        },
        lualine_c = {
            -- "filename", -- 文件名已隐藏（需要时取消注释）
            {
                "lsp_progress",
                spinner_symbols = { "󰇊", "󰇋", "󰇌", "󰇍", "󰇎", "󰇏" },
            },
        },
        lualine_x = {
            "filesize",
            "encoding",
            {
                "fileformat",
                symbols = {
                    unix = "LF",
                    dos = "CRLF",
                    mac = "CR",
                },
            },
            "filetype",
        },
        lualine_y = {
            {
                "progress", -- 右侧百分比（Top/75%），显式声明以便控制间距
                right_padding = 1,
            },
        },
        lualine_z = {
            {
                "location",
                left_padding = 0,
                -- 默认 %3d:%-2d 右对齐会自带前导空格，改为紧凑格式
                fmt = function()
                    return string.format("%d:%d", vim.fn.line("."), vim.fn.charcol("."))
                end,
            },
        },
    },
})
