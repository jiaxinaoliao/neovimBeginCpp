local codecompanion = require("utils").safe_require("codecompanion")
if not codecompanion then
    return
end

codecompanion.setup({
    interactions = {
        opts = {
            date_format = "%Y-%m-%d",
        },
        chat = { adapter = "deepseek" },
        inline = { adapter = { name = "deepseek", model = "deepseek-v4-flash" } },
        background = { adapter = "deepseek" },
    },
    display = {
        chat = {
            window = {
                layout = "vertical",
                position = "right",
                width = 0.36,
                buflisted = true,
            },
            start_in_insert_mode = true,
        },
    },
})
