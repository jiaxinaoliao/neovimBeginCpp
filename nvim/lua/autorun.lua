-- 一键编译/运行快捷键（按 FileType 自动注册到当前 buffer）
local group = vim.api.nvim_create_augroup("AutoRun", { clear = true })

-- TermExec 浮动终端命令包装
local function term(cmd)
    return '<ESC>:w<CR>:TermExec direction=float cmd="' .. cmd .. '"<CR>'
end

-- 外部 pwsh 窗口命令包装（程序运行结束后按任意键关闭窗口）
local function ext(cmd)
    -- 等待真实按键再退出，忽略单独的 Ctrl/Shift/Alt/Win 修饰键，避免 Ctrl+滚轮缩放时窗口关闭
    local pause = " ; Write-Host '' ; Write-Host '按任意键退出...' -NoNewline ; do { $k = $Host.UI.RawUI.ReadKey('NoEcho,IncludeKeyDown') } while ($k.VirtualKeyCode -in 16,17,18,91,92,160,161,162,163,164,165)"
    return '<ESC>:w<CR>:!start pwsh -nol -c "' .. cmd .. pause .. '"<CR>'
end

-- include 目录三分支（../include 优先，其次 ./include，否则无 -I）
local function branches(no_inc, inc_up, inc_here)
    return "if (Test-Path ../include) {"
        .. inc_up
        .. "} elseif(Test-Path ./include) {"
        .. inc_here
        .. "} else {"
        .. no_inc
        .. "}"
end

local function register(ft, keys)
    vim.api.nvim_create_autocmd("FileType", {
        group = group,
        pattern = ft,
        callback = function(ev)
            local buf = ev.buf
            local opts = { silent = true, noremap = true }
            for _, k in ipairs(keys) do
                vim.api.nvim_buf_set_keymap(buf, "n", k[1], k[2], opts)
            end
        end,
    })
end

-- C++
do
    local run_up = "g++ -I ../include/ *.cpp -o %:t:r.exe ; if ($LASTEXITCODE -eq 0) { clear ; ./%:t:r.exe }"
    local run_here = "g++ -I ./include/ *.cpp -o %:t:r.exe ; if ($LASTEXITCODE -eq 0) { clear ; ./%:t:r.exe }"
    local run_no = "g++ *.cpp -o %:t:r.exe ; if ($LASTEXITCODE -eq 0) { clear ; ./%:t:r.exe }"
    local build_up = "g++ -I ../include/ *.cpp -o %:t:r.exe ; if ($LASTEXITCODE -eq 0) { exit }"
    local build_here = "g++ -I ./include/ *.cpp -o %:t:r.exe ; if ($LASTEXITCODE -eq 0) { exit }"
    local build_no = "g++ *.cpp -o %:t:r.exe ; if ($LASTEXITCODE -eq 0) { exit }"
    local dbg_up = "g++ -g -I ../include/ *.cpp -o %:t:r.exe ; if ($LASTEXITCODE -eq 0) { exit }"
    local dbg_here = "g++ -g -I ./include/ *.cpp -o %:t:r.exe ; if ($LASTEXITCODE -eq 0) { exit }"
    local dbg_no = "g++ -g *.cpp -o %:t:r.exe ; if ($LASTEXITCODE -eq 0) { exit }"

    register("cpp", {
        { "<Ca-l>", term(branches(run_no, run_up, run_here)) },
        { "<F5>", ext(branches(run_no, run_up, run_here)) },
        { "<F4>", term(branches(build_no, build_up, build_here)) },
        { "<C-F4>", term(branches(dbg_no, dbg_up, dbg_here)) },
        { "<S-F4>", term("Get-Content a.txt | time ./%:t:r.exe > b.txt ; type b.txt") },
        { "<CA-a>", term("$myCppClassName=Read-Host;New-Item .\\$myCppClassName.cpp;exit") },
        {
            "<CA-h>",
            term(
                "$myCppClassName=Read-Host;if (Test-Path ../include) {cd ../include/;New-Item .\\$myCppClassName.h;cd ../src} elseif(Test-Path ./include) {cd ./include;New-Item .\\$myCppClassName.h;cd ..} else {New-Item .\\$myCppClassName.h};exit"
            ),
        },
        {
            "<CA-s>",
            term(
                "$myCppClassName=Read-Host;if (Test-Path ../include) {New-Item .\\$myCppClassName.cpp;cd ../include/;New-Item .\\$myCppClassName.h;cd ../src} elseif(Test-Path ./include) {New-Item .\\$myCppClassName.cpp;cd ./include;New-Item .\\$myCppClassName.h;cd ..} else {New-Item .\\$myCppClassName.cpp,.\\$myCppClassName.h};exit"
            ),
        },
    })
end

-- C
do
    local run_up = "gcc -I ../include/ *.c -o %:t:r.exe ; if ($LASTEXITCODE -eq 0) { clear ; ./%:t:r.exe }"
    local run_here = "gcc -I ./include/ *.c -o %:t:r.exe ; if ($LASTEXITCODE -eq 0) { clear ; ./%:t:r.exe }"
    local run_no = "gcc *.c -o %:t:r.exe ; if ($LASTEXITCODE -eq 0) { clear ; ./%:t:r.exe }"
    local build_up = "gcc -I ../include/ *.c -o %:t:r.exe ; if ($LASTEXITCODE -eq 0) { exit }"
    local build_here = "gcc -I ./include/ *.c -o %:t:r.exe ; if ($LASTEXITCODE -eq 0) { exit }"
    local build_no = "gcc *.c -o %:t:r.exe ; if ($LASTEXITCODE -eq 0) { exit }"
    local dbg_up = "gcc -g -I ../include/ *.c -o %:t:r.exe ; if ($LASTEXITCODE -eq 0) { exit }"
    local dbg_here = "gcc -g -I ./include/ *.c -o %:t:r.exe ; if ($LASTEXITCODE -eq 0) { exit }"
    local dbg_no = "gcc -g *.c -o %:t:r.exe ; if ($LASTEXITCODE -eq 0) { exit }"

    register("c", {
        { "<Ca-l>", term(branches(run_no, run_up, run_here)) },
        { "<F5>", ext(branches(run_no, run_up, run_here)) },
        { "<F4>", term(branches(build_no, build_up, build_here)) },
        { "<C-F4>", term(branches(dbg_no, dbg_up, dbg_here)) },
        { "<CA-a>", term("$myCClassName=Read-Host;New-Item .\\$myCClassName.c;exit") },
        {
            "<CA-h>",
            term(
                "$myCClassName=Read-Host;if (Test-Path ../include) {cd ../include/;New-Item .\\$myCClassName.h;cd ../src} elseif(Test-Path ./include) {cd ./include;New-Item .\\$myCClassName.h;cd ..} else {New-Item .\\$myCClassName.h};exit"
            ),
        },
        {
            "<CA-c>",
            term(
                "$myCClassName=Read-Host;if (Test-Path ../include) {New-Item .\\$myCClassName.c;cd ../include/;New-Item .\\$myCClassName.h;cd ../src} elseif(Test-Path ./include) {New-Item .\\$myCClassName.c;cd ./include;New-Item .\\$myCClassName.h;cd ..} else {New-Item .\\$myCClassName.c,.\\$myCClassName.h};exit"
            ),
        },
    })
end

-- Python
register("python", {
    { "<Ca-l>", term("python %") },
    { "<F5>", ext("python %") },
    { "<CA-a>", term("$myPythonName=Read-Host;New-Item .\\$myPythonName.py;exit") },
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
    { "<Ca-l>", term("rustc %:t:r.rs ; ./%:t:r.exe") },
    { "<F5>", ext("rustc %:t:r.rs ; ./%:t:r.exe") },
    { "<F4>", "<ESC>:w<CR>:!rustc %:t:r.rs<CR>" },
})

-- C#（.NET 10 单文件运行，dotnet run 直接编译并运行）
register("cs", {
    { "<Ca-l>", term("dotnet run %") },
    { "<F5>", ext("dotnet run %") },
})

-- 汇编（x86-64 GAS 语法，mingw gcc 汇编并链接，.asm / .s 均可）
register("asm", {
    { "<Ca-l>", term("gcc -x assembler % -o %:t:r.exe ; clear ; ./%:t:r.exe") },
    { "<F5>", ext("gcc -x assembler % -o %:t:r.exe ; clear ; ./%:t:r.exe") },
    { "<F4>", term("gcc -x assembler % -o %:t:r.exe ; exit") },
})
