local M = {}

-- 0.10 起 LSP 诊断防抖已内置（默认 150ms），flags.debounce_text_changes 从 API 中移除；
-- 保留空表只是为了不改动 make_server / jdtls 的结构。
M.flags = {}

--- 通用服务端配置工厂：统一 capabilities/flags/settings。
--- LSP 键位不放这里：各 server 的 on_attach 会覆盖 nvim-lspconfig 自带的 on_attach，
--- 统一在 lsp/setup.lua 里通过全局 LspAttach 绑定（见 lsp/setup.lua 末尾）。
--- 所有 server 都保留 LSP 格式化能力：
---   <C-s> = 外部工具优先 + LSP 兜底（见 lsp/formatter.lua），
---   ,lf   = 只走 LSP 格式化。两条路都能用。
---@param opts { settings?: table, extra?: table }
---@return table
function M.make_server(opts)
    opts = opts or {}
    local config = {
        capabilities = M.capabilities,
        flags = M.flags,
        settings = opts.settings or {},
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
