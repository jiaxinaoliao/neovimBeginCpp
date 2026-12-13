local surround = require("utils").safe_require("nvim-surround")
if not surround then
    return
end

surround.setup({
    mappings_style = "nvim-surround",
})
