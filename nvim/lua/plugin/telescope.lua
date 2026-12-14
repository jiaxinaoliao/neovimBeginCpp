local telescope = require("utils").safe_require("telescope")
if not telescope then
    return
end

telescope.setup({
    defaults = {
        -- 打开弹窗后进入的初始模式，默认为 insert，也可以是 normal
        initial_mode = "insert",
        sorting_strategy = "ascending",
        layout_strategy = "horizontal",

        layout_config = { width = 0.98, prompt_position = "top", preview_cutoff = 1 },
        -- 窗口内快捷键
        mappings = require("keybindings").telescopeList,
    },
    pickers = {

        find_files = {
            --theme = "dropdown", -- 可选参数： dropdown, cursor, ivy
            preview = true,
        },
        live_grep = {
            theme = "ivy",
            preview = true,
        },
    },
})

telescope.load_extension("live_grep_args")
