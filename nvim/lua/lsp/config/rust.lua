local common = require("lsp.common-config")

return common.make_server({
    settings = {
        ["rust-analyzer"] = {
            check = { command = "clippy" },
        },
    },
})
