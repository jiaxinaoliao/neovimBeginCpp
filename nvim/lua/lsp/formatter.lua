local M = {}

local formatter_ok, formatter = pcall(require, "formatter")
if formatter_ok then
    -- formatter.nvim 会把 exe/args 拼成一条 shell 命令执行，路径需按 shell 规则转义，
    -- 否则配置目录含空格时 --style=file:<path> 会被拆成多个参数。
    local function quote_shell_arg(value)
        if vim.fn.has("win32") == 1 then
            -- 配置启用了 shellslash = true，此时 vim.fn.shellescape 会给出 POSIX 单引号，
            -- 但 formatter.nvim 最终是交给 cmd.exe 执行的，必须用双引号。
            return '"' .. value .. '"'
        end
        return vim.fn.shellescape(value)
    end
    local clang_format_style = "file:" .. quote_shell_arg(vim.fn.stdpath("config") .. "/.clang-format")

    formatter.setup({
        filetype = {
            cpp = {
                -- clang-format（用配置目录里的 .clang-format，即自定义风格）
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
                        args = {
                            "--stdin-filepath",
                            vim.fn.fnameescape(vim.api.nvim_buf_get_name(0)),
                            "--single-quote",
                        },
                        stdin = true,
                    }
                end,
            },
        },
    })
end

--------------------------------------------------------------------------------
-- 格式化入口
-- 规则（<C-s>）：
--   1. 该 filetype 有可用的外部 formatter → 用外部工具（可保留自定义风格，如 .clang-format）
--   2. 没有外部工具 → 回落到 LSP 格式化（vim.lsp.buf.format）
--   3. 两者都没有 → 只保存，不报错
-- 格式化结果一定会落盘。
-- 仅要 LSP 格式化时用 `,lf`（buffer 内的 LSP 键位），因此"两套都能用"。
--------------------------------------------------------------------------------

--- 该 filetype 是否配置了 formatter.nvim 的 formatter，且可执行文件确实存在
---@param ft string
---@return boolean
local function external_available(ft)
    local cfg_ok, cfg = pcall(require, "formatter.config")
    if not cfg_ok or not cfg.values then
        return false
    end

    for _, item in ipairs(cfg.formatters_for_filetype(ft)) do
        local f = item
        if type(f) == "function" then
            local eval_ok, evaluated = pcall(f)
            f = eval_ok and evaluated or nil
        end
        if f and f.exe then
            -- exe 可能带参数（如 "clang-format --style=file:..."），只取可执行文件部分
            local bin = f.exe:match("^(%S+)") or f.exe
            if vim.fn.executable(bin) == 1 then
                return true
            end
        end
    end

    return false
end

--- 当前 buffer 是否有支持 documentFormatting 的 LSP client
---@param bufnr integer
---@return boolean
local function lsp_can_format(bufnr)
    for _, client in ipairs(vim.lsp.get_clients({ bufnr = bufnr })) do
        if client:supports_method("textDocument/formatting") then
            return true
        end
    end
    return false
end

--- 保存 + 格式化（供 <C-s> 使用）
function M.save_and_format()
    local bufnr = vim.api.nvim_get_current_buf()
    local ft = vim.bo[bufnr].filetype

    if vim.api.nvim_buf_get_name(bufnr) == "" then
        vim.notify("当前 buffer 还没有文件名，先 :w <文件名> 再保存", vim.log.levels.WARN)
        return
    end

    -- 先保存一次：即使格式化失败也不会丢改动
    vim.cmd("write")

    if external_available(ft) then
        vim.cmd("FormatWrite") -- formatter.nvim：格式化后写盘
        return
    end

    if lsp_can_format(bufnr) then
        vim.lsp.buf.format({ bufnr = bufnr, async = false })
        vim.cmd("write")
        return
    end

    vim.notify_once(
        ("已保存：%s 没有可用的格式化器（外部工具与 LSP 都不可用）"):format(
            ft == "" and "该 buffer" or ft
        ),
        vim.log.levels.INFO
    )
end

return M
