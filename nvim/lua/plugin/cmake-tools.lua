local cmake_tools = require("utils").safe_require("cmake-tools")
if not cmake_tools then
    return
end

local osys = require("cmake-tools.osys")
require("cmake-tools").setup({
    cmake_command = "cmake",
    ctest_command = "ctest",
    cmake_use_preset = true,
    cmake_regenerate_on_save = true,
    cmake_generate_options = { "-DCMAKE_EXPORT_COMPILE_COMMANDS=1" },
    cmake_build_options = {},
    -- 支持宏展开：${kit} / ${kitGenerator} / ${variant:xx}
    cmake_build_directory = function()
        if osys.iswin32 then
            return "out\\${variant:buildType}"
        end
        return "out/${variant:buildType}"
    end,
    cmake_compile_commands_options = {
        -- copy | lsp | soft_link | none
        -- Windows 未开开发者模式/无管理员权限时 soft_link 可能失败，copy 结果等价且更稳
        action = "copy",
        target = vim.uv.cwd,
    },
    cmake_kits_path = nil,
    cmake_variants_message = {
        short = { show = true },
        long = { show = true, max_length = 40 },
    },
    -- 仅用于 :CMakeDebug（cmake-tools 自己启动调试会话）。
    -- nvim-dap 键位（<F5>/<C-F5> 等）用的是 lua/dap/nvim-dap/cpp.lua，两套配置有意分开。
    cmake_dap_configuration = {
        name = "cpp",
        type = "cppdbg",
        request = "launch",
        stopOnEntry = false,
        runInTerminal = true,
        console = "integratedTerminal",
    },
    -- 只保留实际用到的 executor(quickfix) 与 runner(terminal)。
    -- 以后切换 name 时要同步补上对应的 default_opts 段（按 name 合并）。
    cmake_executor = {
        name = "quickfix",
        opts = {},
        default_opts = {
            quickfix = {
                show = "always", -- "always" | "only_on_error"
                position = "belowright",
                size = 10,
                encoding = "utf-8",
                auto_close_when_success = true,
            },
        },
    },
    cmake_runner = {
        name = "terminal",
        opts = {},
        default_opts = {
            terminal = {
                name = "Main Terminal",
                -- 必须唯一，否则多个终端会互相干扰
                prefix_name = "[CMakeTools]: ",
                split_direction = "horizontal",
                split_size = 11,
                single_terminal_per_instance = true,
                single_terminal_per_tab = true,
                keep_terminal_static_location = true,
                auto_resize = true,
                start_insert = false,
                focus = false,
                do_not_add_newline = false,
            },
        },
    },
    cmake_notifications = {
        runner = { enabled = true },
        executor = { enabled = true },
        spinner = { "⠋", "⠙", "⠹", "⠸", "⠼", "⠴", "⠦", "⠧", "⠇", "⠏" },
        refresh_rate_ms = 100,
    },
    cmake_virtual_text_support = true,
    cmake_use_scratch_buffer = false,
})
