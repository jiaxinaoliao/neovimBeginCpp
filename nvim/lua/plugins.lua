-- 自动安装 Lazy.nvim
-- 插件安装目录
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
    vim.notify("正在安装Lazy.nvim，请稍后...")
    vim.fn.system({
        "git",
        "clone",
        "--filter=blob:none",
        "https://github.com/folke/lazy.nvim.git",
        "--branch=stable", -- latest stable release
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
        -- Lazy 可以升级自己
        ------------- 基础插件------------------
        -- 基本api
        "nvim-lua/plenary.nvim",
        -- 弹窗窗口
        "rcarriga/nvim-notify",
        "MunifTanjim/nui.nvim",
        {
            "folke/noice.nvim",
            event = "VeryLazy",
            config = function()
                require("plugin.noice")
            end,
        },
        -- nvim-tree
        {
            "nvim-tree/nvim-tree.lua",
            cmd = "NvimTreeToggle",
            config = function()
                require("plugin.nvim-tree")
            end,
        },
        "nvim-tree/nvim-web-devicons",
        { "echasnovski/mini.icons", version = false },
        "akinsho/bufferline.nvim",
        "nvim-lualine/lualine.nvim",
        "arkav/lualine-lsp-progress",
        -- 多光标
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
        -- 单词跳转
        {
            "huawenyu/hop.nvim",
            event = "VeryLazy",
            config = function()
                require("plugin.hop")
            end,
        },
        -- dashboard-nvim
        {
            "glepnir/dashboard-nvim",
            event = "VimEnter",
            config = function()
                require("plugin.dashboard")
            end,
        },
        --语法高亮
        "nvim-treesitter/nvim-treesitter",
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
        -- Lspconfig
        "neovim/nvim-lspconfig",
        "Civitasv/cmake-tools.nvim",
        -- ai补全
        "milanglacier/minuet-ai.nvim",
        -- AI 对话（DeepSeek chat，Space+i 触发）
        {
            "olimorris/codecompanion.nvim",
            dependencies = {
                "nvim-lua/plenary.nvim",
                "nvim-neotest/nvim-nio",
            },
            cmd = { "CodeCompanion", "CodeCompanionChat", "CodeCompanionActions" },
            config = function()
                require("codecompanion").setup({
                    interactions = {
                        opts = {
                            date_format = "%Y-%m-%d",
                        },
                        chat = { adapter = "deepseek" },
                        inline = { adapter = { name = "deepseek", model = "deepseek-v4-flash" } },
                        background = { adapter = "deepseek" },
                    },
                    display = {
                        chat = {
                            window = {
                                layout = "vertical",
                                position = "right",
                                width = 0.36,
                                buflisted = true,
                            },
                            start_in_insert_mode = true,
                        },
                    },
                })
            end,
        },
        -- 补全引擎
        "hrsh7th/nvim-cmp",
        -- 补全源
        "hrsh7th/vim-vsnip",
        "hrsh7th/cmp-vsnip",
        "hrsh7th/cmp-nvim-lsp", -- { name = nvim_lsp }
        "hrsh7th/cmp-buffer", -- { name = 'buffer' },
        "hrsh7th/cmp-path", -- { name = 'path' }
        "hrsh7th/cmp-cmdline", -- { name = 'cmdline' }
        "hrsh7th/cmp-nvim-lsp-signature-help", -- { name = 'nvim_lsp_signature_help' }
        -- 常见编程语言代码段
        "rafamadriz/friendly-snippets",
        -- UI 增强
        "onsails/lspkind-nvim",
        "glepnir/lspsaga.nvim",
        {
            "RaafatTurki/hex.nvim",
            cmd = { "HexDump", "HexAssemble", "HexToggle" },
            config = function()
                require("plugin.hex")
            end,
        },
        -- 代码格式化
        "mhartington/formatter.nvim",
        --------------------- colorschemes --------------------
        -- gruvbox
        "ellisonleao/gruvbox.nvim",
        -- onedark
        "navarasu/onedark.nvim",
        -- vscode
        "Mofiqul/vscode.nvim",
        -- catppuccin
        "catppuccin/nvim",

        --主题透明
        "xiyaowong/transparent.nvim",
        --不同位置的终端
        {
            "akinsho/toggleterm.nvim",
            event = "VeryLazy",
            config = function()
                require("plugin.toggleterm")
            end,
        },
        --关键字
        {
            "folke/which-key.nvim",
            event = "VeryLazy",
            config = function()
                require("plugin.which-key")
            end,
        },
        -- surround
        {
            "kylechui/nvim-surround",
            event = "VeryLazy",
            config = function()
                require("plugin.surround")
            end,
        },
        -- Comment
        {
            "numToStr/Comment.nvim",
            event = "VeryLazy",
            config = function()
                require("plugin.comment")
            end,
        },
        -- nvim-autopairs括号补全
        {
            "windwp/nvim-autopairs",
            event = "InsertEnter",
            config = function()
                require("plugin.nvim-autopairs")
            end,
        },
        -- git
        {
            "lewis6991/gitsigns.nvim",
            event = { "BufReadPre", "BufNewFile" },
            config = function()
                require("plugin.gitsigns")
            end,
        },
        -- 诊断面板（Space+T* 触发）
        {
            "folke/trouble.nvim",
            cmd = { "Trouble", "TroubleToggle", "TroubleRefresh" },
        },
        -- git diff 查看（Space+gf/gp 触发）
        {
            "sindrets/diffview.nvim",
            cmd = { "DiffviewOpen", "DiffviewClose", "DiffviewToggle", "DiffviewFileHistory" },
        },
        ---------------------------dap调试--------------
        "mfussenegger/nvim-dap",
        "rcarriga/nvim-dap-ui",
        "theHamsta/nvim-dap-virtual-text",
        "nvim-neotest/nvim-nio",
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
        --------高亮
        {
            "brenoprata10/nvim-highlight-colors",
            event = { "BufReadPost", "BufNewFile" },
            config = function()
                require("plugin.nvim-highlight-colors")
            end,
        },
        --------平滑光标
        "sphamba/smear-cursor.nvim",
        -- 十六进制查看/编辑（:HexToggle/:HexDump/:HexAssemble，打开二进制文件后使用）
        {
            "RaafatTurki/hex.nvim",
            cmd = { "HexDump", "HexAssemble", "HexToggle" },
            config = function()
                require("plugin.hex")
            end,
        },
        {
            "karb94/neoscroll.nvim",
            event = "VeryLazy",
            config = function()
                require("plugin.neoscroll")
            end,
        },
        ---- 细胞---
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
