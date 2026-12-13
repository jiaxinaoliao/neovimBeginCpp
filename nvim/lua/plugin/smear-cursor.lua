local status, sc = pcall(require, "smear_cursor")
if not status then
    vim.notify("没有找到 smear-cursor")
    return
end

require("smear_cursor").setup({
    smear_between_buffers = true,
    smear_between_neighbor_lines = true,

    scroll_buffer_space = true,

    legacy_computing_symbols_support = false,
    -- 打字时不拖尾（输入更跟手、渲染开销更小）
    smear_insert_mode = false,
    -- 官方 "Faster smear" 轻量参数：动画短促、长距离直接跳
    stiffness = 0.7,
    trailing_stiffness = 0.5,
    stiffness_insert_mode = 0.7,
    trailing_stiffness_insert_mode = 0.7,
    damping = 0.9,
    damping_insert_mode = 0.95,
    distance_stop_animating = 0.5,
})
