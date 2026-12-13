local common = require("lsp.common-config")

return common.make_server({
    settings = {
        css = { validate = true },
        less = { validate = true },
        scss = { validate = true },
    },
})
