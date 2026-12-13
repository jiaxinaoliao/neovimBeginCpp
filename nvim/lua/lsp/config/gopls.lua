local common = require("lsp.common-config")

return {
    -- 继承通用能力
    capabilities = common.capabilities,

    -- 继承通用标志，或根据需要覆盖
    flags = common.flags, -- 假设 common.flags 已包含 debounce_text_changes = 150

    -- 合并 on_attach
    on_attach = function(client, bufnr)
        -- 绑定通用快捷键
        common.keyAttach(bufnr)
    end,

    -- gopls 特有的设置
    settings = {
        gopls = {
            analyses = {
                unusedparams = true,
            },
            staticcheck = true,
        },
    },
}
