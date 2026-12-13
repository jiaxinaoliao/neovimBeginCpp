local ok, minuet = pcall(require, "minuet")
if not ok then
    vim.notify("没有找到 minuet-ai.nvim", "error")
    return
end

minuet.setup({
    virtualtext = {
        auto_trigger_ft = { "lua", "cpp", "toml", "python", "c" },
        keymap = {
            accept = "<A-l>",
            accept_line = "<A-a>",
            accept_n_lines = "<A-z>",
            prev = "<A-[>",
            next = "<A-]>",
            dismiss = "<A-e>",
        },
    },
    provider = "openai_fim_compatible",
    provider_options = {
        openai_fim_compatible = {
            api_key = "DEEPSEEK_API_KEY",
            name = "deepseek",
            end_point = "https://api.deepseek.com/beta/completions", -- DeepSeek 的 FIM 补全端点
            optional = {
                max_tokens = 256,
                top_p = 0.9,
            },
        },
    },
})
