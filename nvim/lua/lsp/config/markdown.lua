local common = require("lsp.common-config")

return {
    capabilities = common.capabilities,
    flags = common.flags, -- common.flags 中应包含 debounce_text_changes 等设置
    on_attach = function(client, bufnr)
        common.keyAttach(bufnr)
    end,
    settings = {},
}
