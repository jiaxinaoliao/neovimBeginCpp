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

-- 异步补齐缺失的 parser（已安装的跳过；无网络时失败也不阻塞启动）
pcall(ts.install, ensure)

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

        -- 折叠（Neovim 原生 foldexpr）
        vim.wo[0][0].foldexpr = "v:lua.vim.treesitter.foldexpr()"
        vim.wo[0][0].foldmethod = "expr"
        vim.wo[0][0].foldlevel = 99

        -- 缩进（main 提供、实验性；沿用旧配置：c/cpp 不启用）
        if ev.match ~= "c" and ev.match ~= "cpp" then
            vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end
    end,
})

-- 旧版的"增量选择"在 main 已移除，改用 flash.treesitter（flash 已安装）
pcall(function()
    local flash = require("flash")
    vim.keymap.set({ "n", "x", "o" }, "<C-space>", function()
        flash.treesitter({
            actions = {
                ["<C-space>"] = "next",
                ["<BS>"] = "prev",
            },
        })
    end, { desc = "Treesitter 增量选择（flash）" })
end)
