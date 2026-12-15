local mason = require("mason")
local mason_lspconfig = require("mason-lspconfig")

mason.setup({
    ui = { border = "rounded" },
})

mason_lspconfig.setup({
    -- 所有 server 都在下面用 vim.lsp.config + vim.lsp.enable 显式注册；
    -- 关闭自动启用，避免 Mason 中其他已安装的 server（如 dockerls、tailwindcss）被隐式启用。
    automatic_enable = false,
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

-- DAP 适配器依赖（cpptools / debugpy）不在 mason-lspconfig 的 ensure_installed 范围内，
-- 这里补齐：已安装跳过，缺失时交给 Mason 异步安装，避免换机后 C++/Python 调试失效。
local function ensure_mason_packages(packages)
    local ok, registry = pcall(require, "mason-registry")
    if not ok then
        return
    end
    for _, name in ipairs(packages) do
        if not registry.is_installed(name) then
            local pkg_ok, package = pcall(registry.get_package, name)
            if pkg_ok then
                package:install()
            else
                vim.notify("无法找到 Mason 包：" .. name, vim.log.levels.WARN)
            end
        end
    end
end

ensure_mason_packages({ "cpptools", "debugpy" })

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
-- 合并顺序：vim.lsp.config["*"] -> nvim-lspconfig 自带的 lsp/<name>.lua -> 本文件传入的 cfg。
-- capabilities/settings 等表会深度合并，但函数字段（如 on_attach/on_init）会整体覆盖；
-- 因此 LSP 键位不写在各 server 的 on_attach 中，而是在下方统一用全局 LspAttach 绑定，
-- 这样既能保留原键位，也不会丢掉 nvim-lspconfig 默认 on_attach 提供的缓冲命令。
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

-- 统一绑定 LSP 键位（原来由 common.make_server 的 on_attach 设置，会覆盖 server 默认 on_attach）。
local lsp_keymap_group = vim.api.nvim_create_augroup("UserLspKeymaps", { clear = true })
vim.api.nvim_create_autocmd("LspAttach", {
    group = lsp_keymap_group,
    callback = function(ev)
        require("lsp.common-config").keyAttach(ev.buf)
    end,
})
