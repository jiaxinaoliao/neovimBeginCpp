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

--- 通用服务端配置工厂：统一 capabilities/flags/on_attach。
--- disable_format 默认 true（统一走 formatter.nvim），需要保留 LSP 格式化的传 false。
---@param opts { disable_format?: boolean, settings?: table, extra?: table }
---@return table
function M.make_server(opts)
    opts = opts or {}
    local config = {
        capabilities = M.capabilities,
        flags = M.flags,
        settings = opts.settings or {},
        on_attach = function(client, bufnr)
            if opts.disable_format ~= false then
                M.disableFormat(client)
            end
            M.keyAttach(bufnr)
        end,
    }
    if opts.extra then
        config = vim.tbl_extend("force", config, opts.extra)
    end
    return config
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
