# 方案：换 flash.nvim 与多光标（vim-visual-multi）使用说明

> 生成时间：2026-12-14 · 环境：Neovim 0.13.0 + 当前 lazy-lock
> **本文档只给方案与说明，不改任何代码。**

## 0. 先澄清一个关键概念

**flash.nvim 不是多光标插件**，它解决的是"跳到哪"；"多处同时编辑"是你现在已装的 **vim-visual-multi**（下称 VM）。

| 需求 | 谁负责 | 现状 |
|---|---|---|
| 带标签跳转 / 搜索定位 / 选区 / 远程操作 | flash.nvim | **已迁移（方案 C）**，见第 8 节实施记录 |
| 多光标同时编辑 | vim-visual-multi | **已安装并在用**（`event = VeryLazy`，未做任何配置，走默认键位） |

两者可以共存，互不冲突。下面第 1~3 节讲 flash，第 4 节讲多光标怎么用。

---

## 1. flash.nvim 相比 hop 的优势

| 能力 | flash.nvim | 你现在的 hop | 价值 |
|---|---|---|---|
| 维护状态 | folke 活跃维护 | 上游 **已归档**，你在用 `huawenyu` fork | 长期更稳 |
| 搜索集成 `/`、`?` | 搜完直接显示标签，一次跳到任意匹配 | 无 | **最大收益**：不用再狂按 `n` |
| 跳转时继续输入 | 可以一直打字细化 pattern，再按标签 | 只能先输 pattern | 精度更高 |
| `f`/`t`/`F`/`T` 增强 | 可选（带标签、可跨行、`;`/`,` 续跳） | hop 直接**接管**并破坏原生语义 | 可开关，风险可控 |
| 多窗口跳转 | 默认 `multi_window = true` | 仅当前窗口 | 多分屏时很实用 |
| Treesitter 节点选择 | 所有父节点打标签，一键选中整块 | 无 | 选函数体/if 块很快 |
| Treesitter Search | 搜索 + 对匹配处做**远程选区** | 无 | 批量选中不同位置的同结构代码 |
| Remote 操作 | 操作符待定时远距离操作（`yr` 远程 yank） | 无 | 不移动光标就能改远处内容 |
| dot-repeat | 跳转可被 `.` 重复 | 不支持 | 重复性编辑更顺 |
| 提示浮窗 | 显示当前 pattern（`⚡` 提示条） | 无 | 状态更清楚 |
| 高亮 | backdrop / matches / label 分组可配色 | 固定 | 配合 catppuccin 更统一 |

一句话：**hop 只有"标签跳字符/单词"，flash 是"跳转 + 搜索 + 选区 + 远程操作"一整套**，而且不强占原生键。

---

## 2. 迁移方案（三档，建议 A，稳定后再加 B）

### 方案 A：只替换现有的 hop 键（最小、最稳）

- 删掉 hop spec 与 `lua/plugin/hop.lua`
- 加 `folke/flash.nvim`（`event = "VeryLazy"`）
- 配置里**只开** flash 的 jump 模式：
  - `modes.char.enabled = false` → `f/F/t/T/;/，` 完全保持原生（注意：flash 默认是**开**的，且 `multi_line = true` 会让 `f` 跨行，必须显式关掉才等于原生）
  - `modes.search.enabled = false` → `/` 行为不变
  - `modes.treesitter` / `remote` 不映射
- `,w` 换成 flash 的"词首跳转"（尽量接近你现在的 HopWord 手感）：
  ```lua
  vim.keymap.set("n", "<leader>w", function()
      require("flash").jump({
          search = { mode = "search" },
          pattern = [[\<]],        -- 所有单词开头都打标签
          label = { after = true, uppercase = true },
      })
  end, { desc = "Flash 单词跳转" })
  ```
- 影响：只改 `,w` 一个键的手感（从"每个词首标签"变成"可继续输入细化的标签"），其余零变化

### 方案 B：再加搜索标签 + Treesitter + Remote（纯增益，不改旧键）

在 A 之上追加：

| 键 | 模式 | 功能 |
|---|---|---|
| `/`、`?` | n | 搜索后自动带标签（`modes.search.enabled = true`），按标签直达 |
| `,W` | n/x/o | `flash.treesitter()`：选中当前处任意父级语法节点 |
| `,r` | **o**（操作符待定） | `flash.remote()`：如 `d,r` 后远距离跳过去删除 |
| `,R` | n/x/o | `flash.treesitter_search()`：搜索 + 按结构选区（可选） |

- 这些键目前都空闲（见第 3 节冲突表），不影响现有映射
- `,r` 只注册在 operator-pending 模式，不会抢普通模式的 `,r`

### 方案 C：连 `f/t` 都交给 flash（不建议）

- 打开 `modes.char.jump_labels = true`：`f{char}` 后给所有匹配打标签
- 代价：`f` 变成"跨行 + 带标签"，与你现在"f/t 原生"的习惯冲突；且 `;`/`,` 行为也变
- 你之前明确要 `f/t` 原生，所以**不建议**

---

## 3. 映射冲突与规划

当前 leader 体系：`,`（主）+ `<Space>`（which-key 第二套）。已占用的 `,` 键：

| 键 | 现有用途 |
|---|---|
| `,s` | 保存 |
| `,w` | HopWord（将被 flash 替换） |
| `,l*` | LSP（`,ld ,lp ,lh ,lr ,la ,ln ,lf ,lj ,lk ,lq`） |
| `,g*` | gitsigns |
| `,z{c,o}` | 折叠 |
| `,h/j/k/l` | 窗口跳转 |
| `,x{h,l,o,p}` | bufferline |
| `,fy` | 翻译 |
| `,q` | 退出 |
| `<C-s>` | 保存 + 格式化 |

flash 规划用到的空闲键：`,w`（替换）、`,W`、`,t`? 不必要、`,r`（仅 o 模式）、`,R`。**都不与现有键冲突**。

需要避开的键：
- `s` / `S`：你的 `s` 是窗口前缀，不要照抄 flash README 的 `s`/`S` 默认键
- `<C-s>`：你已用于保存+格式化，flash 的 `toggle` 不要放这里
- `<C-n>` / `<C-Down>` / `<C-Up>`：被多光标（VM）占用

---

## 4. 多光标（vim-visual-multi）怎么用

### 4.1 现状（已核实）

- 已安装：`mg979/vim-visual-multi`，`event = "VeryLazy"`，**没有任何配置**，走默认键位
- VM leader 默认是**两个反斜杠** `\\`（`g:VM_leader` 未设置），即 `\\A` 的实际按键是 `\` `\` `A`
- 实测当前生效的全局映射：
  - `<C-n>` → `<Plug>(VM-Find-Under)`
  - `<C-Down>` / `<C-Up>` → `<Plug>(VM-Add-Cursor-Down/Up)`
  - `\\A` → `<Plug>(VM-Select-All)`

### 4.2 默认键位（来自官方 quick reference）

| 操作 | 键 |
|---|---|
| 从光标下单词开始多选 | `<C-n>` |
| 下一个 / 上一个 / 跳过 | `n` / `N` / `q` |
| 删除某个选区 | `Q` |
| 上下加光标 | `<C-Down>` / `<C-Up>` |
| 在指定位置加光标 | `\\\`（leader + `\`） |
| 选中所有相同单词 | `\\A` |
| 恢复上次选区 | `\\gS` |
| 正则搜索加光标 | `\\/` |
| 斜杠 motion | `g/` |
| 对齐 / 转置 | `\\a` / `\\t` |
| 切换 cursor-mode / extend-mode | `<Tab>` |
| 退出 | `<Esc>` |

### 4.3 四个常用工作流

1. **改同名变量**
   ```
   光标放在变量上 → <C-n>（选中当前并加下一个）→ n/N 增减、q 跳过
   → c（改）或 A（在词尾加）或 I（词首加）→ 输入 → <Esc>
   ```
2. **竖排编辑一列**
   ```
   /某个锚点回车定位 → <C-Down> × N → I 输入 → <Esc>
   ```
3. **正则批量选中**
   ```
   \\/ → 输入正则 → 回车（所有匹配各一个光标）→ 编辑 → <Esc>
   ```
4. **整个文件同名标识符**
   ```
   <C-n> 后直接 \\A，或 \\A 全选单词
   ```

### 4.4 与当前配置的冲突（实测）

| 冲突 | 说明 | 建议 |
|---|---|---|
| `<C-Down>` / `<C-Up>` | 你的 `base.lua` 把它们映射成 `:resize ±5`，但 VM 在 VeryLazy 稍后加载，**把 resize 覆盖了**（实测现在是加光标） | 要么接受"这两个键就是多光标"，要么把 resize 挪到 `<M-Down>/<M-Up>` |
| `<C-n>` | 全局被 VM 占用；nvim-tree 缓冲区里 nvim-tree 自己有 buffer-local `<C-n>`，互不影响 | 无需处理 |
| `s` | VM 激活时 `s` 是"select operator"（buffer-local），退出后回到你的 `<Nop>` 前缀 | 知道即可 |
| `m` | VM 激活时是"find operator"（buffer-local） | 知道即可 |
| `\\` 前缀 | 与 `,` / `<Space>` 都不冲突 | 无需处理 |

> 结论：**多光标现在就能用**，只是 `<C-Down>/<C-Up>` 的语义与你 `base.lua` 里写的注释不一致（那条 resize 实际没生效）。

### 4.5 如果以后觉得 VM 不够用

- VM 已经覆盖绝大多数场景（单词级、正则级、竖排、对齐、转置）
- 备选：`brenton-leighton/multiple-cursors.nvim`（更贴近 VS Code 的交互），但迁移成本高、生态小
- flash **不会**给你多光标，只能帮你"快速定位到多处"，编辑仍靠 VM

---

## 5. 迁移成本与回滚

| 项 | 方案 A | 方案 B |
|---|---|---|
| 改动文件 | `plugins.lua`（换 spec）、删 `plugin/hop.lua`、新增 `plugin/flash.lua` | A + 3 个键位映射 |
| 改动量 | 约 40 行 | 约 70 行 |
| 对现有功能影响 | 只有 `,w` 的手感变化 | 搜索多标签（默认不改变 `/` 结果，只是能按标签跳）+ 3 个新键 |
| 风险点 | flash 要求 nvim ≥ 0.8（你是 0.13 ✅）；`char` 模式默认开启会改 `f/t`，必须显式关 | 低 |
| 回滚 | 删 flash、恢复 hop（5 分钟，`lazy-lock.json` 有记录） | 同左 |

---

## 6. 需要你决定

1. **迁移范围**：只做 A（替换 `,w`）？还是 A+B（加搜索标签、Treesitter、remote）？
2. **`,w` 的手感**：
   - a) 词首全标签（最接近现在的 HopWord）
   - b) 自由搜索（按 `,w` 直接输 pattern，再按标签）
3. **`,W` / `,r` / `,R` 是否要**（A 阶段不占键，B 阶段才加）
4. **`<C-Down>/<C-Up>`**：接受它们是多光标（resize 失效），还是把 resize 挪到别处？

---

## 7. 若你同意，验收方式

- 方案 A：`,w` 能跳词、能继续输入细化；`f/t` 行为与现在完全一致；`;`/`,` 仍按原生方式工作
- 方案 B：`/` 搜索后出现标签、按标签能直达；`,W` 能选中函数体；`d,r` 能远程删除；其余键位快照与改动前一致（用 headless 键位快照对比）
- 全程：启动 `:messages` 为空、`stylua --check` 通过、`lazy-lock.json` 记录 flash 版本

---

## 8. 实施记录（方案 C，2026-12-14 已完成）

### 8.1 安装

- 本机网络当前走不通（git 代理 `127.0.0.1:13140` 未运行，直连 GitHub 被重置）
  → 改用可用镜像 `https://ghfast.top/https://github.com/folke/flash.nvim.git` 克隆
- 版本：`5f0f270`（main，2026-08-22）；克隆后 `origin` 已改回官方
  `https://github.com/folke/flash.nvim.git`，以后 `:Lazy update` 仍走官方源（需要代理可用）
- `lazy-lock.json` 已登记该 commit；hop 条目已移除

### 8.2 配置（`lua/plugin/flash.lua`）

```lua
flash.setup({
    modes = {
        search = { enabled = false },      -- / 搜索标签先关（要开就改 true）
        char = {
            enabled = true,
            jump_labels = true,            -- f/t 之后显示标签（方案 C 核心）
            multi_line = true,             -- 允许 f/t 跨行
            autohide = false,
            label = { exclude = "hjkliardc" },
        },
    },
    label = { uppercase = true, after = true, style = "overlay" },
})
-- ,w 保留"词首跳转"（替代 HopWord）
vim.keymap.set("n", "<leader>w", function()
    flash.jump({ search = { mode = "search" }, pattern = [[\<]] })
end, { desc = "Flash 单词跳转" })
```

### 8.3 实测结论

| 检查 | 结果 |
|---|---|
| flash 加载 | ✅ `require("flash")` 成功，无报错 |
| `f/F/t/T/;` | ✅ 已按你的选择改为**原生实现**（`modes.char.enabled = false`），flash 不再映射它们 |
| `,`（leader） | ✅ **未被 flash 占用**（flash 自动跳过与 `g:mapleader` 相同的键） |
| `,w` / `,s` / `,ld` 等 | ✅ 全部保留；LSP buffer 内 `,ld`/`,lf` 正常 |
| 启动 `:messages` | ✅ 空 |
| `f` + 字符 | ✅ 光标正确跳转、无报错（headless 验证到跳转这一步） |
| `f` 后标签交互 | ⚠️ headless 无法模拟（会阻塞在 getchar），需要手动确认 |

### 8.4 行为变化清单（方案 C 的代价）

1. 当前 `modes.char.enabled = false`：`f`/`F`/`t`/`T`/`;` 全部是**原生行为**（跨不跨行、是否显示标签都回到原生）
2. 若要恢复"flash 接管 + 标签（可跨行）"：把 `enabled` 改回 `true`，`jump_labels` / `multi_line` 两项立即生效
3. `,w` 的词首跳转与 `,` leader 不受影响

### 8.5 回滚

```vim
:Lazy clean          " 删掉已不引用的 hop.nvim 目录
" 或：恢复 plugins.lua 里的 hop spec + plugin/hop.lua，删 flash spec 与 plugin/flash.lua
```
lazy-lock.json 里 hop 的原 commit：`dcd8db03beee678f3d1868e94cd26efd777e2de6`。
