local lualine = require("utils").safe_require("lualine")
if not lualine then
    return
end

local function file_progress()
    local cur = vim.fn.line(".")
    local total = vim.fn.line("$")
    local percent
    if total <= 1 then
        percent = 100
    else
        -- 把首行映射为 1%、末行映射为 100%，无论文件有多少行
        percent = 1 + math.floor(((cur - 1) * 99) / (total - 1))
    end
    -- Lua 函数组件的返回值不会经过 lualine 的 % 转义，statusline 中需写成 %%
    return percent .. "%%"
end

local function mode_progress_color()
    -- 跟随当前模式的左侧模式块颜色：lualine 用 mode_suffix 选择 theme[mode].a；
    -- 未单独配置的模式（如 terminal）回退到 normal.a。
    -- 注意：get_mode_suffix() 是 lualine 的内部 API，不是公开稳定接口；
    -- 当前已验证版本见 lazy-lock.json，升级 lualine 后需复查此函数。
    local mode = require("lualine.highlight").get_mode_suffix():sub(2)
    local theme = require("lualine").get_config().options.theme
    local a = (theme[mode] or theme.normal).a
    return { fg = a.fg, bg = a.bg or "NONE", gui = a.gui }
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
        lualine_c = {},
        lualine_x = {
            "filesize",
        },
        lualine_y = {
            {
                file_progress,
                right_padding = 1,
                -- 与左侧当前模式块（lualine_a）保持相同的 fg/bg/gui
                color = mode_progress_color,
            },
        },
        lualine_z = {},
    },
})
