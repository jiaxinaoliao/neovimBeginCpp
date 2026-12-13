-- https://github.com/kyazdani42/nvim-tree.lua
local status, nvim_tree = pcall(require, "nvim-tree")
if not status then
    vim.notify("没有找到 nvim-tree")
    return
end

do
    local git_utils = require("nvim-tree.git.utils")
    git_utils.project_files_to_project_dirs = function(project_files, cwd)
        local project_dirs = { direct = {}, indirect = {} }

        local function nil_insert(t, k, v)
            t[k] = t[k] or {}
            t[k][v] = true
        end

        for p, s in pairs(project_files) do
            if s ~= "!!" then
                local modified = vim.fn.fnamemodify(p, ":h")
                nil_insert(project_dirs.direct, modified, s)
            end
        end

        for dirname, statuses in pairs(project_dirs.direct) do
            for s in pairs(statuses) do
                local modified = dirname
                local last
                while modified ~= cwd and modified ~= "/" and modified ~= last do
                    last = modified
                    modified = vim.fn.fnamemodify(modified, ":h")
                    nil_insert(project_dirs.indirect, modified, s)
                end
            end
        end

        for _, d in pairs(project_dirs) do
            for dirname, statuses in pairs(d) do
                local new_statuses = {}
                for s in pairs(statuses) do
                    table.insert(new_statuses, s)
                end
                d[dirname] = new_statuses
            end
        end

        return project_dirs
    end
end

local function on_attach(bufnr)
    local api = require("nvim-tree.api")

    local function opts(desc)
        return { desc = "nvim-tree: " .. desc, buffer = bufnr, noremap = true, silent = true, nowait = true }
    end

    api.config.mappings.default_on_attach(bufnr)

    vim.keymap.set("n", "n", api.tree.change_root_to_node, opts("设为根目录"))
    vim.keymap.set("n", "I", api.node.show_info_popup, opts("文件信息"))
    vim.keymap.set("n", "<C-r>", api.fs.rename_sub, opts("重命名(不含路径)"))
    vim.keymap.set("n", "<C-n>", api.node.open.tab, opts("新标签页打开"))
    vim.keymap.set("n", "v", api.node.open.vertical, opts("垂直分屏打开"))
    vim.keymap.set("n", "b", api.node.open.horizontal, opts("水平分屏打开"))
    vim.keymap.set("n", "<BS>", api.node.navigate.parent_close, opts("关闭目录"))
    vim.keymap.set("n", "<CR>", api.node.open.edit, opts("打开"))
    vim.keymap.set("n", "<Tab>", api.node.open.preview, opts("预览"))
    vim.keymap.set("n", ">", api.node.navigate.sibling.next, opts("下一个同级"))
    vim.keymap.set("n", "<", api.node.navigate.sibling.prev, opts("上一个同级"))
    vim.keymap.set("n", ".", api.node.run.cmd, opts("运行命令"))
    vim.keymap.set("n", "N", api.tree.change_root_to_parent, opts("上级目录"))
    vim.keymap.set("n", "a", api.fs.create, opts("新建"))
    vim.keymap.set("n", "bmv", api.marks.bulk.move, opts("批量移动书签"))
    vim.keymap.set("n", "B", api.tree.toggle_no_buffer_filter, opts("切换无缓冲区过滤"))
    vim.keymap.set("n", "c", api.fs.copy.node, opts("复制"))
    vim.keymap.set("n", "C", api.tree.toggle_git_clean_filter, opts("切换 git 干净过滤"))
    vim.keymap.set("n", "[c", api.node.navigate.git.prev, opts("上一个 git 变更"))
    vim.keymap.set("n", "]c", api.node.navigate.git.next, opts("下一个 git 变更"))
    vim.keymap.set("n", "d", api.fs.remove, opts("删除"))
    vim.keymap.set("n", "D", api.fs.trash, opts("移到回收站"))
    vim.keymap.set("n", "E", api.tree.expand_all, opts("展开全部"))
    vim.keymap.set("n", "e", api.fs.rename_basename, opts("重命名(仅文件名)"))
    vim.keymap.set("n", "]e", api.node.navigate.diagnostics.next, opts("下一个诊断"))
    vim.keymap.set("n", "[e", api.node.navigate.diagnostics.prev, opts("上一个诊断"))
    vim.keymap.set("n", "F", api.live_filter.clear, opts("清除过滤"))
    vim.keymap.set("n", "f", api.live_filter.start, opts("过滤"))
    vim.keymap.set("n", "g?", api.tree.toggle_help, opts("帮助"))
    vim.keymap.set("n", "gy", api.fs.copy.absolute_path, opts("复制绝对路径"))
    vim.keymap.set("n", "H", api.tree.toggle_hidden_filter, opts("切换隐藏文件"))
    vim.keymap.set("n", "i", api.tree.toggle_gitignore_filter, opts("切换 gitignore"))
    vim.keymap.set("n", "J", api.node.navigate.sibling.last, opts("最后一个同级"))
    vim.keymap.set("n", "K", api.node.navigate.sibling.first, opts("第一个同级"))
    vim.keymap.set("n", "m", api.marks.toggle, opts("书签"))
    vim.keymap.set("n", "o", api.node.open.edit, opts("打开"))
    vim.keymap.set("n", "O", api.node.open.no_window_picker, opts("打开(无窗口选择)"))
    vim.keymap.set("n", "p", api.fs.paste, opts("粘贴"))
    vim.keymap.set("n", "P", api.node.navigate.parent, opts("上级目录"))
    vim.keymap.set("n", "q", api.tree.close, opts("关闭"))
    vim.keymap.set("n", "r", api.fs.rename, opts("重命名"))
    vim.keymap.set("n", "R", api.tree.reload, opts("刷新"))
    vim.keymap.set("n", "s", api.node.run.system, opts("系统打开"))
    vim.keymap.set("n", "S", api.tree.search_node, opts("搜索"))
    vim.keymap.set("n", "U", api.tree.toggle_custom_filter, opts("切换隐藏过滤"))
    vim.keymap.set("n", "W", api.tree.collapse_all, opts("折叠全部"))
    vim.keymap.set("n", "x", api.fs.cut, opts("剪切"))
    vim.keymap.set("n", "y", api.fs.copy.filename, opts("复制文件名"))
    vim.keymap.set("n", "Y", api.fs.copy.relative_path, opts("复制相对路径"))
    vim.keymap.set("n", "<2-LeftMouse>", api.node.open.edit, opts("打开"))
    vim.keymap.set("n", "<2-RightMouse>", api.tree.change_root_to_node, opts("设为根目录"))
end

vim.opt.termguicolors = true
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

nvim_tree.setup({
    on_attach = on_attach,
    experimental = {
        git_async_load = true,
    },
    -- 完全禁止内置netrw
    disable_netrw = true,
    -- 不显示 git 状态图标
    git = {
        enable = true,
    },
    -- project plugin 需要这样设置
    update_cwd = false,
    update_focused_file = {
        enable = true,
        update_cwd = true,
    },
    filters = {},
    view = {
        -- 宽度
        width = 20,
        -- 也可以 'right'
        side = "left",
        -- 不显示行数
        number = false,
        relativenumber = false,
        -- 显示图标
        signcolumn = "yes",
        float = {
            enable = false,
            quit_on_focus_loss = true,
            open_win_config = {
                relative = "editor",
                border = "rounded",
                width = 40,
                height = 25,
                row = 3,
                col = 32,
            },
        },
    },
    actions = {
        open_file = {
            -- 首次打开大小适配
            resize_window = true,
            -- 打开文件时关闭 tree
            quit_on_open = true,
        },
        file_popup = {
            open_win_config = {
                border = "rounded",
            },
        },
    },
})
