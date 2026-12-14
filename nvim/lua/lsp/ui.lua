-- 自定义图标
local diag_icons = {
    [vim.diagnostic.severity.ERROR] = "",
    [vim.diagnostic.severity.WARN] = "",
    [vim.diagnostic.severity.INFO] = "",
    [vim.diagnostic.severity.HINT] = "󰌶",
}

vim.diagnostic.config({
    virtual_text = {
        prefix = function(diagnostic)
            return (diag_icons[diagnostic.severity] or "") .. " "
        end,
        source = "if_many",
    },
    update_in_insert = true,
    signs = {
        text = diag_icons,
        numhl = {
            [vim.diagnostic.severity.ERROR] = "DiagnosticSignError",
            [vim.diagnostic.severity.WARN] = "DiagnosticSignWarn",
            [vim.diagnostic.severity.INFO] = "DiagnosticSignInfo",
            [vim.diagnostic.severity.HINT] = "DiagnosticSignHint",
        },
    },
})

-- lspkind
local lspkind = require("lspkind")
lspkind.init({
    mode = "symbol_text",
    preset = "codicons",
    symbol_map = {
        Text = "󰉿",
        Method = "",
        Function = "󰊕",
        Constructor = "",
        Field = "󰜢",
        Variable = "󰀫",
        Class = "󰠱",
        Interface = "󰒪",
        Module = "",
        Property = "󰜣",
        Unit = "",
        Value = "󰎠",
        Enum = "",
        Keyword = "󰌋",
        Snippet = "",
        Color = "󰏘",
        File = "󰈙",
        Reference = "󰋺",
        Folder = "󰉋",
        EnumMember = "",
        Constant = "󰏿",
        Struct = "󰙅",
        Event = "",
        Operator = "󰆕",
        TypeParameter = "",
    },
})

-- lspsaga 2.x：只保留 2.x 真实存在的键。1.x 的 debug / *_sign / code_action_icon /
-- finder_action_keys 等键在 2.x 已被移除，写进去只会被合并而无人读取。
-- 想恢复自定义时：诊断符号交给 vim.diagnostic，其余看 2.x 的 finder/code_action/rename/definition 段。
local lspsaga = require("lspsaga")
lspsaga.setup({
    ui = {
        title = true, -- 2.x 默认即 true
        border = "rounded", -- 2.x 默认即 rounded
    },
    -- 下面两项是原来唯一真正生效的自定义，保持原状
    lightbulb = {
        enable = false, -- 默认 true，这里保持关闭
    },
    symbol_in_winbar = {
        enable = false, -- 默认 true，这里保持关闭
    },
    -- 以下取值与 2.x 默认一致，显式写出便于以后调整
    outline = {
        win_position = "right",
        win_width = 30,
        detail = true,
        auto_preview = true,
        auto_close = true,
        keys = {
            toggle_or_jump = "o",
        },
    },
})

local M = {}
-- 为 cmp.lua 提供参数格式
M.formatting = {
    format = lspkind.cmp_format({
        mode = "symbol_text",

        maxwidth = 50, -- prevent the popup from showing more than provided characters (e.g 50 will not show more than 50 characters)
        before = function(entry, vim_item)
            -- Source 显示提示来源
            vim_item.menu = "[" .. string.upper(entry.source.name) .. "]"
            return vim_item
        end,
    }),
}

return M
