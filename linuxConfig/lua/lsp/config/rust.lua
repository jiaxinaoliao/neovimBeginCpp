local common = require("lsp.common-config")

return common.make_server({
    disable_format = false, -- rust-analyzer 格式化保留（,s 可用）
    settings = {
        ["rust-analyzer"] = {
            check = { command = "clippy" },
        },
    },
})
