-- 浮窗查看按键说明（配置目录下 doc/个人按键说明.md）
local M = {}

local win, buf

local function doc_path()
    return vim.fn.stdpath("config") .. "/doc/个人按键说明.md"
end

function M.close()
    if win and vim.api.nvim_win_is_valid(win) then
        vim.api.nvim_win_close(win, true)
    end
    win = nil
    if buf and vim.api.nvim_buf_is_valid(buf) then
        pcall(vim.api.nvim_buf_delete, buf, { force = true })
    end
    buf = nil
end

function M.open()
    -- 已经开着就关掉（相当于 toggle）
    if win and vim.api.nvim_win_is_valid(win) then
        M.close()
        return
    end

    local path = doc_path()
    if vim.fn.filereadable(path) == 0 then
        vim.notify("找不到按键说明：" .. path, vim.log.levels.WARN)
        return
    end

    local lines = vim.fn.readfile(path)
    buf = vim.api.nvim_create_buf(false, true)
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
    vim.bo[buf].buftype = "nofile"
    vim.bo[buf].bufhidden = "wipe"
    vim.bo[buf].swapfile = false
    vim.bo[buf].modifiable = false
    -- 触发 markdown 高亮与 render-markdown 渲染
    vim.bo[buf].filetype = "markdown"

    local ui = vim.api.nvim_list_uis()[1]
    local cols = (ui and ui.width) or vim.o.columns
    local rows = (ui and ui.height) or vim.o.lines
    local width = math.min(math.max(40, math.floor(cols * 0.85)), 140)
    local height = math.min(math.max(10, math.floor(rows * 0.85)), #lines)

    win = vim.api.nvim_open_win(buf, true, {
        relative = "editor",
        style = "minimal",
        border = "rounded",
        width = width,
        height = height,
        row = math.max(0, math.floor((rows - height) / 2) - 1),
        col = math.max(0, math.floor((cols - width) / 2)),
        title = " 个人按键说明 ",
        title_pos = "center",
    })

    vim.wo[win].wrap = true
    vim.wo[win].linebreak = true
    vim.wo[win].conceallevel = 2
    vim.wo[win].number = false
    vim.wo[win].signcolumn = "no"
    vim.wo[win].foldcolumn = "0"
    vim.wo[win].cursorline = false
    vim.wo[win].spell = false

    local function key(lhs, rhs)
        vim.keymap.set("n", lhs, rhs, { buffer = buf, nowait = true, silent = true, desc = "关闭按键说明" })
    end
    key("q", M.close)
    key("<Esc>", M.close)
    key("<C-c>", M.close)

    vim.api.nvim_create_autocmd("BufWipeout", {
        buffer = buf,
        once = true,
        callback = function()
            win = nil
            buf = nil
        end,
    })
end

return M
