local common = require("lsp.common-config")

local path_sep = package.config:sub(1, 1)
local jdtls_server_path = "D:"
    .. path_sep
    .. "CppApp"
    .. path_sep
    .. "neovim"
    .. path_sep
    .. "nvim-data"
    .. path_sep
    .. "mason"
    .. path_sep
    .. "packages"
    .. path_sep
    .. "jdtls"

local is_windows = vim.fn.has("win32") == 1
local os_config = is_windows and "win" or "linux"

local java_cmd = vim.fn.exepath("java") or "java"

local launcher_pattern = jdtls_server_path .. path_sep .. "plugins" .. path_sep .. "org.eclipse.equinox.launcher_*.jar"

local launcher_jar = vim.fn.glob(launcher_pattern)
if launcher_jar == "" then
    local alt_pattern = launcher_pattern:gsub("\\", "/")
    launcher_jar = vim.fn.glob(alt_pattern)
    if launcher_jar == "" then
        vim.notify(
            "找不到 jdtls 启动器 jar，请检查路径。模式: " .. launcher_pattern,
            vim.log.levels.ERROR
        )
        return {} -- 返回空表，避免无效配置
    end
end

local jvm_memory = "-Xmx" .. (vim.env.JDTLS_MEMORY or "1g")

local function java_arg(arg)
    if is_windows and arg:match("^-D") then
        return arg
    end
    return arg
end

local workspace_dir = vim.fn.stdpath("data")
    .. path_sep
    .. "jdtls-workspace"
    .. path_sep
    .. vim.fn.fnamemodify(vim.fn.getcwd(), ":p:gs?\\?/?"):gsub(":", "")

return {
    capabilities = common.capabilities,
    flags = common.flags,
    filetypes = { "java" },
    cmd = {
        java_cmd,
        java_arg("-Declipse.application=org.eclipse.jdt.ls.core.id1"),
        java_arg("-Dosgi.bundles.defaultStartLevel=4"),
        java_arg("-Declipse.product=org.eclipse.jdt.ls.core.product"),
        java_arg("-Dlog.protocol=true"),
        java_arg("-Dlog.level=ALL"),
        java_arg("-Djava.awt.headless=true"),
        jvm_memory,
        "--add-modules=ALL-SYSTEM",
        "--add-modules=jdk.incubator.vector",
        "-jar",
        launcher_jar,
        "-configuration",
        jdtls_server_path .. path_sep .. "config_" .. os_config,
        "-data",
        workspace_dir,
    },
    root_dir = function(fname)
        return require("lspconfig").util.root_pattern("pom.xml", "build.gradle", ".git", "mvnw", "gradlew")(fname)
            or vim.fn.getcwd()
    end,
    on_attach = function(client, bufnr)
        common.disableFormat(client, "jdtls")
        common.keyAttach(bufnr)
    end,
    settings = {
        java = {
            signatureHelp = { enabled = true },
            contentProvider = { preferred = "fernflower" },
            format = { enabled = true },
        },
    },
}
