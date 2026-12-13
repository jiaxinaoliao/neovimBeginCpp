local common = require("lsp.common-config")

return common.make_server({
    disable_format = false, -- gopls 自带 gofmt 格式化，保留 LSP 格式化
    settings = {
        gopls = {
            analyses = {
                unusedparams = true,
            },
            staticcheck = true,
        },
    },
})
