local common = require("lsp.common-config")

return common.make_server({
    disable_format = false, -- lua_ls 格式化保留
    settings = {
        Lua = {
            runtime = { version = "LuaJIT" },
            diagnostics = { globals = { "vim" } },
            workspace = {
                library = vim.api.nvim_get_runtime_file("", true),
            },
            telemetry = { enable = false },
        },
    },
})
