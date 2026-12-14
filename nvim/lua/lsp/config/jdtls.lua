local common = require("lsp.common-config")

local path_sep = package.config:sub(1, 1)
local jdtls_server_path = vim.fn.stdpath("data") .. path_sep .. "mason" .. path_sep .. "packages" .. path_sep .. "jdtls"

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

-- workspace 目录按「项目根」命名，而不是加载配置时的 cwd：
-- 旧写法在 require 时求值 getcwd()，配合 autochdir / 多项目会让同一工程落到多个 workspace。
local function workspace_for(root)
    local name = vim.fn.fnamemodify(root or vim.fn.getcwd(), ":p:gs?\\?/?"):gsub(":", "")
    return vim.fn.stdpath("data") .. path_sep .. "jdtls-workspace" .. path_sep .. name
end

return {
    capabilities = common.capabilities,
    flags = common.flags,
    filetypes = { "java" },
    -- cmd 用函数形式：只有 root_dir 解析完才知道项目根，才能把 -data 指向对应 workspace。
    -- 参数与原来的静态 cmd 表完全一致（同样 java、-D 参数、launcher jar、config_* 目录）。
    cmd = function(dispatchers, config)
        local args = {
            java_cmd,
            "-Declipse.application=org.eclipse.jdt.ls.core.id1",
            "-Dosgi.bundles.defaultStartLevel=4",
            "-Declipse.product=org.eclipse.jdt.ls.core.product",
            "-Dlog.protocol=true",
            "-Dlog.level=ALL",
            "-Djava.awt.headless=true",
            jvm_memory,
            "--add-modules=ALL-SYSTEM",
            "--add-modules=jdk.incubator.vector",
            "-jar",
            launcher_jar,
            "-configuration",
            jdtls_server_path .. path_sep .. "config_" .. os_config,
            "-data",
            workspace_for(config.root_dir),
        }
        return vim.lsp.rpc.start(args, dispatchers, {
            cwd = config.cmd_cwd,
            env = config.cmd_env,
            detached = config.detached,
        })
    end,
    -- 0.11+ 的 root_dir 函数必须是 (bufnr, on_dir) 形式；旧式 (fname) 不会回调 on_dir，
    -- 会导致 jdtls 静默不启动。标记与回退逻辑与原来保持一致。
    root_dir = function(bufnr, on_dir)
        on_dir(vim.fs.root(bufnr, { "pom.xml", "build.gradle", ".git", "mvnw", "gradlew" }) or vim.fn.getcwd())
    end,
    on_attach = function(_, bufnr)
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
