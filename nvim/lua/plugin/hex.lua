-- https://github.com/RaafatTurki/hex.nvim
local hex = require("utils").safe_require("hex", "hex.nvim")
if not hex then
    return
end

require("hex").setup({
    dump_cmd = "xxd",
    assemble_cmd = "xxd -r",
    is_buf_binary_pre_read = function()
        return false
    end,
    is_buf_binary_post_read = function()
        return false
    end,
})

-- ═══ 猴子补丁：覆盖 hex.nvim 内部函数（升级 hex.nvim 后需要复查）════════════════
-- 依赖：hex.nvim/lua/hex/utils.lua 的 dump_to_hex(hex_dump_cmd)
-- 已验证版本：lazy-lock 中 hex.nvim @ 4992bce（master）
-- 作用：进 hex 视图时改用「清空 buffer + read !xxd」而不是上游的「%! 过滤」，
--       并顺手清 undo 历史、断开该 buffer 的 LSP、把 ft 设成 xxd；
--       避免 hex 视图被 LSP 当源码解析、undo 跨模式保留。
-- 还依赖同模块的 drop_undo_history() / dettach_all_lsp_clients_from_current_buf()（只做可选调用）。
-- 失效表现：不报错，但 hex 视图下 LSP 可能继续附着、undo 历史可能保留。
-- 自查：:lua print(debug.getinfo(require("hex.utils").dump_to_hex).source)
--       来源若指向 hex.nvim 目录，说明补丁没生效（函数名被上游改了）。
-- ═══════════════════════════════════════════════════════════════════════════════
local hex_utils = require("hex.utils")
if type(hex_utils.dump_to_hex) ~= "function" then
    vim.notify(
        "[hex] 内部函数 dump_to_hex 不存在了，补丁已跳过（升级 hex.nvim 后请复查 plugin/hex.lua）",
        vim.log.levels.WARN
    )
else
    hex_utils.dump_to_hex = function(hex_dump_cmd)
        vim.bo.bin = true
        vim.b["hex"] = true
        vim.cmd("silent! %delete _")
        vim.cmd("silent! read !" .. hex_dump_cmd .. ' "' .. vim.fn.expand("%:p") .. '"')
        if vim.api.nvim_buf_get_lines(0, 0, 1, false)[1] == "" then
            vim.api.nvim_buf_set_lines(0, 0, 1, false, {})
        end
        vim.b.hex_ft = vim.bo.ft
        vim.bo.ft = "xxd"
        if type(hex_utils.drop_undo_history) == "function" then
            hex_utils.drop_undo_history()
        end
        if type(hex_utils.dettach_all_lsp_clients_from_current_buf) == "function" then
            hex_utils.dettach_all_lsp_clients_from_current_buf()
        end
        vim.bo.mod = false
        vim.bo.fenc = ""
    end
end
