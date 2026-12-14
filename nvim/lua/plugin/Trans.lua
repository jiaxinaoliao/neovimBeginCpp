local Trans = require("utils").safe_require("Trans")
if not Trans then
    return
end

Trans.setup({
    frontend = {
        hover = {
            keymaps = {
                pageup = "<C-u>",
                pagedown = "<C-d>",
                pin = "<leader>[",
                close = "<leader>]",
                toggle_entry = "<leader>;",
            },
        },
    },
})
