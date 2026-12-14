-- 通用工具函数
local M = {}

--- 安全加载模块：失败时给出中文提示并返回 nil
---@param module string 模块名（require 参数）
---@param display string? 提示中显示的名称
---@return any|nil 模块或 nil
function M.safe_require(module, display)
    local ok, mod = pcall(require, module)
    if not ok then
        -- 用 ERROR 级别并带上真实原因：插件缺失时不应该只是被 noice 吞掉的一条 WARN
        vim.notify(("没有找到 %s：%s"):format(display or module, tostring(mod)), vim.log.levels.ERROR)
        return nil
    end
    return mod
end

return M
