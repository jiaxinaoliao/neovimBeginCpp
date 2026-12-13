local M = {}

M.flags = {
    debounce_text_changes = 150,
}

function M.disableFormat(client)
    if client.server_capabilities.documentFormattingProvider then
        client.server_capabilities.documentFormattingProvider = false
    end
    if client.server_capabilities.documentRangeFormattingProvider then
        client.server_capabilities.documentRangeFormattingProvider = false
    end
end

M.keyAttach = function(bufnr)
    local function buf_set_keymap(mode, lhs, rhs, opts)
        vim.keymap.set(
            mode,
            lhs,
            rhs,
            vim.tbl_extend("force", { noremap = true, silent = true, buffer = bufnr }, opts or {})
        )
    end
    -- 绑定快捷键
    require("keybindings").mapLSP(buf_set_keymap)
end

-- 当前补全引擎是 nvim-cmp
M.capabilities = require("cmp_nvim_lsp").default_capabilities()

return M
