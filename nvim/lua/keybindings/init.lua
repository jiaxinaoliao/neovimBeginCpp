-- 按键聚合入口：执行基础映射并汇总各插件的按键表（对外接口与原 keybindings.lua 一致）
local pluginKeys = {}

require("keybindings.base")

pluginKeys.telescopeList = require("keybindings.telescope")
pluginKeys.comment = require("keybindings.comment")
pluginKeys.mapLSP = require("keybindings.lsp")
pluginKeys.mapDAP = require("keybindings.dap")
pluginKeys.cmp = require("keybindings.cmp")
pluginKeys.mapToggleTerm = require("keybindings.toggleterm")
pluginKeys.gitsigns_on_attach = require("keybindings.gitsigns")

return pluginKeys
