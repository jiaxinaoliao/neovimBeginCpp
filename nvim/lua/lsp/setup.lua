local mason = require("mason")
local mason_lspconfig = require("mason-lspconfig")

mason.setup({
    ui = { border = "rounded" },
})

mason_lspconfig.setup({
    ensure_installed = {
        "lua_ls",
        "clangd",
        "csharp_ls",
        "pyright",
        "bashls",
        "html",
        "cssls",
        "emmet_ls",
        "jsonls",
        "ts_ls",
        "rust_analyzer",
        "yamlls",
        "marksman",
        "jdtls",
        "cmake",
        "gopls",
    },
    automatic_installation = false,
})

local lspconfig_configs = require("lspconfig.configs")
local servers = {
    asm_lsp = require("lsp.config.asm"),
    bashls = require("lsp.config.bash"),
    clangd = require("lsp.config.clangd"),
    cmake = require("lsp.config.cmake"),
    cssls = require("lsp.config.css"),
    csharp_ls = require("lsp.config.csharp"),
    emmet_ls = require("lsp.config.emmet"),
    gopls = require("lsp.config.gopls"),
    html = require("lsp.config.html"),
    jdtls = require("lsp.config.jdtls"),
    jsonls = require("lsp.config.json"),
    lua_ls = require("lsp.config.lua"),
    marksman = require("lsp.config.markdown"),
    pyright = require("lsp.config.pyright"),
    rust_analyzer = require("lsp.config.rust"),
    ts_ls = require("lsp.config.ts"),
    yamlls = require("lsp.config.yamlls"),
}
for name, config in pairs(servers) do
    local ok, config_def = pcall(require, "lspconfig.configs." .. name)
    if ok and config_def then
        lspconfig_configs[name] = config_def -- 触发 configs.__newindex，生成带 setup 的对象（与框架相同）
        lspconfig_configs[name].setup(config)
    else
        vim.notify("[lsp] 找不到服务端配置: " .. name, vim.log.levels.WARN)
    end
end

require("lsp.dedup")

require("lsp.ui")
