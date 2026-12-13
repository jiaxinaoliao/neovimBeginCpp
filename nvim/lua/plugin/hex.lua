-- https://github.com/RaafatTurki/hex.nvim
local status, hex = pcall(require, "hex")
if not status then
    vim.notify("没有找到 hex.nvim")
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

local hex_utils = require("hex.utils")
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
    hex_utils.drop_undo_history()
    hex_utils.dettach_all_lsp_clients_from_current_buf()
    vim.bo.mod = false
    vim.bo.fenc = ""
end
