-- https://github.com/kyazdani42/nvim-tree.lua
local nvim_tree = require("utils").safe_require("nvim-tree")
if not nvim_tree then
    return
end

-- ═══ 猴子补丁：覆盖 nvim-tree 内部函数（升级 nvim-tree 后需要复查）══════════════
-- 依赖：nvim-tree/lua/nvim-tree/git/utils.lua 的 project_files_to_project_dirs()
-- 已验证版本：lazy-lock.json 中 nvim-tree.lua @ 61f0f36（master）
-- 作用：把文件级 git 状态向父目录 / 间接父目录传播，深层目录也能显示 git 标记
-- 失效表现：不报错，只是深层、间接父目录的 git 标记消失（文件操作不受影响）
-- 自查：:lua print(type(require("nvim-tree.git.utils").project_files_to_project_dirs))
--       返回 "function" 只说明函数还在；若上游改了实现，这里会在启动时给出 WARN
-- 备注：删掉这个补丁也不会影响文件操作，只是 git 状态显示范围变小
-- ═══════════════════════════════════════════════════════════════════════════════
do
    local ok, git_utils = pcall(require, "nvim-tree.git.utils")
    if not ok or type(git_utils.project_files_to_project_dirs) ~= "function" then
        vim.notify(
            "[nvim-tree] 内部函数 project_files_to_project_dirs 不存在了，"
                .. "git 状态向父目录传播的补丁已跳过（升级 nvim-tree 后请复查 plugin/nvim-tree.lua）",
            vim.log.levels.WARN
        )
    else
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

            -- 性能：缓存父目录结果，且每个目录只向上走一次；
            -- 结果与逐状态重复调用 fnamemodify 的旧实现一致。
            local parent_cache = {}
            local function parent_of(path)
                local parent = parent_cache[path]
                if parent == nil then
                    parent = vim.fn.fnamemodify(path, ":h")
                    parent_cache[path] = parent
                end
                return parent
            end

            for dirname, statuses in pairs(project_dirs.direct) do
                local ancestors = {}
                local modified = dirname
                local last
                while modified ~= cwd and modified ~= "/" and modified ~= last do
                    last = modified
                    modified = parent_of(modified)
                    ancestors[#ancestors + 1] = modified
                end
                for s in pairs(statuses) do
                    for _, ancestor in ipairs(ancestors) do
                        nil_insert(project_dirs.indirect, ancestor, s)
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
    vim.keymap.set("n", "B", api.filter.no_buffer.toggle, opts("切换无缓冲区过滤"))
    vim.keymap.set("n", "c", api.fs.copy.node, opts("复制"))
    vim.keymap.set("n", "C", api.filter.git.clean.toggle, opts("切换 git 干净过滤"))
    vim.keymap.set("n", "[c", api.node.navigate.git.prev, opts("上一个 git 变更"))
    vim.keymap.set("n", "]c", api.node.navigate.git.next, opts("下一个 git 变更"))
    vim.keymap.set("n", "d", api.fs.remove, opts("删除"))
    vim.keymap.set("n", "D", api.fs.trash, opts("移到回收站"))
    vim.keymap.set("n", "E", api.tree.expand_all, opts("展开全部"))
    vim.keymap.set("n", "e", api.fs.rename_basename, opts("重命名(仅文件名)"))
    vim.keymap.set("n", "]e", api.node.navigate.diagnostics.next, opts("下一个诊断"))
    vim.keymap.set("n", "[e", api.node.navigate.diagnostics.prev, opts("上一个诊断"))
    vim.keymap.set("n", "F", api.filter.live.clear, opts("清除过滤"))
    vim.keymap.set("n", "f", api.filter.live.start, opts("过滤"))
    vim.keymap.set("n", "g?", api.tree.toggle_help, opts("帮助"))
    vim.keymap.set("n", "gy", api.fs.copy.absolute_path, opts("复制绝对路径"))
    vim.keymap.set("n", "H", api.filter.dotfiles.toggle, opts("切换隐藏文件"))
    vim.keymap.set("n", "i", api.filter.git.ignored.toggle, opts("切换 gitignore"))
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
    vim.keymap.set("n", "U", api.filter.custom.toggle, opts("切换隐藏过滤"))
    vim.keymap.set("n", "W", api.tree.collapse_all, opts("折叠全部"))
    vim.keymap.set("n", "x", api.fs.cut, opts("剪切"))
    vim.keymap.set("n", "y", api.fs.copy.filename, opts("复制文件名"))
    vim.keymap.set("n", "Y", api.fs.copy.relative_path, opts("复制相对路径"))
    vim.keymap.set("n", "<2-LeftMouse>", api.node.open.edit, opts("打开"))
    vim.keymap.set("n", "<2-RightMouse>", api.tree.change_root_to_node, opts("设为根目录"))
end

vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

nvim_tree.setup({
    on_attach = on_attach,
    experimental = {
        git_async_load = true,
    },
    disable_netrw = true,
    git = {
        enable = true,
    },
    -- project plugin 需要这样设置（新键名 sync_root_with_cwd，等价于旧的 update_cwd = false）
    sync_root_with_cwd = false,
    update_focused_file = {
        enable = true,
        -- 新键名：update_root = { enable = true }（等价于旧的 update_focused_file.update_cwd = true）
        update_root = { enable = true },
    },
    filters = {},
    view = {
        width = 20,
        side = "left",
        number = false,
        relativenumber = false,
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
            resize_window = true,
            quit_on_open = true,
        },
        file_popup = {
            open_win_config = {
                border = "rounded",
            },
        },
    },
})
