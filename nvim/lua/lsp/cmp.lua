local cmp = require("cmp")

cmp.setup({
    -- 指定 snippet 引擎
    snippet = {
        expand = function(args)
            vim.fn["vsnip#anonymous"](args.body)
        end,
    },
    -- 补全源
    sources = cmp.config.sources({
        { name = "nvim_lsp" },
        { name = "nvim_lsp_signature_help" },
        { name = "vsnip" },
    }, { { name = "buffer" }, { name = "path" } }),
    -- 代码补全菜单也使用 lspkind（图标 + 来源标记）；此前只作用于 : 命令行补全
    formatting = require("lsp.ui").formatting,

    -- 快捷键设置
    mapping = require("keybindings").cmp(cmp),
})

-- / 查找模式使用 buffer 源
cmp.setup.cmdline("/", {
    mapping = cmp.mapping.preset.cmdline(),
    sources = {
        { name = "buffer" },
    },
})

-- : 命令行模式中使用 path 和 cmdline 源.
cmp.setup.cmdline(":", {
    mapping = cmp.mapping.preset.cmdline(),
    sources = cmp.config.sources({
        { name = "path" },
    }, {
        { name = "cmdline" },
    }),

    formatting = require("lsp.ui").formatting,
})
