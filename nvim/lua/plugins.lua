local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
    vim.notify("正在安装Lazy.nvim，请稍后...")
    vim.fn.system({
        "git",
        "clone",
        "--filter=blob:none",
        "https://github.com/folke/lazy.nvim.git",
        "--branch=stable",
        lazypath,
    })
    local rtp_addition = vim.fn.stdpath("data") .. "/lazy/*"
    if not string.find(vim.o.runtimepath, rtp_addition) then
        vim.o.runtimepath = rtp_addition .. "," .. vim.o.runtimepath
    end
    vim.notify("Lazy.nvim 安装完毕")
end
vim.opt.rtp:prepend(lazypath)

local status_ok, lazy = pcall(require, "lazy")
if not status_ok then
    vim.notify("没有安装 lazy.nvim")
    return
end

lazy.setup({
    spec = {
        ------------- 基础插件------------------
        "nvim-lua/plenary.nvim",
        {
            "folke/noice.nvim",
            event = "VeryLazy",
            -- nvim-notify / nui 只在这里声明一次（noice 显示消息时会延迟 require）。
            -- 依赖默认会跟随父插件懒加载，这里显式 lazy = false，保持启动时加载。
            dependencies = {
                { "rcarriga/nvim-notify", lazy = false },
                { "MunifTanjim/nui.nvim", lazy = false },
            },
            config = function()
                require("plugin.noice")
            end,
        },
        {
            "nvim-tree/nvim-tree.lua",
            cmd = "NvimTreeToggle",
            config = function()
                require("plugin.nvim-tree")
            end,
        },
        "nvim-tree/nvim-web-devicons",
        { "echasnovski/mini.icons", version = false, opts = {} },
        "akinsho/bufferline.nvim",
        "nvim-lualine/lualine.nvim",
        {
            "mg979/vim-visual-multi",
            event = "VeryLazy",
        },
        -- telescope（plenary 保持立即加载；live-grep-args 作为依赖随 telescope 一起加载）
        {
            "nvim-telescope/telescope.nvim",
            event = "VeryLazy",
            dependencies = {
                "nvim-telescope/telescope-live-grep-args.nvim",
            },
            config = function()
                require("plugin.telescope")
            end,
        },
        {
            "MeanderingProgrammer/render-markdown.nvim",
            ft = { "markdown", "codecompanion" },
        },
        -- 跳转：,w = 词首标签跳转
        {
            "folke/flash.nvim",
            event = "VeryLazy",
            config = function()
                require("plugin.flash")
            end,
        },
        {
            "glepnir/dashboard-nvim",
            event = "VimEnter",
            config = function()
                require("plugin.dashboard")
            end,
        },
        -- 语法高亮
        -- main 分支（2.0 重写版）：只负责安装 parser / 提供 queries；
        -- 高亮、折叠、缩进由 plugin/nvim-treesitter.lua 用 Neovim 原生 API 开启。
        -- main 不支持懒加载，必须 lazy = false；解析器版本要与插件匹配，用 build = :TSUpdate。
        {
            "nvim-treesitter/nvim-treesitter",
            branch = "main",
            lazy = false,
            build = ":TSUpdate",
        },
        "hiphish/rainbow-delimiters.nvim",
        {
            "lukas-reineke/indent-blankline.nvim",
            main = "ibl",
            event = { "BufReadPost", "BufNewFile" },
            config = function()
                require("plugin.indent-blankline")
            end,
        },
        --------------------- LSP --------------------
        "mason-org/mason.nvim",
        "mason-org/mason-lspconfig.nvim",
        "neovim/nvim-lspconfig",
        "Civitasv/cmake-tools.nvim",
        "milanglacier/minuet-ai.nvim",
        -- AI 对话（DeepSeek chat，Space+i 触发）
        {
            "olimorris/codecompanion.nvim",
            dependencies = {
                "nvim-neotest/nvim-nio",
            },
            cmd = { "CodeCompanion", "CodeCompanionChat", "CodeCompanionActions" },
            config = function()
                require("plugin.codecompanion")
            end,
        },
        "hrsh7th/nvim-cmp",
        "hrsh7th/vim-vsnip",
        "hrsh7th/cmp-vsnip",
        "hrsh7th/cmp-nvim-lsp",
        "hrsh7th/cmp-buffer",
        "hrsh7th/cmp-path",
        "hrsh7th/cmp-cmdline",
        "hrsh7th/cmp-nvim-lsp-signature-help",
        "rafamadriz/friendly-snippets",
        "onsails/lspkind-nvim",
        "glepnir/lspsaga.nvim",
        {
            "RaafatTurki/hex.nvim",
            cmd = { "HexDump", "HexAssemble", "HexToggle" },
            config = function()
                require("plugin.hex")
            end,
        },
        "mhartington/formatter.nvim",
        --------------------- colorschemes --------------------
        -- 非当前主题按需加载（:colorscheme gruvbox 时由 lazy 自动载入）
        { "ellisonleao/gruvbox.nvim", lazy = true },
        { "navarasu/onedark.nvim", lazy = true },
        { "Mofiqul/vscode.nvim", lazy = true },
        -- catppuccin（仓库名就叫 nvim，这里给个显式 name，lazy-lock 里就不会出现莫名其妙的 "nvim" 条目）
        { "catppuccin/nvim", name = "catppuccin" },

        "xiyaowong/transparent.nvim",
        {
            "akinsho/toggleterm.nvim",
            event = "VeryLazy",
            config = function()
                require("plugin.toggleterm")
            end,
        },
        {
            "folke/which-key.nvim",
            event = "VeryLazy",
            config = function()
                require("plugin.which-key")
            end,
        },
        {
            "kylechui/nvim-surround",
            event = "VeryLazy",
            config = function()
                require("plugin.surround")
            end,
        },
        {
            "numToStr/Comment.nvim",
            event = "VeryLazy",
            config = function()
                require("plugin.comment")
            end,
        },
        {
            "windwp/nvim-autopairs",
            event = "InsertEnter",
            config = function()
                require("plugin.nvim-autopairs")
            end,
        },
        {
            "lewis6991/gitsigns.nvim",
            event = { "BufReadPre", "BufNewFile" },
            -- 同时提供 :Gitsigns 命令的懒加载入口，避免 Dashboard/空 buffer 下
            -- which-key 的 Space+Tg / Space+gd 在插件加载前报 E492
            cmd = "Gitsigns",
            config = function()
                require("plugin.gitsigns")
            end,
        },
        -- 诊断面板（Space+T* 触发）
        {
            "folke/trouble.nvim",
            -- Trouble v3 已移除 document_diagnostics/workspace_diagnostics；
            -- 用自定义 mode 保持原有命令和键位不变。
            opts = {
                modes = {
                    document_diagnostics = {
                        mode = "diagnostics",
                        filter = { buf = 0 },
                    },
                    workspace_diagnostics = {
                        mode = "diagnostics",
                    },
                },
            },
            cmd = "Trouble",
        },
        -- git diff 查看（Space+gf/gp 触发）
        {
            "sindrets/diffview.nvim",
            cmd = { "DiffviewOpen", "DiffviewClose", "DiffviewFileHistory" },
        },
        ---------------------------dap调试--------------
        -- 懒加载：首次按调试键时加载，节省启动时间（其余加载项不动）
        {
            "mfussenegger/nvim-dap",
            keys = {
                "<S-F5>",
                "<C-F5>",
                "<F6>",
                "<S-F6>",
                "<F7>",
                "<S-F7>",
                "<F10>",
                "<S-F10>",
                "<F12>",
                "<S-F12>",
            },
            dependencies = {
                "rcarriga/nvim-dap-ui",
                "theHamsta/nvim-dap-virtual-text",
                "nvim-neotest/nvim-nio",
            },
            config = function()
                require("dap.nvim-dap")
            end,
        },
        {
            "JuanZoran/Trans.nvim",
            build = function()
                require("Trans").install()
            end,
            dependencies = { "kkharji/sqlite.lua" },
            cmd = { "Translate", "TransPlay", "TranslateInput" },
            config = function()
                require("plugin.Trans")
            end,
        },
        {
            "brenoprata10/nvim-highlight-colors",
            event = { "BufReadPost", "BufNewFile" },
            config = function()
                require("plugin.nvim-highlight-colors")
            end,
        },
        "sphamba/smear-cursor.nvim",
        {
            "karb94/neoscroll.nvim",
            event = "VeryLazy",
            config = function()
                require("plugin.neoscroll")
            end,
        },
        {
            "eandrju/cellular-automaton.nvim",
            cmd = "CellularAutomaton",
        },
    },
    -- 插件有更新时静默提示（:Lazy update 前可见）
    checker = { enabled = true, notify = false },
    git = {},
    display = {
        -- 使用浮动窗口显示
        open_fn = function()
            return require("lazy.util").float({ border = "single" })
        end,
    },
})
