
# PTW 设计与功能检测点文档

> 模板结构版本：v6.0.0

## 文档摘要

**模块职责**

PTW 是处理器存储管理单元中的页表遍历器（Page Table Walker，一阶段/两阶段地址翻译）。它接收上游 TLB 的翻译请求，依据 `satp`/`vsatp`/`hgatp` 提供的翻译模式与根页表基址，经存储器读取 PTE、可选的 G 阶段页表遍历、内存位图检查与 PMP 检查，最终给出翻译后的物理页号、权限与故障标志，并向 TLB 提供 refill 信息。模块不负责 TLB 命中判定本身，也不缓存完整翻译结果；它负责在未命中时执行页表遍历并返回结果或故障。

**输入与生产者**

- `request`：由上游 TLB/访存单元提供，携带虚拟页号、翻译类型、来源、命中线索与 stage-1 命中条目，用于发起一次翻译。
- `csr.satp`、`csr.vsatp`、`csr.hgatp`、`csr.mbmc`、`csr.priv`、`csr.pbmt`：由 CSR 与特权控制提供，用于选择翻译模式、根页表基址、ASID/VMID、位图检查开关与 PBMT 使能。
- `memory.response`、`pmp.response`、`hptw.response`、`bitmap.response`：由存储、PMP、HPTW 与位图引擎提供，用于返回 PTE 数据、访问检查结果、G 阶段遍历结果与位图检查结果。
- `flush.sfence`：由 sfence/特权控制提供，用于取消在途遍历。

**输出与消费者**

- `response`：由上游 TLB/访存单元接收，返回翻译条目、故障标志与来源标识。
- `refill`：由 TLB 接收，提供 refill 所需的虚拟页号、翻译类型、来源与遍历层级。
- `memory.request`、`pmp.request`、`hptw.request`、`llptw`、`bitmap.request`：由存储、PMP、HPTW、下一级 PTW 与位图引擎接收，用于继续遍历或检查。
- `perf`：由性能观测逻辑接收，用于统计事务与背压事件。

**关键概念**

- **一阶段翻译**：依据 `satp` 或 `vsatp` 的根页表基址，从内存逐级读取 PTE 并做权限/有效性检查。
- **两阶段翻译**：先完成 G 阶段（`hgatp`）对 guest 物理地址的翻译，或复用 stage-1 命中条目，再与 G 阶段结果合并得到最终物理地址。
- **stage-1 命中旁路**：请求携带 `stage1Hit` 与 8 条 stage-1 条目时，跳过 stage-1 遍历，直接进入 G 阶段遍历。
- **内存位图检查（mbmc）**：`BME` 使能且 `CMODE` 关闭时，对 PTE 页号发起位图检查请求，返回 `cf` 结果参与故障判定。
- **故障分类**：页故障 `pf`、访问故障 `af`、G 阶段页故障 `gpf`、G 阶段访问故障 `gaf`。

**关键延迟与容量**

- 典型时延：一次遍历由多次存储器往返、可选位图往返与可选 HPTW 往返组成，时延可变；`io_req_ready` 仅在空闲时断言，事务不在同一周期完成。
- 吞吐与容量：单事务上下文，无队列；同一时刻最多处理一个请求，最多 8 条 stage-1 条目旁路输入。

**验证范围**

覆盖请求接受与背压、一阶段遍历、stage-1 命中旁路、两阶段 G 阶段遍历、下一级 PTW 请求、位图检查、PMP 访问检查、响应生成、refill 输出、flush 取消与性能事件。未执行仿真、综合、形式化或覆盖率统计。

**开放项**

见 Sign-off 章节；关键开放项包括翻译模式编码、环境响应假设、性能事件语义、非复位寄存器初值与未执行验证。

## 设计概览

### 职责与边界

PTW 接收上游翻译请求并执行页表遍历，输出翻译条目与故障标志（P-ACCEPT、P-RESPONSE，E-RTL-01、E-RTL-09）。DUT 边界包含请求接受、页表读取、位图与 PMP 检查、G 阶段遍历与结果输出；不包含 TLB 存储、存储器仲裁、PMP 规则本身或 HPTW 内部实现，这些由对端模块负责。

### 事务模型

1. **产生**：上游在 `request.valid` 有效并保持 `request` 载荷稳定时表示一次翻译请求已就绪（E-RTL-07、E-RTL-08）。
2. **接受**：DUT 在空闲时输出 `request.ready`；当 `request.valid` 与 `request.ready` 同时为高时接受该请求，并锁存请求载荷（E-RTL-07）。未接受时不接受新事务，载荷无需保持约定由上游负责。
3. **处理**：DUT 依据 `csr.satp`/`csr.vsatp`/`csr.hgatp` 选择翻译路径，逐级从 `memory.request`/`memory.response` 读取 PTE，按请求发起 `bitmap.request`/`bitmap.response` 检查与 `pmp.request`/`pmp.response` 检查；两阶段翻译时通过 `hptw.request`/`hptw.response` 执行 G 阶段遍历（E-RTL-02、E-RTL-04、E-RTL-05）。
4. **完成**：遍历结束或检测到故障后，DUT 在 `response.valid` 有效时输出翻译条目、来源、`s2xlate` 与故障标志；由上游用 `response.ready` 接收（E-RTL-06、E-RTL-09）。
5. **取消与恢复**：`flush.sfence` 或任一 CSR changed 置位形成 flush，取消在途遍历并使 DUT 回到空闲，等待新请求（E-RTL-08）。reset 为高有效异步复位内部状态（E-RTL-12）。

### 数据与控制通路

| 逻辑接口 | 生产者 / 消费者 | 方向 | 事务阶段 | 有效与背压约束 |
| --- | --- | --- | --- | --- |
| `control.clock` | 测试控制 / DUT | 控制 | 时序 | 上升沿采样 |
| `control.reset` | 测试控制 / DUT | 控制 | 复位 | 高有效，异步复位内部状态 |
| `flush.sfence` | sfence/特权控制 / DUT | 控制 | 取消 | 高有效，取消在途事务 |
| `csr.satp` | CSR / DUT | 控制 | 实时配置 | 遍历使用时读取 |
| `csr.vsatp` | CSR / DUT | 控制 | 实时配置 | 遍历使用时读取 |
| `csr.hgatp` | CSR / DUT | 控制 | 实时配置 | 遍历使用时读取 |
| `csr.mbmc` | CSR / DUT | 控制 | 实时配置 | 决定位图检查是否使能 |
| `csr.priv` | CSR / DUT | 控制 | 取消 | 变化触发 flush |
| `csr.pbmt` | CSR / DUT | 控制 | 实时配置 | 决定 PBMT 合法性 |
| `request` | 上游 TLB / DUT | 输入 | 产生/接受 | valid/ready，接受时锁存载荷 |
| `response` | DUT / 上游 TLB | 输出 | 完成 | valid/ready，未被接收时保持 |
| `refill` | DUT / TLB | 输出 | 完成 | 无握手，随响应有效 |
| `memory.request` | DUT / 存储 | 输出 | 处理 | ready/valid |
| `memory.response` | 存储 / DUT | 输入 | 处理 | valid，`mask` 屏蔽请求 |
| `pmp.request` | DUT / PMP | 输出 | 处理 | 地址直连 |
| `pmp.response` | PMP / DUT | 输入 | 处理 | ld/mmio 结果 |
| `hptw.request` | DUT / HPTW | 输出 | 处理 | valid/ready |
| `hptw.response` | HPTW / DUT | 输入 | 处理 | valid |
| `llptw` | DUT / 下一级 PTW | 输出 | 处理 | valid/ready |
| `bitmap.request` | DUT / 位图引擎 | 输出 | 处理 | valid/ready |
| `bitmap.response` | 位图引擎 / DUT | 输入 | 处理 | valid/ready |
| `perf` | DUT / 观测逻辑 | 输出 | 观测 | 无握手 |

正常路径：`request` 被接受后，DUT 经 `memory.request`/`memory.response` 读取 PTE，必要时经 `bitmap.request`/`bitmap.response` 与 `pmp.request`/`pmp.response` 检查，两阶段时经 `hptw.request`/`hptw.response` 遍历 G 阶段；完成后由 `response` 交付结果，并经 `refill` 提供 TLB refill 信息（P-S1WALK、P-GWALK、P-RESPONSE、P-REFILL）。错误路径以 `response` 的 `pf`/`af`/`gpf`/`gaf` 呈现；被 flush 的事务不产生 `response`（P-FLUSH）。

### 关键资源与冲突

| 资源 | 类型 / 容量 | 写入 / 产生 | 读取 / 消费 | 冲突 / 优先级 | 观测点 |
| --- | --- | --- | --- | --- | --- |
| 活动事务上下文 | `entry` / 1 | 接受请求时锁存载荷 | 遍历与响应时读取 | 单事务，空闲才接受新请求 | `request.ready`、`response.valid` |
| stage-1 条目锁存 | `entry` / 8 | 接受请求时锁存 8 条条目 | stage-1 命中旁路读取 | 与请求同拍锁存 | `request`、`response` |
| PTE 缓存寄存器 | `entry` / 1 | 位图跳转前缓存 PTE 字段 | 位图返回后复用 PTE | 单入口，覆盖式 | `bitmap.request`、`response` |
| G 阶段响应锁存 | `entry` / 1 | `hptw.response` 到达锁存 | 合并最终地址与响应 | 单入口 | `hptw.response`、`response` |

模块只服务一个在途事务，没有仲裁或替换策略；冲突表现为新请求在 `request.ready` 为低时无法被接受。

### 时序与状态

`request.ready` 由空闲状态驱动，接受发生在 `request.valid` 与 `request.ready` 同拍为高（E-RTL-07）。PTE 读取、位图检查、PMP 检查、G 阶段遍历各自需要外部往返，属于可变时延；`response.valid` 在遍历完成或故障后置位，并在 `response.ready` 为低时保持载荷不丢失（E-RTL-06、E-RTL-09）。`refill` 与 `response` 同源，跟随遍历层级与请求信息有效（E-RTL-10）。flush 与 reset 的优先级高于进行中的遍历，会使遍历终止且不产生有效 `response`（E-RTL-08、E-RTL-12）。公开协议编码见附录 B。

```mermaid
flowchart LR
    P[上游 TLB]
    C[上游 TLB]
    MEM[存储]
    PMP[PMP]
    HPTW[HPTW]
    BM[位图引擎]
    CSRC[CSR / sfence 控制]
    subgraph DUT["DUT: PTW"]
        REQ[请求接受]
        CORE[页表遍历与检查]
        RESP[响应与 refill]
        REQ --> CORE --> RESP
    end
    P -->|request| REQ
    RESP -->|response| C
    RESP -->|refill| C
    CORE -->|memory.request| MEM
    MEM -->|memory.response| CORE
    CORE -->|pmp.request| PMP
    PMP -->|pmp.response| CORE
    CORE -->|hptw.request| HPTW
    HPTW -->|hptw.response| CORE
    CORE -->|bitmap.request| BM
    BM -->|bitmap.response| CORE
    CSRC -.->|flush.sfence| CORE
```

## 功能行为

### P-ACCEPT：请求接受与载荷锁存

DUT 在空闲时接受一次翻译请求，并把请求信息与 stage-1 条目锁存到活动事务上下文中，供后续遍历使用。

**激励条件**：`request.ready` 为高（空闲），且 `request.valid` 为高；`request` 载荷（虚拟页号、`s2xlate`、来源、命中线索、stage-1 条目、位图检查信息）稳定。

**处理过程**：在 `request.valid` 与 `request.ready` 同拍为高时，DUT 锁存 `req_info`、`source`、stage-1 条目与位图检查字段，并据 `s2xlate` 选择 `satp`/`vsatp` 作为当前根页表来源（E-RTL-02、E-RTL-07）。

**输出与状态结果**：`request.ready` 在空闲时为高；接受后活动事务上下文更新，后续遍历基于锁存值而非后续输入变化。

**时延与顺序**：接受为单周期事件；不接受时 `request.ready` 为低，上游不得认为事务已被接受。

**边界与恢复**：flush 或 reset 期间不接受新请求；`request.ready` 不与 `response.valid` 形成同事务重叠。未接受的请求不产生副作用。

**配置裁剪**：请求字段宽度与 8 条 stage-1 条目固定，无参数裁剪；`s2xlate` 选择逻辑无独立使能。

**证据**：E-RTL-01、E-RTL-02、E-RTL-07。完整位置见附录 C。

### P-S1WALK：一阶段页表遍历

DUT 依据根页表基址逐级读取 PTE，完成一阶段翻译并判定页故障。

**激励条件**：已接受请求，翻译路径不依赖 stage-1 命中旁路；`memory.response.valid` 提供 PTE 数据。

**处理过程**：DUT 用当前虚拟页号片段与根页表基址形成 PTE 地址，经 `memory.request` 发出读取，经 `memory.response` 取回 64 位 PTE；解析 `n`、`pbmt`、`ppn`、权限与 `v` 等字段，按遍历层级判断是否为叶节点，叶节点时组合出物理页号，非叶节点时继续下一级（E-RTL-03、E-RTL-04、E-RTL-05）。

**输出与状态结果**：叶节点产生有效翻译条目（`v` 与权限位、`ppn`、`level`），并通过 `response`/`refill` 输出；非法 PTE 或权限不符产生页故障 `pf`（E-RTL-04、E-RTL-09）。

**时延与顺序**：每级 PTE 读取需外部往返，总时延随层级可变；同一事务内按层级顺序推进，不并发读取多级。

**边界与恢复**：`memory.response.mask` 有效时抑制 `memory.request`；PMP 或位图检查失败会转入相应故障路径。flush/reset 中止遍历。

**配置裁剪**：`satp`/`vsatp` 的 `mode` 决定遍历起始层级与地址宽度；PBMT 位合法性受 `mPBMTE`/`hPBMTE` 影响（E-RTL-02、E-RTL-04）。

**证据**：E-RTL-02、E-RTL-03、E-RTL-04、E-RTL-05。完整位置见附录 C。

### P-S1HIT：stage-1 命中旁路

当请求携带 stage-1 命中条目时，DUT 跳过一阶段遍历，直接使用该条目进入后续阶段。

**激励条件**：`request.stage1Hit` 为高，且 8 条 stage-1 条目与 PTE 索引有效；翻译需要 G 阶段。

**处理过程**：DUT 锁存 stage-1 条目，按 PTE 索引选择对应条目，使用其 `ppn`、权限、`level` 等字段构造 guest 物理地址，并进入 G 阶段遍历（E-RTL-05、E-RTL-07）。若无需 G 阶段则直接形成响应。

**输出与状态结果**：`response` 中的条目字段在命中路径下来自 stage-1 条目而非新读 PTE；`resp_not_super` 跟随 stage-1 条目的 `not_super`（E-RTL-09）。

**时延与顺序**：旁路省去一阶段多级存储器往返，时延主要取决于 G 阶段；条目选择在锁存后组合完成。

**边界与恢复**：stage-1 条目需在请求接受时有效；flush/reset 中止。位图检查是否参与受 `BME`/`CMODE` 控制。

**配置裁剪**：无 stage-1 命中时该路径不被激活，普通一阶段路径行为不变。

**证据**：E-RTL-05、E-RTL-07、E-RTL-09。完整位置见附录 C。

### P-GWALK：G 阶段遍历（HPTW 接口）

两阶段翻译中，DUT 通过 HPTW 接口请求 G 阶段页表遍历并消费其结果，最终合并出物理地址。

**激励条件**：`s2xlate` 指示存在 G 阶段翻译，且 G 阶段尚未完成；需要 G 阶段的 guest 物理地址已就绪。

**处理过程**：DUT 经 `hptw.request` 发出 `gvpn` 与 `source`，等待 `hptw.response`；收到响应后锁存 `h_resp` 条目，依据 `level` 与 `ppn` 合并出最终物理地址，并检测 `gpf`/`gaf`（E-RTL-05、E-RTL-07）。

**输出与状态结果**：G 阶段成功时 `response` 的 `h_resp` 字段反映遍历结果；G 阶段故障时 `gpf`/`gaf` 置位，`h_resp` 字段按故障路径清零或置默认值（E-RTL-09）。

**时延与顺序**：取决于 HPTW 往返；一次请求可能需要多次 HPTW 往返以推进层级，响应按层级顺序消费。

**边界与恢复**：`hptw.response.valid` 到达后锁存，未到达时保持等待；flush/reset 中止。G 阶段故障优先级高于普通响应输出。

**配置裁剪**：`hgatp.mode` 决定 GVPN 高位合法性检查与地址宽度；无 `s2xlate` 时该路径不激活（E-RTL-02、E-RTL-04）。

**证据**：E-RTL-04、E-RTL-05、E-RTL-07、E-RTL-09。完整位置见附录 C。

### P-LLPTW：下一级 PTW 请求

在需要更低层级继续遍历时，DUT 通过 `llptw` 接口把请求转交下一级页表遍历器。

**激励条件**：一阶段遍历到达需要下一级处理的层级，且 `llptw.ready` 可用。

**处理过程**：DUT 在 `llptw.valid` 有效时输出虚拟页号、`s2xlate` 与 `source`，等待 `llptw.ready`；完成交接后结束本事务的本地遍历（E-RTL-06、E-RTL-10）。

**输出与状态结果**：`llptw.valid` 仅在满足层级条件且无故障时置位；`llptw` 载荷来自锁存的请求信息（E-RTL-10）。

**时延与顺序**：以 `llptw.ready` 完成交接为准；背压时 `llptw.valid` 保持。

**边界与恢复**：存在故障或已完成翻译时不发起 `llptw`；flush/reset 中止。

**配置裁剪**：无独立使能，取决于遍历层级与 `s2xlate` 组合。

**证据**：E-RTL-06、E-RTL-10。完整位置见附录 C。

### P-BITMAP：内存位图检查

`BME` 使能且 `CMODE` 关闭时，DUT 对 PTE 页号发起位图检查并消费 `cf` 结果。

**激励条件**：`csr.mbmc.BME` 为高、`CMODE` 为低，且当前翻译路径需要对 PTE 做位图检查。

**处理过程**：DUT 经 `bitmap.request` 输出 `bmppn`、`vpn`、`level`、`s2xlate` 与 `n`，等待 `bitmap.response`；收到后把 `cf` 纳入故障/响应判定（E-RTL-02、E-RTL-04、E-RTL-10）。

**输出与状态结果**：`cf` 参与形成响应中的 `cf` 标志（`bitmap_checkfailed`）；位图检查失败可与页故障并存（E-RTL-09）。

**时延与顺序**：取决于位图引擎往返；请求在 `bitmap.request.ready` 有效时被接受。

**边界与恢复**：`CMODE` 为高或 `BME` 为低时位图检查被禁用，不发起请求；flush/reset 中止。

**配置裁剪**：`BME`/`CMODE` 是运行时 CSR，禁用时该行为无副作用。

**证据**：E-RTL-02、E-RTL-04、E-RTL-10。完整位置见附录 C。

### P-PMP：PMP 访问检查

DUT 把 PTE 读取地址送 PMP 检查，并根据 `ld`/`mmio` 结果判定访问故障。

**激励条件**：DUT 正在为 PTE 读取产生地址，且需要 PMP 判定。

**处理过程**：DUT 经 `pmp.request` 输出与 `memory.request` 相同的地址，采样 `pmp.response.ld` 与 `pmp.response.mmio`；当检查失败或 mmio 命中时置位访问故障（E-RTL-04、E-RTL-05）。

**输出与状态结果**：访问故障 `af` 在响应中体现，并影响后续 PTE 读取是否继续（E-RTL-04、E-RTL-09）。

**时延与顺序**：PMP 结果与地址同事务返回；未有效时沿用上次结果属环境假设（OPEN-ENV-01）。

**边界与恢复**：flush/reset 中止并清除进行中的检查影响。

**配置裁剪**：无独立使能；PMP 规则由对端实现，DUT 只消费结果。

**证据**：E-RTL-04、E-RTL-05、E-RTL-09。完整位置见附录 C。

### P-RESPONSE：响应生成与故障标志

遍历完成或检测到故障时，DUT 组装响应条目、来源、翻译类型与故障标志，并在 `response.ready` 前保持。

**激励条件**：遍历到达终态（成功、页故障、访问故障、G 阶段故障）且活动事务未 flush。

**处理过程**：DUT 依据是否 stage-1 命中、是否处于 G 阶段故障、PTE 是否有效等条件，组合 `resp_entry_*`（tag/asid/vmid/n/pbmt/perm/level/v/ppn/ppn_low/af/pf/cf）、`source`、`s2xlate`、`resp_pteidx_*`、`resp_not_super` 与 `h_resp_*`（E-RTL-04、E-RTL-06、E-RTL-09）。

**输出与状态结果**：`response.valid` 有效时，载荷反映最终翻译或故障；`pf`/`af`/`gpf`/`gaf` 按优先级置位；未被接收时载荷保持（E-RTL-06、E-RTL-09）。

**时延与顺序**：`response.valid` 与遍历终态对齐，`response.ready` 完成消费；故障优先级为页故障高于访问故障、G 阶段故障参与 `h_resp` 指定。

**边界与恢复**：`response.ready` 为低时背压保持；flush/reset 丢弃未消费响应。

**配置裁剪**：`s2xlate` 与 `hgatp` 决定 `h_resp` 字段是否具有意义；位图/ PBMT 使能影响 `cf`/`pbmt`。

**证据**：E-RTL-04、E-RTL-06、E-RTL-09。完整位置见附录 C。

### P-REFILL：TLB refill 信息输出

DUT 向 TLB 提供 refill 所需的请求信息与遍历层级，供 TLB 填充翻译条目。

**激励条件**：活动事务持有效的虚拟页号、`s2xlate`、`source` 与遍历层级。

**处理过程**：DUT 直接输出锁存的 `vpn`、`s2xlate`、`source` 与当前 `level`，无握手（E-RTL-10）。

**输出与状态结果**：`refill` 字段随活动事务变化，反映当前遍历上下文；无独立有效位，需与 `response` 配合使用。

**时延与顺序**：组合跟随锁存值，无额外时延；在事务进行期间保持稳定。

**边界与恢复**：flush/reset 后 refill 字段随上下文失效。

**配置裁剪**：无参数裁剪。

**证据**：E-RTL-10。完整位置见附录 C。

### P-FLUSH：flush 取消与恢复

`sfence` 或任一 CSR changed 触发 flush，DUT 取消在途遍历并回到空闲。

**激励条件**：`flush.sfence` 有效，或 `csr.satp_changed`、`csr.vsatp_changed`、`csr.hgatp_changed`、`csr.priv_virt_changed` 任一为高。

**处理过程**：flush 与 reset 共同作用于内部状态，取消在途遍历，清除挂起请求/响应，并使 DUT 回到可接受新请求的空闲态（E-RTL-08、E-RTL-12）。

**输出与状态结果**：被取消事务不产生有效 `response`；flush 后 `request.ready` 恢复为高，等待新请求。

**时延与顺序**：flush 为最高优先级控制；与进行中的存储器/位图/HPTW 往返并发时取消该事务。

**边界与恢复**：flush 与 reset 效果相似但 reset 为异步复位；flush 不改变 CSR 配置值本身。

**配置裁剪**：无使能，CSR changed 与 sfence 均有效。

**证据**：E-RTL-08、E-RTL-12。完整位置见附录 C。

### P-PERF：性能事件统计

DUT 输出 7 个性能事件计数，用于观测事务与背压。

**激励条件**：时钟上升沿，内部事件（请求接受、忙、空闲、响应背压、存储器请求/响应、存储器背压）发生。

**处理过程**：DUT 对事件做两级寄存后以 6 位输出 `perf_0..6`（E-RTL-11、E-RTL-10）。

**输出与状态结果**：`perf_*` 每周期给出寄存后的事件值；具体事件到索引映射属推断（OPEN-PERF-01）。

**时延与顺序**：输出经过两级寄存器，相对原始事件有固定延迟。

**边界与恢复**：reset 不清零计数器寄存器（属 OPEN-RESET-01），仅受随机初始化影响。

**配置裁剪**：固定 7 个事件，无参数裁剪。

**证据**：E-RTL-10、E-RTL-11。完整位置见附录 C。

## 验证策略与 Testplan

### 验证策略

以参考模型/scoreboard 复核翻译结果，以 assertion 检查握手与故障编码，以 coverage 检查路径与边界。优先级依据数据正确性与恢复风险划分；不声称任何仿真或形式化已执行。

**优先级原则**

- `P0`：翻译结果、故障分类、请求接受与响应消费、flush 恢复的正确性。
- `P1`：stage-1 命中、G 阶段、下一级 PTW、位图、PMP、refill 与边界背压。
- `P2`：性能事件可观测性与补充覆盖。

### 验证架构与采样点

| 组件 | 责任 | 输入 / 输出 | 采样点或工件 |
| --- | --- | --- | --- |
| `stimulus` | 产生合法与边界翻译请求及 CSR 配置 | `request`、`csr.*` | 接受握手有效拍 |
| `monitor` | 采集接受、完成、故障与取消事件 | `request`、`response`、`flush.sfence` | 事件事务流 |
| `checker` | 比较翻译结果与参考模型 | `response`、参考模型 | 结果与故障检查 |
| `formal harness` | 定义时钟、复位、约束与观察 | `control.*`、`request`、`response` | 属性编译工件 |

### 功能分组

`<FG-API>`

- FC-REQUEST-CONTRACT：请求必须有稳定载荷，接受遵循 valid/ready。

`<FG-CORE>`

- FC-STAGE1：一阶段遍历与 stage-1 命中旁路产生正确的物理页号与故障。
- FC-STAGE2：G 阶段遍历合并结果与 guest 故障正确。
- FC-LLPTW：下一级 PTW 请求条件与载荷正确。
- FC-BITMAP：位图检查使能与 `cf` 结果正确。
- FC-PMP：PMP 访问故障判定正确。
- FC-RESPONSE：响应条目、来源与故障标志正确且背压保持。
- FC-REFILL：refill 信息与事务上下文一致。

`<FG-RECOVERY>`

- FC-RECOVERY：flush 取消在途事务并恢复接受新请求。

`<FG-OBSERVE>`

- FC-PERF：性能事件按定义输出。

### Testplan

| 优先级 | FC | CK | Style | 关联行为 | 检查机制 | 激励 / 前置条件 | 可观察结果 | Coverage / 场景 | 关闭标准 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| P0 | `FC-REQUEST-CONTRACT` | `CK-API-INPUT` | Assume | `P-ACCEPT` | Assertion | `request.valid` 时载荷稳定 | `request`、`response` | `COV-NORMAL` / `CASE-NORMAL` | 假设无违例 |
| P0 | `FC-REQUEST-CONTRACT` | `CK-REQ-ACCEPT` | Seq | `P-ACCEPT` | Assertion | 空闲时驱动 valid | `request.ready` 与接受事件 | `COV-NORMAL` / `CASE-NORMAL` | 仅同拍 valid&ready 才接受 |
| P0 | `FC-STAGE1` | `CK-S1-WALK` | Seq | `P-S1WALK` | Scoreboard | 合法多级页表 | `response` 物理页号 | `COV-NORMAL` / `CASE-NORMAL` | 参考模型一致 |
| P1 | `FC-STAGE1` | `CK-S1-HIT` | Seq | `P-S1HIT` | Scoreboard | `stage1Hit` 有效且需 G 阶段 | `response` 条目来源 | `COV-NORMAL` / `CASE-S1HIT` | 旁路结果一致 |
| P0 | `FC-STAGE2` | `CK-GWALK` | Seq | `P-GWALK` | Scoreboard | 两阶段翻译 | `h_resp`、`gpf`/`gaf` | `COV-NORMAL` / `CASE-STAGE2` | 合并地址与故障一致 |
| P1 | `FC-LLPTW` | `CK-LLPTW` | Seq | `P-LLPTW` | Assertion | 需下一级且 `llptw.ready` | `llptw.valid` 与载荷 | `COV-NORMAL` / `CASE-LLPTW` | 交接条件正确 |
| P1 | `FC-BITMAP` | `CK-BITMAP` | Seq | `P-BITMAP` | Scoreboard | `BME=1,CMODE=0` | `bitmap.request`、`cf` | `COV-CONFIG` / `CASE-BITMAP` | `cf` 合并正确 |
| P1 | `FC-PMP` | `CK-PMP` | Seq | `P-PMP` | Assertion | PMP 拒绝或 mmio | `af` | `COV-NORMAL` / `CASE-PMP` | 故障置位正确 |
| P0 | `FC-RESPONSE` | `CK-RESP-RESULT` | Seq | `P-RESPONSE` | Scoreboard | 完成或故障 | `response` 载荷与背压 | `COV-NORMAL` / `CASE-NORMAL` | 载荷保持且分类正确 |
| P1 | `FC-REFILL` | `CK-REFILL` | Seq | `P-REFILL` | Assertion | 事务进行中 | `refill` 字段 | `COV-NORMAL` / `CASE-REFILL` | 与上下文一致 |
| P0 | `FC-RECOVERY` | `CK-FLUSH` | Seq | `P-FLUSH` | Assertion + scoreboard | 遍历中触发 flush | `request.ready` 恢复、无响应 | `COV-RECOVERY` / `CASE-RECOVERY` | 取消且可再接受 |
| P1 | `FC-STAGE1` | `CK-COVER-BOUNDARY` | Cover | `P-S1WALK` | Coverage | 遍历完成与 `response.ready` 等待 | 等待事件、层级边界 | `COV-BOUNDARY` / `CASE-BOUNDARY` | 分箱命中（按等待条件采样） |
| P2 | `FC-PERF` | `CK-PERF` | Cover | `P-PERF` | Coverage | 事务/背压事件 | `perf` 输出 | `COV-PERF` / `CASE-PERF` | 事件分箱命中 |

### Coverage Summary

| Coverage ID | 目标行为 | 观察事件 | 重要取值 / 分箱 | 依赖 / 交叉 | 非法 / 忽略条件 | 有效性保护 | 关闭标准 | 状态 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `COV-NORMAL` | 正常翻译与响应 | `response` 握手完成且检查通过 | 一阶段/命中/G 阶段/故障 | 翻译类型 x 层级 | flush 期间不采样 | 参考模型一致 | 各正常分箱命中 | Planned |
| `COV-BOUNDARY` | 背压与层级边界 | `response.valid` 且 `response.ready` 为低的等待拍 | 等待/层级 0-3 | 等待 x 层级 | 无有效事务不采样 | 等待条件成立即采样 | 等待与层级分箱命中 | Planned |
| `COV-RECOVERY` | flush 取消与恢复 | flush 后接受新请求且无旧响应 | sfence/各 CSR changed | 恢复类型 x 在途历史 | reset 与 flush 区分 | 取消检查通过 | 各恢复分箱命中 | Planned |
| `COV-CONFIG` | 位图/PBMT 配置 | 位图请求-响应事件 | BME=1/CMODE=0、PBMT 使能 | 配置 x 结果 | 配置关闭时不采样 | `cf` 检查通过 | 配置分箱命中 | Planned |
| `COV-PERF` | 性能事件 | `perf` 寄存输出 | 7 个事件索引 | 事件 x 事务 | 复位期间不采样 | 事件定义确认 | 事件分箱命中 | Planned |

## 形式化属性契约

### 契约边界与执行条件

| 项目 | 约束或定义 | 依据 / 状态 |
| --- | --- | --- |
| 时钟与复位 | `control.clock` 上升沿采样；`control.reset` 高有效异步复位 | `E-RTL-12` |
| X 态与未知值 | 采样前输入为已知值，PTE 与响应不含 X | `OPEN-SIM-01` |
| 公平性与等待界限 | 单事务无仲裁；外部往返时延无上界 | `OPEN-ENV-01` |
| Harness 边界 | 绑定 `request`/`response`/`flush.sfence`/`csr.*` 与各对端接口 | `E-RTL-01` |

### 属性实现状态

| CK | 类型 | 契约 | 当前实现 | 属性状态 | 签核状态 |
| --- | --- | --- | --- | --- | --- |
| `CK-API-INPUT` | Assume | `request.valid` 时载荷稳定 | 未实现 | Planned | OPEN |
| `CK-REQ-ACCEPT` | Assert | 仅 valid&ready 同拍接受 | 未实现 | Planned | OPEN |
| `CK-S1-WALK` | Assert | 叶节点翻译与故障符合参考模型 | 未实现 | Planned | OPEN |
| `CK-S1-HIT` | Assert | 命中旁路条目用于响应 | 未实现 | Planned | OPEN |
| `CK-GWALK` | Assert | G 阶段合并与 `gpf`/`gaf` 正确 | 未实现 | Planned | OPEN |
| `CK-LLPTW` | Assert | `llptw` 仅在条件满足时有效 | 未实现 | Planned | OPEN |
| `CK-BITMAP` | Assert | `cf` 正确合并 | 未实现 | Planned | OPEN |
| `CK-PMP` | Assert | 访问故障正确置位 | 未实现 | Planned | OPEN |
| `CK-RESP-RESULT` | Assert | 响应载荷保持且分类正确 | 未实现 | Planned | OPEN |
| `CK-REFILL` | Assert | refill 与上下文一致 | 未实现 | Planned | OPEN |
| `CK-FLUSH` | Assert | flush 取消且可恢复 | 未实现 | Planned | OPEN |
| `CK-COVER-BOUNDARY` | Cover | 背压与层级边界可达 | 未实现 | Planned | OPEN |
| `CK-PERF` | Cover | 性能事件可达 | 未实现 | Planned | OPEN |

### Assume

CK-API-INPUT：`request.valid` 有效期间 `request` 载荷保持稳定；采样时输入不含 X/Z；`memory.response`、`pmp.response`、`hptw.response`、`bitmap.response` 按各自协议返回且数据有效。

### Assert

CK-REQ-ACCEPT：仅在 `request.valid` 与 `request.ready` 同拍时接受事务。CK-S1-WALK/CK-GWALK/CK-S1-HIT：对已知页表输入，`response` 的物理页号、权限与故障标志等于参考模型。CK-RESP-RESULT：`response.valid` 且 `response.ready` 为低时载荷保持。CK-FLUSH：flush 后不产生旧事务响应且恢复接受。

### Cover

CK-COVER-BOUNDARY：在 `response.valid` 且 `response.ready` 为低的等待拍采样，覆盖等待与层级 0-3 组合。CK-PERF：覆盖 7 个性能事件索引。均未运行。

## Sign-off 与开放项

### 开放项

| ID | 缺口或问题 | 影响 | 关闭动作与所需证据 | 状态 |
| --- | --- | --- | --- | --- |
| `OPEN-MODE-01` | `satp`/`hgatp.mode` 仅见 4'h8/4'h9 分支，其余模式到 Sv39/Sv48/Sv57 的完整映射未经独立证实 | 行为/边界 | 对照架构手册与上层配置确认编码 | Open |
| `OPEN-ENV-01` | 存储器/PMP/HPTW/位图响应的时序与数据有效性依赖对端，RTL 未自证 | 行为/时序 | 结合对端协议与集成约束复核 | Open |
| `OPEN-RESET-01` | 部分寄存器无显式复位值，仅 RANDOMIZE_REG_INIT 初始化 | 复位/恢复 | 明确仿真初始化策略并复核 | Open |
| `OPEN-PERF-01` | 7 个性能事件到索引的语义由信号名推断，未文档化 | 可观测性 | 对照性能定义确认映射 | Open |
| `OPEN-CTRL-01` | CIRCT 展开的控制由大量内部 wire 组合，行为级完成条件无法用单一确定性赋值事实表达 | 行为/时序 | 以事务级复核与仿真补充确认 | Open |
| `OPEN-SIM-01` | 未运行仿真、综合、回归、断言编译、formal 或 coverage | 全部验证 | 运行并保存工件 | Open |

### 签核状态

| 项目 | 状态 | 依据 |
| --- | --- | --- |
| I/O mapping | Pass | 附录 A / `E-RTL-01` |
| Testplan | Review | `FC-*` / `CK-*` 追溯 |
| Formal / assertion | Unrun | `OPEN-SIM-01` |
| Regression / coverage | Unrun | `OPEN-SIM-01` |
| 当前文档状态 | Draft | `OPEN-SIM-01` |

## 附录 A：I/O 定义与接口约束

| IO-ID | 正文逻辑接口 | 源字段 / 端口分组 | 定义位置 | 方向 / 位宽 | 配置状态 | 精确 RTL I/O | 协议 / 对端 | 证据 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `IO-000` | `control.clock` | control | `inputs/PTW/PTW.sv:47` | `I/1` | Generated | `clock` | 时钟 | `E-RTL-PORTS` |
| `IO-001` | `control.reset` | control | `inputs/PTW/PTW.sv:48` | `I/1` | Generated | `reset` | 复位，高有效异步 | `E-RTL-PORTS` |
| `IO-002` | `flush.sfence` | flush | `inputs/PTW/PTW.sv:49` | `I/1` | Generated | `io_sfence_valid` | 取消在途遍历 | `E-RTL-PORTS` |
| `IO-003` | `csr.satp` | csr.satp.mode | `inputs/PTW/PTW.sv:50` | `I/4` | Generated | `io_csr_satp_mode` | 实时配置 | `E-RTL-PORTS` |
| `IO-004` | `csr.satp` | csr.satp.asid | `inputs/PTW/PTW.sv:51` | `I/16` | Generated | `io_csr_satp_asid` | 实时配置 | `E-RTL-PORTS` |
| `IO-005` | `csr.satp` | csr.satp.ppn | `inputs/PTW/PTW.sv:52` | `I/44` | Generated | `io_csr_satp_ppn` | 实时配置 | `E-RTL-PORTS` |
| `IO-006` | `csr.satp` | csr.satp.changed | `inputs/PTW/PTW.sv:53` | `I/1` | Generated | `io_csr_satp_changed` | 变化触发 flush | `E-RTL-PORTS` |
| `IO-007` | `csr.vsatp` | csr.vsatp.mode | `inputs/PTW/PTW.sv:54` | `I/4` | Generated | `io_csr_vsatp_mode` | 实时配置 | `E-RTL-PORTS` |
| `IO-008` | `csr.vsatp` | csr.vsatp.asid | `inputs/PTW/PTW.sv:55` | `I/16` | Generated | `io_csr_vsatp_asid` | 实时配置 | `E-RTL-PORTS` |
| `IO-009` | `csr.vsatp` | csr.vsatp.ppn | `inputs/PTW/PTW.sv:56` | `I/44` | Generated | `io_csr_vsatp_ppn` | 实时配置 | `E-RTL-PORTS` |
| `IO-010` | `csr.vsatp` | csr.vsatp.changed | `inputs/PTW/PTW.sv:57` | `I/1` | Generated | `io_csr_vsatp_changed` | 变化触发 flush | `E-RTL-PORTS` |
| `IO-011` | `csr.hgatp` | csr.hgatp.mode | `inputs/PTW/PTW.sv:58` | `I/4` | Generated | `io_csr_hgatp_mode` | 实时配置 | `E-RTL-PORTS` |
| `IO-012` | `csr.hgatp` | csr.hgatp.vmid | `inputs/PTW/PTW.sv:59` | `I/16` | Generated | `io_csr_hgatp_vmid` | 实时配置 | `E-RTL-PORTS` |
| `IO-013` | `csr.hgatp` | csr.hgatp.changed | `inputs/PTW/PTW.sv:60` | `I/1` | Generated | `io_csr_hgatp_changed` | 变化触发 flush | `E-RTL-PORTS` |
| `IO-014` | `csr.mbmc` | csr.mbmc.bme | `inputs/PTW/PTW.sv:61` | `I/1` | Generated | `io_csr_mbmc_BME` | 实时配置 | `E-RTL-PORTS` |
| `IO-015` | `csr.mbmc` | csr.mbmc.cmode | `inputs/PTW/PTW.sv:62` | `I/1` | Generated | `io_csr_mbmc_CMODE` | 实时配置 | `E-RTL-PORTS` |
| `IO-016` | `csr.priv` | csr.priv.virt_changed | `inputs/PTW/PTW.sv:63` | `I/1` | Generated | `io_csr_priv_virt_changed` | 变化触发 flush | `E-RTL-PORTS` |
| `IO-017` | `csr.pbmt` | csr.pbmt.m | `inputs/PTW/PTW.sv:64` | `I/1` | Generated | `io_csr_mPBMTE` | 实时配置 | `E-RTL-PORTS` |
| `IO-018` | `csr.pbmt` | csr.pbmt.h | `inputs/PTW/PTW.sv:65` | `I/1` | Generated | `io_csr_hPBMTE` | 实时配置 | `E-RTL-PORTS` |
| `IO-019` | `response` | response.ready | `inputs/PTW/PTW.sv:66` | `O/1` | Generated | `io_req_ready` | 上游请求 ready | `E-RTL-PORTS` |
| `IO-020` | `request` | request.valid | `inputs/PTW/PTW.sv:67` | `I/1` | Generated | `io_req_valid` | 上游请求 valid | `E-RTL-PORTS` |
| `IO-021` | `request` | request.req_info.vpn | `inputs/PTW/PTW.sv:68` | `I/38` | Generated | `io_req_bits_req_info_vpn` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-022` | `request` | request.req_info.s2xlate | `inputs/PTW/PTW.sv:69` | `I/2` | Generated | `io_req_bits_req_info_s2xlate` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-023` | `request` | request.req_info.source | `inputs/PTW/PTW.sv:70` | `I/2` | Generated | `io_req_bits_req_info_source` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-024` | `request` | request.l3Hit | `inputs/PTW/PTW.sv:71` | `I/1` | Generated | `io_req_bits_l3Hit` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-025` | `request` | request.l2Hit | `inputs/PTW/PTW.sv:72` | `I/1` | Generated | `io_req_bits_l2Hit` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-026` | `request` | request.ppn | `inputs/PTW/PTW.sv:73` | `I/44` | Generated | `io_req_bits_ppn` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-027` | `request` | request.stage1Hit | `inputs/PTW/PTW.sv:74` | `I/1` | Generated | `io_req_bits_stage1Hit` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-028` | `request` | request.s1_entry_0.tag | `inputs/PTW/PTW.sv:75` | `I/35` | Generated | `io_req_bits_stage1_entry_0_tag` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-029` | `request` | request.s1_entry_0.asid | `inputs/PTW/PTW.sv:76` | `I/16` | Generated | `io_req_bits_stage1_entry_0_asid` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-030` | `request` | request.s1_entry_0.vmid | `inputs/PTW/PTW.sv:77` | `I/14` | Generated | `io_req_bits_stage1_entry_0_vmid` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-031` | `request` | request.s1_entry_0.n | `inputs/PTW/PTW.sv:78` | `I/1` | Generated | `io_req_bits_stage1_entry_0_n` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-032` | `request` | request.s1_entry_0.pbmt | `inputs/PTW/PTW.sv:79` | `I/2` | Generated | `io_req_bits_stage1_entry_0_pbmt` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-033` | `request` | request.s1_entry_0.perm_d | `inputs/PTW/PTW.sv:80` | `I/1` | Generated | `io_req_bits_stage1_entry_0_perm_d` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-034` | `request` | request.s1_entry_0.perm_a | `inputs/PTW/PTW.sv:81` | `I/1` | Generated | `io_req_bits_stage1_entry_0_perm_a` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-035` | `request` | request.s1_entry_0.perm_g | `inputs/PTW/PTW.sv:82` | `I/1` | Generated | `io_req_bits_stage1_entry_0_perm_g` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-036` | `request` | request.s1_entry_0.perm_u | `inputs/PTW/PTW.sv:83` | `I/1` | Generated | `io_req_bits_stage1_entry_0_perm_u` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-037` | `request` | request.s1_entry_0.perm_x | `inputs/PTW/PTW.sv:84` | `I/1` | Generated | `io_req_bits_stage1_entry_0_perm_x` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-038` | `request` | request.s1_entry_0.perm_w | `inputs/PTW/PTW.sv:85` | `I/1` | Generated | `io_req_bits_stage1_entry_0_perm_w` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-039` | `request` | request.s1_entry_0.perm_r | `inputs/PTW/PTW.sv:86` | `I/1` | Generated | `io_req_bits_stage1_entry_0_perm_r` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-040` | `request` | request.s1_entry_0.level | `inputs/PTW/PTW.sv:87` | `I/2` | Generated | `io_req_bits_stage1_entry_0_level` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-041` | `request` | request.s1_entry_0.v | `inputs/PTW/PTW.sv:88` | `I/1` | Generated | `io_req_bits_stage1_entry_0_v` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-042` | `request` | request.s1_entry_0.ppn | `inputs/PTW/PTW.sv:89` | `I/41` | Generated | `io_req_bits_stage1_entry_0_ppn` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-043` | `request` | request.s1_entry_0.ppn_low | `inputs/PTW/PTW.sv:90` | `I/3` | Generated | `io_req_bits_stage1_entry_0_ppn_low` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-044` | `request` | request.s1_entry_0.pf | `inputs/PTW/PTW.sv:91` | `I/1` | Generated | `io_req_bits_stage1_entry_0_pf` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-045` | `request` | request.s1_entry_0.cf | `inputs/PTW/PTW.sv:92` | `I/1` | Generated | `io_req_bits_stage1_entry_0_cf` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-046` | `request` | request.s1_entry_1.tag | `inputs/PTW/PTW.sv:93` | `I/35` | Generated | `io_req_bits_stage1_entry_1_tag` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-047` | `request` | request.s1_entry_1.asid | `inputs/PTW/PTW.sv:94` | `I/16` | Generated | `io_req_bits_stage1_entry_1_asid` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-048` | `request` | request.s1_entry_1.vmid | `inputs/PTW/PTW.sv:95` | `I/14` | Generated | `io_req_bits_stage1_entry_1_vmid` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-049` | `request` | request.s1_entry_1.n | `inputs/PTW/PTW.sv:96` | `I/1` | Generated | `io_req_bits_stage1_entry_1_n` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-050` | `request` | request.s1_entry_1.pbmt | `inputs/PTW/PTW.sv:97` | `I/2` | Generated | `io_req_bits_stage1_entry_1_pbmt` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-051` | `request` | request.s1_entry_1.perm_d | `inputs/PTW/PTW.sv:98` | `I/1` | Generated | `io_req_bits_stage1_entry_1_perm_d` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-052` | `request` | request.s1_entry_1.perm_a | `inputs/PTW/PTW.sv:99` | `I/1` | Generated | `io_req_bits_stage1_entry_1_perm_a` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-053` | `request` | request.s1_entry_1.perm_g | `inputs/PTW/PTW.sv:100` | `I/1` | Generated | `io_req_bits_stage1_entry_1_perm_g` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-054` | `request` | request.s1_entry_1.perm_u | `inputs/PTW/PTW.sv:101` | `I/1` | Generated | `io_req_bits_stage1_entry_1_perm_u` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-055` | `request` | request.s1_entry_1.perm_x | `inputs/PTW/PTW.sv:102` | `I/1` | Generated | `io_req_bits_stage1_entry_1_perm_x` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-056` | `request` | request.s1_entry_1.perm_w | `inputs/PTW/PTW.sv:103` | `I/1` | Generated | `io_req_bits_stage1_entry_1_perm_w` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-057` | `request` | request.s1_entry_1.perm_r | `inputs/PTW/PTW.sv:104` | `I/1` | Generated | `io_req_bits_stage1_entry_1_perm_r` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-058` | `request` | request.s1_entry_1.level | `inputs/PTW/PTW.sv:105` | `I/2` | Generated | `io_req_bits_stage1_entry_1_level` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-059` | `request` | request.s1_entry_1.v | `inputs/PTW/PTW.sv:106` | `I/1` | Generated | `io_req_bits_stage1_entry_1_v` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-060` | `request` | request.s1_entry_1.ppn | `inputs/PTW/PTW.sv:107` | `I/41` | Generated | `io_req_bits_stage1_entry_1_ppn` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-061` | `request` | request.s1_entry_1.ppn_low | `inputs/PTW/PTW.sv:108` | `I/3` | Generated | `io_req_bits_stage1_entry_1_ppn_low` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-062` | `request` | request.s1_entry_1.pf | `inputs/PTW/PTW.sv:109` | `I/1` | Generated | `io_req_bits_stage1_entry_1_pf` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-063` | `request` | request.s1_entry_1.cf | `inputs/PTW/PTW.sv:110` | `I/1` | Generated | `io_req_bits_stage1_entry_1_cf` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-064` | `request` | request.s1_entry_2.tag | `inputs/PTW/PTW.sv:111` | `I/35` | Generated | `io_req_bits_stage1_entry_2_tag` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-065` | `request` | request.s1_entry_2.asid | `inputs/PTW/PTW.sv:112` | `I/16` | Generated | `io_req_bits_stage1_entry_2_asid` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-066` | `request` | request.s1_entry_2.vmid | `inputs/PTW/PTW.sv:113` | `I/14` | Generated | `io_req_bits_stage1_entry_2_vmid` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-067` | `request` | request.s1_entry_2.n | `inputs/PTW/PTW.sv:114` | `I/1` | Generated | `io_req_bits_stage1_entry_2_n` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-068` | `request` | request.s1_entry_2.pbmt | `inputs/PTW/PTW.sv:115` | `I/2` | Generated | `io_req_bits_stage1_entry_2_pbmt` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-069` | `request` | request.s1_entry_2.perm_d | `inputs/PTW/PTW.sv:116` | `I/1` | Generated | `io_req_bits_stage1_entry_2_perm_d` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-070` | `request` | request.s1_entry_2.perm_a | `inputs/PTW/PTW.sv:117` | `I/1` | Generated | `io_req_bits_stage1_entry_2_perm_a` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-071` | `request` | request.s1_entry_2.perm_g | `inputs/PTW/PTW.sv:118` | `I/1` | Generated | `io_req_bits_stage1_entry_2_perm_g` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-072` | `request` | request.s1_entry_2.perm_u | `inputs/PTW/PTW.sv:119` | `I/1` | Generated | `io_req_bits_stage1_entry_2_perm_u` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-073` | `request` | request.s1_entry_2.perm_x | `inputs/PTW/PTW.sv:120` | `I/1` | Generated | `io_req_bits_stage1_entry_2_perm_x` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-074` | `request` | request.s1_entry_2.perm_w | `inputs/PTW/PTW.sv:121` | `I/1` | Generated | `io_req_bits_stage1_entry_2_perm_w` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-075` | `request` | request.s1_entry_2.perm_r | `inputs/PTW/PTW.sv:122` | `I/1` | Generated | `io_req_bits_stage1_entry_2_perm_r` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-076` | `request` | request.s1_entry_2.level | `inputs/PTW/PTW.sv:123` | `I/2` | Generated | `io_req_bits_stage1_entry_2_level` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-077` | `request` | request.s1_entry_2.v | `inputs/PTW/PTW.sv:124` | `I/1` | Generated | `io_req_bits_stage1_entry_2_v` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-078` | `request` | request.s1_entry_2.ppn | `inputs/PTW/PTW.sv:125` | `I/41` | Generated | `io_req_bits_stage1_entry_2_ppn` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-079` | `request` | request.s1_entry_2.ppn_low | `inputs/PTW/PTW.sv:126` | `I/3` | Generated | `io_req_bits_stage1_entry_2_ppn_low` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-080` | `request` | request.s1_entry_2.pf | `inputs/PTW/PTW.sv:127` | `I/1` | Generated | `io_req_bits_stage1_entry_2_pf` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-081` | `request` | request.s1_entry_2.cf | `inputs/PTW/PTW.sv:128` | `I/1` | Generated | `io_req_bits_stage1_entry_2_cf` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-082` | `request` | request.s1_entry_3.tag | `inputs/PTW/PTW.sv:129` | `I/35` | Generated | `io_req_bits_stage1_entry_3_tag` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-083` | `request` | request.s1_entry_3.asid | `inputs/PTW/PTW.sv:130` | `I/16` | Generated | `io_req_bits_stage1_entry_3_asid` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-084` | `request` | request.s1_entry_3.vmid | `inputs/PTW/PTW.sv:131` | `I/14` | Generated | `io_req_bits_stage1_entry_3_vmid` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-085` | `request` | request.s1_entry_3.n | `inputs/PTW/PTW.sv:132` | `I/1` | Generated | `io_req_bits_stage1_entry_3_n` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-086` | `request` | request.s1_entry_3.pbmt | `inputs/PTW/PTW.sv:133` | `I/2` | Generated | `io_req_bits_stage1_entry_3_pbmt` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-087` | `request` | request.s1_entry_3.perm_d | `inputs/PTW/PTW.sv:134` | `I/1` | Generated | `io_req_bits_stage1_entry_3_perm_d` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-088` | `request` | request.s1_entry_3.perm_a | `inputs/PTW/PTW.sv:135` | `I/1` | Generated | `io_req_bits_stage1_entry_3_perm_a` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-089` | `request` | request.s1_entry_3.perm_g | `inputs/PTW/PTW.sv:136` | `I/1` | Generated | `io_req_bits_stage1_entry_3_perm_g` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-090` | `request` | request.s1_entry_3.perm_u | `inputs/PTW/PTW.sv:137` | `I/1` | Generated | `io_req_bits_stage1_entry_3_perm_u` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-091` | `request` | request.s1_entry_3.perm_x | `inputs/PTW/PTW.sv:138` | `I/1` | Generated | `io_req_bits_stage1_entry_3_perm_x` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-092` | `request` | request.s1_entry_3.perm_w | `inputs/PTW/PTW.sv:139` | `I/1` | Generated | `io_req_bits_stage1_entry_3_perm_w` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-093` | `request` | request.s1_entry_3.perm_r | `inputs/PTW/PTW.sv:140` | `I/1` | Generated | `io_req_bits_stage1_entry_3_perm_r` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-094` | `request` | request.s1_entry_3.level | `inputs/PTW/PTW.sv:141` | `I/2` | Generated | `io_req_bits_stage1_entry_3_level` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-095` | `request` | request.s1_entry_3.v | `inputs/PTW/PTW.sv:142` | `I/1` | Generated | `io_req_bits_stage1_entry_3_v` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-096` | `request` | request.s1_entry_3.ppn | `inputs/PTW/PTW.sv:143` | `I/41` | Generated | `io_req_bits_stage1_entry_3_ppn` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-097` | `request` | request.s1_entry_3.ppn_low | `inputs/PTW/PTW.sv:144` | `I/3` | Generated | `io_req_bits_stage1_entry_3_ppn_low` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-098` | `request` | request.s1_entry_3.pf | `inputs/PTW/PTW.sv:145` | `I/1` | Generated | `io_req_bits_stage1_entry_3_pf` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-099` | `request` | request.s1_entry_3.cf | `inputs/PTW/PTW.sv:146` | `I/1` | Generated | `io_req_bits_stage1_entry_3_cf` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-100` | `request` | request.s1_entry_4.tag | `inputs/PTW/PTW.sv:147` | `I/35` | Generated | `io_req_bits_stage1_entry_4_tag` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-101` | `request` | request.s1_entry_4.asid | `inputs/PTW/PTW.sv:148` | `I/16` | Generated | `io_req_bits_stage1_entry_4_asid` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-102` | `request` | request.s1_entry_4.vmid | `inputs/PTW/PTW.sv:149` | `I/14` | Generated | `io_req_bits_stage1_entry_4_vmid` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-103` | `request` | request.s1_entry_4.n | `inputs/PTW/PTW.sv:150` | `I/1` | Generated | `io_req_bits_stage1_entry_4_n` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-104` | `request` | request.s1_entry_4.pbmt | `inputs/PTW/PTW.sv:151` | `I/2` | Generated | `io_req_bits_stage1_entry_4_pbmt` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-105` | `request` | request.s1_entry_4.perm_d | `inputs/PTW/PTW.sv:152` | `I/1` | Generated | `io_req_bits_stage1_entry_4_perm_d` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-106` | `request` | request.s1_entry_4.perm_a | `inputs/PTW/PTW.sv:153` | `I/1` | Generated | `io_req_bits_stage1_entry_4_perm_a` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-107` | `request` | request.s1_entry_4.perm_g | `inputs/PTW/PTW.sv:154` | `I/1` | Generated | `io_req_bits_stage1_entry_4_perm_g` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-108` | `request` | request.s1_entry_4.perm_u | `inputs/PTW/PTW.sv:155` | `I/1` | Generated | `io_req_bits_stage1_entry_4_perm_u` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-109` | `request` | request.s1_entry_4.perm_x | `inputs/PTW/PTW.sv:156` | `I/1` | Generated | `io_req_bits_stage1_entry_4_perm_x` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-110` | `request` | request.s1_entry_4.perm_w | `inputs/PTW/PTW.sv:157` | `I/1` | Generated | `io_req_bits_stage1_entry_4_perm_w` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-111` | `request` | request.s1_entry_4.perm_r | `inputs/PTW/PTW.sv:158` | `I/1` | Generated | `io_req_bits_stage1_entry_4_perm_r` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-112` | `request` | request.s1_entry_4.level | `inputs/PTW/PTW.sv:159` | `I/2` | Generated | `io_req_bits_stage1_entry_4_level` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-113` | `request` | request.s1_entry_4.v | `inputs/PTW/PTW.sv:160` | `I/1` | Generated | `io_req_bits_stage1_entry_4_v` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-114` | `request` | request.s1_entry_4.ppn | `inputs/PTW/PTW.sv:161` | `I/41` | Generated | `io_req_bits_stage1_entry_4_ppn` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-115` | `request` | request.s1_entry_4.ppn_low | `inputs/PTW/PTW.sv:162` | `I/3` | Generated | `io_req_bits_stage1_entry_4_ppn_low` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-116` | `request` | request.s1_entry_4.pf | `inputs/PTW/PTW.sv:163` | `I/1` | Generated | `io_req_bits_stage1_entry_4_pf` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-117` | `request` | request.s1_entry_4.cf | `inputs/PTW/PTW.sv:164` | `I/1` | Generated | `io_req_bits_stage1_entry_4_cf` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-118` | `request` | request.s1_entry_5.tag | `inputs/PTW/PTW.sv:165` | `I/35` | Generated | `io_req_bits_stage1_entry_5_tag` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-119` | `request` | request.s1_entry_5.asid | `inputs/PTW/PTW.sv:166` | `I/16` | Generated | `io_req_bits_stage1_entry_5_asid` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-120` | `request` | request.s1_entry_5.vmid | `inputs/PTW/PTW.sv:167` | `I/14` | Generated | `io_req_bits_stage1_entry_5_vmid` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-121` | `request` | request.s1_entry_5.n | `inputs/PTW/PTW.sv:168` | `I/1` | Generated | `io_req_bits_stage1_entry_5_n` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-122` | `request` | request.s1_entry_5.pbmt | `inputs/PTW/PTW.sv:169` | `I/2` | Generated | `io_req_bits_stage1_entry_5_pbmt` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-123` | `request` | request.s1_entry_5.perm_d | `inputs/PTW/PTW.sv:170` | `I/1` | Generated | `io_req_bits_stage1_entry_5_perm_d` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-124` | `request` | request.s1_entry_5.perm_a | `inputs/PTW/PTW.sv:171` | `I/1` | Generated | `io_req_bits_stage1_entry_5_perm_a` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-125` | `request` | request.s1_entry_5.perm_g | `inputs/PTW/PTW.sv:172` | `I/1` | Generated | `io_req_bits_stage1_entry_5_perm_g` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-126` | `request` | request.s1_entry_5.perm_u | `inputs/PTW/PTW.sv:173` | `I/1` | Generated | `io_req_bits_stage1_entry_5_perm_u` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-127` | `request` | request.s1_entry_5.perm_x | `inputs/PTW/PTW.sv:174` | `I/1` | Generated | `io_req_bits_stage1_entry_5_perm_x` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-128` | `request` | request.s1_entry_5.perm_w | `inputs/PTW/PTW.sv:175` | `I/1` | Generated | `io_req_bits_stage1_entry_5_perm_w` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-129` | `request` | request.s1_entry_5.perm_r | `inputs/PTW/PTW.sv:176` | `I/1` | Generated | `io_req_bits_stage1_entry_5_perm_r` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-130` | `request` | request.s1_entry_5.level | `inputs/PTW/PTW.sv:177` | `I/2` | Generated | `io_req_bits_stage1_entry_5_level` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-131` | `request` | request.s1_entry_5.v | `inputs/PTW/PTW.sv:178` | `I/1` | Generated | `io_req_bits_stage1_entry_5_v` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-132` | `request` | request.s1_entry_5.ppn | `inputs/PTW/PTW.sv:179` | `I/41` | Generated | `io_req_bits_stage1_entry_5_ppn` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-133` | `request` | request.s1_entry_5.ppn_low | `inputs/PTW/PTW.sv:180` | `I/3` | Generated | `io_req_bits_stage1_entry_5_ppn_low` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-134` | `request` | request.s1_entry_5.pf | `inputs/PTW/PTW.sv:181` | `I/1` | Generated | `io_req_bits_stage1_entry_5_pf` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-135` | `request` | request.s1_entry_5.cf | `inputs/PTW/PTW.sv:182` | `I/1` | Generated | `io_req_bits_stage1_entry_5_cf` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-136` | `request` | request.s1_entry_6.tag | `inputs/PTW/PTW.sv:183` | `I/35` | Generated | `io_req_bits_stage1_entry_6_tag` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-137` | `request` | request.s1_entry_6.asid | `inputs/PTW/PTW.sv:184` | `I/16` | Generated | `io_req_bits_stage1_entry_6_asid` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-138` | `request` | request.s1_entry_6.vmid | `inputs/PTW/PTW.sv:185` | `I/14` | Generated | `io_req_bits_stage1_entry_6_vmid` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-139` | `request` | request.s1_entry_6.n | `inputs/PTW/PTW.sv:186` | `I/1` | Generated | `io_req_bits_stage1_entry_6_n` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-140` | `request` | request.s1_entry_6.pbmt | `inputs/PTW/PTW.sv:187` | `I/2` | Generated | `io_req_bits_stage1_entry_6_pbmt` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-141` | `request` | request.s1_entry_6.perm_d | `inputs/PTW/PTW.sv:188` | `I/1` | Generated | `io_req_bits_stage1_entry_6_perm_d` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-142` | `request` | request.s1_entry_6.perm_a | `inputs/PTW/PTW.sv:189` | `I/1` | Generated | `io_req_bits_stage1_entry_6_perm_a` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-143` | `request` | request.s1_entry_6.perm_g | `inputs/PTW/PTW.sv:190` | `I/1` | Generated | `io_req_bits_stage1_entry_6_perm_g` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-144` | `request` | request.s1_entry_6.perm_u | `inputs/PTW/PTW.sv:191` | `I/1` | Generated | `io_req_bits_stage1_entry_6_perm_u` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-145` | `request` | request.s1_entry_6.perm_x | `inputs/PTW/PTW.sv:192` | `I/1` | Generated | `io_req_bits_stage1_entry_6_perm_x` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-146` | `request` | request.s1_entry_6.perm_w | `inputs/PTW/PTW.sv:193` | `I/1` | Generated | `io_req_bits_stage1_entry_6_perm_w` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-147` | `request` | request.s1_entry_6.perm_r | `inputs/PTW/PTW.sv:194` | `I/1` | Generated | `io_req_bits_stage1_entry_6_perm_r` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-148` | `request` | request.s1_entry_6.level | `inputs/PTW/PTW.sv:195` | `I/2` | Generated | `io_req_bits_stage1_entry_6_level` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-149` | `request` | request.s1_entry_6.v | `inputs/PTW/PTW.sv:196` | `I/1` | Generated | `io_req_bits_stage1_entry_6_v` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-150` | `request` | request.s1_entry_6.ppn | `inputs/PTW/PTW.sv:197` | `I/41` | Generated | `io_req_bits_stage1_entry_6_ppn` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-151` | `request` | request.s1_entry_6.ppn_low | `inputs/PTW/PTW.sv:198` | `I/3` | Generated | `io_req_bits_stage1_entry_6_ppn_low` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-152` | `request` | request.s1_entry_6.pf | `inputs/PTW/PTW.sv:199` | `I/1` | Generated | `io_req_bits_stage1_entry_6_pf` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-153` | `request` | request.s1_entry_6.cf | `inputs/PTW/PTW.sv:200` | `I/1` | Generated | `io_req_bits_stage1_entry_6_cf` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-154` | `request` | request.s1_entry_7.tag | `inputs/PTW/PTW.sv:201` | `I/35` | Generated | `io_req_bits_stage1_entry_7_tag` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-155` | `request` | request.s1_entry_7.asid | `inputs/PTW/PTW.sv:202` | `I/16` | Generated | `io_req_bits_stage1_entry_7_asid` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-156` | `request` | request.s1_entry_7.vmid | `inputs/PTW/PTW.sv:203` | `I/14` | Generated | `io_req_bits_stage1_entry_7_vmid` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-157` | `request` | request.s1_entry_7.n | `inputs/PTW/PTW.sv:204` | `I/1` | Generated | `io_req_bits_stage1_entry_7_n` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-158` | `request` | request.s1_entry_7.pbmt | `inputs/PTW/PTW.sv:205` | `I/2` | Generated | `io_req_bits_stage1_entry_7_pbmt` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-159` | `request` | request.s1_entry_7.perm_d | `inputs/PTW/PTW.sv:206` | `I/1` | Generated | `io_req_bits_stage1_entry_7_perm_d` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-160` | `request` | request.s1_entry_7.perm_a | `inputs/PTW/PTW.sv:207` | `I/1` | Generated | `io_req_bits_stage1_entry_7_perm_a` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-161` | `request` | request.s1_entry_7.perm_g | `inputs/PTW/PTW.sv:208` | `I/1` | Generated | `io_req_bits_stage1_entry_7_perm_g` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-162` | `request` | request.s1_entry_7.perm_u | `inputs/PTW/PTW.sv:209` | `I/1` | Generated | `io_req_bits_stage1_entry_7_perm_u` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-163` | `request` | request.s1_entry_7.perm_x | `inputs/PTW/PTW.sv:210` | `I/1` | Generated | `io_req_bits_stage1_entry_7_perm_x` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-164` | `request` | request.s1_entry_7.perm_w | `inputs/PTW/PTW.sv:211` | `I/1` | Generated | `io_req_bits_stage1_entry_7_perm_w` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-165` | `request` | request.s1_entry_7.perm_r | `inputs/PTW/PTW.sv:212` | `I/1` | Generated | `io_req_bits_stage1_entry_7_perm_r` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-166` | `request` | request.s1_entry_7.level | `inputs/PTW/PTW.sv:213` | `I/2` | Generated | `io_req_bits_stage1_entry_7_level` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-167` | `request` | request.s1_entry_7.v | `inputs/PTW/PTW.sv:214` | `I/1` | Generated | `io_req_bits_stage1_entry_7_v` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-168` | `request` | request.s1_entry_7.ppn | `inputs/PTW/PTW.sv:215` | `I/41` | Generated | `io_req_bits_stage1_entry_7_ppn` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-169` | `request` | request.s1_entry_7.ppn_low | `inputs/PTW/PTW.sv:216` | `I/3` | Generated | `io_req_bits_stage1_entry_7_ppn_low` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-170` | `request` | request.s1_entry_7.pf | `inputs/PTW/PTW.sv:217` | `I/1` | Generated | `io_req_bits_stage1_entry_7_pf` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-171` | `request` | request.s1_entry_7.cf | `inputs/PTW/PTW.sv:218` | `I/1` | Generated | `io_req_bits_stage1_entry_7_cf` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-172` | `request` | request.s1_pteidx_0 | `inputs/PTW/PTW.sv:219` | `I/1` | Generated | `io_req_bits_stage1_pteidx_0` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-173` | `request` | request.s1_pteidx_1 | `inputs/PTW/PTW.sv:220` | `I/1` | Generated | `io_req_bits_stage1_pteidx_1` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-174` | `request` | request.s1_pteidx_2 | `inputs/PTW/PTW.sv:221` | `I/1` | Generated | `io_req_bits_stage1_pteidx_2` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-175` | `request` | request.s1_pteidx_3 | `inputs/PTW/PTW.sv:222` | `I/1` | Generated | `io_req_bits_stage1_pteidx_3` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-176` | `request` | request.s1_pteidx_4 | `inputs/PTW/PTW.sv:223` | `I/1` | Generated | `io_req_bits_stage1_pteidx_4` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-177` | `request` | request.s1_pteidx_5 | `inputs/PTW/PTW.sv:224` | `I/1` | Generated | `io_req_bits_stage1_pteidx_5` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-178` | `request` | request.s1_pteidx_6 | `inputs/PTW/PTW.sv:225` | `I/1` | Generated | `io_req_bits_stage1_pteidx_6` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-179` | `request` | request.s1_pteidx_7 | `inputs/PTW/PTW.sv:226` | `I/1` | Generated | `io_req_bits_stage1_pteidx_7` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-180` | `request` | request.s1_not_super | `inputs/PTW/PTW.sv:227` | `I/1` | Generated | `io_req_bits_stage1_not_super` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-181` | `request` | request.bitmap.jmp | `inputs/PTW/PTW.sv:228` | `I/1` | Generated | `io_req_bits_bitmapCheck_jmp_bitmap_check` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-182` | `request` | request.bitmap.pte | `inputs/PTW/PTW.sv:229` | `I/64` | Generated | `io_req_bits_bitmapCheck_pte` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-183` | `request` | request.bitmap.splevel | `inputs/PTW/PTW.sv:230` | `I/2` | Generated | `io_req_bits_bitmapCheck_SPlevel` | 上游请求 valid/ready | `E-RTL-PORTS` |
| `IO-184` | `response` | response.ready | `inputs/PTW/PTW.sv:231` | `I/1` | Generated | `io_resp_ready` | 上游响应 ready | `E-RTL-PORTS` |
| `IO-185` | `response` | response.valid | `inputs/PTW/PTW.sv:232` | `O/1` | Generated | `io_resp_valid` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-186` | `response` | response.source | `inputs/PTW/PTW.sv:233` | `O/2` | Generated | `io_resp_bits_source` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-187` | `response` | response.s2xlate | `inputs/PTW/PTW.sv:234` | `O/2` | Generated | `io_resp_bits_s2xlate` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-188` | `response` | response.r0.tag | `inputs/PTW/PTW.sv:235` | `O/35` | Generated | `io_resp_bits_resp_entry_0_tag` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-189` | `response` | response.r0.asid | `inputs/PTW/PTW.sv:236` | `O/16` | Generated | `io_resp_bits_resp_entry_0_asid` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-190` | `response` | response.r0.vmid | `inputs/PTW/PTW.sv:237` | `O/14` | Generated | `io_resp_bits_resp_entry_0_vmid` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-191` | `response` | response.r0.n | `inputs/PTW/PTW.sv:238` | `O/1` | Generated | `io_resp_bits_resp_entry_0_n` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-192` | `response` | response.r0.pbmt | `inputs/PTW/PTW.sv:239` | `O/2` | Generated | `io_resp_bits_resp_entry_0_pbmt` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-193` | `response` | response.r0.perm_d | `inputs/PTW/PTW.sv:240` | `O/1` | Generated | `io_resp_bits_resp_entry_0_perm_d` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-194` | `response` | response.r0.perm_a | `inputs/PTW/PTW.sv:241` | `O/1` | Generated | `io_resp_bits_resp_entry_0_perm_a` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-195` | `response` | response.r0.perm_g | `inputs/PTW/PTW.sv:242` | `O/1` | Generated | `io_resp_bits_resp_entry_0_perm_g` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-196` | `response` | response.r0.perm_u | `inputs/PTW/PTW.sv:243` | `O/1` | Generated | `io_resp_bits_resp_entry_0_perm_u` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-197` | `response` | response.r0.perm_x | `inputs/PTW/PTW.sv:244` | `O/1` | Generated | `io_resp_bits_resp_entry_0_perm_x` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-198` | `response` | response.r0.perm_w | `inputs/PTW/PTW.sv:245` | `O/1` | Generated | `io_resp_bits_resp_entry_0_perm_w` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-199` | `response` | response.r0.perm_r | `inputs/PTW/PTW.sv:246` | `O/1` | Generated | `io_resp_bits_resp_entry_0_perm_r` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-200` | `response` | response.r0.level | `inputs/PTW/PTW.sv:247` | `O/2` | Generated | `io_resp_bits_resp_entry_0_level` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-201` | `response` | response.r0.v | `inputs/PTW/PTW.sv:248` | `O/1` | Generated | `io_resp_bits_resp_entry_0_v` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-202` | `response` | response.r0.ppn | `inputs/PTW/PTW.sv:249` | `O/41` | Generated | `io_resp_bits_resp_entry_0_ppn` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-203` | `response` | response.r0.ppn_low | `inputs/PTW/PTW.sv:250` | `O/3` | Generated | `io_resp_bits_resp_entry_0_ppn_low` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-204` | `response` | response.r0.af | `inputs/PTW/PTW.sv:251` | `O/1` | Generated | `io_resp_bits_resp_entry_0_af` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-205` | `response` | response.r0.pf | `inputs/PTW/PTW.sv:252` | `O/1` | Generated | `io_resp_bits_resp_entry_0_pf` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-206` | `response` | response.r0.cf | `inputs/PTW/PTW.sv:253` | `O/1` | Generated | `io_resp_bits_resp_entry_0_cf` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-207` | `response` | response.r1.tag | `inputs/PTW/PTW.sv:254` | `O/35` | Generated | `io_resp_bits_resp_entry_1_tag` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-208` | `response` | response.r1.asid | `inputs/PTW/PTW.sv:255` | `O/16` | Generated | `io_resp_bits_resp_entry_1_asid` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-209` | `response` | response.r1.vmid | `inputs/PTW/PTW.sv:256` | `O/14` | Generated | `io_resp_bits_resp_entry_1_vmid` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-210` | `response` | response.r1.n | `inputs/PTW/PTW.sv:257` | `O/1` | Generated | `io_resp_bits_resp_entry_1_n` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-211` | `response` | response.r1.pbmt | `inputs/PTW/PTW.sv:258` | `O/2` | Generated | `io_resp_bits_resp_entry_1_pbmt` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-212` | `response` | response.r1.perm_d | `inputs/PTW/PTW.sv:259` | `O/1` | Generated | `io_resp_bits_resp_entry_1_perm_d` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-213` | `response` | response.r1.perm_a | `inputs/PTW/PTW.sv:260` | `O/1` | Generated | `io_resp_bits_resp_entry_1_perm_a` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-214` | `response` | response.r1.perm_g | `inputs/PTW/PTW.sv:261` | `O/1` | Generated | `io_resp_bits_resp_entry_1_perm_g` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-215` | `response` | response.r1.perm_u | `inputs/PTW/PTW.sv:262` | `O/1` | Generated | `io_resp_bits_resp_entry_1_perm_u` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-216` | `response` | response.r1.perm_x | `inputs/PTW/PTW.sv:263` | `O/1` | Generated | `io_resp_bits_resp_entry_1_perm_x` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-217` | `response` | response.r1.perm_w | `inputs/PTW/PTW.sv:264` | `O/1` | Generated | `io_resp_bits_resp_entry_1_perm_w` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-218` | `response` | response.r1.perm_r | `inputs/PTW/PTW.sv:265` | `O/1` | Generated | `io_resp_bits_resp_entry_1_perm_r` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-219` | `response` | response.r1.level | `inputs/PTW/PTW.sv:266` | `O/2` | Generated | `io_resp_bits_resp_entry_1_level` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-220` | `response` | response.r1.v | `inputs/PTW/PTW.sv:267` | `O/1` | Generated | `io_resp_bits_resp_entry_1_v` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-221` | `response` | response.r1.ppn | `inputs/PTW/PTW.sv:268` | `O/41` | Generated | `io_resp_bits_resp_entry_1_ppn` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-222` | `response` | response.r1.ppn_low | `inputs/PTW/PTW.sv:269` | `O/3` | Generated | `io_resp_bits_resp_entry_1_ppn_low` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-223` | `response` | response.r1.af | `inputs/PTW/PTW.sv:270` | `O/1` | Generated | `io_resp_bits_resp_entry_1_af` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-224` | `response` | response.r1.pf | `inputs/PTW/PTW.sv:271` | `O/1` | Generated | `io_resp_bits_resp_entry_1_pf` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-225` | `response` | response.r1.cf | `inputs/PTW/PTW.sv:272` | `O/1` | Generated | `io_resp_bits_resp_entry_1_cf` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-226` | `response` | response.r2.tag | `inputs/PTW/PTW.sv:273` | `O/35` | Generated | `io_resp_bits_resp_entry_2_tag` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-227` | `response` | response.r2.asid | `inputs/PTW/PTW.sv:274` | `O/16` | Generated | `io_resp_bits_resp_entry_2_asid` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-228` | `response` | response.r2.vmid | `inputs/PTW/PTW.sv:275` | `O/14` | Generated | `io_resp_bits_resp_entry_2_vmid` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-229` | `response` | response.r2.n | `inputs/PTW/PTW.sv:276` | `O/1` | Generated | `io_resp_bits_resp_entry_2_n` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-230` | `response` | response.r2.pbmt | `inputs/PTW/PTW.sv:277` | `O/2` | Generated | `io_resp_bits_resp_entry_2_pbmt` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-231` | `response` | response.r2.perm_d | `inputs/PTW/PTW.sv:278` | `O/1` | Generated | `io_resp_bits_resp_entry_2_perm_d` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-232` | `response` | response.r2.perm_a | `inputs/PTW/PTW.sv:279` | `O/1` | Generated | `io_resp_bits_resp_entry_2_perm_a` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-233` | `response` | response.r2.perm_g | `inputs/PTW/PTW.sv:280` | `O/1` | Generated | `io_resp_bits_resp_entry_2_perm_g` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-234` | `response` | response.r2.perm_u | `inputs/PTW/PTW.sv:281` | `O/1` | Generated | `io_resp_bits_resp_entry_2_perm_u` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-235` | `response` | response.r2.perm_x | `inputs/PTW/PTW.sv:282` | `O/1` | Generated | `io_resp_bits_resp_entry_2_perm_x` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-236` | `response` | response.r2.perm_w | `inputs/PTW/PTW.sv:283` | `O/1` | Generated | `io_resp_bits_resp_entry_2_perm_w` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-237` | `response` | response.r2.perm_r | `inputs/PTW/PTW.sv:284` | `O/1` | Generated | `io_resp_bits_resp_entry_2_perm_r` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-238` | `response` | response.r2.level | `inputs/PTW/PTW.sv:285` | `O/2` | Generated | `io_resp_bits_resp_entry_2_level` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-239` | `response` | response.r2.v | `inputs/PTW/PTW.sv:286` | `O/1` | Generated | `io_resp_bits_resp_entry_2_v` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-240` | `response` | response.r2.ppn | `inputs/PTW/PTW.sv:287` | `O/41` | Generated | `io_resp_bits_resp_entry_2_ppn` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-241` | `response` | response.r2.ppn_low | `inputs/PTW/PTW.sv:288` | `O/3` | Generated | `io_resp_bits_resp_entry_2_ppn_low` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-242` | `response` | response.r2.af | `inputs/PTW/PTW.sv:289` | `O/1` | Generated | `io_resp_bits_resp_entry_2_af` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-243` | `response` | response.r2.pf | `inputs/PTW/PTW.sv:290` | `O/1` | Generated | `io_resp_bits_resp_entry_2_pf` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-244` | `response` | response.r2.cf | `inputs/PTW/PTW.sv:291` | `O/1` | Generated | `io_resp_bits_resp_entry_2_cf` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-245` | `response` | response.r3.tag | `inputs/PTW/PTW.sv:292` | `O/35` | Generated | `io_resp_bits_resp_entry_3_tag` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-246` | `response` | response.r3.asid | `inputs/PTW/PTW.sv:293` | `O/16` | Generated | `io_resp_bits_resp_entry_3_asid` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-247` | `response` | response.r3.vmid | `inputs/PTW/PTW.sv:294` | `O/14` | Generated | `io_resp_bits_resp_entry_3_vmid` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-248` | `response` | response.r3.n | `inputs/PTW/PTW.sv:295` | `O/1` | Generated | `io_resp_bits_resp_entry_3_n` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-249` | `response` | response.r3.pbmt | `inputs/PTW/PTW.sv:296` | `O/2` | Generated | `io_resp_bits_resp_entry_3_pbmt` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-250` | `response` | response.r3.perm_d | `inputs/PTW/PTW.sv:297` | `O/1` | Generated | `io_resp_bits_resp_entry_3_perm_d` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-251` | `response` | response.r3.perm_a | `inputs/PTW/PTW.sv:298` | `O/1` | Generated | `io_resp_bits_resp_entry_3_perm_a` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-252` | `response` | response.r3.perm_g | `inputs/PTW/PTW.sv:299` | `O/1` | Generated | `io_resp_bits_resp_entry_3_perm_g` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-253` | `response` | response.r3.perm_u | `inputs/PTW/PTW.sv:300` | `O/1` | Generated | `io_resp_bits_resp_entry_3_perm_u` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-254` | `response` | response.r3.perm_x | `inputs/PTW/PTW.sv:301` | `O/1` | Generated | `io_resp_bits_resp_entry_3_perm_x` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-255` | `response` | response.r3.perm_w | `inputs/PTW/PTW.sv:302` | `O/1` | Generated | `io_resp_bits_resp_entry_3_perm_w` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-256` | `response` | response.r3.perm_r | `inputs/PTW/PTW.sv:303` | `O/1` | Generated | `io_resp_bits_resp_entry_3_perm_r` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-257` | `response` | response.r3.level | `inputs/PTW/PTW.sv:304` | `O/2` | Generated | `io_resp_bits_resp_entry_3_level` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-258` | `response` | response.r3.v | `inputs/PTW/PTW.sv:305` | `O/1` | Generated | `io_resp_bits_resp_entry_3_v` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-259` | `response` | response.r3.ppn | `inputs/PTW/PTW.sv:306` | `O/41` | Generated | `io_resp_bits_resp_entry_3_ppn` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-260` | `response` | response.r3.ppn_low | `inputs/PTW/PTW.sv:307` | `O/3` | Generated | `io_resp_bits_resp_entry_3_ppn_low` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-261` | `response` | response.r3.af | `inputs/PTW/PTW.sv:308` | `O/1` | Generated | `io_resp_bits_resp_entry_3_af` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-262` | `response` | response.r3.pf | `inputs/PTW/PTW.sv:309` | `O/1` | Generated | `io_resp_bits_resp_entry_3_pf` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-263` | `response` | response.r3.cf | `inputs/PTW/PTW.sv:310` | `O/1` | Generated | `io_resp_bits_resp_entry_3_cf` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-264` | `response` | response.r4.tag | `inputs/PTW/PTW.sv:311` | `O/35` | Generated | `io_resp_bits_resp_entry_4_tag` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-265` | `response` | response.r4.asid | `inputs/PTW/PTW.sv:312` | `O/16` | Generated | `io_resp_bits_resp_entry_4_asid` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-266` | `response` | response.r4.vmid | `inputs/PTW/PTW.sv:313` | `O/14` | Generated | `io_resp_bits_resp_entry_4_vmid` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-267` | `response` | response.r4.n | `inputs/PTW/PTW.sv:314` | `O/1` | Generated | `io_resp_bits_resp_entry_4_n` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-268` | `response` | response.r4.pbmt | `inputs/PTW/PTW.sv:315` | `O/2` | Generated | `io_resp_bits_resp_entry_4_pbmt` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-269` | `response` | response.r4.perm_d | `inputs/PTW/PTW.sv:316` | `O/1` | Generated | `io_resp_bits_resp_entry_4_perm_d` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-270` | `response` | response.r4.perm_a | `inputs/PTW/PTW.sv:317` | `O/1` | Generated | `io_resp_bits_resp_entry_4_perm_a` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-271` | `response` | response.r4.perm_g | `inputs/PTW/PTW.sv:318` | `O/1` | Generated | `io_resp_bits_resp_entry_4_perm_g` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-272` | `response` | response.r4.perm_u | `inputs/PTW/PTW.sv:319` | `O/1` | Generated | `io_resp_bits_resp_entry_4_perm_u` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-273` | `response` | response.r4.perm_x | `inputs/PTW/PTW.sv:320` | `O/1` | Generated | `io_resp_bits_resp_entry_4_perm_x` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-274` | `response` | response.r4.perm_w | `inputs/PTW/PTW.sv:321` | `O/1` | Generated | `io_resp_bits_resp_entry_4_perm_w` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-275` | `response` | response.r4.perm_r | `inputs/PTW/PTW.sv:322` | `O/1` | Generated | `io_resp_bits_resp_entry_4_perm_r` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-276` | `response` | response.r4.level | `inputs/PTW/PTW.sv:323` | `O/2` | Generated | `io_resp_bits_resp_entry_4_level` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-277` | `response` | response.r4.v | `inputs/PTW/PTW.sv:324` | `O/1` | Generated | `io_resp_bits_resp_entry_4_v` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-278` | `response` | response.r4.ppn | `inputs/PTW/PTW.sv:325` | `O/41` | Generated | `io_resp_bits_resp_entry_4_ppn` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-279` | `response` | response.r4.ppn_low | `inputs/PTW/PTW.sv:326` | `O/3` | Generated | `io_resp_bits_resp_entry_4_ppn_low` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-280` | `response` | response.r4.af | `inputs/PTW/PTW.sv:327` | `O/1` | Generated | `io_resp_bits_resp_entry_4_af` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-281` | `response` | response.r4.pf | `inputs/PTW/PTW.sv:328` | `O/1` | Generated | `io_resp_bits_resp_entry_4_pf` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-282` | `response` | response.r4.cf | `inputs/PTW/PTW.sv:329` | `O/1` | Generated | `io_resp_bits_resp_entry_4_cf` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-283` | `response` | response.r5.tag | `inputs/PTW/PTW.sv:330` | `O/35` | Generated | `io_resp_bits_resp_entry_5_tag` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-284` | `response` | response.r5.asid | `inputs/PTW/PTW.sv:331` | `O/16` | Generated | `io_resp_bits_resp_entry_5_asid` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-285` | `response` | response.r5.vmid | `inputs/PTW/PTW.sv:332` | `O/14` | Generated | `io_resp_bits_resp_entry_5_vmid` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-286` | `response` | response.r5.n | `inputs/PTW/PTW.sv:333` | `O/1` | Generated | `io_resp_bits_resp_entry_5_n` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-287` | `response` | response.r5.pbmt | `inputs/PTW/PTW.sv:334` | `O/2` | Generated | `io_resp_bits_resp_entry_5_pbmt` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-288` | `response` | response.r5.perm_d | `inputs/PTW/PTW.sv:335` | `O/1` | Generated | `io_resp_bits_resp_entry_5_perm_d` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-289` | `response` | response.r5.perm_a | `inputs/PTW/PTW.sv:336` | `O/1` | Generated | `io_resp_bits_resp_entry_5_perm_a` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-290` | `response` | response.r5.perm_g | `inputs/PTW/PTW.sv:337` | `O/1` | Generated | `io_resp_bits_resp_entry_5_perm_g` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-291` | `response` | response.r5.perm_u | `inputs/PTW/PTW.sv:338` | `O/1` | Generated | `io_resp_bits_resp_entry_5_perm_u` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-292` | `response` | response.r5.perm_x | `inputs/PTW/PTW.sv:339` | `O/1` | Generated | `io_resp_bits_resp_entry_5_perm_x` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-293` | `response` | response.r5.perm_w | `inputs/PTW/PTW.sv:340` | `O/1` | Generated | `io_resp_bits_resp_entry_5_perm_w` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-294` | `response` | response.r5.perm_r | `inputs/PTW/PTW.sv:341` | `O/1` | Generated | `io_resp_bits_resp_entry_5_perm_r` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-295` | `response` | response.r5.level | `inputs/PTW/PTW.sv:342` | `O/2` | Generated | `io_resp_bits_resp_entry_5_level` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-296` | `response` | response.r5.v | `inputs/PTW/PTW.sv:343` | `O/1` | Generated | `io_resp_bits_resp_entry_5_v` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-297` | `response` | response.r5.ppn | `inputs/PTW/PTW.sv:344` | `O/41` | Generated | `io_resp_bits_resp_entry_5_ppn` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-298` | `response` | response.r5.ppn_low | `inputs/PTW/PTW.sv:345` | `O/3` | Generated | `io_resp_bits_resp_entry_5_ppn_low` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-299` | `response` | response.r5.af | `inputs/PTW/PTW.sv:346` | `O/1` | Generated | `io_resp_bits_resp_entry_5_af` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-300` | `response` | response.r5.pf | `inputs/PTW/PTW.sv:347` | `O/1` | Generated | `io_resp_bits_resp_entry_5_pf` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-301` | `response` | response.r5.cf | `inputs/PTW/PTW.sv:348` | `O/1` | Generated | `io_resp_bits_resp_entry_5_cf` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-302` | `response` | response.r6.tag | `inputs/PTW/PTW.sv:349` | `O/35` | Generated | `io_resp_bits_resp_entry_6_tag` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-303` | `response` | response.r6.asid | `inputs/PTW/PTW.sv:350` | `O/16` | Generated | `io_resp_bits_resp_entry_6_asid` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-304` | `response` | response.r6.vmid | `inputs/PTW/PTW.sv:351` | `O/14` | Generated | `io_resp_bits_resp_entry_6_vmid` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-305` | `response` | response.r6.n | `inputs/PTW/PTW.sv:352` | `O/1` | Generated | `io_resp_bits_resp_entry_6_n` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-306` | `response` | response.r6.pbmt | `inputs/PTW/PTW.sv:353` | `O/2` | Generated | `io_resp_bits_resp_entry_6_pbmt` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-307` | `response` | response.r6.perm_d | `inputs/PTW/PTW.sv:354` | `O/1` | Generated | `io_resp_bits_resp_entry_6_perm_d` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-308` | `response` | response.r6.perm_a | `inputs/PTW/PTW.sv:355` | `O/1` | Generated | `io_resp_bits_resp_entry_6_perm_a` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-309` | `response` | response.r6.perm_g | `inputs/PTW/PTW.sv:356` | `O/1` | Generated | `io_resp_bits_resp_entry_6_perm_g` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-310` | `response` | response.r6.perm_u | `inputs/PTW/PTW.sv:357` | `O/1` | Generated | `io_resp_bits_resp_entry_6_perm_u` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-311` | `response` | response.r6.perm_x | `inputs/PTW/PTW.sv:358` | `O/1` | Generated | `io_resp_bits_resp_entry_6_perm_x` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-312` | `response` | response.r6.perm_w | `inputs/PTW/PTW.sv:359` | `O/1` | Generated | `io_resp_bits_resp_entry_6_perm_w` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-313` | `response` | response.r6.perm_r | `inputs/PTW/PTW.sv:360` | `O/1` | Generated | `io_resp_bits_resp_entry_6_perm_r` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-314` | `response` | response.r6.level | `inputs/PTW/PTW.sv:361` | `O/2` | Generated | `io_resp_bits_resp_entry_6_level` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-315` | `response` | response.r6.v | `inputs/PTW/PTW.sv:362` | `O/1` | Generated | `io_resp_bits_resp_entry_6_v` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-316` | `response` | response.r6.ppn | `inputs/PTW/PTW.sv:363` | `O/41` | Generated | `io_resp_bits_resp_entry_6_ppn` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-317` | `response` | response.r6.ppn_low | `inputs/PTW/PTW.sv:364` | `O/3` | Generated | `io_resp_bits_resp_entry_6_ppn_low` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-318` | `response` | response.r6.af | `inputs/PTW/PTW.sv:365` | `O/1` | Generated | `io_resp_bits_resp_entry_6_af` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-319` | `response` | response.r6.pf | `inputs/PTW/PTW.sv:366` | `O/1` | Generated | `io_resp_bits_resp_entry_6_pf` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-320` | `response` | response.r6.cf | `inputs/PTW/PTW.sv:367` | `O/1` | Generated | `io_resp_bits_resp_entry_6_cf` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-321` | `response` | response.r7.tag | `inputs/PTW/PTW.sv:368` | `O/35` | Generated | `io_resp_bits_resp_entry_7_tag` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-322` | `response` | response.r7.asid | `inputs/PTW/PTW.sv:369` | `O/16` | Generated | `io_resp_bits_resp_entry_7_asid` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-323` | `response` | response.r7.vmid | `inputs/PTW/PTW.sv:370` | `O/14` | Generated | `io_resp_bits_resp_entry_7_vmid` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-324` | `response` | response.r7.n | `inputs/PTW/PTW.sv:371` | `O/1` | Generated | `io_resp_bits_resp_entry_7_n` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-325` | `response` | response.r7.pbmt | `inputs/PTW/PTW.sv:372` | `O/2` | Generated | `io_resp_bits_resp_entry_7_pbmt` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-326` | `response` | response.r7.perm_d | `inputs/PTW/PTW.sv:373` | `O/1` | Generated | `io_resp_bits_resp_entry_7_perm_d` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-327` | `response` | response.r7.perm_a | `inputs/PTW/PTW.sv:374` | `O/1` | Generated | `io_resp_bits_resp_entry_7_perm_a` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-328` | `response` | response.r7.perm_g | `inputs/PTW/PTW.sv:375` | `O/1` | Generated | `io_resp_bits_resp_entry_7_perm_g` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-329` | `response` | response.r7.perm_u | `inputs/PTW/PTW.sv:376` | `O/1` | Generated | `io_resp_bits_resp_entry_7_perm_u` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-330` | `response` | response.r7.perm_x | `inputs/PTW/PTW.sv:377` | `O/1` | Generated | `io_resp_bits_resp_entry_7_perm_x` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-331` | `response` | response.r7.perm_w | `inputs/PTW/PTW.sv:378` | `O/1` | Generated | `io_resp_bits_resp_entry_7_perm_w` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-332` | `response` | response.r7.perm_r | `inputs/PTW/PTW.sv:379` | `O/1` | Generated | `io_resp_bits_resp_entry_7_perm_r` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-333` | `response` | response.r7.level | `inputs/PTW/PTW.sv:380` | `O/2` | Generated | `io_resp_bits_resp_entry_7_level` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-334` | `response` | response.r7.v | `inputs/PTW/PTW.sv:381` | `O/1` | Generated | `io_resp_bits_resp_entry_7_v` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-335` | `response` | response.r7.ppn | `inputs/PTW/PTW.sv:382` | `O/41` | Generated | `io_resp_bits_resp_entry_7_ppn` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-336` | `response` | response.r7.ppn_low | `inputs/PTW/PTW.sv:383` | `O/3` | Generated | `io_resp_bits_resp_entry_7_ppn_low` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-337` | `response` | response.r7.af | `inputs/PTW/PTW.sv:384` | `O/1` | Generated | `io_resp_bits_resp_entry_7_af` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-338` | `response` | response.r7.pf | `inputs/PTW/PTW.sv:385` | `O/1` | Generated | `io_resp_bits_resp_entry_7_pf` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-339` | `response` | response.r7.cf | `inputs/PTW/PTW.sv:386` | `O/1` | Generated | `io_resp_bits_resp_entry_7_cf` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-340` | `response` | response.pteidx_0 | `inputs/PTW/PTW.sv:387` | `O/1` | Generated | `io_resp_bits_resp_pteidx_0` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-341` | `response` | response.pteidx_1 | `inputs/PTW/PTW.sv:388` | `O/1` | Generated | `io_resp_bits_resp_pteidx_1` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-342` | `response` | response.pteidx_2 | `inputs/PTW/PTW.sv:389` | `O/1` | Generated | `io_resp_bits_resp_pteidx_2` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-343` | `response` | response.pteidx_3 | `inputs/PTW/PTW.sv:390` | `O/1` | Generated | `io_resp_bits_resp_pteidx_3` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-344` | `response` | response.pteidx_4 | `inputs/PTW/PTW.sv:391` | `O/1` | Generated | `io_resp_bits_resp_pteidx_4` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-345` | `response` | response.pteidx_5 | `inputs/PTW/PTW.sv:392` | `O/1` | Generated | `io_resp_bits_resp_pteidx_5` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-346` | `response` | response.pteidx_6 | `inputs/PTW/PTW.sv:393` | `O/1` | Generated | `io_resp_bits_resp_pteidx_6` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-347` | `response` | response.pteidx_7 | `inputs/PTW/PTW.sv:394` | `O/1` | Generated | `io_resp_bits_resp_pteidx_7` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-348` | `response` | response.not_super | `inputs/PTW/PTW.sv:395` | `O/1` | Generated | `io_resp_bits_resp_not_super` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-349` | `response` | response.h_resp.tag | `inputs/PTW/PTW.sv:396` | `O/38` | Generated | `io_resp_bits_h_resp_entry_tag` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-350` | `response` | response.h_resp.vmid | `inputs/PTW/PTW.sv:397` | `O/14` | Generated | `io_resp_bits_h_resp_entry_vmid` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-351` | `response` | response.h_resp.n | `inputs/PTW/PTW.sv:398` | `O/1` | Generated | `io_resp_bits_h_resp_entry_n` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-352` | `response` | response.h_resp.pbmt | `inputs/PTW/PTW.sv:399` | `O/2` | Generated | `io_resp_bits_h_resp_entry_pbmt` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-353` | `response` | response.h_resp.ppn | `inputs/PTW/PTW.sv:400` | `O/38` | Generated | `io_resp_bits_h_resp_entry_ppn` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-354` | `response` | response.h_resp.perm_d | `inputs/PTW/PTW.sv:401` | `O/1` | Generated | `io_resp_bits_h_resp_entry_perm_d` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-355` | `response` | response.h_resp.perm_a | `inputs/PTW/PTW.sv:402` | `O/1` | Generated | `io_resp_bits_h_resp_entry_perm_a` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-356` | `response` | response.h_resp.perm_x | `inputs/PTW/PTW.sv:403` | `O/1` | Generated | `io_resp_bits_h_resp_entry_perm_x` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-357` | `response` | response.h_resp.perm_w | `inputs/PTW/PTW.sv:404` | `O/1` | Generated | `io_resp_bits_h_resp_entry_perm_w` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-358` | `response` | response.h_resp.perm_r | `inputs/PTW/PTW.sv:405` | `O/1` | Generated | `io_resp_bits_h_resp_entry_perm_r` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-359` | `response` | response.h_resp.level | `inputs/PTW/PTW.sv:406` | `O/2` | Generated | `io_resp_bits_h_resp_entry_level` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-360` | `response` | response.h_resp.gpf | `inputs/PTW/PTW.sv:407` | `O/1` | Generated | `io_resp_bits_h_resp_gpf` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-361` | `response` | response.h_resp.gaf | `inputs/PTW/PTW.sv:408` | `O/1` | Generated | `io_resp_bits_h_resp_gaf` | 上游响应 valid/ready | `E-RTL-PORTS` |
| `IO-362` | `llptw` | llptw.ready | `inputs/PTW/PTW.sv:409` | `I/1` | Generated | `io_llptw_ready` | 下一级 PTW ready | `E-RTL-PORTS` |
| `IO-363` | `llptw` | llptw.valid | `inputs/PTW/PTW.sv:410` | `O/1` | Generated | `io_llptw_valid` | 下一级 PTW valid/ready | `E-RTL-PORTS` |
| `IO-364` | `llptw` | llptw.vpn | `inputs/PTW/PTW.sv:411` | `O/38` | Generated | `io_llptw_bits_req_info_vpn` | 下一级 PTW valid/ready | `E-RTL-PORTS` |
| `IO-365` | `llptw` | llptw.s2xlate | `inputs/PTW/PTW.sv:412` | `O/2` | Generated | `io_llptw_bits_req_info_s2xlate` | 下一级 PTW valid/ready | `E-RTL-PORTS` |
| `IO-366` | `llptw` | llptw.source | `inputs/PTW/PTW.sv:413` | `O/2` | Generated | `io_llptw_bits_req_info_source` | 下一级 PTW valid/ready | `E-RTL-PORTS` |
| `IO-367` | `hptw.request` | hptw.req.ready | `inputs/PTW/PTW.sv:414` | `I/1` | Generated | `io_hptw_req_ready` | HPTW 请求 ready | `E-RTL-PORTS` |
| `IO-368` | `hptw.request` | hptw.req.valid | `inputs/PTW/PTW.sv:415` | `O/1` | Generated | `io_hptw_req_valid` | HPTW 请求 valid/ready | `E-RTL-PORTS` |
| `IO-369` | `hptw.request` | hptw.req.source | `inputs/PTW/PTW.sv:416` | `O/2` | Generated | `io_hptw_req_bits_source` | HPTW 请求 valid/ready | `E-RTL-PORTS` |
| `IO-370` | `hptw.request` | hptw.req.gvpn | `inputs/PTW/PTW.sv:417` | `O/44` | Generated | `io_hptw_req_bits_gvpn` | HPTW 请求 valid/ready | `E-RTL-PORTS` |
| `IO-371` | `hptw.response` | hptw.resp.valid | `inputs/PTW/PTW.sv:418` | `I/1` | Generated | `io_hptw_resp_valid` | HPTW 响应 valid | `E-RTL-PORTS` |
| `IO-372` | `hptw.response` | hptw.resp.tag | `inputs/PTW/PTW.sv:419` | `I/38` | Generated | `io_hptw_resp_bits_h_resp_entry_tag` | HPTW 响应 valid | `E-RTL-PORTS` |
| `IO-373` | `hptw.response` | hptw.resp.vmid | `inputs/PTW/PTW.sv:420` | `I/14` | Generated | `io_hptw_resp_bits_h_resp_entry_vmid` | HPTW 响应 valid | `E-RTL-PORTS` |
| `IO-374` | `hptw.response` | hptw.resp.n | `inputs/PTW/PTW.sv:421` | `I/1` | Generated | `io_hptw_resp_bits_h_resp_entry_n` | HPTW 响应 valid | `E-RTL-PORTS` |
| `IO-375` | `hptw.response` | hptw.resp.pbmt | `inputs/PTW/PTW.sv:422` | `I/2` | Generated | `io_hptw_resp_bits_h_resp_entry_pbmt` | HPTW 响应 valid | `E-RTL-PORTS` |
| `IO-376` | `hptw.response` | hptw.resp.ppn | `inputs/PTW/PTW.sv:423` | `I/38` | Generated | `io_hptw_resp_bits_h_resp_entry_ppn` | HPTW 响应 valid | `E-RTL-PORTS` |
| `IO-377` | `hptw.response` | hptw.resp.perm_d | `inputs/PTW/PTW.sv:424` | `I/1` | Generated | `io_hptw_resp_bits_h_resp_entry_perm_d` | HPTW 响应 valid | `E-RTL-PORTS` |
| `IO-378` | `hptw.response` | hptw.resp.perm_a | `inputs/PTW/PTW.sv:425` | `I/1` | Generated | `io_hptw_resp_bits_h_resp_entry_perm_a` | HPTW 响应 valid | `E-RTL-PORTS` |
| `IO-379` | `hptw.response` | hptw.resp.perm_x | `inputs/PTW/PTW.sv:426` | `I/1` | Generated | `io_hptw_resp_bits_h_resp_entry_perm_x` | HPTW 响应 valid | `E-RTL-PORTS` |
| `IO-380` | `hptw.response` | hptw.resp.perm_w | `inputs/PTW/PTW.sv:427` | `I/1` | Generated | `io_hptw_resp_bits_h_resp_entry_perm_w` | HPTW 响应 valid | `E-RTL-PORTS` |
| `IO-381` | `hptw.response` | hptw.resp.perm_r | `inputs/PTW/PTW.sv:428` | `I/1` | Generated | `io_hptw_resp_bits_h_resp_entry_perm_r` | HPTW 响应 valid | `E-RTL-PORTS` |
| `IO-382` | `hptw.response` | hptw.resp.level | `inputs/PTW/PTW.sv:429` | `I/2` | Generated | `io_hptw_resp_bits_h_resp_entry_level` | HPTW 响应 valid | `E-RTL-PORTS` |
| `IO-383` | `hptw.response` | hptw.resp.gpf | `inputs/PTW/PTW.sv:430` | `I/1` | Generated | `io_hptw_resp_bits_h_resp_gpf` | HPTW 响应 valid | `E-RTL-PORTS` |
| `IO-384` | `hptw.response` | hptw.resp.gaf | `inputs/PTW/PTW.sv:431` | `I/1` | Generated | `io_hptw_resp_bits_h_resp_gaf` | HPTW 响应 valid | `E-RTL-PORTS` |
| `IO-385` | `memory.request` | memory.req.ready | `inputs/PTW/PTW.sv:432` | `I/1` | Generated | `io_mem_req_ready` | 存储请求 ready | `E-RTL-PORTS` |
| `IO-386` | `memory.request` | memory.req.valid | `inputs/PTW/PTW.sv:433` | `O/1` | Generated | `io_mem_req_valid` | 存储请求 valid/ready | `E-RTL-PORTS` |
| `IO-387` | `memory.request` | memory.req.addr | `inputs/PTW/PTW.sv:434` | `O/48` | Generated | `io_mem_req_bits_addr` | 存储请求 valid/ready | `E-RTL-PORTS` |
| `IO-388` | `memory.response` | memory.resp.valid | `inputs/PTW/PTW.sv:435` | `I/1` | Generated | `io_mem_resp_valid` | 存储响应 valid | `E-RTL-PORTS` |
| `IO-389` | `memory.response` | memory.resp.bits | `inputs/PTW/PTW.sv:436` | `I/64` | Generated | `io_mem_resp_bits` | 存储响应 PTE 数据 | `E-RTL-PORTS` |
| `IO-390` | `memory.response` | memory.resp.mask | `inputs/PTW/PTW.sv:437` | `I/1` | Generated | `io_mem_mask` | 存储请求屏蔽 | `E-RTL-PORTS` |
| `IO-391` | `pmp.request` | pmp.req.addr | `inputs/PTW/PTW.sv:438` | `O/48` | Generated | `io_pmp_req_bits_addr` | PMP 地址直连 | `E-RTL-PORTS` |
| `IO-392` | `pmp.response` | pmp.resp.ld | `inputs/PTW/PTW.sv:439` | `I/1` | Generated | `io_pmp_resp_ld` | PMP 读检查结果 | `E-RTL-PORTS` |
| `IO-393` | `pmp.response` | pmp.resp.mmio | `inputs/PTW/PTW.sv:440` | `I/1` | Generated | `io_pmp_resp_mmio` | PMP mmio 结果 | `E-RTL-PORTS` |
| `IO-394` | `refill` | refill.vpn | `inputs/PTW/PTW.sv:441` | `O/38` | Generated | `io_refill_req_info_vpn` | TLB refill，无握手 | `E-RTL-PORTS` |
| `IO-395` | `refill` | refill.s2xlate | `inputs/PTW/PTW.sv:442` | `O/2` | Generated | `io_refill_req_info_s2xlate` | TLB refill，无握手 | `E-RTL-PORTS` |
| `IO-396` | `refill` | refill.source | `inputs/PTW/PTW.sv:443` | `O/2` | Generated | `io_refill_req_info_source` | TLB refill，无握手 | `E-RTL-PORTS` |
| `IO-397` | `refill` | refill.level | `inputs/PTW/PTW.sv:444` | `O/2` | Generated | `io_refill_level` | TLB refill，无握手 | `E-RTL-PORTS` |
| `IO-398` | `bitmap.request` | bitmap.req.ready | `inputs/PTW/PTW.sv:445` | `I/1` | Generated | `io_bitmap_req_ready` | 位图请求 ready | `E-RTL-PORTS` |
| `IO-399` | `bitmap.request` | bitmap.req.valid | `inputs/PTW/PTW.sv:446` | `O/1` | Generated | `io_bitmap_req_valid` | 位图请求 valid/ready | `E-RTL-PORTS` |
| `IO-400` | `bitmap.request` | bitmap.req.bmppn | `inputs/PTW/PTW.sv:447` | `O/36` | Generated | `io_bitmap_req_bits_bmppn` | 位图请求 valid/ready | `E-RTL-PORTS` |
| `IO-401` | `bitmap.request` | bitmap.req.vpn | `inputs/PTW/PTW.sv:448` | `O/38` | Generated | `io_bitmap_req_bits_vpn` | 位图请求 valid/ready | `E-RTL-PORTS` |
| `IO-402` | `bitmap.request` | bitmap.req.level | `inputs/PTW/PTW.sv:449` | `O/2` | Generated | `io_bitmap_req_bits_level` | 位图请求 valid/ready | `E-RTL-PORTS` |
| `IO-403` | `bitmap.request` | bitmap.req.s2xlate | `inputs/PTW/PTW.sv:450` | `O/2` | Generated | `io_bitmap_req_bits_s2xlate` | 位图请求 valid/ready | `E-RTL-PORTS` |
| `IO-404` | `bitmap.request` | bitmap.req.n | `inputs/PTW/PTW.sv:451` | `O/1` | Generated | `io_bitmap_req_bits_n` | 位图请求 valid/ready | `E-RTL-PORTS` |
| `IO-405` | `bitmap.response` | bitmap.resp.ready | `inputs/PTW/PTW.sv:452` | `O/1` | Generated | `io_bitmap_resp_ready` | 位图响应 ready | `E-RTL-PORTS` |
| `IO-406` | `bitmap.response` | bitmap.resp.valid | `inputs/PTW/PTW.sv:453` | `I/1` | Generated | `io_bitmap_resp_valid` | 位图响应 valid/ready | `E-RTL-PORTS` |
| `IO-407` | `bitmap.response` | bitmap.resp.cf | `inputs/PTW/PTW.sv:454` | `I/1` | Generated | `io_bitmap_resp_bits_cf` | 位图响应 valid/ready | `E-RTL-PORTS` |
| `IO-408` | `perf` | perf.0 | `inputs/PTW/PTW.sv:455` | `O/6` | Generated | `io_perf_0_value` | 性能观测，无握手 | `E-RTL-PORTS` |
| `IO-409` | `perf` | perf.1 | `inputs/PTW/PTW.sv:456` | `O/6` | Generated | `io_perf_1_value` | 性能观测，无握手 | `E-RTL-PORTS` |
| `IO-410` | `perf` | perf.2 | `inputs/PTW/PTW.sv:457` | `O/6` | Generated | `io_perf_2_value` | 性能观测，无握手 | `E-RTL-PORTS` |
| `IO-411` | `perf` | perf.3 | `inputs/PTW/PTW.sv:458` | `O/6` | Generated | `io_perf_3_value` | 性能观测，无握手 | `E-RTL-PORTS` |
| `IO-412` | `perf` | perf.4 | `inputs/PTW/PTW.sv:459` | `O/6` | Generated | `io_perf_4_value` | 性能观测，无握手 | `E-RTL-PORTS` |
| `IO-413` | `perf` | perf.5 | `inputs/PTW/PTW.sv:460` | `O/6` | Generated | `io_perf_5_value` | 性能观测，无握手 | `E-RTL-PORTS` |
| `IO-414` | `perf` | perf.6 | `inputs/PTW/PTW.sv:461` | `O/6` | Generated | `io_perf_6_value` | 性能观测，无握手 | `E-RTL-PORTS` |

附录 A 覆盖 ports.csv 全部 415 个端口，方向与位宽逐一对应，无额外状态或错误接口。`request` 的入口接受条件为 `request.valid && request.ready`，`response` 的完成握手为 `response.valid && response.ready`，未被接收时载荷保持；`memory.request`、`hptw.request`、`llptw`、`bitmap.request` 为各自对端的 ready/valid 通道，`refill` 与 `perf` 无握手。

## 附录 B：参数、编码、状态与复位

### 参数与配置

| 参数 ID | 参数 / 派生常量 | 配置值 | 约束或裁剪 | 证据 |
| --- | --- | --- | --- | --- |
| `PARAM-01` | stage-1 条目数 | `8` | 结构与端口固定，不可裁剪 | `E-RTL-01` |
| `PARAM-02` | 虚拟页号宽度 | `38` | `vpn` 端口固定 38 位 | `E-RTL-01` |
| `PARAM-03` | 物理页号宽度 | `44` | `ppn` 端口固定 44 位 | `E-RTL-01` |
| `PARAM-04` | PTE 宽度 | `64` | `memory.response.bits` 固定 64 位 | `E-RTL-01` |
| `PARAM-05` | 性能事件数 | `7` | `perf_0..6` | `E-RTL-10` |
| `PARAM-06` | 位图检查开关 | `BME & ~CMODE` | 运行时 CSR，禁用无效 | `E-RTL-02` |

### 编码、状态与复位

| 状态/编码 ID | 名称或编码 | 进入条件 | 退出条件 | reset 值 / 复位行为 | 证据 |
| --- | --- | --- | --- | --- | --- |
| `STATE-01` | `s2xlate` 编码 `2'b00` | 请求 `s2xlate=0`，无 G 阶段 | 响应消费或 flush | 由请求锁存，不单独复位 | `E-RTL-02` |
| `STATE-02` | `s2xlate` 编码 `2'b01` | 请求 `s2xlate=1`，仅 stage-1 | 响应消费或 flush | 由请求锁存 | `E-RTL-02` |
| `STATE-03` | `s2xlate` 编码 `2'b1x` | 请求 `s2xlate` 高位为 1，含 G 阶段 | 响应消费或 flush | 由请求锁存 | `E-RTL-02` |
| `STATE-04` | 故障标志 `pf/af/gpf/gaf` | 对应故障判定成立 | 响应消费或 flush | reset 时故障内部状态清零 | `E-RTL-04`、`E-RTL-12` |
| `STATE-05` | `request.ready` | 空闲时驱动为高 | 接受请求后转低 | reset 后空闲，ready 恢复高 | `E-RTL-12` |

复位为高有效异步复位：`level`/`af_level`/`gpf_level` 复位为 `2'h3`，内部收发与检查标志复位为高，`idle` 复位为高，故障与 `pte_valid` 复位为低；复位结束后 `request.ready` 为高、可接受新请求。部分数据寄存器无显式复位值，见 `OPEN-RESET-01`。

## 附录 C：范围、文档控制、证据与版本变更

### 范围与文档控制

| 项目 | 内容 |
| --- | --- |
| 使用模板版本 | v6.0.0 |
| DUT / 顶层模块 | `PTW` |
| Elaborated RTL 顶层 | `PTW` |
| 文档状态 | Draft |
| RTL/source 基线 | `3499ec978169bf3c5b1cc30c5acad6fbcc7a3e08e7e02dab2b7a6c2355b2a81c`（commit `e716c765824900ff78816b92ac827fd4aa2cab35`） |
| 适用配置 | `Generic`（files=`PTW.sv`，无 include/define/parameter 覆盖） |
| RTL 生成状态 | `provided` |
| RTL 证据 | `outputs/evidence/manifest.json`；`rtl_sha256=d5cf267a…`；415 ports |
| Mermaid 图形源码 | `1` |
| 生成日期 | `2026-12-10` |

| 范围或条件 | 裁定 | 理由 / 证据 |
| --- | --- | --- |
| DUT 边界 | `included` | `PTW` 顶层及其 415 个端口，`E-RTL-01` |
| 相关模块源码（支撑正文的） | `inputs/PTW/source.json`（来源元数据） | `E-REL-0D7185DBCE8E` |
| 未覆盖验证 | 仿真、综合、回归、断言编译、formal、coverage | `OPEN-SIM-01` |
| 特性门控 | `applied` | `BME`/`CMODE`、`mPBMTE`/`hPBMTE` 运行时门控，`E-RTL-02` |

### 证据与版本变更

| Evidence ID | 类型 | 来源位置 | Commit / 配置 | 支持内容 |
| --- | --- | --- | --- | --- |
| `E-RTL-PORTS` | RTL/ports | `outputs/evidence/PTW.sv:46-462` | `e716c7658/Generic` | 端口声明与附录 A 映射 |
| `E-RTL-01` | RTL/ports | `outputs/evidence/PTW.sv:46-462` | `e716c7658/Generic` | 模块边界与 I/O |
| `E-RTL-02` | RTL | `outputs/evidence/PTW.sv:464-500` | `e716c7658/Generic` | satp/vsatp/hgatp 选择与 bitmap_enable |
| `E-RTL-03` | RTL | `outputs/evidence/PTW.sv:495-530` | `e716c7658/Generic` | PTE 字段解析 |
| `E-RTL-04` | RTL | `outputs/evidence/PTW.sv:689-708` | `e716c7658/Generic` | 页故障与 find_pte 判定 |
| `E-RTL-05` | RTL | `outputs/evidence/PTW.sv:711-793` | `e716c7658/Generic` | guest 物理地址与 PTE 地址生成 |
| `E-RTL-06` | RTL | `outputs/evidence/PTW.sv:781-839` | `e716c7658/Generic` | 响应与 valid 握手计算 |
| `E-RTL-07` | RTL | `outputs/evidence/PTW.sv:901-1139` | `e716c7658/Generic` | 请求载荷锁存与时序更新 |
| `E-RTL-08` | RTL | `outputs/evidence/PTW.sv:1140-1324` | `e716c7658/Generic` | flush 定义与次态/reset |
| `E-RTL-09` | RTL | `outputs/evidence/PTW.sv:1600-1930` | `e716c7658/Generic` | 响应载荷组装 |
| `E-RTL-10` | RTL | `outputs/evidence/PTW.sv:1931-1958` | `e716c7658/Generic` | llptw/hptw/mem/pmp/refill/bitmap/perf 输出 |
| `E-RTL-11` | RTL | `outputs/evidence/PTW.sv:825-839` | `e716c7658/Generic` | 性能事件寄存 |
| `E-RTL-12` | RTL | `outputs/evidence/PTW.sv:1199-1226` | `e716c7658/Generic` | 异步复位值 |
| `E-REL-0D7185DBCE8E` | Related source | `inputs/PTW/source.json:1-7` | `inputs/PTW/source.json @ 454ce78745228a0a0d1f705668f298ec980a6b9d7646330307dcabb2a3c2d591` | 顶层名 `PTW`、导出名 `PtwDut`、仓库与提交基线元数据 |

| 版本变更 ID | 变更类型 | 本次变更 | 影响范围 | 依据 |
| --- | --- | --- | --- | --- |
| `CHANGE-01` | Initial | 初始文档，含 11 个 P-*、13 个 CK、5 个 COV 与 415 端口映射 | 全部章节 | `E-RTL-01`…`E-RTL-12` / `OPEN-*` |

## 附录 D：CK 追溯矩阵

### 功能组与 FC

| FC | 所属 FG | 验证目标 | 关联行为 | Testplan 行 |
| --- | --- | --- | --- | --- |
| `FC-REQUEST-CONTRACT` | `FG-API` | 请求有效性与接受条件 | `P-ACCEPT` | 1,2 |
| `FC-STAGE1` | `FG-CORE` | 一阶段遍历与命中旁路 | `P-S1WALK`, `P-S1HIT` | 3,4,12 |
| `FC-STAGE2` | `FG-CORE` | G 阶段遍历与故障 | `P-GWALK` | 5 |
| `FC-LLPTW` | `FG-CORE` | 下一级 PTW 交接 | `P-LLPTW` | 6 |
| `FC-BITMAP` | `FG-CORE` | 位图检查结果 | `P-BITMAP` | 7 |
| `FC-PMP` | `FG-CORE` | PMP 访问故障 | `P-PMP` | 8 |
| `FC-RESPONSE` | `FG-CORE` | 响应载荷与背压 | `P-RESPONSE` | 9 |
| `FC-REFILL` | `FG-CORE` | refill 信息 | `P-REFILL` | 10 |
| `FC-RECOVERY` | `FG-RECOVERY` | flush 取消与恢复 | `P-FLUSH` | 11 |
| `FC-PERF` | `FG-OBSERVE` | 性能事件 | `P-PERF` | 13 |

### CK 追溯

| CK | FC | 检查目标 | Style | 属性状态 | Test Case | Coverage | 签核状态 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `CK-API-INPUT` | `FC-REQUEST-CONTRACT` | 请求载荷稳定假设 | Assume | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-REQ-ACCEPT` | `FC-REQUEST-CONTRACT` | 仅 valid&ready 同拍接受 | Assert | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-S1-WALK` | `FC-STAGE1` | 一阶段翻译与故障 | Seq | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-S1-HIT` | `FC-STAGE1` | 命中旁路结果 | Seq | Planned | `CASE-S1HIT` | `COV-NORMAL` | OPEN |
| `CK-GWALK` | `FC-STAGE2` | G 阶段合并与故障 | Seq | Planned | `CASE-STAGE2` | `COV-NORMAL` | OPEN |
| `CK-LLPTW` | `FC-LLPTW` | 下一级请求条件 | Assert | Planned | `CASE-LLPTW` | `COV-NORMAL` | OPEN |
| `CK-BITMAP` | `FC-BITMAP` | `cf` 合并 | Seq | Planned | `CASE-BITMAP` | `COV-CONFIG` | OPEN |
| `CK-PMP` | `FC-PMP` | 访问故障置位 | Assert | Planned | `CASE-PMP` | `COV-NORMAL` | OPEN |
| `CK-RESP-RESULT` | `FC-RESPONSE` | 响应载荷保持与分类 | Assert | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-REFILL` | `FC-REFILL` | refill 一致性 | Assert | Planned | `CASE-REFILL` | `COV-NORMAL` | OPEN |
| `CK-FLUSH` | `FC-RECOVERY` | flush 取消与恢复 | Assert | Planned | `CASE-RECOVERY` | `COV-RECOVERY` | OPEN |
| `CK-COVER-BOUNDARY` | `FC-STAGE1` | 背压与层级边界可达 | Cover | Planned | `CASE-BOUNDARY` | `COV-BOUNDARY` | OPEN |
| `CK-PERF` | `FC-PERF` | 性能事件可达 | Cover | Planned | `CASE-PERF` | `COV-PERF` | OPEN |

## 附录 E：场景视角 Test Case

### CASE-NORMAL：正常一阶段翻译

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| 上游 TLB、DUT、检查器 | DUT 空闲、`satp` 配置为有效根页表 | `request` 有效、`s2xlate=2'b01` 或 `2'b00` | `response` 返回物理页号与权限 | `FC-REQUEST-CONTRACT`、`FC-STAGE1`、`CK-REQ-ACCEPT`、`CK-S1-WALK` |

**参与者与前置条件**：上游提供合法虚拟页号与页表；检查器持有期望物理地址与权限。

1. 驱动 `request.valid` 并保持载荷，等待 `request.ready`。
2. 观察 DUT 经 `memory.request`/`memory.response` 完成 PTE 读取。
3. 在 `response.valid` 时采样物理页号、权限与故障标志。

**验收标准**：物理页号与权限等于参考模型，`pf`/`af` 无误置位；引用 P-ACCEPT、P-S1WALK、CK-REQ-ACCEPT、CK-S1-WALK、COV-NORMAL。

### CASE-S1HIT：stage-1 命中旁路

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| 上游 TLB、DUT、检查器 | 两阶段翻译，stage-1 已在 TLB 命中 | `stage1Hit=1` 且 8 条 stage-1 条目有效 | `response` 复用条目并完成 G 阶段 | `FC-STAGE1`、`CK-S1-HIT` |

**参与者与前置条件**：请求携带有效 stage-1 条目，需 G 阶段。

1. 驱动 `stage1Hit` 与条目、PTE 索引。
2. DUT 跳过一阶段遍历，发起 `hptw.request`。
3. 检查 `response` 条目来源与 `resp_not_super`。

**验收标准**：`response` 条目来自 stage-1 条目，结果符合参考模型；引用 P-S1HIT、CK-S1-HIT、COV-NORMAL。

### CASE-STAGE2：两阶段 G 阶段故障

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| 上游 TLB、DUT、HPTW、检查器 | 两阶段翻译 | `hptw.response` 携带 `gpf` 或 `gaf` | `response.h_resp.gpf/gaf` 置位 | `FC-STAGE2`、`CK-GWALK` |

**参与者与前置条件**：G 阶段遍历返回故障。

1. 发起两阶段翻译。
2. 返回带故障的 `hptw.response`。
3. 采样 `response` 的 `h_resp` 故障标志。

**验收标准**：`gpf`/`gaf` 与 HPTW 返回一致，`h_resp` 字段按故障路径处理；引用 P-GWALK、CK-GWALK、COV-NORMAL。

### CASE-LLPTW：下一级 PTW 交接

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| 上游 TLB、DUT、下一级 PTW | 遍历到达需下一级处理的层级 | `llptw.ready=1` | `llptw.valid` 与载荷 | `FC-LLPTW`、`CK-LLPTW` |

**参与者与前置条件**：层级条件满足且无故障。

1. 驱动请求使遍历进入下一级条件。
2. 观察 `llptw.valid` 与 `vpn`/`s2xlate`/`source`。
3. 置 `llptw.ready` 完成交接。

**验收标准**：`llptw` 仅在条件满足时有效，载荷等于锁存请求信息；引用 P-LLPTW、CK-LLPTW、COV-NORMAL。

### CASE-BITMAP：位图检查

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| DUT、位图引擎、检查器 | `BME=1`、`CMODE=0` | 位图请求与 `cf` 响应 | `response` 的 `cf` 正确 | `FC-BITMAP`、`CK-BITMAP` |

**参与者与前置条件**：位图检查使能。

1. DUT 发出 `bitmap.request`。
2. 位图引擎返回 `cf`。
3. 采样 `response` 的 `cf`。

**验收标准**：`cf` 与位图响应一致；引用 P-BITMAP、CK-BITMAP、COV-CONFIG。

### CASE-PMP：PMP 访问故障

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| DUT、PMP、检查器 | PTE 地址被 PMP 拒绝或命中 mmio | `pmp.response.ld=0` 或 `mmio=1` | `response` 的 `af` 置位 | `FC-PMP`、`CK-PMP` |

**参与者与前置条件**：PMP 检查失败。

1. 发起 PTE 读取。
2. PMP 返回拒绝/mmio。
3. 采样 `af`。

**验收标准**：`af` 置位且不误报其他故障；引用 P-PMP、CK-PMP、COV-NORMAL。

### CASE-REFILL：refill 一致性

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| DUT、TLB | 事务进行中 | 活动上下文 | `refill` 字段与上下文一致 | `FC-REFILL`、`CK-REFILL` |

**参与者与前置条件**：事务持有效 vpn/s2xlate/source/level。

1. 发起请求。
2. 在事务期间观察 `refill`。
3. 与锁存值比较。

**验收标准**：`refill` 字段等于上下文；引用 P-REFILL、CK-REFILL、COV-NORMAL。

### CASE-BOUNDARY：背压与层级边界

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| 上游 TLB、DUT | `response.valid=1` 且 `response.ready=0`；覆盖层级 0-3 | 完成的遍历 | 载荷保持、等待接受 | `FC-STAGE1`、`CK-COVER-BOUNDARY` |

**参与者与前置条件**：人为拉低 `response.ready` 形成等待。

1. 完成一次遍历。
2. 保持 `response.ready=0` 若干拍并采样等待事件。
3. 置 `response.ready=1` 完成消费。

**验收标准**：等待与层级分箱按等待条件命中，载荷在等待期间保持；引用 P-S1WALK、P-RESPONSE、CK-COVER-BOUNDARY、COV-BOUNDARY。

### CASE-RECOVERY：flush 取消与恢复

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| 上游 TLB、DUT、sfence 控制 | 遍历进行中 | `flush.sfence` 或 CSR changed | 无旧响应、`request.ready` 恢复 | `FC-RECOVERY`、`CK-FLUSH` |

**参与者与前置条件**：在途事务存在。

1. 发起一次遍历。
2. 遍历途中置 `flush.sfence`。
3. 观察无旧 `response`，并确认可接受新请求。

**验收标准**：旧事务被取消且新请求可被接受；引用 P-FLUSH、CK-FLUSH、COV-RECOVERY。

### CASE-PERF：性能事件

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| DUT、观测逻辑 | 正常时钟 | 事务与背压事件 | `perf_0..6` 输出 | `FC-PERF`、`CK-PERF` |

**参与者与前置条件**：产生可观测事务/背压事件。

1. 产生请求接受、响应背压等事件。
2. 采样 `perf_*` 两级寄存输出。

**验收标准**：事件分箱命中；索引语义见 OPEN-PERF-01；引用 P-PERF、CK-PERF、COV-PERF。

<!-- rtl2spec: {"config": "Generic", "date": "2026-12-10", "generation_status": "provided", "module": "PTW", "rtl_sha256": "d5cf267adbac5fac3872a53a214925852beef0463349b52bce371d4f6f453289", "source_baseline": "3499ec978169bf3c5b1cc30c5acad6fbcc7a3e08e7e02dab2b7a6c2355b2a81c", "template_version": "v6.0.0"} -->
