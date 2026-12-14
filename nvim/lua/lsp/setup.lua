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
        "asm_lsp",
    },
})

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
-- 注册方式：0.11+ 原生的 vim.lsp.config() + vim.lsp.enable()。
-- 旧写法是 require("lspconfig.configs." .. name) 再借 configs.__newindex 手写注册，
-- 但 nvim-lspconfig 已把 lua/lspconfig/configs/ 标记为"将来删除"，升级后会全部失效。
--
-- 语义不变：解析 vim.lsp.config[name] 时的合并顺序是
--   vim.lsp.config["*"] -> nvim-lspconfig 自带的 lsp/<name>.lua -> 本文件传入的 cfg，
-- 本地配置优先级最高，结果与旧的 lspconfig.setup(cfg) 一致。
-- 注意：lsp/<name>.lua 由 runtimepath 提供，因此本文件必须在 nvim-lspconfig 已加载后执行；
-- 目前它是启动即加载（lazy=false），如果以后改成懒加载，需要把这段注册挪到加载之后。
local names = {}
for name, config in pairs(servers) do
    vim.lsp.config(name, config)
    table.insert(names, name)
end
table.sort(names) -- 固定启用顺序，避免 pairs 随机遍历

for _, name in ipairs(names) do
    local ok, err = pcall(function()
        -- 先解析一次：lsp/<name>.lua 有语法错误或缺 cmd 时会在这里抛出
        local resolved = vim.lsp.config[name]
        if not resolved or not resolved.cmd then
            error("缺少 server 配置（lsp/" .. name .. ".lua 未提供 cmd）")
        end
        vim.lsp.enable(name)
    end)
    if not ok then
        vim.notify("[lsp] 启用 " .. name .. " 失败: " .. tostring(err), vim.log.levels.WARN)
    end
end

require("lsp.dedup")

require("lsp.ui")
