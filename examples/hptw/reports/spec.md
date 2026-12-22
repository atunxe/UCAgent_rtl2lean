
# HPTW 设计与功能检测点文档

> 模板结构版本：v6.0.0

## 文档摘要

**模块职责**

HPTW 是单事务硬件页表遍历器：接收一个客户机虚拟页号请求，按当前 `hgatp` 配置逐级读取页表项（PTE），对 PTE 读取地址执行 PMP 检查，按 MBMC 配置对叶子 PTE 执行位图检查，最后输出由 PTE 派生的翻译条目，并以 GPF/GAF 指示页错误或访问错误。HPTW 不负责 TLB 替换、不写回 Accessed/Dirty 位、不执行指令或数据访问本身。

**输入与生产者**

- `req`：由请求方（TLB/PTW 前端）提供，携带 `gvpn`、`ppn` 命中提示、L1/L2/L3 命中提示、旁路标志及位图检查快照；以 `req.valid/req.ready` 握手。
- `control.flush`：由 CSR/SFENCE 逻辑提供，任一 `sfence` 或地址空间/虚拟化状态变更使当前遍历取消。
- `config.hgatp`、`config.mbmc`、`config.pbmt`：由 CSR 提供，实时参与根表地址、位图使能和 PBMT 页错误判断。
- `mem`、`pmp`、`bitmap`、`l0.way_info`：分别由 PTE 存储、PMP 检查器、MBMC 位图单元和 L0 缓存提供；`mem` 与 `bitmap` 使用请求/响应握手，`pmp` 和 `l0.way_info` 为同周期采样输入。

**输出与消费者**

- `resp`：由请求方/上层 PTW 消费，返回翻译条目的 tag、vmid、n、pbmt、ppn、权限、层级以及 `gpf`、`gaf` 和 `id`；以 `resp.valid/resp.ready` 握手。
- `mem`：由 PTE 存储消费，发出 PTE 读地址与旁路标志。
- `bitmap`：由 MBMC 位图单元消费，发出位图检查请求并接收检查结果。
- `pmp`：由 PMP 检查器消费，发出待检查地址并接收同周期允许/拒绝结果。
- `refill`：由 TLB/填充路径作为响应侧带信息消费，给出 `vpn`、`source` 与当前层级，无独立 valid。

**关键概念**

- **客户机虚拟页号（GVPN）**：请求携带的 38 位页号；与 12 位页内偏移拼接为 50 位客户机物理地址视图，用作页表索引和响应 tag。
- **PTE 旁路（bitmapCheck）**：请求可携带已在缓存中的 PTE 或 8 项 PTE 数组，`jmp_bitmap_check` 时 HPTW 跳过 PTE 内存读取，直接使用该快照进入位图检查/响应路径。
- **GPF 与 GAF**：`gpf` 表示页表格式/权限导致的客户机页错误；`gaf` 表示 PMP 访问错误、PPN 高位非法或位图检查失败导致的访问错误。GAF 优先于 GPF。
- **层级**：页表层级取 0–3；非 9 的 `hgatp_mode` 使用 3 级路径，`hgatp_mode==9` 使用 4 级路径及更宽的根索引。

**关键延迟与容量**

- 典型时延：可变；每级 PTE 至少包含一次 PMP 呈现、一次内存请求握手和一次内存响应等待；叶子 PTE 在 MBMC 使能时还要增加一次位图请求/响应往返。内存或位图响应未返回时遍历不推进。
- 吞吐与容量：单个执行上下文，最多一个在途请求、一个在途内存请求、一个在途位图请求和一个待消费响应；没有请求队列或响应队列，不支持流水化多请求。

**验证范围**

本次覆盖：请求接受与字段快照、逐级地址生成与层级推进、命中提示旁路、PMP 访问错误、内存/位图握手与背压、位图检查结果、缓存 PTE 旁路、响应编码与消费、flush 取消、复位行为。未覆盖：仿真、综合、SVA 编译、形式化证明和覆盖率统计；这些项目保持 Unrun/Open。

**开放项**

`OPEN-VERIFY-01`（未执行动态/形式化验证）、`OPEN-RESET-01`（访问错误状态无复位值）、`OPEN-ASSUME-01`（内存响应载荷保持）、`OPEN-ASSUME-02`（响应未消费时的新请求覆盖风险）、`OPEN-ASSUME-03`（实时配置稳定性）、`OPEN-ASSUME-04`（PMP/位图/way_info 同周期时序假设）、`OPEN-TIMING-01`（PMP 地址与内存请求地址的跨拍对齐未仿真确认）、`OPEN-ISA-01`（`hgatp_mode` 仅按是否等于 9 解码）、`OPEN-JMP-01`（缓存 PTE 路径的位图请求与访问错误继承）。

## 设计概览

### 职责与边界

HPTW 负责把一个 GVPN 翻译条目所需的多级 PTE 读取、格式检查和错误分类串行完成，并把结果以单条 `resp` 事务返回。其职责边界是：

- 只发出 PTE 读请求，不发出数据页访问；PBMT 仅参与页错误判断和响应编码。
- 不更新 PTE 的 A/D 位；`a=0` 按页错误处理，`d` 仅随响应透传。
- 不维护 TLB 或页表缓存；`jmp_bitmap_check` 的 PTE 快照由请求方提供。
- 不处理 SFENCE 的广播语义；`control.flush` 只取消本模块当前事务。
- 不定义 `hgatp_mode` 的所有 ISA 编码；RTL 仅区分等于 9 与其他值。

以上边界对应 P-ACCEPT、P-WALK、P-MEMPATH、P-BITMAP、P-JMP、P-RESP、P-FLUSH、P-RESET 与 E-RTL-01 至 E-RTL-07。

### 事务模型

1. **产生**：请求方在 `req.valid=1` 时给出稳定的 `gvpn`、`ppn`、命中提示、`bypassed` 与位图快照字段；`req.ready=1` 表示 HPTW 当前没有执行中的遍历。
2. **接受**：`req.ready & req.valid` 同拍成立即接受；接受沿锁存请求字段并开始遍历。`req.ready` 不等于响应缓冲空：待消费响应可能与 `req.ready=1` 同时存在，因此请求方必须先消费旧响应再发起新请求（`OPEN-ASSUME-02`）。
3. **处理**：逐级生成 PTE 读地址，经 PMP 检查后发出 `mem` 读请求；收到响应后判定叶子/非叶子、页错误或继续下一级；在 MBMC 使能且遇到有效叶子时发出 `bitmap` 请求；缓存 PTE 路径则跳过 `mem`。
4. **完成**：结果以 `resp.valid=1` 呈现；消费者在 `resp.valid & resp.ready` 时消费。结果在消费前保持由当前执行上下文驱动（`OPEN-ASSUME-01`）。
5. **取消与恢复**：`control.flush` 任一输入有效时，下一拍回到可接受状态并丢弃在途遍历；同一拍已经成立的 `resp.valid` 不被组合屏蔽，若未消费则随取消丢失。复位为异步高有效，复位后 `req.ready=1`、`resp.valid=0`，但访问错误状态没有复位值（`OPEN-RESET-01`）。

### 数据与控制通路

| 逻辑接口 | 生产者 / 消费者 | 方向 | 事务阶段 | 有效与背压约束 |
| --- | --- | --- | --- | --- |
| `control.clock` | 测试/系统时钟 / DUT | 控制 | 全阶段 | 上升沿采样；无门控描述 |
| `control.reset` | 测试/系统复位 / DUT | 控制 | 复位 | 异步高有效；释放需满足恢复/去除时序 |
| `control.flush` | CSR/SFENCE / DUT | 控制 | 取消 | 五个输入按位或；有效后下一拍可重新接受 |
| `config.hgatp` | CSR / DUT | 控制 | 地址与响应 | 实时输入；`mode`、`ppn` 在遍历期间必须稳定，`vmid` 在响应消费前稳定 |
| `config.mbmc` | CSR / DUT | 控制 | 位图 | 实时输入；`BME & ~CMODE` 决定是否检查位图 |
| `config.pbmt` | CSR / DUT | 控制 | 页错误 | 实时输入；`mPBMTE=0` 时非零 PBMT 触发页错误 |
| `req` | 请求方 / DUT | 输入 | 产生、接受 | `valid/ready`；未接受时 payload 必须保持；接受后字段锁存 |
| `resp` | DUT / 请求方 | 输出 | 完成 | `valid/ready`；payload 在消费前保持，无独立响应队列 |
| `mem` | DUT / PTE 存储 | 输出/输入 | 处理 | 请求 `valid/ready`；响应仅 `valid`，HPTW 以等待标志采样一次 |
| `pmp` | DUT / PMP 检查器 | 输出/输入 | 处理 | 无 valid/ready；地址与结果在同一检查周期有效 |
| `bitmap` | DUT / MBMC | 输出/输入 | 处理 | 请求 `valid/ready`；响应 `valid`；payload 在检查期间保持 |
| `refill` | DUT / TLB 填充 | 输出 | 完成侧带 | 无握手；仅在对应响应有效期内可解释 |
| `l0.way_info` | L0 缓存 / DUT | 输入 | 位图 | 位图请求拍采样；最近内存响应后优先使用实时值 |

正常路径为 `req` → 地址生成 → `pmp`/`mem` → PTE 判定（按需 `bitmap`）→ `resp`。错误路径在 PMP 拒绝、PPN 高位非法、页表格式错误或位图失败时汇入 `resp.gaf`/`resp.gpf`。被 `control.flush` 取消的遍历不再产生后续 `mem`/`bitmap` 请求；同拍已成立的响应仍可能被外部采样。`refill` 与 `resp` 由同一执行上下文并行驱动，不构成独立事务。

### 关键资源与冲突

| 资源 | 类型 / 容量 | 写入 / 产生 | 读取 / 消费 | 冲突 / 优先级 | 观测点 |
| --- | --- | --- | --- | --- | --- |
| 执行上下文 | 寄存器组 / 1 个在途遍历 | 接受请求时写入客户机地址、请求提示与标识 | 每拍参与地址、判定与响应 | 新请求仅在 `req.ready=1` 时接受；旧响应未消费时接受新请求会覆盖上下文（`OPEN-ASSUME-02`） | `req.ready`、`resp.valid` |
| 响应保持 | 寄存器组合 / 1 条响应 | 遍历得到最终结果时置 `resp.valid` | `resp.valid & resp.ready` 消费 | 无独立队列；flush 取消，未消费响应丢失 | `resp` |
| 缓存 PTE 快照 | 请求携带 / 1 项 PTE 或 8 项数组之一 | 接受 `jmp_bitmap_check` 请求时锁存选择结果 | 缓存 PTE 路径的位图/响应 | `fromSP=1` 选择单项 `pte`，否则按 `gvpn[2:0]` 选择 `ptes_0..7` | `req` 快照字段、`resp` |
| way 信息 | 4 位捕获 / 1 项 | 每次内存响应有效时捕获 `l0.way_info` | 位图请求的 `way_info` | 最近一次内存响应后实时输入优先于捕获值；缓存 PTE 路径使用 `hitway` | `bitmap.way_info` |
| 请求/响应队列 | 无 | 不适用：没有队列存储 | 不适用：没有队列出队 | 无空/满旁路；所有握手由单上下文状态直接驱动 | `req.ready`、`resp.valid` |

### 时序与状态

HPTW 使用异步高有效 `reset`，所有时序更新在 `clock` 上升沿发生。`req.ready` 与 `resp.valid` 均为寄存器/组合派生输出：接受请求后 `req.ready` 在下一拍拉低；得到最终结果后 `resp.valid` 可先于 `resp.ready` 成立并保持，直到消费或 flush。`mem` 请求在 `mem.valid & mem.ready` 时接受，`mem.addr` 在等待期间由上下文保持稳定；内存响应没有独立 ready，HPTW 仅在等待响应的窗口内采样一次 `mem.valid` 与 `mem.bits`。`bitmap` 请求同理，`bitmap.req.valid` 保持到 `ready`，响应由 `bitmap.resp.valid` 单次采样。

配置不是内部影子寄存器：`hgatp_mode`、`hgatp_ppn`、`mPBMTE`、`BME`、`CMODE` 在地址生成和页错误判定的当拍被直接使用，`hgatp_vmid` 在响应形成时直接使用。因此遍历期间必须保持这些输入稳定；只有 `hgatp_changed`、`satp_changed`、`vsatp_changed`、`priv_virt_changed`、`sfence_valid` 会通过 `control.flush` 取消遍历。若配置在遍历中变化而未 flush，后续 PTE 地址或错误分类可能与本事务开始时的配置不一致（`OPEN-ASSUME-03`）。

没有对外公开的内部状态编码；对外的可观察编码仅为 `resp` 的 `gpf`、`gaf`、`level`、`n` 与 `pbmt`。`gpf` 与 `gaf` 由同一拍的结果条件组合生成，GAF 优先。

```mermaid
flowchart LR
    REQ[请求方]
    CSR[CSR/SFENCE]
    MEM[PTE 存储]
    PMP[PMP]
    BM[MBMC]
    CONS[响应消费者]
    subgraph DUT[HPTW]
        ACC[请求接受与快照]
        ADDR[PTE 地址与层级]
        CHK[PTE 判定]
        OUT[响应形成]
        ACC --> ADDR --> CHK --> OUT
    end
    REQ -->|req| ACC
    CSR -.->|flush| ACC
    ADDR -->|pmp| PMP
    PMP -->|accessFault| CHK
    ADDR -->|mem| MEM
    MEM -->|mem.resp| CHK
    CHK -->|bitmap| BM
    BM -->|bitmap.resp| OUT
    OUT -->|resp| CONS
```

```mermaid
sequenceDiagram
    participant R as 请求方
    participant H as HPTW
    participant M as PTE 存储
    participant B as MBMC
    R->>H: req.valid + GVPN/提示
    H-->>R: req.ready（同拍接受）
    H->>M: mem.req 读 PTE
    M-->>H: mem.resp PTE
    opt 叶子且 MBMC 使能
        H->>B: bitmap.req
        B-->>H: bitmap.resp.cf
    end
    H-->>R: resp.valid（保持至 resp.ready）
```

## 功能行为

### P-ACCEPT：请求接受与字段快照

请求方在 HPTW 可接受时提交一个新的遍历请求；该行为建立本次事务的地址、提示、标识和缓存 PTE 快照，不产生翻译结果。

**激励条件**：`req.ready=1` 且 `req.valid=1`；`gvpn`、`ppn`、`l1Hit/l2Hit/l3Hit`、`bypassed`、`bitmapCheck_jmp_bitmap_check`、`bitmapCheck_pte`、`bitmapCheck_ptes_0..7`、`bitmapCheck_hitway`、`bitmapCheck_fromSP`、`bitmapCheck_SPlevel`、`source`、`id` 稳定。若 `req.ready=0`，请求方必须保持这些字段不变直到接受。

**处理过程**：接受沿把 `gvpn` 左移 12 位形成 50 位客户机地址视图，并锁存 `ppn` 与命中提示；初始层级由 `l1Hit`、`l2Hit`、`l3Hit` 和 `hgatp_mode` 决定。普通请求在 `l1Hit=1` 时从层级 0 开始，`l2Hit=1` 时从层级 1 开始，否则非 9 模式从层级 2 开始，9 模式在 `l3Hit=1` 时从层级 2 开始、否则从层级 3 开始。`jmp_bitmap_check=1` 时同时锁存缓存 PTE：`fromSP=1` 选择单项 `bitmapCheck_pte`，否则按 `gvpn[2:0]` 从 `bitmapCheck_ptes_0..7` 选择一项；并锁存 `source`、`hitway` 与 `SPlevel`。接受后 `req.ready` 在下一拍为低，直到本次遍历结束或 flush。

**输出与状态结果**：`req.ready` 拉低；`refill.vpn` 反映新 `gvpn`，`refill.source` 反映锁存的 `source`；不会在同拍产生 `resp.valid`。若为缓存 PTE 请求，后续位图请求使用锁存的 PTE 字段；普通请求的 PTE 字段仍来自 `mem.resp.bits`。

**时延与顺序**：接受为一个时钟沿的握手事件；字段锁存与 `req.ready` 拉低在同一沿生效。被拒绝的请求不改变任何事务字段；请求方在 `req.ready=0` 期间保持 payload 是环境义务。

**边界与恢复**：`req.ready=1` 只表示遍历上下文可接受，不表示旧响应已被消费；若 `resp.valid=1` 且未 `resp.ready`，接受新请求会覆盖客户机地址、id、source、提示等上下文并可能改变未消费响应（`OPEN-ASSUME-02`）。`control.flush` 有效时仍可能同拍接受请求；下一拍 flush 优先使遍历回到可接受并丢弃新上下文，实际优先级需按同拍事件复核。

**配置裁剪**：`hgatp_mode==9` 才让 `l3Hit` 参与初始层级并允许层级 3；其他模式忽略 `l3Hit` 并从层级 2 或更低开始。`jmp_bitmap_check` 的缓存 PTE 选择只由 `fromSP` 和 `gvpn[2:0]` 决定，与其他配置无关。

**证据**：E-RTL-02、E-RTL-03、E-RTL-04、E-RTL-05、E-RTL-07。完整位置见附录 C。

### P-WALK：多级页表遍历与 PTE 判定

本行为完成从初始层级到叶子 PTE 或错误的逐级地址生成、PTE 读取和格式判定；它决定何时继续下一级、何时形成最终响应。

**激励条件**：普通请求已被接受，`control.flush=0`，没有未解决的访问错误；每级需要 `mem` 返回一个 64 位 PTE。命中提示在请求接受时已锁存；`hgatp_mode` 与 `hgatp_ppn` 在遍历期间保持稳定。

**处理过程**：顶层地址使用 `hgatp_ppn` 作为根表基址：9 模式用 `gpaddr[49:39]` 作为 11 位根索引并与 `hgatp_ppn[1:0]` 的 16 KiB 对齐位拼接；非 9 模式用 `gpaddr[40:30]` 作为 11 位根索引并同样拼接对齐位。非顶层地址以命中提示提供的 `req.ppn` 或上一级 PTE 的 `ppn` 为基址，拼接 `gpaddr` 中当前层级的 9 位索引（层级 0 用 `[20:12]`，1 用 `[29:21]`，2 用 `[38:30]`，3 用 `[47:39]`），低 3 位补零形成 48 位 PTE 地址。命中提示的含义是：`l1Hit` 直接把请求 `ppn` 作为层级 0 的基址，`l2Hit` 作为层级 1 的基址，9 模式的 `l3Hit` 作为层级 2 的基址，从而跳过更高层读取。

PTE 解码使用 bit 63 为 `n`，`[62:61]` 为 `pbmt`，`[60:54]` 为保留位，`[53:46]` 为 PPN 高位，`[45:10]` 为 PPN，bit 7/6/4/3/2/1/0 分别为 `d/a/u/x/w/r/v`；bit 9、8、5 不参与判定。页错误条件包括：保留位非零、`pbmt==3`、`mPBMTE=0` 时 `pbmt!=0`、有效但无 R/W/X 时任一 `u/a/d/n/pbmt` 非零、无效、W 而无 R、`u=0`、`n=1` 但 `ppn[3:0]!=8`、`a=0`，以及叶子权限下的超级页对齐违例：层级 1 要求 `ppn[8:0]=0`，层级 2 要求 `ppn[17:0]=0`，层级 3 要求 `ppn[26:0]=0`；层级 0 不要求对齐。有效 PTE 且具有任一 R/W/X 时进入叶子判定；叶子且无页错误时停止遍历并形成正常响应；非叶子（无 R/W/X 且格式合法）继续下一级。

**输出与状态结果**：每级产生一次 `mem.req` 的 PTE 地址；收到 PTE 后更新当前层级输出与 `refill.level`。最终 `find_pte` 或 `pageFault` 使遍历停止并进入响应形成；`resp.gpf` 由页错误且无访问错误产生。命中提示只影响起始层级与基址，不改变 PTE 格式和权限检查。

**时延与顺序**：地址生成是组合的；每级 PTE 需要一次 `pmp` 检查、一次 `mem.req` 握手和一次 `mem.resp` 等待，因此层级间严格串行，不能重叠读取下一级。层级按 3→2→1→0（9 模式且无 `l3Hit`）或 2→1→0（其他情况）递减；`l3Hit` 有效时从 2 开始，`l2Hit` 从 1 开始，`l1Hit` 从 0 开始。超级页在较高层级直接结束，不再读取低层级。

**边界与恢复**：无效 PTE、保留位、非法 PBMT、U/A/D/N 编码和超级页对齐错误都形成页错误而不是继续遍历；`a=0` 也形成页错误，HPTW 不会写回 A 位。`mem.mask=1` 会抑制 PTE 读请求并使遍历等待，直到 mask 撤销；`mem` 背压期间地址保持不变。遍历期间收到 `control.flush` 则丢弃当前层级推进。

**配置裁剪**：`hgatp_mode==9` 使用 4 级路径和 `gpaddr[49:39]` 根索引；其他值使用 3 级路径和 `gpaddr[40:30]` 根索引，且 `l3Hit` 被忽略。`mPBMTE` 控制非零 PBMT 是否页错误；MBMC 配置不改变地址生成，只决定叶子 PTE 是否进入 P-BITMAP。

**证据**：E-RTL-02、E-RTL-03、E-RTL-04、E-RTL-05。完整位置见附录 C。

### P-MEMPATH：PMP 检查与 PTE 内存请求

本行为把当前 PTE 地址先呈现给 PMP，再按允许结果发起 PTE 读请求，并在背压、屏蔽和响应窗口内维持请求语义。

**激励条件**：遍历上下文需要一个新 PTE 地址；`control.flush=0`；当前没有未解决的访问错误；`mem.mask` 允许读请求。`pmp.resp_ld` 与 `pmp.resp_mmio` 在 PMP 检查拍有效。

**处理过程**：HPTW 在地址更新阶段把当前 PTE 地址驱动到 `pmp.req.addr`，并在同一拍采样 `pmp.resp_ld` 与 `pmp.resp_mmio`；任一为 1 时把访问错误锁存，阻止后续 `mem.req.valid`。PMP 允许后，`mem.req.valid` 与 `mem.req.addr` 有效；`mem.req.valid & mem.req.ready` 完成一次请求接受，随后 HPTW 进入等待响应窗口。等待窗口内只采样一次 `mem.resp.valid` 与 `mem.resp.bits`；收到后关闭等待窗口。`mem.req.bits.hptw_bypassed` 直接转发请求接受时锁存的 `bypassed`，不参与本模块判定。

**输出与状态结果**：`pmp.req.addr` 与 `mem.req.addr` 均来自当前 PTE 地址；`mem.req.valid` 在 PMP 拒绝、`mem.mask=1` 或已有在途请求时为 0。PMP 拒绝后最终响应为 `gaf=1`，不产生该 PTE 的内存读请求。内存响应不产生独立 ready，HPTW 只在其等待窗口内消费。

**时延与顺序**：PMP 没有 ready/valid，结果必须在地址呈现的同一拍有效；内存请求在 PMP 允许后发出，`mem.req.valid` 在 `ready=0` 时保持，地址由上下文保持稳定。一个 PTE 只对应一次内存请求；在响应窗口结束后到达的额外 `mem.resp.valid` 被忽略。PMP 地址呈现与随后内存请求之间存在流水化时序，二者是否在同一拍完全对齐未通过仿真确认（`OPEN-TIMING-01`）。

**边界与恢复**：`mem.mask=1` 时请求被抑制，遍历停留等待，没有超时；mask 撤销后才可能握手。PMP 拒绝立即终止本 PTE 路径并形成 GAF；不会重试或回退。`control.flush` 会取消等待并清掉访问错误；同一拍的 `mem` 输出可能仍呈现旧地址，消费者应以 flush 后的协议状态解释。

**配置裁剪**：`bypassed` 只透传到 `mem.req.bits.hptw_bypassed`，不改变 PMP 检查或地址生成；`hgatp`/MBMC 配置通过地址和位图路径间接影响本行为，不改变 PMP 的同拍采样方式。

**证据**：E-RTL-02、E-RTL-03、E-RTL-04、E-RTL-07。完整位置见附录 C。

### P-BITMAP：MBMC 位图检查

本行为在 MBMC 使能且普通路径得到有效、无页错误的叶子 PTE 时，向位图单元发出检查请求，并用检查结果决定是否把响应升级为 GAF。

**激励条件**：`BME=1` 且 `CMODE=0`（位图使能）；普通路径的当前 PTE 是有效叶子、具有 R/W/X 之一且 `pageFault=0`；`bitmap.req.ready` 可用于请求握手。缓存 PTE 路径的位图行为见 P-JMP。

**处理过程**：HPTW 在叶子 PTE 被确认且位图使能时发出 `bitmap.req`：`bmppn` 为当前 PTE 的 `ppn`，`vpn` 为 `gpaddr[49:12]`，`level` 为当前层级，`way_info` 按 `l0.way_info` 的最近响应/捕获规则选择，`hptw_bypassed` 为锁存的 `bypassed`，`n` 为 PTE 的 `n`。`bitmap.req.valid` 保持到 `bitmap.req.ready`，随后等待 `bitmap.resp.valid` 并锁存 `bitmap.resp.cf`。当位图使能时，`cf=1` 使 `ppn_af` 成立；若没有同时成立 `pageFault`，最终响应为 `gaf=1`。位图检查不改变 PTE 的权限、层级或 PPN 字段。

**输出与状态结果**：`bitmap.req.valid`、`bmppn`、`vpn`、`level`、`way_info`、`hptw_bypassed`、`n` 在请求期间有效；`bitmap.resp.ready` 在等待响应窗口内为 1。检查失败最终体现为 `resp.gaf=1`，此时 PPN、PBMT 和权限在响应中被清零或屏蔽。检查通过则不改变正常响应。

**时延与顺序**：位图检查位于叶子确认之后、响应形成之前；每级遍历最多触发一次，因为叶子一旦确认即结束遍历。请求握手和响应等待均可能无限期阻塞，环境必须最终返回响应。`bitmap.req.valid` 在 ready 前保持，payload 由当前 PTE/上下文保持；`bitmap.resp.valid` 只在等待窗口采样一次。

**边界与恢复**：位图使能关闭时，普通路径不发出位图请求，`cf` 不参与 `ppn_af`；`CMODE=1` 或 `BME=0` 都属于关闭。位图检查只在有效叶子且无页错误时触发，页错误路径不请求位图。`control.flush` 取消等待并清除位图失败记录；`bitmap.resp.valid` 与 flush 同拍时该响应不被锁存。

**配置裁剪**：位图使能由运行时的 `BME & ~CMODE` 实时决定，不锁存；`mPBMTE` 只影响 PTE 页错误，不影响位图请求。`l0.way_info` 的选择规则为：最近一次 `mem.resp.valid` 后优先使用实时 `l0.way_info`，否则使用最近捕获值；该输入必须在位图请求拍有效（`OPEN-ASSUME-04`）。

**证据**：E-RTL-02、E-RTL-03、E-RTL-04、E-RTL-05、E-RTL-07。完整位置见附录 C。

### P-JMP：缓存 PTE 旁路路径

本行为处理 `jmp_bitmap_check=1` 的请求：不读取 PTE 内存，直接使用请求携带的 PTE 快照进行位图检查并形成响应。

**激励条件**：请求在接受时 `bitmapCheck_jmp_bitmap_check=1`；`fromSP` 选择单项 `bitmapCheck_pte` 或按 `gvpn[2:0]` 选择 `bitmapCheck_ptes_0..7`；`bitmapCheck_SPlevel` 在 `fromSP=1` 时提供起始层级，`bitmapCheck_hitway` 提供位图 `way_info`。

**处理过程**：接受沿锁存 `jmp_bitmap_check`、`fromSP`、选中 PTE 的 `n/pbmt/保留/ppn_high/ppn/d/a/u/x/w/r/v`、`source`、`hitway` 与 `SPlevel`。该路径不产生 `mem.req` 和 PMP 检查；起始层级在 `fromSP=1` 时取 `SPlevel`，否则固定为 0。HPTW 随即进入位图请求路径（即使 `BME & ~CMODE` 为 0，缓存 PTE 路径仍会发起一次位图请求），等待位图响应后按缓存 PTE 形成 `resp`。`bitmap.req.level` 在 `fromSP=1` 时取缓存 `SPlevel`，否则为 0；`way_info` 取 `hitway`。

**输出与状态结果**：不产生 PTE 内存请求；`refill.vpn/source/level` 反映请求锁存值与缓存层级。最终响应使用缓存 PTE 的字段；位图 `cf` 只在位图使能时参与 `ppn_af`。缓存 PTE 的页错误判定与普通路径使用同一套保留位、PBMT、U/A/D/N 和超级页对齐规则。

**时延与顺序**：没有 PMP 和内存往返，延迟由位图请求/响应决定；若位图单元不响应则一直等待。位图请求 `valid` 在 ready 前保持，响应只在等待窗口采样。该路径与普通 PTE 路径互斥，`jmp_bitmap_check=0` 时不使用缓存 PTE。

**边界与恢复**：`fromSP=0` 时层级固定为 0，且 PTE 选择由 `gvpn[2:0]` 决定；`fromSP=1` 时使用单项 PTE 与 `SPlevel`。该路径接受时不会清除此前的访问错误状态，后续响应可能继承旧的 `gaf`；同时只有在位图使能时 `cf` 才影响结果，但位图请求本身无条件发起（`OPEN-JMP-01`）。`control.flush` 与复位行为与普通路径相同。

**配置裁剪**：`fromSP` 决定 PTE 源与层级；`hitway` 只影响位图 `way_info`；`BME/CMODE` 决定 `cf` 是否升级为 GAF；`mPBMTE` 仍参与缓存 PTE 的页错误判定。

**证据**：E-RTL-02、E-RTL-03、E-RTL-04、E-RTL-05、E-RTL-07。完整位置见附录 C。

### P-RESP：响应形成与消费

本行为把遍历结果编码为翻译条目，并在 `resp.valid/resp.ready` 握手时完成消费。

**激励条件**：当前 PTE 已得到最终结果（正常叶子或页错误），或 PMP 访问错误已锁存；`resp.valid=1` 后请求方可在任意周期给出 `resp.ready=1`。

**处理过程**：`resp.valid` 在遍历得到最终结果且不在接受/取消拍时成立；`resp.bits.entry.tag` 取 `gpaddr[49:12]`，`vmid` 直接取实时 `hgatp_vmid[13:0]`，`ppn` 为 36 位 PTE PPN 零扩展，`level` 在访问错误时取失败层级、否则取当前层级，`gpf=pageFault & ~accessFault`，`gaf=accessFault | ppn_af & ~pageFault`，`id` 为 3 位请求 `id` 零扩展。GAF 成立时 `ppn`、`pbmt` 置零，`n` 和全部权限位被屏蔽；否则 `n=1` 仅在层级 0、`ppn[3:0]==8` 且 `n` 位为 1 时成立。`resp.valid` 保持到 `resp.valid & resp.ready` 被消费。

**输出与状态结果**：`resp.valid` 与编码后的条目；`refill.vpn/source/level` 并行给出侧带信息。正常结果为 `gpf=0,gaf=0`；页错误为 `gpf=1,gaf=0`；访问错误为 `gaf=1,gpf=0`。消费后遍历上下文回到可接受状态；若未消费，`resp.valid` 继续成立且 payload 由当前上下文保持。

**时延与顺序**：响应形成是组合的，`resp.valid` 可在遍历完成的同一拍成立；消费者可在同一拍以 `resp.ready=1` 完成消费。没有响应队列，因此同一时刻最多一条响应；`resp.valid` 不因 `resp.ready=0` 撤销。响应消费与新请求接受互不握手，二者的先后由请求方控制（`OPEN-ASSUME-02`）。

**边界与恢复**：`accessFault` 存在时 GPF 被屏蔽；`ppn_af` 在无页错误时形成 GAF，位图失败通过 `ppn_af` 汇入。`hgatp_vmid` 在响应形成时实时采样，若在有效期内变化，未消费响应的 `vmid` 会变化（`OPEN-ASSUME-03`）。`control.flush` 下一拍撤销响应；同拍已成立的 `resp.valid` 不被组合屏蔽。

**配置裁剪**：`hgatp_vmid` 只影响 `entry.vmid`；`mPBMTE` 通过页错误影响 `gpf`；`BME/CMODE` 通过位图失败影响 `gaf`；`hgatp_mode` 通过遍历层级影响 `level` 和 PTE 来源。

**证据**：E-RTL-02、E-RTL-03、E-RTL-04、E-RTL-07。完整位置见附录 C。

### P-FLUSH：取消与恢复

本行为定义 `control.flush` 对在途遍历、待消费响应和后续请求接受的影响。

**激励条件**：`sfence_valid`、`hgatp_changed`、`satp_changed`、`vsatp_changed`、`priv_virt_changed` 任一为 1；可发生在请求等待、PMP/内存/位图等待或响应保持期间。

**处理过程**：flush 是组合输入，在时钟沿被用于下一状态选择。下一拍 HPTW 回到可接受状态：`req.ready=1`，`mem.req.valid=0`，`bitmap.req.valid=0`，`resp.valid=0`；内部请求/响应等待与位图失败记录被清除，访问错误被清除。当前客户机地址、层级、请求标识和缓存 PTE 快照不被清除，但不再属于有效事务。flush 与某个握手同拍时，flush 在下一状态中优先；同一拍已经由组合逻辑成立的 `resp.valid` 不会被 flush 组合屏蔽。

**输出与状态结果**：flush 后的下一拍 `req.ready=1`，可接受新请求；`resp.valid` 为 0（除 flush 同拍已成立且未被消费的响应）。未消费的响应在 flush 后丢失，不会排队保留。`refill` 侧带随上下文保留，直到下一次接受覆盖。

**时延与顺序**：flush 到可接受状态为一个时钟沿；不等待未完成的内存或位图响应。若内存/位图响应与 flush 同拍，该响应不被当前事务采用。flush 取消与响应消费同拍时，外部可能同时看到 `resp.valid=1` 与 flush；请求方应按取消语义丢弃该响应。

**边界与恢复**：flush 不重置层级、客户机地址或缓存 PTE；下一次普通请求会重新建立这些字段并清除访问错误，缓存 PTE 请求不会清除旧的访问错误（`OPEN-JMP-01`）。flush 期间 `req.valid` 仍可有效，但同拍接受与 flush 的优先级未由单独输出区分，需在验证中固定采样顺序。

**配置裁剪**：flush 的五个来源完全等价，均按位或进入取消；没有按配置屏蔽的 flush 源。`hgatp_changed` 本身也是 `config.hgatp` 的变更通知，但不区分 mode/ppn/vmid 的哪一部分变化。

**证据**：E-RTL-02、E-RTL-04、E-RTL-05、E-RTL-07。完整位置见附录 C。

### P-RESET：复位与初始可用性

本行为定义异步复位后的外部可见状态、首次请求前提和已知复位缺口。

**激励条件**：`reset=1` 异步有效；释放后 `clock` 继续运行。复位期间请求方不应依赖任何事务结果。

**处理过程**：复位分支把可接受状态、请求/响应等待标志、位图等待和失败记录置为初始值，使 `req.ready=1`、`mem.req.valid=0`、`bitmap.req.valid=0`、`resp.valid=0`。层级与客户机地址等上下文寄存器不在复位列表中；`accessFault` 也不在复位列表中，因此复位后该状态没有确定的硬件复位值，只有接受一个普通请求时才会被清除。缓存 PTE 请求不清除它。

**输出与状态结果**：复位有效及释放后，`req.ready=1`；`resp.valid=0`；`mem.req.valid` 与 `bitmap.req.valid` 为 0。`refill.vpn/source/level` 和响应 payload 在首次请求前没有有效含义，消费者只能在 `resp.valid=1` 时解释。`accessFault` 的未知值不会在复位后立即产生有效响应，但可能影响首个缓存 PTE 请求（`OPEN-RESET-01`）。

**时延与顺序**：复位为异步高有效；释放后的第一个上升沿即可接受请求。复位不与 flush 同时定义优先级，二者都作用于下一状态；验证需避免同拍断言。

**边界与恢复**：建议在复位释放后先执行一次普通请求以建立确定的访问错误清除，再使用缓存 PTE 路径；这不是 RTL 强制，而是对复位缺口的保守环境约束（`OPEN-RESET-01`）。复位不会清空外部存储或 MBMC 状态。

**配置裁剪**：复位行为与 `hgatp_mode`、MBMC、PBMTE 配置无关；配置输入在复位期间不被采样为事务字段。

**证据**：E-RTL-04、E-RTL-05、E-RTL-06、E-RTL-07。完整位置见附录 C。

## 验证策略与 Testplan

### 验证策略

以参考模型/scoreboard 为主检查地址生成、层级推进、PTE 判定和响应编码；以 assertion 检查握手、背压、payload 保持、flush/复位和 GAF/GPF 互斥；以 coverage 覆盖层级、超级页、命中提示、位图配置、缓存 PTE 和等待边界。P0 聚焦接受、地址、内存/PMP、位图、响应和取消；P1 聚焦边界、配置交叉和恢复覆盖；P2 用于补充随机 PTE 取值和长等待观测。

**优先级原则**

- `P0`：请求接受/字段锁定、PTE 地址与层级、内存/PMP 协议、位图结果、响应编码、flush 与复位；这些错误会导致翻译错误、死锁或错误页错误分类。
- `P1`：背压、mask、超级页对齐、层级 3/0、配置交叉、缓存 PTE 与等待边界；影响可达性和分类完整性。
- `P2`：随机 PTE 字段组合、长等待和观测性补充；不改变核心协议判定。

### 验证架构与采样点

| 组件 | 责任 | 输入 / 输出 | 采样点或工件 |
| --- | --- | --- | --- |
| `stimulus` | 产生合法请求、PTE 序列、PMP/位图响应和 flush | `req`、`mem`、`pmp`、`bitmap`、`control` | 在 `clock` 上升沿驱动；`req.ready=0` 时保持 payload |
| `monitor` | 采集接受、请求握手、响应消费、取消和复位事件 | 逻辑接口 | `req.ready&req.valid`、`mem.valid&mem.ready`、`bitmap.req.valid&ready`、`resp.valid&ready`、flush/reset |
| `checker` | 比较地址、层级、PTE 判定、响应编码和顺序 | monitor / reference | 参考模型事务记录、断言日志 |
| `formal harness` | 定义时钟、复位、输入约束和观察范围 | DUT / assumptions | 属性编译与证明工件（本次未生成） |

### 功能分组

`<FG-API>`

- FC-INPUT-CONTRACT：请求、内存、PMP、位图和配置输入在握手/采样窗口内稳定，响应最终返回。
- FC-REQUEST：请求接受、字段锁存、ready 释放和未接受保持。

`<FG-WALK>`

- FC-WALK：根表选择、层级推进、命中提示、PTE 解码、页错误和超级页对齐。

`<FG-MEM>`

- FC-MEM：PMP 同拍检查、PTE 内存请求/响应、mask、背压和 GAF 生成。

`<FG-BITMAP>`

- FC-BITMAP：MBMC 位图请求、响应、cf 与 GAF 关系。
- FC-JMP：缓存 PTE 旁路、fromSP/PTE 选择、位图无条件请求和层级。

`<FG-RESP>`

- FC-RESPONSE：响应有效保持、字段编码、GPF/GAF 优先级和消费握手。

`<FG-RECOVERY>`

- FC-RECOVERY：flush 取消、复位初值、访问错误恢复和未消费响应处理。

`<FG-CONFIG>`

- FC-CONFIG：mode9/非 9、l3Hit、BME/CMODE、mPBMTE、fromSP 的配置分箱。

### Testplan

| 优先级 | FC | CK | Style | 关联行为 | 检查机制 | 激励 / 前置条件 | 可观察结果 | Coverage / 场景 | 关闭标准 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| P0 | `FC-INPUT-CONTRACT` | `CK-API-INPUT` | Assume | `P-ACCEPT` | Assertion | `req.valid` 前 payload 稳定；`mem`/`bitmap` 响应最终返回；`pmp`/`l0.way_info` 在采样拍有效 | `req`、`mem`、`bitmap`、`pmp` 握手与采样点 | `COV-NORMAL` / `CASE-NORMAL` | 所有采样拍满足输入假设；未运行仿真时保持 OPEN-VERIFY-01 |
| P0 | `FC-REQUEST` | `CK-ACCEPT` | Seq | `P-ACCEPT` | Scoreboard | `req.ready&req.valid` 同拍，携带不同 GVPN、提示、id、source | 下一拍 `req.ready=0`；后续 `resp` 的 tag/id/level 对应本请求 | `COV-NORMAL` / `CASE-NORMAL` | 接受字段与参考模型一致且无错位响应 |
| P0 | `FC-WALK` | `CK-WALK-ADDR` | Seq | `P-WALK` | Scoreboard + reference model | 多级 PTE 链、命中提示、mode9/非 9、超级页和对齐违例 | `mem.req.addr`、`resp.level`、`gpf`、`refill.level` | `COV-NORMAL` / `CASE-NORMAL` | 每级地址、层级和页错误与模型一致 |
| P0 | `FC-MEM` | `CK-MEM-HS` | Assert | `P-MEMPATH` | Assertion | `mem.req.valid/ready`、`mem.mask`、`mem.resp.valid` | `valid` 保持、地址稳定、mask 抑制、单次响应消费 | `COV-BOUNDARY` / `CASE-BOUNDARY` | 握手和背压断言无违例 |
| P0 | `FC-MEM` | `CK-PMP-FAULT` | Assert | `P-MEMPATH` | Assertion | `pmp.resp_ld=1` 或 `pmp.resp_mmio=1`；`pmp` 拒绝拍 | 无 PTE `mem.req`；`resp.gaf=1`、`gpf=0`、PPN/PBMT/权限清零 | `COV-RECOVERY` / `CASE-RECOVERY` | PMP 拒绝路径稳定产生 GAF 且不发出内存请求 |
| P0 | `FC-BITMAP` | `CK-BITMAP` | Seq | `P-BITMAP` | Scoreboard | `BME=1,CMODE=0`，有效叶子 PTE；`cf=0/1` | `bitmap.req` 字段、`resp.gaf`、PPN/权限清理 | `COV-NORMAL` / `CASE-NORMAL` | 位图请求字段和 cf 到 GAF 的关系与模型一致 |
| P0 | `FC-JMP` | `CK-JMP` | Seq | `P-JMP` | Scoreboard | `jmp_bitmap_check=1`，`fromSP=0/1`，不同 `gvpn[2:0]` 和 `hitway` | 无 `mem.req`；响应来自选中缓存 PTE；位图字段正确 | `COV-CONFIG` / `CASE-CONFIG` | 缓存 PTE 选择、层级和响应编码一致 |
| P0 | `FC-RESPONSE` | `CK-RESP` | Seq | `P-RESP` | Scoreboard | 正常叶子、GPF、GAF、NAPOT、不同层级与 `resp.ready` 延迟 | `resp.valid` 保持、字段编码、GPF/GAF 互斥、消费一次 | `COV-NORMAL` / `CASE-NORMAL` | 响应与模型一致且在消费前保持 |
| P0 | `FC-RECOVERY` | `CK-FLUSH` | Seq | `P-FLUSH` | Assertion + scoreboard | 在 PMP/内存/位图等待和响应保持期间施加 flush | 下一拍 `req.ready=1`；无后续请求；同拍响应按取消处理 | `COV-RECOVERY` / `CASE-RECOVERY` | flush 后无残留响应或请求，重新请求正确 |
| P0 | `FC-RECOVERY` | `CK-RESET` | Assert | `P-RESET` | Assertion | 异步 reset 断言/释放；首次普通请求；首次缓存 PTE 请求 | `req.ready=1`、`resp.valid=0`；普通请求清除访问错误 | `COV-RECOVERY` / `CASE-RECOVERY` | 复位输出和首次事务符合约定；复位缺口被记录 |
| P1 | `FC-WALK` | `CK-COVER-BOUNDARY` | Cover | `P-WALK` | Coverage | 层级 3/0、超级页对齐、`mem.mask` 等待、`req.ready=0` 等待、`resp.ready=0` 等待 | 等待条件本身被采样；边界结果在检查通过时计数 | `COV-BOUNDARY` / `CASE-BOUNDARY` | 边界与等待分箱全部命中 |
| P1 | `FC-CONFIG` | `CK-COVER-CONFIG` | Cover | `P-WALK` | Coverage | mode9/非 9、`l3Hit=0/1`、`BME/CMODE` 组合、`mPBMTE=0/1`、`fromSP=0/1` | 接受拍配置值与响应结果交叉 | `COV-CONFIG` / `CASE-CONFIG` | 配置分箱全部命中 |
| P1 | `FC-RECOVERY` | `CK-COVER-RECOVERY` | Cover | `P-FLUSH` | Coverage | flush 发生在不同等待阶段；reset；PMP/位图失败 | 恢复事件与在途历史交叉 | `COV-RECOVERY` / `CASE-RECOVERY` | 恢复分箱全部命中且检查通过 |

### Coverage Summary

| Coverage ID | 目标行为 | 观察事件 | 重要取值 / 分箱 | 依赖 / 交叉 | 非法 / 忽略条件 | 有效性保护 | 关闭标准 | 状态 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `COV-NORMAL` | 正常遍历与响应 | `resp.valid&resp.ready` 且 checker 通过 | 层级 0/1/2/3、l1/l2/l3 命中、正常叶子、NAPOT、不同 GVPN | 层级 × 命中提示 × 响应类型 | 未消费响应、flush 拍、X 输入不计数 | 地址/PTE/响应 scoreboard 通过 | 各代表分箱命中且无错误 | Planned |
| `COV-BOUNDARY` | 等待与边界 | `req.ready=0&req.valid=1`、`mem.req.valid=1&mem.req.ready=0`、`bitmap.req.valid=1&bitmap.req.ready=0`、`resp.valid=1&resp.ready=0` 等有效等待事件 | 层级 3/0、超级页对齐、mask、背压、响应等待 | 等待类型 × 层级/配置 | 无有效 valid 的 idle 拍不计数 | 对应 checker 通过 | 每个等待/边界分箱命中 | Planned |
| `COV-RECOVERY` | 取消、复位与错误恢复 | flush 后 `req.ready=1`、reset 释放、PMP/位图失败后的下一次正常响应 | flush 阶段 × 在途历史；reset；GAF | 恢复类型 × 等待阶段 | 同拍无有效事件的空拍不计数 | 恢复后新事务检查通过 | 恢复分箱命中且无残留事务 | Planned |
| `COV-CONFIG` | 配置作用 | 接受拍配置值与响应结果 | mode9/非 9、l3Hit、BME/CMODE、mPBMTE、fromSP | 配置 × 层级 × 结果 | 配置在遍历中变化且未 flush 的样本标记为非法 | 配置稳定假设下 checker 通过 | 配置交叉分箱命中 | Planned |

## 形式化属性契约

### 契约边界与执行条件

| 项目 | 约束或定义 | 依据 / 状态 |
| --- | --- | --- |
| 时钟与复位 | `clock` 上升沿采样；`reset` 异步高有效，释放后首个上升沿可接受请求 | E-RTL-06 |
| X 态与未知值 | 只在握手/采样拍要求已知值；复位后首次请求前响应 payload 不解释 | E-RTL-06、OPEN-RESET-01 |
| 公平性与等待界限 | 无内部仲裁；要求 `mem.resp.valid`、`bitmap.resp.valid` 最终返回，否则遍历无限等待 | OPEN-ASSUME-04、OPEN-VERIFY-01 |
| Harness 边界 | 顶层 HPTW；绑定全部 77 个端口；不暴露内部层级/访问错误寄存器 | E-RTL-01、E-RTL-07 |

### 属性实现状态

| CK | 类型 | 契约 | 当前实现 | 属性状态 | 签核状态 |
| --- | --- | --- | --- | --- | --- |
| `CK-API-INPUT` | Assume | 请求、PMP、内存、位图和 way_info 在采样拍稳定；响应最终返回 | 未实现（未编写 SVA） | Planned | OPEN |
| `CK-ACCEPT` | Assert | 接受后下一拍 `req.ready=0`，响应 tag/id/level 对应本请求 | 未实现 | Planned | OPEN |
| `CK-WALK-ADDR` | Assert | PTE 地址、层级、命中提示和页错误与参考模型一致 | 未实现 | Planned | OPEN |
| `CK-MEM-HS` | Assert | `mem.req.valid` 在 ready 前保持，地址稳定，mask 抑制，响应只消费一次 | 未实现 | Planned | OPEN |
| `CK-PMP-FAULT` | Assert | PMP 拒绝拍不发出内存请求，最终 GAF 且 GPF=0 | 未实现 | Planned | OPEN |
| `CK-BITMAP` | Assert | 位图请求字段正确，`cf` 在位图使能时产生 GAF | 未实现 | Planned | OPEN |
| `CK-JMP` | Assert | 缓存 PTE 路径无内存请求，选择/层级正确 | 未实现 | Planned | OPEN |
| `CK-RESP` | Assert | 响应在消费前保持，GAF/GPF 互斥，GAF 清零 PPN/PBMT/权限 | 未实现 | Planned | OPEN |
| `CK-FLUSH` | Assert | flush 后下一拍可接受，旧事务无后续请求或响应 | 未实现 | Planned | OPEN |
| `CK-RESET` | Assert | reset 期间/释放后 `req.ready=1`、`resp.valid=0` | 未实现 | Planned | OPEN |
| `CK-COVER-BOUNDARY` | Cover | 层级 3/0、超级页、mask、背压、响应等待可达 | 未实现 | Planned | OPEN |
| `CK-COVER-CONFIG` | Cover | mode9、l3Hit、BME/CMODE、mPBMTE、fromSP 分箱可达 | 未实现 | Planned | OPEN |
| `CK-COVER-RECOVERY` | Cover | flush 各阶段、reset、PMP/位图失败恢复可达 | 未实现 | Planned | OPEN |

### Assume

`CK-API-INPUT` 要求：`req.valid` 有效到 `req.ready` 握手前 payload 保持不变；`pmp.resp_ld/mmio` 在 `pmp.req.addr` 呈现的同拍有效；`mem.resp.bits` 在 HPTW 等待窗口内保持稳定直到响应被消费或遍历完成；`bitmap.resp.cf` 在等待窗口内有效；`l0.way_info` 在对应位图请求拍有效。环境还必须保证每个 `mem`/`bitmap` 请求最终收到响应，且不在未请求时插入响应。`hgatp_mode/ppn/vmid`、`BME/CMODE`、`mPBMTE` 在遍历期间保持稳定，或通过 flush 显式取消。

### Assert

`CK-ACCEPT`：`req.ready & req.valid` 后下一拍 `req.ready=0`，且后续响应 tag 等于该请求 `gvpn`、id 等于该请求 id、level 对应初始层级/命中提示。`CK-WALK-ADDR`：每级 `mem.req.addr` 等于参考模型按根表/PPN 基址与当前 `gpaddr` 索引计算出的地址；页错误和超级页对齐条件与模型一致。`CK-MEM-HS`：`mem.req.valid` 在 `ready` 前保持，`mem.req.addr` 在等待期间稳定；`mem.mask=1` 时不出现 `mem.req.valid`；每个请求最多消费一个响应。`CK-PMP-FAULT`：PMP 拒绝后不发出该 PTE 的内存请求，最终 `gaf=1`、`gpf=0`。`CK-BITMAP`：位图字段与当前 PTE/上下文一致；`BME&~CMODE` 且 `cf=1` 时 `resp.gaf=1`。`CK-JMP`：缓存 PTE 路径无 `mem.req`，响应 PPN/权限来自选中的缓存 PTE。`CK-RESP`：`resp.valid` 保持到 `ready`；`gpf&gaf` 不同时为 1；GAF 时 PPN/PBMT/权限/n 清零或屏蔽。`CK-FLUSH`：flush 后下一拍 `req.ready=1`，旧事务不再产生新请求；`CK-RESET`：复位期间及释放后 `req.ready=1`、`resp.valid=0`。所有属性当前未编写、未编译、未证明。

### Cover

`CK-COVER-BOUNDARY` 覆盖层级 3/0、超级页对齐、`mem.mask` 等待、`mem.req` 背压、`bitmap.req` 背压和 `resp.valid & ~resp.ready`；等待分箱在对应 valid/ready 等待条件采样，不要求完成握手。`CK-COVER-CONFIG` 覆盖 mode9/非 9、`l3Hit`、`BME/CMODE`、`mPBMTE`、`fromSP` 的交叉。`CK-COVER-RECOVERY` 覆盖 flush 在 PMP/内存/位图/响应各阶段的取消、复位和 PMP/位图失败后的恢复。上述均为 Planned，未运行覆盖工具。

## Sign-off 与开放项

### 开放项

| ID | 缺口或问题 | 影响 | 关闭动作与所需证据 | 状态 |
| --- | --- | --- | --- | --- |
| `OPEN-VERIFY-01` | 未运行仿真、综合、回归、SVA 编译、formal 或 coverage | 全部行为 | 建立验证环境并保存仿真/证明/覆盖工件 | Open |
| `OPEN-RESET-01` | `accessFault` 不在复位列表；复位后值不确定，缓存 PTE 请求也不清除它 | 复位、缓存 PTE、GAF | 波形或形式化确认复位后首次普通请求清除；必要时修正 RTL 或增加复位覆盖 | Open |
| `OPEN-ASSUME-01` | 普通路径直接使用 `mem.resp.bits` 组合形成 PTE 和响应，未捕获；要求内存响应载荷在遍历完成/消费前稳定 | 地址、位图、响应 | 与存储协议确认保持窗口；加入协议断言/仿真检查 | Open |
| `OPEN-ASSUME-02` | `req.ready` 只表示遍历上下文空闲，不表示响应已消费；旧响应未消费时接受新请求可能覆盖响应 | 响应、顺序 | 请求方约束：消费旧响应后再发新请求；或增加响应缓冲 | Open |
| `OPEN-ASSUME-03` | `hgatp_mode/ppn/vmid`、`BME/CMODE`、`mPBMTE` 为实时输入，遍历中没有影子寄存器 | 地址、页错误、GAF/GPM、vmid | 验证配置在遍历期间稳定；审查配置变化是否都伴随 flush | Open |
| `OPEN-ASSUME-04` | PMP 结果同拍、内存/位图响应单次采样、`l0.way_info` 位图拍有效均依赖环境时序 | 协议、位图 | 协议断言与存储模型覆盖；确认 `l0.way_info` 保持窗口 | Open |
| `OPEN-TIMING-01` | 中间层级 PMP 地址呈现与随后内存请求地址跨拍，未通过仿真确认完全对齐 | PMP、地址 | 波形检查每级 PMP 与 `mem.addr` 关系；必要时修正或记录假设 | Open |
| `OPEN-ISA-01` | RTL 仅按 `hgatp_mode==9` 区分宽根索引，其他非零值均走 3 级路径 | 配置、地址 | 对照 ISA 规范与上层约束确认允许的 mode 集合 | Open |
| `OPEN-JMP-01` | 缓存 PTE 路径无条件发起位图请求；接受时不清除旧 `accessFault`；位图关闭时 `cf` 被忽略 | 位图、GAF、复位 | 确认上层仅在合法状态发起 `jmp_bitmap_check`；补充断言/仿真 | Open |

### 签核状态

| 项目 | 状态 | 依据 |
| --- | --- | --- |
| I/O mapping | Pass | 附录 A 与 E-RTL-01 |
| Testplan | Review | FC/CK 追溯与附录 D |
| Formal / assertion | Unrun | OPEN-VERIFY-01 |
| Regression / coverage | Unrun | OPEN-VERIFY-01 |
| 当前文档状态 | Draft | OPEN-VERIFY-01、OPEN-RESET-01 |

## 附录 A：I/O 定义与接口约束

| IO-ID | 正文逻辑接口 | 源字段 / 端口分组 | 定义位置 | 方向 / 位宽 | 配置状态 | 精确 RTL I/O | 协议 / 对端 | 证据 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `IO-000` | `control.clock` | 时钟 | `inputs/HPTW/HPTW.sv:47` | `I/1` | Generated | `clock` | 时钟，上升沿采样 | `E-RTL-01` |
| `IO-001` | `control.reset` | 复位 | `inputs/HPTW/HPTW.sv:48` | `I/1` | Generated | `reset` | 异步高有效复位 | `E-RTL-01` |
| `IO-002` | `control.flush` | SFENCE | `inputs/HPTW/HPTW.sv:49` | `I/1` | Generated | `io_sfence_valid` | CSR/SFENCE 取消，按位或 | `E-RTL-01` |
| `IO-003` | `control.flush` | SATP 变更 | `inputs/HPTW/HPTW.sv:50` | `I/1` | Generated | `io_csr_satp_changed` | CSR 变更通知，按位或 | `E-RTL-01` |
| `IO-004` | `control.flush` | VSATP 变更 | `inputs/HPTW/HPTW.sv:51` | `I/1` | Generated | `io_csr_vsatp_changed` | CSR 变更通知，按位或 | `E-RTL-01` |
| `IO-005` | `config.hgatp` | mode | `inputs/HPTW/HPTW.sv:52` | `I/4` | Generated | `io_csr_hgatp_mode` | 实时配置；仅等于 9 走 4 级 | `E-RTL-01` |
| `IO-006` | `config.hgatp` | vmid | `inputs/HPTW/HPTW.sv:53` | `I/16` | Generated | `io_csr_hgatp_vmid` | 实时配置；响应取低 14 位 | `E-RTL-01` |
| `IO-007` | `config.hgatp` | ppn | `inputs/HPTW/HPTW.sv:54` | `I/44` | Generated | `io_csr_hgatp_ppn` | 根表基址；遍历期间保持 | `E-RTL-01` |
| `IO-008` | `control.flush` | HGATP 变更 | `inputs/HPTW/HPTW.sv:55` | `I/1` | Generated | `io_csr_hgatp_changed` | CSR 变更通知，按位或 | `E-RTL-01` |
| `IO-009` | `config.mbmc` | BME | `inputs/HPTW/HPTW.sv:56` | `I/1` | Generated | `io_csr_mbmc_BME` | 实时配置；与 CMODE 组合 | `E-RTL-01` |
| `IO-010` | `config.mbmc` | CMODE | `inputs/HPTW/HPTW.sv:57` | `I/1` | Generated | `io_csr_mbmc_CMODE` | 实时配置；CMODE=1 关闭位图 | `E-RTL-01` |
| `IO-011` | `control.flush` | 特权/虚拟化变更 | `inputs/HPTW/HPTW.sv:58` | `I/1` | Generated | `io_csr_priv_virt_changed` | CSR 变更通知，按位或 | `E-RTL-01` |
| `IO-012` | `config.pbmt` | PBMTE | `inputs/HPTW/HPTW.sv:59` | `I/1` | Generated | `io_csr_mPBMTE` | 实时配置；非零 PBMT 判定 | `E-RTL-01` |
| `IO-013` | `req` | ready | `inputs/HPTW/HPTW.sv:60` | `O/1` | Generated | `io_req_ready` | 请求方；可接受新请求 | `E-RTL-01` |
| `IO-014` | `req` | valid | `inputs/HPTW/HPTW.sv:61` | `I/1` | Generated | `io_req_valid` | 请求方；valid/ready | `E-RTL-01` |
| `IO-015` | `req` | source | `inputs/HPTW/HPTW.sv:62` | `I/2` | Generated | `io_req_bits_source` | 请求方；响应/refill 侧带 | `E-RTL-01` |
| `IO-016` | `req` | id | `inputs/HPTW/HPTW.sv:63` | `I/3` | Generated | `io_req_bits_id` | 请求方；响应零扩展为 4 位 | `E-RTL-01` |
| `IO-017` | `req` | gvpn | `inputs/HPTW/HPTW.sv:64` | `I/38` | Generated | `io_req_bits_gvpn` | 请求方；形成 50 位地址视图 | `E-RTL-01` |
| `IO-018` | `req` | ppn 提示 | `inputs/HPTW/HPTW.sv:65` | `I/36` | Generated | `io_req_bits_ppn` | 请求方；命中提示的基址 | `E-RTL-01` |
| `IO-019` | `req` | l3Hit | `inputs/HPTW/HPTW.sv:66` | `I/1` | Generated | `io_req_bits_l3Hit` | 请求方；仅 mode9 参与 | `E-RTL-01` |
| `IO-020` | `req` | l2Hit | `inputs/HPTW/HPTW.sv:67` | `I/1` | Generated | `io_req_bits_l2Hit` | 请求方；命中层级提示 | `E-RTL-01` |
| `IO-021` | `req` | l1Hit | `inputs/HPTW/HPTW.sv:68` | `I/1` | Generated | `io_req_bits_l1Hit` | 请求方；命中层级提示 | `E-RTL-01` |
| `IO-022` | `req` | bypassed | `inputs/HPTW/HPTW.sv:69` | `I/1` | Generated | `io_req_bits_bypassed` | 请求方；透传到 mem/bitmap | `E-RTL-01` |
| `IO-023` | `req` | jmp_bitmap_check | `inputs/HPTW/HPTW.sv:70` | `I/1` | Generated | `io_req_bits_bitmapCheck_jmp_bitmap_check` | 请求方；选择缓存 PTE 路径 | `E-RTL-01` |
| `IO-024` | `req` | bitmapCheck.pte | `inputs/HPTW/HPTW.sv:71` | `I/64` | Generated | `io_req_bits_bitmapCheck_pte` | 请求方；fromSP=1 的 PTE | `E-RTL-01` |
| `IO-025` | `req` | bitmapCheck.ptes_0 | `inputs/HPTW/HPTW.sv:72` | `I/64` | Generated | `io_req_bits_bitmapCheck_ptes_0` | 请求方；gvpn[2:0]=0 | `E-RTL-01` |
| `IO-026` | `req` | bitmapCheck.ptes_1 | `inputs/HPTW/HPTW.sv:73` | `I/64` | Generated | `io_req_bits_bitmapCheck_ptes_1` | 请求方；gvpn[2:0]=1 | `E-RTL-01` |
| `IO-027` | `req` | bitmapCheck.ptes_2 | `inputs/HPTW/HPTW.sv:74` | `I/64` | Generated | `io_req_bits_bitmapCheck_ptes_2` | 请求方；gvpn[2:0]=2 | `E-RTL-01` |
| `IO-028` | `req` | bitmapCheck.ptes_3 | `inputs/HPTW/HPTW.sv:75` | `I/64` | Generated | `io_req_bits_bitmapCheck_ptes_3` | 请求方；gvpn[2:0]=3 | `E-RTL-01` |
| `IO-029` | `req` | bitmapCheck.ptes_4 | `inputs/HPTW/HPTW.sv:76` | `I/64` | Generated | `io_req_bits_bitmapCheck_ptes_4` | 请求方；gvpn[2:0]=4 | `E-RTL-01` |
| `IO-030` | `req` | bitmapCheck.ptes_5 | `inputs/HPTW/HPTW.sv:77` | `I/64` | Generated | `io_req_bits_bitmapCheck_ptes_5` | 请求方；gvpn[2:0]=5 | `E-RTL-01` |
| `IO-031` | `req` | bitmapCheck.ptes_6 | `inputs/HPTW/HPTW.sv:78` | `I/64` | Generated | `io_req_bits_bitmapCheck_ptes_6` | 请求方；gvpn[2:0]=6 | `E-RTL-01` |
| `IO-032` | `req` | bitmapCheck.ptes_7 | `inputs/HPTW/HPTW.sv:79` | `I/64` | Generated | `io_req_bits_bitmapCheck_ptes_7` | 请求方；gvpn[2:0]=7 | `E-RTL-01` |
| `IO-033` | `req` | bitmapCheck.hitway | `inputs/HPTW/HPTW.sv:80` | `I/4` | Generated | `io_req_bits_bitmapCheck_hitway` | 请求方；缓存路径位图 way | `E-RTL-01` |
| `IO-034` | `req` | bitmapCheck.fromSP | `inputs/HPTW/HPTW.sv:81` | `I/1` | Generated | `io_req_bits_bitmapCheck_fromSP` | 请求方；选择单项 PTE 与层级 | `E-RTL-01` |
| `IO-035` | `req` | bitmapCheck.SPlevel | `inputs/HPTW/HPTW.sv:82` | `I/2` | Generated | `io_req_bits_bitmapCheck_SPlevel` | 请求方；fromSP=1 的层级 | `E-RTL-01` |
| `IO-036` | `resp` | ready | `inputs/HPTW/HPTW.sv:83` | `I/1` | Generated | `io_resp_ready` | 消费者；valid/ready | `E-RTL-01` |
| `IO-037` | `resp` | valid | `inputs/HPTW/HPTW.sv:84` | `O/1` | Generated | `io_resp_valid` | 消费者；保持到 ready | `E-RTL-01` |
| `IO-038` | `resp` | entry.tag | `inputs/HPTW/HPTW.sv:85` | `O/38` | Generated | `io_resp_bits_resp_entry_tag` | 消费者；GVPN 标签 | `E-RTL-01` |
| `IO-039` | `resp` | entry.vmid | `inputs/HPTW/HPTW.sv:86` | `O/14` | Generated | `io_resp_bits_resp_entry_vmid` | 消费者；实时 hgatp_vmid 低 14 位 | `E-RTL-01` |
| `IO-040` | `resp` | entry.n | `inputs/HPTW/HPTW.sv:87` | `O/1` | Generated | `io_resp_bits_resp_entry_n` | 消费者；NAPOT 编码 | `E-RTL-01` |
| `IO-041` | `resp` | entry.pbmt | `inputs/HPTW/HPTW.sv:88` | `O/2` | Generated | `io_resp_bits_resp_entry_pbmt` | 消费者；GAF 时清零 | `E-RTL-01` |
| `IO-042` | `resp` | entry.ppn | `inputs/HPTW/HPTW.sv:89` | `O/38` | Generated | `io_resp_bits_resp_entry_ppn` | 消费者；GAF 时清零 | `E-RTL-01` |
| `IO-043` | `resp` | entry.perm_d | `inputs/HPTW/HPTW.sv:90` | `O/1` | Generated | `io_resp_bits_resp_entry_perm_d` | 消费者；GAF 时屏蔽 | `E-RTL-01` |
| `IO-044` | `resp` | entry.perm_a | `inputs/HPTW/HPTW.sv:91` | `O/1` | Generated | `io_resp_bits_resp_entry_perm_a` | 消费者；GAF 时屏蔽 | `E-RTL-01` |
| `IO-045` | `resp` | entry.perm_x | `inputs/HPTW/HPTW.sv:92` | `O/1` | Generated | `io_resp_bits_resp_entry_perm_x` | 消费者；GAF 时屏蔽 | `E-RTL-01` |
| `IO-046` | `resp` | entry.perm_w | `inputs/HPTW/HPTW.sv:93` | `O/1` | Generated | `io_resp_bits_resp_entry_perm_w` | 消费者；GAF 时屏蔽 | `E-RTL-01` |
| `IO-047` | `resp` | entry.perm_r | `inputs/HPTW/HPTW.sv:94` | `O/1` | Generated | `io_resp_bits_resp_entry_perm_r` | 消费者；GAF 时屏蔽 | `E-RTL-01` |
| `IO-048` | `resp` | entry.level | `inputs/HPTW/HPTW.sv:95` | `O/2` | Generated | `io_resp_bits_resp_entry_level` | 消费者；访问错误取失败层级 | `E-RTL-01` |
| `IO-049` | `resp` | gpf | `inputs/HPTW/HPTW.sv:96` | `O/1` | Generated | `io_resp_bits_resp_gpf` | 消费者；页错误 | `E-RTL-01` |
| `IO-050` | `resp` | gaf | `inputs/HPTW/HPTW.sv:97` | `O/1` | Generated | `io_resp_bits_resp_gaf` | 消费者；访问错误 | `E-RTL-01` |
| `IO-051` | `resp` | id | `inputs/HPTW/HPTW.sv:98` | `O/4` | Generated | `io_resp_bits_id` | 消费者；请求 id 零扩展 | `E-RTL-01` |
| `IO-052` | `mem` | req.ready | `inputs/HPTW/HPTW.sv:99` | `I/1` | Generated | `io_mem_req_ready` | PTE 存储；请求握手 | `E-RTL-01` |
| `IO-053` | `mem` | req.valid | `inputs/HPTW/HPTW.sv:100` | `O/1` | Generated | `io_mem_req_valid` | PTE 存储；请求握手 | `E-RTL-01` |
| `IO-054` | `mem` | req.addr | `inputs/HPTW/HPTW.sv:101` | `O/48` | Generated | `io_mem_req_bits_addr` | PTE 存储；PTE 读地址 | `E-RTL-01` |
| `IO-055` | `mem` | req.bypassed | `inputs/HPTW/HPTW.sv:102` | `O/1` | Generated | `io_mem_req_bits_hptw_bypassed` | PTE 存储；旁路标志透传 | `E-RTL-01` |
| `IO-056` | `mem` | resp.valid | `inputs/HPTW/HPTW.sv:103` | `I/1` | Generated | `io_mem_resp_valid` | PTE 存储；单次响应 | `E-RTL-01` |
| `IO-057` | `mem` | resp.bits | `inputs/HPTW/HPTW.sv:104` | `I/64` | Generated | `io_mem_resp_bits` | PTE 存储；要求保持稳定 | `E-RTL-01` |
| `IO-058` | `mem` | mask | `inputs/HPTW/HPTW.sv:105` | `I/1` | Generated | `io_mem_mask` | 抑制 PTE 读请求，无握手 | `E-RTL-01` |
| `IO-059` | `refill` | vpn | `inputs/HPTW/HPTW.sv:106` | `O/38` | Generated | `io_refill_req_info_vpn` | TLB 侧带；对应 GVPN | `E-RTL-01` |
| `IO-060` | `refill` | source | `inputs/HPTW/HPTW.sv:107` | `O/2` | Generated | `io_refill_req_info_source` | TLB 侧带；锁存 source | `E-RTL-01` |
| `IO-061` | `refill` | level | `inputs/HPTW/HPTW.sv:108` | `O/2` | Generated | `io_refill_level` | TLB 侧带；当前层级 | `E-RTL-01` |
| `IO-062` | `pmp` | req.addr | `inputs/HPTW/HPTW.sv:109` | `O/48` | Generated | `io_pmp_req_bits_addr` | PMP；同拍检查地址 | `E-RTL-01` |
| `IO-063` | `pmp` | resp.ld | `inputs/HPTW/HPTW.sv:110` | `I/1` | Generated | `io_pmp_resp_ld` | PMP；1 表示拒绝/异常 | `E-RTL-01` |
| `IO-064` | `pmp` | resp.mmio | `inputs/HPTW/HPTW.sv:111` | `I/1` | Generated | `io_pmp_resp_mmio` | PMP；1 表示拒绝/异常 | `E-RTL-01` |
| `IO-065` | `bitmap` | req.ready | `inputs/HPTW/HPTW.sv:112` | `I/1` | Generated | `io_bitmap_req_ready` | MBMC；请求握手 | `E-RTL-01` |
| `IO-066` | `bitmap` | req.valid | `inputs/HPTW/HPTW.sv:113` | `O/1` | Generated | `io_bitmap_req_valid` | MBMC；请求握手 | `E-RTL-01` |
| `IO-067` | `bitmap` | req.bmppn | `inputs/HPTW/HPTW.sv:114` | `O/36` | Generated | `io_bitmap_req_bits_bmppn` | MBMC；叶子 PTE PPN | `E-RTL-01` |
| `IO-068` | `bitmap` | req.vpn | `inputs/HPTW/HPTW.sv:115` | `O/38` | Generated | `io_bitmap_req_bits_vpn` | MBMC；GVPN | `E-RTL-01` |
| `IO-069` | `bitmap` | req.level | `inputs/HPTW/HPTW.sv:116` | `O/2` | Generated | `io_bitmap_req_bits_level` | MBMC；层级 | `E-RTL-01` |
| `IO-070` | `bitmap` | req.way_info | `inputs/HPTW/HPTW.sv:117` | `O/4` | Generated | `io_bitmap_req_bits_way_info` | MBMC；L0/缓存 way | `E-RTL-01` |
| `IO-071` | `bitmap` | req.bypassed | `inputs/HPTW/HPTW.sv:118` | `O/1` | Generated | `io_bitmap_req_bits_hptw_bypassed` | MBMC；旁路标志透传 | `E-RTL-01` |
| `IO-072` | `bitmap` | req.n | `inputs/HPTW/HPTW.sv:119` | `O/1` | Generated | `io_bitmap_req_bits_n` | MBMC；PTE N 位 | `E-RTL-01` |
| `IO-073` | `bitmap` | resp.ready | `inputs/HPTW/HPTW.sv:120` | `O/1` | Generated | `io_bitmap_resp_ready` | MBMC；等待响应窗口 | `E-RTL-01` |
| `IO-074` | `bitmap` | resp.valid | `inputs/HPTW/HPTW.sv:121` | `I/1` | Generated | `io_bitmap_resp_valid` | MBMC；单次响应 | `E-RTL-01` |
| `IO-075` | `bitmap` | resp.cf | `inputs/HPTW/HPTW.sv:122` | `I/1` | Generated | `io_bitmap_resp_bits_cf` | MBMC；检查失败标志 | `E-RTL-01` |
| `IO-076` | `l0.way_info` | way_info | `inputs/HPTW/HPTW.sv:123` | `I/4` | Generated | `io_l0_way_info` | L0 缓存；位图拍有效 | `E-RTL-01` |

完整端口清单共 77 项：46 个输入、31 个输出、0 个双向。`req` 的接受条件是 `req.ready & req.valid`，未接受时 payload 必须保持；`resp` 的消费条件是 `resp.valid & resp.ready`，消费前 payload 保持。`mem` 的请求接受条件是 `mem.req.valid & mem.req.ready`，等待响应窗口由 HPTW 内部单次采样驱动；`bitmap` 的请求接受条件是 `bitmap.req.valid & bitmap.req.ready`，响应只在等待窗口内单次采样。`pmp` 无 valid/ready，地址与结果同拍有效。`refill` 无握手，属于 `resp` 的侧带信息，不能独立作为完成事件。

## 附录 B：参数、编码、状态与复位

### 参数与配置

| 参数 ID | 参数 / 派生常量 | 配置值 | 约束或裁剪 | 证据 |
| --- | --- | --- | --- | --- |
| `PARAM-01` | `hgatp_mode` 位宽 | `4` | 仅判断是否等于 `4'h9`；其他值同属非 9 路径 | `E-RTL-03` |
| `PARAM-02` | 根表路径 | `mode9：4 级，根索引 gpaddr[49:39]；其他：3 级，根索引 gpaddr[40:30]` | 两种路径均使用 `hgatp_ppn[35:2]` 与 16 KiB 根对齐位 | `E-RTL-03` |
| `PARAM-03` | 位图使能 | `BME & ~CMODE` | 组合派生，非独立寄存器 | `E-RTL-02` |
| `PARAM-04` | PTE 字段布局 | `n[63], pbmt[62:61], reserved[60:54], ppn_high[53:46], ppn[45:10], d[7], a[6], u[4], x[3], w[2], r[1], v[0]` | bit 9/8/5 不参与判定 | `E-RTL-03` |
| `PARAM-05` | 页错误条件 | 保留位、PBMT、U/A/D/N、W/R、对齐和无效组合 | 具体组合见 P-WALK；`a=0` 也触发页错误 | `E-RTL-03` |
| `PARAM-06` | NAPOT N 编码 | `n=1` 且 `level=0` 且 `ppn[3:0]=8` | 不满足时 `n & ppn[3:0]!=8` 触发页错误 | `E-RTL-03`、`E-RTL-07` |
| `PARAM-07` | 复位值 | 可接受=1，请求/响应/位图等待=初始，访问错误无复位值 | 异步高有效；见 `OPEN-RESET-01` | `E-RTL-04`、`E-RTL-06` |
| `PARAM-08` | 地址与数据宽度 | `gpaddr=50`、`gvpn=38`、`ppn=36`、`mem.addr=48`、`PTE=64` | 固定端口位宽，不是可覆盖参数 | `E-RTL-03` |
| `PARAM-09` | 缓存 PTE 数组 | `8 x 64`，索引 `gvpn[2:0]` | `fromSP=1` 使用单项 PTE，忽略数组 | `E-RTL-05` |
| `PARAM-10` | 实时配置 | `hgatp_mode/ppn/vmid`、`BME/CMODE`、`mPBMTE` | 无影子寄存器，遍历期间需稳定 | `E-RTL-02`、`E-RTL-03` |

### 编码、状态与复位

| 状态/编码 ID | 名称或编码 | 进入条件 | 退出条件 | reset 值 / 复位行为 | 证据 |
| --- | --- | --- | --- | --- | --- |
| `STATE-RESP` | `gpf`/`gaf` 结果编码 | `gpf=pageFault & ~accessFault`；`gaf=accessFault \| (ppn_af & ~pageFault)` | `resp.valid&resp.ready` 消费或 flush | 复位时 `resp.valid=0`，payload 无效 | `E-RTL-07` |
| `STATE-LEVEL` | `resp.level` / `bitmap.level` | 当前遍历层级 0–3；访问错误时输出失败层级 | 响应消费或 flush | 层级寄存器无外部复位语义；复位后仅在有效请求内解释 | `E-RTL-04`、`E-RTL-07` |
| `STATE-N` | `entry.n` NAPOT 编码 | `~gaf & n & ppn[3:0]==8 & level==0` | 响应消费或 flush | 复位时无有效响应；不单独编码 | `E-RTL-07` |
| `STATE-PBMT` | `entry.pbmt` | 非 GAF 时透传 PTE PBMT；GAF 时 0 | 响应消费或 flush | 复位时无有效响应 | `E-RTL-07` |

没有对外公开的内部遍历阶段名称或编码；本表只列出响应协议可见的结果/层级/PBMT/N 编码。复位不会把未消费的响应保留下来；`accessFault` 的复位缺口单独记录在 `OPEN-RESET-01`。

## 附录 C：范围、文档控制、证据与版本变更

### 范围与文档控制

| 项目 | 内容 |
| --- | --- |
| 使用模板版本 | v6.0.0 |
| DUT / 顶层模块 | `HPTW` |
| Elaborated RTL 顶层 | `HPTW` |
| 文档状态 | Draft |
| RTL/source 基线 | `public-e716c7658` / `b77f839eb924d2c792e350aca102f1fd13ecf4027e37ddf5b14f9853d3b0268a` / `rtl_sha256=18ed1faa77e2c45bc2d4553a0668169b48b1ccba0c531fa51461f5b8e1776690` |
| 适用配置 | `Generic` |
| RTL 生成状态 | `provided` |
| RTL 证据 | `outputs/evidence/manifest.json`；77 ports；`rtl_sha256=18ed1faa...` |
| Mermaid 图形源码 | `2` |
| 生成日期 | `2026-12-10` |

| 范围或条件 | 裁定 | 理由 / 证据 |
| --- | --- | --- |
| DUT 边界 | `included` | 单顶层 `HPTW`，全部 77 端口纳入附录 A |
| 相关模块源码（支撑正文的） | `inputs/HPTW/source.json`（仅出处基线） | E-REL-12A6614537A4；无其他 RTL 依赖 |
| 未覆盖验证 | 仿真、综合、回归、SVA 编译、formal、coverage | `OPEN-VERIFY-01` |
| 特性门控 | `applied` | `hgatp_mode`、`BME/CMODE`、`mPBMTE`、`fromSP` 为运行时/请求门控 |

### 证据与版本变更

| Evidence ID | 类型 | 来源位置 | Commit / 配置 | 支持内容 |
| --- | --- | --- | --- | --- |
| `E-RTL-01` | RTL/ports | `outputs/evidence/HPTW.preprocessed.sv:46-124` | `e716c7658/Generic` | 77 个端口的方向、位宽和分组 |
| `E-RTL-02` | RTL/control | `outputs/evidence/HPTW.preprocessed.sv:126-155` | `e716c7658/Generic` | flush 或、位图使能、握手与请求字段 |
| `E-RTL-03` | RTL/walk | `outputs/evidence/HPTW.preprocessed.sv:156-242` | `e716c7658/Generic` | PTE 解码、地址生成、页错误、响应有效条件 |
| `E-RTL-04` | RTL/sequential | `outputs/evidence/HPTW.preprocessed.sv:243-292` | `e716c7658/Generic` | 请求/响应/位图/错误状态的时序更新 |
| `E-RTL-05` | RTL/snapshot | `outputs/evidence/HPTW.preprocessed.sv:293-367` | `e716c7658/Generic` | 请求快照、缓存 PTE、accessFault、way 捕获 |
| `E-RTL-06` | RTL/reset | `outputs/evidence/HPTW.preprocessed.sv:368-438` | `e716c7658/Generic` | 初始化/复位分支和复位缺口 |
| `E-RTL-07` | RTL/outputs | `outputs/evidence/HPTW.preprocessed.sv:439-472` | `e716c7658/Generic` | 响应、refill、pmp、bitmap 输出映射 |
| `E-REL-12A6614537A4` | Related source | `inputs/HPTW/source.json:1`；`sha256=c2413d91fb764431fb77b6b9afbcd3f093a3f5fed0231c7bfa29add3a2db4705` | `e716c7658/Generic` | XiangShan 公开基线与 RTL 出处 |

| 版本变更 ID | 变更类型 | 本次变更 | 影响范围 | 依据 |
| --- | --- | --- | --- | --- |
| `CHANGE-01` | Initial | 初始文档、Testplan、覆盖计划与开放项 | 全部章节 | `E-RTL-01` 至 `E-RTL-07`、`E-REL-12A6614537A4`、`OPEN-VERIFY-01` |

## 附录 D：CK 追溯矩阵

### 功能组与 FC

| FC | 所属 FG | 验证目标 | 关联行为 | Testplan 行 |
| --- | --- | --- | --- | --- |
| `FC-INPUT-CONTRACT` | `FG-API` | 输入在采样拍稳定且响应最终返回 | `P-ACCEPT` | 1 |
| `FC-REQUEST` | `FG-API` | 请求接受、字段锁定与 ready 释放 | `P-ACCEPT` | 2 |
| `FC-WALK` | `FG-WALK` | 地址、层级、命中提示和页错误 | `P-WALK` | 3,11 |
| `FC-MEM` | `FG-MEM` | PMP 与 PTE 内存协议、GAF | `P-MEMPATH` | 4,5 |
| `FC-BITMAP` | `FG-BITMAP` | MBMC 位图检查与 cf | `P-BITMAP` | 6 |
| `FC-JMP` | `FG-BITMAP` | 缓存 PTE 旁路 | `P-JMP` | 7 |
| `FC-RESPONSE` | `FG-RESP` | 响应编码、保持与消费 | `P-RESP` | 8 |
| `FC-RECOVERY` | `FG-RECOVERY` | flush、复位和错误恢复 | `P-FLUSH`、`P-RESET` | 9,10,13 |
| `FC-CONFIG` | `FG-CONFIG` | 配置交叉分箱 | `P-WALK` | 12 |

### CK 追溯

| CK | FC | 检查目标 | Style | 属性状态 | Test Case | Coverage | 签核状态 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `CK-API-INPUT` | `FC-INPUT-CONTRACT` | 握手/采样拍输入稳定 | Assume | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-ACCEPT` | `FC-REQUEST` | 接受与字段锁定 | Seq | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-WALK-ADDR` | `FC-WALK` | 地址/层级/页错误 | Seq | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-MEM-HS` | `FC-MEM` | 内存握手与背压 | Assert | Planned | `CASE-BOUNDARY` | `COV-BOUNDARY` | OPEN |
| `CK-PMP-FAULT` | `FC-MEM` | PMP 拒绝到 GAF | Assert | Planned | `CASE-RECOVERY` | `COV-RECOVERY` | OPEN |
| `CK-BITMAP` | `FC-BITMAP` | 位图请求与 cf | Seq | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-JMP` | `FC-JMP` | 缓存 PTE 旁路 | Seq | Planned | `CASE-CONFIG` | `COV-CONFIG` | OPEN |
| `CK-RESP` | `FC-RESPONSE` | 响应编码/保持/消费 | Seq | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-FLUSH` | `FC-RECOVERY` | flush 取消 | Seq | Planned | `CASE-RECOVERY` | `COV-RECOVERY` | OPEN |
| `CK-RESET` | `FC-RECOVERY` | 复位初值与首个事务 | Assert | Planned | `CASE-RECOVERY` | `COV-RECOVERY` | OPEN |
| `CK-COVER-BOUNDARY` | `FC-WALK` | 边界与等待可达 | Cover | Planned | `CASE-BOUNDARY` | `COV-BOUNDARY` | OPEN |
| `CK-COVER-CONFIG` | `FC-CONFIG` | 配置分箱可达 | Cover | Planned | `CASE-CONFIG` | `COV-CONFIG` | OPEN |
| `CK-COVER-RECOVERY` | `FC-RECOVERY` | 恢复分箱可达 | Cover | Planned | `CASE-RECOVERY` | `COV-RECOVERY` | OPEN |

## 附录 E：场景视角 Test Case

### CASE-NORMAL：正常两级/多级遍历

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| 请求方、HPTW、PTE 存储、MBMC、消费者 | 复位释放；`req.ready=1`；`hgatp_mode` 与 `hgatp_ppn` 稳定；MBMC 配置已知 | `req.valid` + 选中配置下的 GVPN/提示；各级 PTE | `req.ready` 接受后拉低；`mem.req` 逐级地址；`resp` 正常叶子条目 | `FC-INPUT-CONTRACT`, `FC-REQUEST`, `FC-WALK`, `FC-BITMAP`, `FC-RESPONSE`, `CK-API-INPUT`, `CK-ACCEPT`, `CK-WALK-ADDR`, `CK-BITMAP`, `CK-RESP` |

**参与者与前置条件**：请求方提供稳定请求；PTE 存储按 HPTW 地址返回合法 PTE；MBMC 在使能时返回 `cf=0`；消费者在 `resp.valid` 后给出 `ready`。

1. 请求方提交 `req.valid`，HPTW 在同拍 `req.ready` 接受并锁存 GVPN、id、source 和提示。
2. HPTW 逐级发出 PMP/内存请求；PTE 存储返回 PTE；必要时 MBMC 返回检查通过。
3. 消费者在 `resp.valid & resp.ready` 消费翻译条目。

**验收标准**：`resp` 的 tag/id/level/ppn/权限与参考模型一致，`gpf=0`、`gaf=0`；引用 P-ACCEPT、P-WALK、P-MEMPATH、P-BITMAP、P-RESP、CK-API-INPUT、CK-ACCEPT、CK-WALK-ADDR、CK-BITMAP、CK-RESP、COV-NORMAL。

### CASE-BOUNDARY：等待、背压与层级边界

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| 请求方、HPTW、PTE 存储、消费者 | 遍历进行中；可控制 `mem.mask`、`mem.ready`、`bitmap.ready`、`resp.ready` | 层级 3/0、超级页对齐、mask 等待、背压和响应等待 | 请求/地址/响应保持；无错误完成；等待分箱按等待条件采样 | `FC-WALK`, `FC-MEM`, `CK-COVER-BOUNDARY`, `CK-MEM-HS` |

**参与者与前置条件**：参考模型配置可产生高层级/低层级和超级页；激励在等待条件成立时采样覆盖，不要求完成握手。

1. 分别施加 `mem.mask=1`、`mem.req.ready=0`、`bitmap.req.ready=0`、`resp.ready=0`。
2. 观察 `mem.req.valid`、`mem.req.addr`、`bitmap.req.valid`、`resp.valid` 的保持。
3. 撤销等待后检查遍历继续并完成。

**验收标准**：等待分箱在 `valid=1` 且对应 `ready=0` 时命中；边界结果与模型一致；引用 P-WALK、P-MEMPATH、CK-COVER-BOUNDARY、CK-MEM-HS、COV-BOUNDARY。

### CASE-CONFIG：配置交叉

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| CSR、请求方、HPTW、消费者 | 遍历期间配置稳定；请求可重复 | `hgatp_mode=9/非9`、`l3Hit=0/1`、`BME/CMODE` 组合、`mPBMTE=0/1`、`fromSP=0/1` | 根索引/层级、位图请求、GPF/GAF、缓存 PTE 选择符合配置 | `FC-CONFIG`, `FC-JMP`, `CK-COVER-CONFIG`, `CK-JMP` |

**参与者与前置条件**：对每种配置组合建立独立请求；配置在请求接受前稳定，且遍历期间不变化。

1. 设置 `hgatp_mode`、`l3Hit`、`BME/CMODE`、`mPBMTE`、`fromSP`。
2. 提交普通请求或缓存 PTE 请求。
3. 观察根索引、层级、位图请求、GPF/GAF 与缓存 PTE 选择。

**验收标准**：配置分箱在对应接受/响应事件命中；引用 P-WALK、P-BITMAP、P-JMP、CK-COVER-CONFIG、CK-JMP、COV-CONFIG。

### CASE-RECOVERY：flush、复位与错误恢复

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| CSR、请求方、HPTW、消费者 | 遍历处于 PMP/内存/位图等待或响应保持；可控制 reset | flush 脉冲、异步 reset、PMP 拒绝、位图 `cf=1` | 旧事务取消或 GAF；下一拍可接受；新请求独立完成 | `FC-RECOVERY`, `FC-MEM`, `CK-FLUSH`, `CK-RESET`, `CK-PMP-FAULT`, `CK-COVER-RECOVERY` |

**参与者与前置条件**：在遍历不同阶段施加 flush；另起一组施加 reset 和 PMP/位图失败；观察旧事务与新事务的边界。

1. 在等待或响应保持期间施加 flush，记录同拍 `resp.valid` 是否成立。
2. 断言 reset 并释放，检查 `req.ready=1`、`resp.valid=0`。
3. 施加 PMP 拒绝或位图失败，确认 `resp.gaf=1` 且后续正常请求独立完成。

**验收标准**：flush 后无残留请求/响应；复位输出符合约定；GAF 路径不发出错误内存请求；引用 P-FLUSH、P-RESET、P-MEMPATH、CK-FLUSH、CK-RESET、CK-PMP-FAULT、CK-COVER-RECOVERY、COV-RECOVERY。

<!-- rtl2spec: {"config": "Generic", "date": "2026-12-10", "generation_status": "provided", "module": "HPTW", "rtl_sha256": "18ed1faa77e2c45bc2d4553a0668169b48b1ccba0c531fa51461f5b8e1776690", "source_baseline": "b77f839eb924d2c792e350aca102f1fd13ecf4027e37ddf5b14f9853d3b0268a", "template_version": "v6.0.0"} -->
