local db = require("utils").safe_require("dashboard")
if not db then
    return
end

db.setup({
    theme = "doom",
    config = {
        footer = {
            "",
            "",
            " https://github.com/jiaxinaoliao",
        },

        center = {
            {
                icon = "                    󰈞  ",
                icon_hl = "title",
                desc = "Find file                           ",
                desc_hl = "string",
                action = "Telescope find_files",
            },
            {
                icon = "                      ",
                icon_hl = "title",
                desc = "Edit keybindings                    ",
                desc_hl = "string",
                action = function()
                    local path = vim.fn.stdpath("config") .. "/lua/keybindings/init.lua"
                    vim.cmd("edit " .. vim.fn.fnameescape(path))
                end,
            },
            {
                icon = "                      ",
                icon_hl = "title",
                desc = "Edit PowerShell                     ",
                desc_hl = "string",
                -- 点击时才用 pwsh 查询 $PROFILE：换机器/用户名/文档重定向都自动正确。
                -- 用 vim.system 而不是 vim.fn.system(list)：Windows 上 Microsoft Store 的
                -- pwsh 是 App Execution Alias，vim.fn.executable("pwsh") 可能返回 0，
                -- 导致 vim.fn.system({"pwsh", ...}) 报 E475；vim.system 可正常启动它。
                action = function()
                    local ok, result = pcall(
                        vim.system,
                        { "pwsh", "-NoProfile", "-Command", "Write-Output $PROFILE" },
                        { text = true }
                    )
                    if not ok then
                        vim.notify("无法启动 pwsh：" .. tostring(result), vim.log.levels.WARN)
                        return
                    end
                    local completed = result:wait()
                    local profile = (completed.stdout or ""):gsub("%s+$", "")
                    if completed.code ~= 0 or profile == "" then
                        vim.notify("无法获取 PowerShell profile", vim.log.levels.WARN)
                        return
                    end
                    vim.cmd("edit " .. vim.fn.fnameescape(profile))
                end,
            },
            {
                icon = "                      ",
                icon_hl = "title",
                desc = "Edit init.lua                       ",
                desc_hl = "string",
                action = function()
                    local path = vim.fn.stdpath("config") .. "/init.lua"
                    vim.cmd("edit " .. vim.fn.fnameescape(path))
                end,
            },
        },

        header = {
            [[]],
            [[                                               ]],
            [[        ██╗██╗ █████╗        █████╗  ██████╗   ]],
            [[        ██║██║██╔══██╗      ██╔══██╗██╔═══██╗  ]],
            [[        ██║██║███████║      ███████║██║   ██║  ]],
            [[   ██   ██║██║██╔══██║      ██╔══██║██║   ██║  ]],
            [[   ╚█████╔╝██║██║  ██║      ██║  ██║╚██████╔╝  ]],
            [[    ╚════╝ ╚═╝╚═╝  ╚═╝      ╚═╝  ╚═╝ ╚═════╝   ]],
            [[                                               ]],
            [[                                               ]],
            [[               [ version : 5.2.1 ]             ]],
            [[]],
            [[]],
        },
    },
})
