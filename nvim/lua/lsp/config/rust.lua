local common = require("lsp.common-config")

return {
    capabilities = common.capabilities,
    flags = common.flags,
    on_attach = function(client, bufnr)
        common.keyAttach(bufnr)
    end,
    settings = {
        ["rust-analyzer"] = {
            check = { command = "clippy" },
        },
    },
}
