local status, formatter = pcall(require, "formatter")
if not status then
    vim.notify("没有找到 formatter")
    return
end

local clang_format_style = "file:" .. vim.fn.stdpath("config") .. "/.clang-format"

formatter.setup({
    filetype = {
        cpp = {
            -- clang-format
            function()
                return {
                    exe = "clang-format --style=" .. clang_format_style,
                    args = {},
                    stdin = true,
                    try_node_modules = true,
                }
            end,
        },
        lua = {
            function()
                return {
                    exe = "stylua",
                    args = {
                        "-",
                    },
                    stdin = true,
                }
            end,
        },
        c = {
            -- clang-format
            function()
                return {
                    exe = "clang-format --style=" .. clang_format_style,
                    args = {},
                    stdin = true,
                    try_node_modules = true,
                }
            end,
        },
        python = {
            -- black
            function()
                return {
                    exe = "black",
                    args = { "-" },
                    stdin = true,
                }
            end,
        },
        rust = {
            -- Rustfmt
            function()
                return {
                    exe = "rustfmt",
                    args = { "--emit=stdout" },
                    stdin = true,
                }
            end,
        },
        javascript = {
            -- prettier
            function()
                return {
                    exe = "prettier",
                    args = { "--stdin-filepath", vim.fn.fnameescape(vim.api.nvim_buf_get_name(0)), "--single-quote" },
                    stdin = true,
                }
            end,
        },
    },
})
