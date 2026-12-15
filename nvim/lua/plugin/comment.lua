local comment = require("utils").safe_require("Comment")
if not comment then
    return
end

-- 只写与 Comment.nvim 默认值的差异，以及 keybindings/comment.lua 中的键位定义；
-- padding/sticky/extra/pre_hook/post_hook 等保持插件默认值。
-- 关闭 extra 快捷键（gcO/gco/gcA），只用 keybindings 里定义的基础快捷键。
local plugin_keys = require("keybindings").comment
comment.setup({
    mappings = {
        basic = true,
        extra = false,
        extended = false,
    },
    toggler = plugin_keys.toggler,
    opleader = plugin_keys.opleader,
})
