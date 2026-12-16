-- 启动最早阶段禁用 netrw，避免 `nvim .` 时 netrw 抢在懒加载的 nvim-tree 之前接管目录
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

-- 基础配置
require("basic")
-- 快捷键映射（同时设置 leader，必须在 plugins 之前执行）
require("keybindings")
-- Lazy插件管理
require("plugins")
-- 主题设置
require("colorscheme")
require("autorun")
-- 以下插件在 plugins.lua 的 spec 中没有单独写 config，统一在这里按启动顺序配置。
-- 顺序会影响主题/高亮初始化（colorscheme 先于 transparent/bufferline/lualine），调整前需核对。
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
-- 格式化
require("lsp.formatter")
