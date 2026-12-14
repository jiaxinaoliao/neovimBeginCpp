-- https://github.com/folke/flash.nvim
local flash_ok, flash = pcall(require, "flash")
if not flash_ok then
    vim.notify("flash.nvim 未安装或加载失败（:Lazy install flash.nvim）", vim.log.levels.WARN)
    return
end

-- 方案 C：f / F / t / T 交给 flash（跳转时显示标签、可跨行），
-- 并保留 ,w 作为"词首跳转"（替代原来的 hop HopWord）。
-- 说明：flash 会自动跳过与 g:mapleader 相同的键，所以 leader "," 不会被它占用。
flash.setup({
    modes = {
        -- / 搜索后的标签默认关闭；想开就把它改成 true（纯增益，不改原有键）
        search = { enabled = false },
        char = {
            -- 关闭：f / F / t / T / ; 全部使用 Neovim 原生实现
            -- （想恢复"flash 接管 + 标签跳转"时把 enabled 改成 true 即可，下面参数自动生效）
            enabled = false,
            jump_labels = true, -- 仅在 enabled = true 时生效：f/t 之后显示跳转标签
            multi_line = true, -- 仅在 enabled = true 时生效：允许 f/t 跨行
            autohide = false,
            label = { exclude = "hjkliardc" },
            -- keys 保持默认 { "f", "F", "t", "T", ";", "," }；
            -- "," 会被 flash 自动跳过（等于 leader）
        },
    },
    label = { uppercase = true, after = true, style = "overlay" },
})

vim.keymap.set("n", "<leader>w", function()
    flash.jump({
        search = { mode = "search" },
        pattern = [[\<]], -- 所有单词开头打标签（贴近原来的 HopWord）
    })
end, { desc = "Flash 单词跳转" })
