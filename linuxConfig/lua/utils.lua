-- 通用工具函数
local M = {}

--- 安全加载模块：失败时给出中文提示并返回 nil
---@param module string 模块名（require 参数）
---@param display string? 提示中显示的名称
---@return any|nil 模块或 nil
function M.safe_require(module, display)
    local ok, mod = pcall(require, module)
    if not ok then
        vim.notify("没有找到 " .. (display or module), vim.log.levels.WARN)
    end
    return ok and mod or nil
end

return M
