-- 说明：cmake-tools 另有一套 cmake_dap_configuration（:CMakeDebug 用），
-- 与这里给 nvim-dap 直接启动用的配置是两条入口，字段有意不同，不要合并。
local dap = require("dap")

local gdb_path = vim.fn.exepath("gdb")

dap.adapters.cppdbg = {
    id = "cppdbg",
    type = "executable",
    command = vim.fn.stdpath("data") .. "/mason/bin/OpenDebugAD7.cmd",
    options = {
        detached = false,
    },
}

dap.configurations.cpp = {
    {
        name = "Launch file",
        type = "cppdbg",
        request = "launch",
        program = function()
            -- 用绝对路径：不再依赖 cwd（autochdir / 多项目时更稳），文件名与行为不变
            return vim.fn.expand("%:p:r") .. ".exe"
        end,
        cwd = "${workspaceFolder}",
        stopAtEntry = true,
        externalConsole = false,
        MIMode = "gdb",
        miDebuggerPath = gdb_path ~= "" and gdb_path or nil,
        setupCommands = {
            {
                text = "-enable-pretty-printing",
                description = "enable pretty printing",
                ignoreFailures = false,
            },
        },
    },
}

dap.configurations.c = dap.configurations.cpp
dap.configurations.rust = vim.deepcopy(dap.configurations.cpp)
