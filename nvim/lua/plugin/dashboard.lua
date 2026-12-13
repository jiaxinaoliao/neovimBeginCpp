local status, db = pcall(require, "dashboard")
if not status then
    vim.notify("没有找到 dashboard")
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
                action = "edit " .. vim.fn.stdpath("config") .. "/lua/keybindings.lua",
            },
            {
                icon = "                      ",
                icon_hl = "title",
                desc = "Edit PowerShell                     ",
                desc_hl = "string",
                action = "edit D:/UsersData/Documents/PowerShell/Microsoft.PowerShell_profile.ps1",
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
