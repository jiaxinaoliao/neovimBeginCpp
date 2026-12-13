-- LSP 重复客户端防护：
-- lspconfig 异步启动存在竞态，偶尔会产生两个同名客户端附着到同一 buffer
-- （各自发布一份诊断），导致行尾提示/下划线显示两遍。
-- 这里保留最先附着的客户端并自动停掉重复的，随后强制重绘诊断清理残留显示。
local M = {}

vim.api.nvim_create_autocmd("LspAttach", {
    callback = function(ev)
        local client = vim.lsp.get_client_by_id(ev.data.client_id)
        if not client then
            return
        end
        local attached = vim.lsp.get_clients({ bufnr = ev.buf, name = client.name })
        if #attached > 1 then
            local keep = attached[1]
            for _, c in ipairs(attached) do
                if c.id < keep.id then
                    keep = c
                end
            end
            if client.id ~= keep.id then
                vim.schedule(function()
                    client:stop(true)
                    vim.schedule(function()
                        if vim.api.nvim_buf_is_valid(ev.buf) then
                            vim.diagnostic.hide(nil, ev.buf)
                            vim.diagnostic.show(nil, ev.buf)
                        end
                    end)
                end)
            end
        end
    end,
})

vim.api.nvim_create_autocmd("LspDetach", {
    callback = function(ev)
        vim.schedule(function()
            if vim.api.nvim_buf_is_valid(ev.buf) then
                vim.diagnostic.hide(nil, ev.buf)
                vim.diagnostic.show(nil, ev.buf)
            end
        end)
    end,
})

return M
