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

-- lspsaga 2.x：只保留 2.x 真实存在的键。
-- 原先那一批是 1.x 键名（debug / use_saga_diagnostic_sign / error_sign / warn_sign /
-- hint_sign / infor_sign / diagnostic_header_icon / code_action_icon / code_action_prompt /
-- finder_definition_icon / finder_reference_icon / max_preview_lines / finder_action_keys /
-- code_action_keys / rename_action_keys / definition_preview_icon / rename_prompt_prefix /
-- rename_output_qflist / server_filetype_map / diagnostic_prefix_format /
-- diagnostic_message_format / highlight_prefix）：2.x 已全部移除，写进去只会被
-- tbl_deep_extend 合进 config 而无人读取，即"配了不生效"。
-- 本次只做版本对齐，不补新键，保持当前实际显示效果不变。
-- 这些旧键在 2.x 的对应位置（以后想恢复自定义时看这里）：
--   * *_sign / diagnostic_*_format / highlight_prefix -> diagnostic 段
--     （当前诊断符号由上面 vim.diagnostic.config 统一负责）
--   * code_action_icon / code_action_prompt -> lightbulb 段 + ui.code_action
--   * finder_action_keys / code_action_keys / rename_action_keys
--     -> finder.keys / code_action.keys / rename.keys（2.x 里 split/vsplit 默认键位与 1.x 相反）
--   * max_preview_lines / definition_preview_icon -> definition 段
--   * rename_prompt_prefix -> rename 段
--   * outline.keys.expand_or_jump -> outline.keys.toggle_or_jump
--   * use_saga_diagnostic_sign -> 2.x 无此开关，诊断符号完全交给 vim.diagnostic
-- 注意：outline 的 quit 原来写的是 "<F8>"，但它同样从未生效（2.x 默认是 "q"）。
-- 若想让 F8 真正关闭 outline，需要显式加 keys = { quit = "<F8>" }，那属于行为变更，不在本次修正内。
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
