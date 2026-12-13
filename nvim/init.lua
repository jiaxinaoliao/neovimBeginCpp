-- 基础配置
require("basic")
-- 快捷键映射
require("keybindings")
-- Lazy插件管理
require("plugins")
-- 主题设置
require("colorscheme")
require("autorun")
require("plugin.transparent")
require("neovide")
require("plugin.bufferline")
require("plugin.lualine")
require("plugin.minuet-ai")
require("plugin.nvim-treesitter")
require("plugin.smear-cursor")
require("plugin.cmake-tools")
-- 内置LSP
require("lsp.setup")
require("lsp.cmp")
require("lsp.ui")
-- 格式化
require("lsp.formatter")
-- DAP
require("dap.nvim-dap")
