if vim.g.neovide then
    vim.g.neovide_scale_factor = vim.g.neovide_scale_factor or 1.0
    -- 设置字体以及大小
    vim.o.guifont = "ComicShannsMono Nerd Font Mono:h18"
    --
    vim.g.neovide_window_blurred = false
    -- 透明度
    vim.g.neovide_opacity = 0.66
    vim.g.neovide_normal_opacity = 0.66
    -- 全屏
    vim.g.neovide_fullscreen = false
    -- 设置行距
    vim.opt.linespace = 0
    -- 输入时隐藏光标
    vim.g.neovide_hide_mouse_when_typing = false
    -- 上次的大小
    vim.g.neovide_remember_window_size = true
    -- 动画时间
    vim.g.neovide_cursor_animation_length = 0.08
    -- 轨迹大小
    vim.g.neovide_cursor_trail_size = 0.5
    -- 抗锯齿
    vim.g.neovide_cursor_antialiasing = true
    -- 光标模式(void railgun torpedo pixiedust sonicboom ripple wireframe)
    vim.g.neovide_cursor_vfx_mode = "pixiedust"
    -- 粒子不透明度
    vim.g.neovide_cursor_vfx_opacity = 200.0
    vim.g.neovide_cursor_vfx_particle_lifetime = 1.2
    vim.g.neovide_cursor_vfx_particle_density = 15.0
    vim.g.neovide_cursor_vfx_particle_speed = 10.0
    -- 浮动
    -- 悬浮窗透明度（原 100 全透明会导致 hover/补全内容看不清，改为 70）
    vim.opt.winblend = 70
    vim.opt.pumblend = 70
    -- 模糊
    vim.g.neovide_floating_blur_amount_x = 0
    vim.g.neovide_floating_blur_amount_y = 0
    -- 放大：Ctrl + +
    vim.keymap.set({ "n", "v" }, "<C-=>", ":lua vim.g.neovide_scale_factor = vim.g.neovide_scale_factor + 0.1<CR>")
    -- 缩小：Ctrl + -
    vim.keymap.set({ "n", "v" }, "<C-->", ":lua vim.g.neovide_scale_factor = vim.g.neovide_scale_factor - 0.1<CR>")
    -- 重置：Ctrl + 0
    vim.keymap.set({ "n", "v" }, "<C-0>", ":lua vim.g.neovide_scale_factor = 1<CR>")
    -- 设置透明度的步长，0.05 比较平滑，你可以根据需要修改
    local opacity_step = 0.05

    -- 调整透明度的函数
    local function adjust_opacity(delta)
        -- 获取当前的不透明度，如果没有设置过则默认为 1.0
        local current = vim.g.neovide_opacity or 1.0
        local new_val = current + delta

        -- 限制在 0.0 到 1.0 之间
        if new_val < 0.0 then
            new_val = 0.0
        end
        if new_val > 1.0 then
            new_val = 1.0
        end

        -- 保留两位小数，避免浮点数精度问题
        new_val = math.floor(new_val * 100 + 0.5) / 100

        -- 同时应用到窗口和背景
        vim.g.neovide_opacity = new_val
        vim.g.neovide_normal_opacity = new_val

        -- 在底部命令行提示当前透明度
        vim.api.nvim_echo({ { "Opacity: " .. new_val } }, true, {})
    end

    -- 增加透明度 (变亮)：Ctrl + Alt + 右方向键
    vim.keymap.set({ "n", "v" }, "<C-A-Right>", function()
        adjust_opacity(opacity_step)
    end, { desc = "Increase Neovide opacity" })

    -- 降低透明度 (变暗)：Ctrl + Alt + 左方向键
    vim.keymap.set({ "n", "v" }, "<C-A-Left>", function()
        adjust_opacity(-opacity_step)
    end, { desc = "Decrease Neovide opacity" })
end
