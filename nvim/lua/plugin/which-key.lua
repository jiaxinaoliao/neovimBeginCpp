local which_key = require("utils").safe_require("which-key")
if not which_key then
    return
end

which_key.setup({
    show_help = true,
    -- 按键名显示替换为中文（注意保留第一位的默认格式化函数）
    replace = {
        key = {
            function(key)
                return require("which-key.view").format(key)
            end,
            { "<Space>", "空格" },
            { "<CR>", "回车" },
            { "<Tab>", "Tab" },
        },
    },
})

-- 分组标签：只声明描述，不定义映射
which_key.add({
    { "<Space>T", group = "诊断" },
    { "<Space>c", group = "CMake" },
    { "<Space>d", group = "调试" },
    { "<Space>g", group = "Git" },
    { "<Space>h", group = "帮助" },
    { "<Space>l", group = "LSP" },
})

-- 映射表：{ 键, 命令, 描述 [, 额外选项] }
-- 统一 nowait + noremap（与重构前的写法等价），按原顺序注册。
-- 需要指定模式或图标的条目用第 4 项传额外选项。
-- 注意：which-key 的 add() 只接受字符串 rhs，函数型映射用 vim.keymap.set 定义
-- （which-key 会自动收录带 desc 的映射）。
local function close_other_buffers()
    -- 记录当前文件，:e# 只对具名 buffer 有意义
    local current = vim.fn.expand("%:p")
    vim.cmd("%bd")
    -- %bd 之后 alternate 会指回刚才的文件；未命名 buffer 下 e# 会报 E499/E23
    if current ~= "" then
        pcall(vim.cmd, "e#")
    end
end

vim.keymap.set("n", "<Space>C", close_other_buffers, { desc = "关闭其他缓冲区", nowait = true })

local specs = {
    {
        "<Space>F",
        "<cmd>lua require('telescope').extensions.live_grep_args.live_grep_args(require('telescope.themes').get_ivy())<cr>",
        "查找文本",
    },
    { "<Space>S", "<cmd>lua require('telescope.builtin').lsp_dynamic_workspace_symbols()<cr>", "查找符号" },

    -- 诊断 (Trouble)
    { "<Space>Tg", "<cmd>Gitsigns setloclist<cr>", "打开变更列表" },
    { "<Space>Td", "<cmd>Trouble document_diagnostics<cr>", "文档诊断" },
    { "<Space>Tq", "<cmd>Trouble quickfix<cr>", "Quickfix 列表" },
    { "<Space>Tt", "<cmd>Trouble diagnostics toggle<cr>", "开关诊断面板" },
    { "<Space>Tu", "<cmd>Trouble lsp_references<cr>", "符号引用" },
    { "<Space>Tw", "<cmd>Trouble workspace_diagnostics<cr>", "工作区诊断" },

    { "<Space>a", "<cmd>Dashboard<cr>", "欢迎页" },

    -- CMake
    { "<Space>cT", "<cmd>CMakeSelectBuildType<CR>", "选择构建类型" },
    { "<Space>ca", "<cmd>CMakeGenerate<CR>", "生成" },
    { "<Space>cb", "<cmd>CMakeBuild<CR>", "编译" },
    { "<Space>cc", "<cmd>CMakeStopExecutor<CR>", "取消构建" },
    { "<Space>cd", "<cmd>CMakeDebug<CR>", "调试" },
    { "<Space>cg", "<cmd>CMakeGenerate<CR>", "配置生成" },
    { "<Space>cr", "<cmd>CMakeRun<CR>", "运行" },
    { "<Space>cs", "<cmd>CMakeLaunchArgs<CR>", "设置运行参数" },
    { "<Space>ct", "<cmd>CMakeSelectBuildTarget<CR>", "选择目标" },

    -- 调试 (DAP)
    { "<Space>dE", "<cmd>lua require'dapui'.eval(vim.fn.input '[Expression] > ')<cr>", "求值表达式" },
    { "<Space>dR", "<cmd>lua require'dap'.run_to_cursor()<cr>", "运行到光标" },
    { "<Space>dT", "<cmd>lua require('dap'); require('dapui').toggle({ layout = 1 })<cr>", "开关调试侧栏" },
    { "<Space>dX", "<cmd>lua require'dap'.terminate()<cr>", "结束调试" },
    { "<Space>dp", "<cmd>lua require'dap'.pause()<cr>", "暂停" },
    { "<Space>dq", "<cmd>lua require'dap'.close()<cr>", "退出调试" },
    { "<Space>dr", "<cmd>lua require'dap'.repl.toggle()<cr>", "开关 REPL" },

    { "<Space>e", "<cmd>NvimTreeToggle<cr>", "文件树" },
    { "<Space>f", "<cmd>lua require('telescope.builtin').find_files()<cr>", "查找文件" },

    -- Git
    { "<Space>gN", "<cmd>lua require 'gitsigns'.prev_hunk()<cr>", "上一个改动块" },
    { "<Space>gR", "<cmd>lua require 'gitsigns'.reset_buffer()<cr>", "重置缓冲区" },
    { "<Space>gS", "<cmd>lua require 'gitsigns'.stage_buffer()<cr>", "暂存整个缓冲区" },
    { "<Space>gU", "<cmd>lua require 'gitsigns'.undo_stage_hunk()<cr>", "取消暂存" },
    { "<Space>gb", "<cmd>Telescope git_branches<cr>", "切换分支" },
    { "<Space>gc", "<cmd>Telescope git_commits<cr>", "提交历史" },
    { "<Space>gd", "<cmd>Gitsigns diffthis HEAD<cr>", "查看差异" },
    { "<Space>gf", "<cmd>DiffviewFileHistory<CR>", "文件历史" },
    { "<Space>gl", "<cmd>lua require 'gitsigns'.blame_line()<cr>", "行归属" },
    { "<Space>gn", "<cmd>lua require 'gitsigns'.next_hunk()<cr>", "下一个改动块" },
    { "<Space>go", "<cmd>Telescope git_status<cr>", "打开变更文件" },
    { "<Space>gp", "<cmd>DiffviewOpen<CR>", "仓库差异" },
    { "<Space>gr", "<cmd>lua require 'gitsigns'.reset_hunk()<cr>", "重置改动块" },
    { "<Space>gs", "<cmd>lua require 'gitsigns'.stage_hunk()<cr>", "暂存改动块" },
    { "<Space>gu", "<cmd>lua require 'gitsigns'.undo_stage_hunk()<cr>", "取消暂存" },

    -- 帮助
    { "<Space>hC", "<cmd>Telescope commands<cr>", "命令列表" },
    { "<Space>hM", "<cmd>Telescope man_pages<cr>", "手册页" },
    { "<Space>hR", "<cmd>Telescope registers<cr>", "寄存器" },
    { "<Space>hc", "<cmd>Telescope colorscheme<cr>", "配色方案" },
    { "<Space>hh", "<cmd>Telescope help_tags<cr>", "帮助文档" },
    { "<Space>hk", "<cmd>Telescope keymaps<cr>", "键位列表" },

    -- AI
    { "<Space>i", "<cmd>CodeCompanionChat Toggle<cr>", "AI 对话", { mode = "n", icon = "" } },
    { "<Space>i", "<cmd>CodeCompanion<cr>", "AI 代码操作", { mode = "v", icon = "" } },

    -- LSP
    { "<Space>lI", "<cmd>Mason<cr>", "LSP 安装器" },
    { "<Space>lS", "<cmd>Telescope lsp_dynamic_workspace_symbols<cr>", "工作区符号" },
    { "<Space>ld", "<cmd>lua require('telescope.builtin').diagnostics({ bufnr = 0 })<cr>", "文档诊断" },
    { "<Space>lf", "<cmd>Format<cr>", "格式化" },
    { "<Space>li", "<cmd>LspInfo<cr>", "LSP 信息" },
    { "<Space>lj", "<cmd>lua vim.diagnostic.jump({ count = 1 })<CR>", "下一个诊断" },
    { "<Space>lk", "<cmd>lua vim.diagnostic.jump({ count = -1 })<CR>", "上一个诊断" },
    { "<Space>ll", "<cmd>lua vim.lsp.buf.code_action()<cr>", "代码操作" },
    { "<Space>lq", "<cmd>lua vim.diagnostic.setloclist()<CR>", "Quickfix" },
    { "<Space>lr", "<cmd>lua vim.lsp.buf.rename()<cr>", "重命名" },
    { "<Space>ls", "<cmd>Telescope lsp_document_symbols<cr>", "文档符号" },
    { "<Space>lw", "<cmd>lua require('telescope.builtin').diagnostics({ workspace = true })<cr>", "工作区诊断" },

    { "<Space>r", "<cmd>Telescope oldfiles<cr>", "最近文件" },
    { "<Space>s", "<cmd>lua require('telescope.builtin').lsp_document_symbols()<cr>", "查找文档符号" },
    { "<Space>x", "<cmd>HexToggle<cr>", "十六进制切换" },
}

for _, spec in ipairs(specs) do
    -- which-key 的 spec 形式是 { lhs, rhs } + 具名字段，不能把 opts 当第三个元素，
    -- 否则会被解析器当作 "expected 1 or 2 elements" 丢掉。
    local entry = { spec[1], spec[2], desc = spec[3], nowait = true, remap = false }
    local extra = spec[4]
    if extra then
        entry.mode = extra.mode
        entry.icon = extra.icon
    end
    which_key.add({ entry })
end
