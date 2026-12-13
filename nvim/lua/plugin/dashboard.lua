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
                action = "edit " .. vim.fn.stdpath("config") .. "/lua/keybindings/init.lua",
            },
            {
                icon = "                      ",
                icon_hl = "title",
                desc = "Edit PowerShell                     ",
                desc_hl = "string",
                -- 点击时才用 pwsh 查询 $PROFILE：换机器/用户名/文档重定向都自动正确
                action = function()
                    local profile =
                        vim.fn.system({ "pwsh", "-NoProfile", "-Command", "Write-Output $PROFILE" }):gsub("%s+$", "")
                    vim.cmd("edit " .. vim.fn.fnameescape(profile))
                end,
            },
            {
                icon = "                      ",
                icon_hl = "title",
                desc = "Edit init.lua                       ",
                desc_hl = "string",
                action = "edit " .. vim.fn.stdpath("config") .. "/init.lua",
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
