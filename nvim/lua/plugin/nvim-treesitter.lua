-- nvim-treesitter（main 分支）
-- main 是重写版：插件只负责安装 parser、提供 queries；
-- 高亮 / 折叠 / 缩进要在 FileType 时用 Neovim 原生 API 开启。
local ok, ts = pcall(require, "nvim-treesitter")
if not ok then
    vim.notify("没有找到 nvim-treesitter（main 分支）", vim.log.levels.WARN)
    return
end

ts.setup({})

-- 需要安装的 parser（与原 master 列表一致，补上 markdown_inline/yaml/bash）
local ensure = {
    "c",
    "cpp",
    "c_sharp",
    "cmake",
    "java",
    "python",
    "json",
    "html",
    "css",
    "vim",
    "lua",
    "markdown",
    "markdown_inline",
    "javascript",
    "typescript",
    "yaml",
    "bash",
}

-- 异步补齐缺失的 parser（无网络时失败也不阻塞启动）。
-- 仅在确有缺失时才调用 install：避免每次启动都触发 reload_parsers/TSUpdate 扫描。
local installed = {}
for _, parser in ipairs(ts.get_installed("parsers") or {}) do
    installed[parser] = true
end
local missing = vim.tbl_filter(function(lang)
    return not installed[lang]
end, ensure)
if #missing > 0 then
    pcall(ts.install, missing)
end

-- 高亮 / 折叠 / 缩进（main 不再自动开启）
local group = vim.api.nvim_create_augroup("TSStart", { clear = true })
vim.api.nvim_create_autocmd("FileType", {
    group = group,
    callback = function(ev)
        local lang = vim.treesitter.language.get_lang(ev.match)
        -- 该语言没有安装 parser 就跳过，避免启动时报错
        if not lang or not vim.treesitter.language.add(lang) then
            return
        end
        pcall(vim.treesitter.start, ev.buf)

        -- 折叠（Neovim 原生 foldexpr）；优先当前窗口，非当前 buffer 的事件则找显示它的窗口，
        -- 避免把选项写到与 ev.buf 无关的当前窗口。
        local win = vim.api.nvim_get_current_win()
        if vim.api.nvim_win_get_buf(win) ~= ev.buf then
            win = vim.fn.bufwinid(ev.buf)
        end
        if win ~= -1 then
            vim.wo[win].foldexpr = "v:lua.vim.treesitter.foldexpr()"
            vim.wo[win].foldmethod = "expr"
            vim.wo[win].foldlevel = 99
        end

        -- 缩进（main 提供、实验性；沿用旧配置：c/cpp 不启用；
        -- 没有 indents 查询的语言不设置，否则 indentexpr 会返回 0）
        local has_indent_query = vim.treesitter.query.get(lang, "indents") ~= nil
        if ev.match ~= "c" and ev.match ~= "cpp" and has_indent_query then
            vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end
    end,
})
