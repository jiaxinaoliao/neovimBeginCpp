local status, telescope = pcall(require, "telescope")
if not status then
    vim.notify("没有找到 telescope")
    return
end

local previewers = require("telescope.previewers")
local Job = require("plenary.job")

local actions = require("telescope.actions")
telescope.setup({
    defaults = {
        -- 打开弹窗后进入的初始模式，默认为 insert，也可以是 normal
        event = "VeryLazy",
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
        layout_config = {
            prompt_position = "top",
        },
    },
})

telescope.load_extension("live_grep_args")
