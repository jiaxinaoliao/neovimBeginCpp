-- 一键编译/运行快捷键（按 FileType 自动注册到当前 buffer）
-- Linux/bash 版（与 Windows 版键位一致，命令为 bash 语法）
local group = vim.api.nvim_create_augroup("AutoRun", { clear = true })

-- TermExec 浮动终端命令包装
local function term(cmd)
    return '<ESC>:w<CR>:TermExec direction=float cmd="' .. cmd .. '"<CR>'
end

-- 外部终端命令包装（x-terminal-emulator + 程序结束按任意键退出）
local function ext(cmd)
    local pause = " ; echo '' ; read -n1 -p '按任意键退出...'"
    return '<ESC>:w<CR>:!x-terminal-emulator -e bash -c "' .. cmd .. pause .. '"<CR>'
end

-- include 目录三分支（bash：../include 优先，其次 ./include，否则无 -I）
local function branches(no_inc, inc_up, inc_here)
    return "if [ -d ../include ]; then "
        .. inc_up
        .. " ; elif [ -d ./include ]; then "
        .. inc_here
        .. " ; else "
        .. no_inc
        .. " ; fi"
end

local function register(ft, keys)
    vim.api.nvim_create_autocmd("FileType", {
        group = group,
        pattern = ft,
        callback = function()
            local buf = vim.api.nvim_get_current_buf()
            local opts = { silent = true, noremap = true }
            for _, k in ipairs(keys) do
                vim.api.nvim_buf_set_keymap(buf, "n", k[1], k[2], opts)
            end
        end,
    })
end

-- C++
do
    local run_up = "g++ -I ../include/ *.cpp -o %:t:r && ./%:t:r"
    local run_here = "g++ -I ./include/ *.cpp -o %:t:r && ./%:t:r"
    local run_no = "g++ *.cpp -o %:t:r && ./%:t:r"
    local build_up = "g++ -I ../include/ *.cpp -o %:t:r"
    local build_here = "g++ -I ./include/ *.cpp -o %:t:r"
    local build_no = "g++ *.cpp -o %:t:r"
    local dbg_up = "g++ -g -I ../include/ *.cpp -o %:t:r"
    local dbg_here = "g++ -g -I ./include/ *.cpp -o %:t:r"
    local dbg_no = "g++ -g *.cpp -o %:t:r"

    register("cpp", {
        { "<Ca-l>", term(branches(run_no, run_up, run_here)) },
        { "<F5>", ext(branches(run_no, run_up, run_here)) },
        { "<F4>", term(branches(build_no, build_up, build_here)) },
        { "<C-F4>", term(branches(dbg_no, dbg_up, dbg_here)) },
        { "<S-F4>", term("time ./%:t:r") },
        { "<CA-a>", term('read -p "文件名: " n; touch "$n.cpp"') },
        {
            "<CA-h>",
            term(
                'read -p "文件名: " n; if [ -d ../include ]; then touch "../include/$n.h"; elif [ -d ./include ]; then touch "./include/$n.h"; else touch "$n.h"; fi'
            ),
        },
        {
            "<CA-s>",
            term(
                'read -p "文件名: " n; touch "$n.cpp"; if [ -d ../include ]; then touch "../include/$n.h"; elif [ -d ./include ]; then touch "./include/$n.h"; else touch "$n.h"; fi'
            ),
        },
    })
end

-- C
do
    local run_up = "gcc -I ../include/ *.c -o %:t:r && ./%:t:r"
    local run_here = "gcc -I ./include/ *.c -o %:t:r && ./%:t:r"
    local run_no = "gcc *.c -o %:t:r && ./%:t:r"
    local build_up = "gcc -I ../include/ *.c -o %:t:r"
    local build_here = "gcc -I ./include/ *.c -o %:t:r"
    local build_no = "gcc *.c -o %:t:r"
    local dbg_up = "gcc -g -I ../include/ *.c -o %:t:r"
    local dbg_here = "gcc -g -I ./include/ *.c -o %:t:r"
    local dbg_no = "gcc -g *.c -o %:t:r"

    register("c", {
        { "<Ca-l>", term(branches(run_no, run_up, run_here)) },
        { "<F5>", ext(branches(run_no, run_up, run_here)) },
        { "<F4>", term(branches(build_no, build_up, build_here)) },
        { "<C-F4>", term(branches(dbg_no, dbg_up, dbg_here)) },
        { "<CA-a>", term('read -p "文件名: " n; touch "$n.c"') },
        {
            "<CA-h>",
            term(
                'read -p "文件名: " n; if [ -d ../include ]; then touch "../include/$n.h"; elif [ -d ./include ]; then touch "./include/$n.h"; else touch "$n.h"; fi'
            ),
        },
        {
            "<CA-c>",
            term(
                'read -p "文件名: " n; touch "$n.c"; if [ -d ../include ]; then touch "../include/$n.h"; elif [ -d ./include ]; then touch "./include/$n.h"; else touch "$n.h"; fi'
            ),
        },
    })
end

-- Python
register("python", {
    { "<Ca-l>", term("python3 %") },
    { "<F5>", ext("python3 %") },
    { "<CA-a>", term('read -p "文件名: " n; touch "$n.py"') },
})

-- Lua
register("lua", {
    { "<Ca-l>", term("lua %") },
    { "<F5>", ext("lua %") },
})

-- Java
register("java", {
    { "<Ca-l>", term("javac %:t:r.java ; java %:t:r") },
    { "<F5>", ext("javac %:t:r.java ; java %:t:r") },
    { "<F4>", "<ESC>:w<CR>:!javac %:t:r.java<CR>" },
})

-- Go
register("go", {
    { "<Ca-l>", term("go run %:t:r.go") },
    { "<F5>", ext("go run %:t:r.go") },
    { "<F4>", "<ESC>:w<CR>:!go build %:t:r.go<CR>" },
})

-- Rust
register("rust", {
    { "<Ca-l>", term("rustc %:t:r.rs && ./%:t:r") },
    { "<F5>", ext("rustc %:t:r.rs && ./%:t:r") },
    { "<F4>", "<ESC>:w<CR>:!rustc %:t:r.rs<CR>" },
})

-- C#（.NET SDK 单文件运行，dotnet run 直接编译并运行）
register("cs", {
    { "<Ca-l>", term("dotnet run %") },
    { "<F5>", ext("dotnet run %") },
})

-- 汇编（x86-64 GAS 语法，gcc 汇编并链接，.asm / .s 均可）
register("asm", {
    { "<Ca-l>", term("gcc -x assembler % -o %:t:r && ./%:t:r") },
    { "<F5>", ext("gcc -x assembler % -o %:t:r && ./%:t:r") },
    { "<F4>", term("gcc -x assembler % -o %:t:r") },
})
