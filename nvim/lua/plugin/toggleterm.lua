---@diagnostic disable: missing-parameter
local toggleterm = require("utils").safe_require("toggleterm")
if not toggleterm then
    return
end

toggleterm.setup({
    -- 终端跟随 Neovim 的当前目录（配合 basic.lua 的 autochdir = true，
    -- 即"终端目录跟随当前文件所在目录"）
    autochdir = true,
    size = function(term)
        if term.direction == "horizontal" then
            return 10
        elseif term.direction == "vertical" then
            return vim.o.columns * 0.3
        end
    end,
    shell = "pwsh -nologo",
    start_in_insert = true,
})

local Terminal = require("toggleterm.terminal").Terminal

local lazygit = Terminal:new({
    cmd = "lazygit",
    dir = "git_dir",
    direction = "float",
    float_opts = {
        border = "double",
    },
    on_open = function(term)
        vim.cmd("startinsert!")
        -- q / <leader>tg 关闭 terminal
        vim.api.nvim_buf_set_keymap(term.bufnr, "n", "q", "<cmd>close<CR>", { noremap = true, silent = true })
        vim.api.nvim_buf_set_keymap(term.bufnr, "n", "<leader>tg", "<cmd>close<CR>", { noremap = true, silent = true })
    end,
})

local ta = Terminal:new({
    direction = "float",
    close_on_exit = true,
})

local tb = Terminal:new({
    direction = "vertical",
    close_on_exit = true,
})

local tc = Terminal:new({
    direction = "horizontal",
    close_on_exit = true,
})

-- 当前文件所在目录（无文件名或非普通 buffer 时退回 cwd）
local function current_dir()
    local name = vim.api.nvim_buf_get_name(0)
    if name == "" or vim.bo.buftype ~= "" then
        return vim.fn.getcwd()
    end
    return vim.fn.fnamemodify(name, ":p:h")
end

--- 让要打开的终端跟随当前文件目录。
--- 只用 `cd` 同步，不清屏、不抢焦点；
--- 注：toggleterm 自带的 autochdir 对"已运行的终端"不生效（上游 open() 先覆盖 self.dir
--- 再比较，条件恒假），所以这里显式补一次。
local function sync_dir(term)
    local dir = current_dir()
    if term.dir == dir then
        return
    end
    if term.bufnr and vim.api.nvim_buf_is_valid(term.bufnr) and term.job_id then
        term:send("cd " .. vim.fn.shellescape(dir), true)
        term.dir = dir
    end
end

local M = {}

M.toggleA = function()
    if ta:is_open() then
        ta:close()
        return
    end
    tb:close()
    tc:close()
    sync_dir(ta)
    ta:open()
end

M.toggleB = function()
    if tb:is_open() then
        tb:close()
        return
    end
    ta:close()
    tc:close()
    sync_dir(tb)
    tb:open()
end

M.toggleC = function()
    if tc:is_open() then
        tc:close()
        return
    end
    ta:close()
    tb:close()
    sync_dir(tc)
    tc:open()
end

M.toggleG = function()
    lazygit:toggle()
end

require("keybindings").mapToggleTerm(M)
