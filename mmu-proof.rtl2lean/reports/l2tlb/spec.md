
# L2TLB 设计与功能检测点文档

> 模板结构版本：v6.0.0

## 文档摘要

**模块职责**

L2TLB 是位于处理器前端/L1 TLB 与内存系统之间的二级地址翻译缓冲。它接收两个客户端端口（TLB 端口 0 和端口 1）的虚拟页号翻译请求，在内部多级 PTE 缓存中查找；未命中时通过页表遍历器（PTW、LLPTW、HPTW）发起 64 字节对齐的 PTE 读取，并把 8 项 PTE 扇区结果返回给对应客户端端口。模块还接收 sfence、WFI 和 CSR 配置，并提供 PMP/PMM 检查、连续 PTE 的 Bitmap 加速、预取以及性能计数。本文只覆盖 `Generic` 配置下 `inputs/L2TLB/rtl2spec.json` 所确定、端口为 381 个的顶层 `L2TLB` 行为。

**输入与生产者**

- `mmu.port0.req`、`mmu.port1.req`：由 L1 TLB 或前端翻译请求方提供，给出 38 位 `vpn` 和 2 位 `s2xlate`。
- `mem.d`：由内存或 L2 提供，返回 4 位 `opcode`、3 位 `size`、4 位 `source` 与 256 位 `data`。
- `tlb.sfence`、`tlb.wfi`：由控制/提交逻辑提供，用于地址翻译刷新与等待安全点。
- `csr.tlb_config`、`csr.distribute`：由 CSR 模块提供 satp/vsatp/hgatp、mbmc、priv、pmm、PBMTE 与 PMP 配置。
- `control.clock`、`control.reset`：由时钟复位控制提供。
- `dft.sram_sideband`、`dft.clockgate`：由 SRAM 宏和 DFT/时钟控制提供，作为存储宏旁路与门控输入。

**输出与消费者**

- `mmu.port0.resp`、`mmu.port1.resp`：由 L1 TLB 或请求方接收，返回 8 项 PTE 扇区、命中级别、权限与异常标志。
- `mem.a`：由内存或 L2 接收，输出 64 字节对齐读地址、4 位源标识与有效信号。
- `perf.counters`：由性能观察者接收，输出 19 个 6 位计数。
- `dft.sram_bist`、`dft.clockgate`：由 SRAM/DFT 观察者接收或驱动，属于存储测试旁路。

**关键概念**

- **PTE 扇区**：一次内存读取覆盖 64 字节，按每 PTE 8 字节拆成 8 项，作为响应主体返回。
- **多级 PTE 缓存**：PtwCache 维护 l0、l1、l2、l3 与 SP 级别的条目以及 refill 旁路数据。
- **二级翻译 `s2xlate`**：2 位编码区分无二级翻译、仅 VS-stage、仅 G-stage 与两阶段翻译。
- **在途事务上限**：`tlbCounter` 以 40 为上限限制已接受但未消费的客户端请求数。
- **刷新**：sfence 或 satp/vsatp/hgatp/priv_virt 变化形成 `flush`，清空队列、缓存并丢弃过期 refill。

**关键延迟与容量**

- 典型时延：请求准入为当拍组合 ready/valid；PtwCache 查找与响应为至少两级流水；页表遍历和 64 字节读的端到端时延可变，未运行仿真给出精确周期数。
- 吞吐与容量：每周期最多接受 2 个客户端请求（受 40 在途上限约束），内存读为 64 字节扇区、数据通道 256 位分两拍返回，响应每端口每周期最多 1 个扇区。

**验证范围**

覆盖双端口请求准入、PtwCache 命中/旁路/未命中分类、PTW/LLPTW/HPTW/MissQueue 分派、内存读写握手与扇区拼装、响应汇聚与端口完成、sfence/WFI 恢复、CSR/PMP 权限与 DFT 旁路。未覆盖真实页表内容正确性、TLB 一致性协议、精确性能、综合时序、断言编译、形式化证明与覆盖率统计。

**开放项**

`OPEN-VERIFY-01` 未执行仿真/综合/formal/coverage；`OPEN-DETAIL-01` 缓存组相联几何未完全枚举；`OPEN-DETAIL-02` 旁路精确条件与精确延迟未仿真确认；`OPEN-ASSUME-01` 响应顺序与消费者关联假设；`OPEN-ASSUME-02` 内存协议合规性依赖环境；`OPEN-CONFIG-01` 特性门控依赖运行时 CSR 默认值；`OPEN-DFT-01` 存储测试旁路未做功能验证。

## 设计概览

### 职责与边界

L2TLB 负责把两个客户端端口的虚拟页号翻译请求转换为对 PTE 缓存和页表遍历器的处理，并按端口返回 PTE 扇区。它不负责指令/数据访问本身的权限裁决、L1 TLB 的替换与命中、页表内容生成、内存一致性或中断处理。边界包括：客户端请求/响应接口、内存 AXI 式读请求/响应接口、sfence/WFI、CSR 配置、性能计数与 SRAM/DFT 旁路。P-REQUEST-ADMIT、P-LOOKUP-SECTOR、P-MISS-DISPATCH、P-RESPONSE-ARBITRATION 描述核心路径；E-RTL-ADMIT、E-RTL-LOOKUP、E-RTL-MISS、E-RTL-RESP 给出源码位置。

### 事务模型

1. **产生**：客户端在 `req_0_valid` 有效时给出 `vpn[37:0]` 与 `s2xlate[1:0]`；sfence、WFI、CSR 变化由控制方产生；内存响应由外部内存按 64 字节读返回。
2. **接受**：客户端请求在对应端口的 `req_0_ready` 与 `req_0_valid` 同拍为高时被接受；端口 0 优先于端口 1，且必须满足 `tlbCounter < 40` 与下游仲裁可用。未接受时请求方必须保持 `valid` 与 payload 不变；DUT 内部不缓存未被接受的请求。PtwCache 请求还需 `io_req_ready`，即不在 refill 与 bitmap wakeup 冲突期间。
3. **处理**：被接受请求进入 arb2，与 HPTW、PTW 转 LLPTW、MissQueue、预取请求按固定优先级竞争 PtwCache 入口；PtwCache 返回 8 项扇区或未命中分类，未命中再分派到 PTW、LLPTW、HPTW 或 MissQueue。
4. **完成**：响应经 Arbiter3 汇聚 cache、PTW、LLPTW 三类 8 项扇区，再由每端口 Arbiter1 输出；端口 0 在 `io_tlb_0_resp_ready` 为高时完成消费，端口 1 没有 ready 端口，DUT 视为恒接受。`tlbCounter` 在响应被消费时递减。
5. **取消与恢复**：`flush` 由 sfence 有效或 satp/vsatp/hgatp/priv_virt 变化产生，清空 `tlbCounter`、MissQueue、预取历史与缓存有效条目，并把在途内存响应登记为可丢弃；WFI 请求经一拍延迟阻塞新的内存请求，并在无 `waiting_resp` 后两拍给出 `wfiSafe`。

### 数据与控制通路

| 逻辑接口 | 生产者 / 消费者 | 方向 | 事务阶段 | 有效与背压约束 |
| --- | --- | --- | --- | --- |
| `control.clock` | 时钟源 / DUT | 控制 | 全程 | 上升沿采样；无握手 |
| `control.reset` | 复位源 / DUT | 控制 | 恢复 | 同步高有效复位清空状态与 valid |
| `mem.a` | DUT / 内存或 L2 | 输出 | 处理/完成请求 | `a_valid` 受 `~flush` 与 `~wfi` 门控，`a_ready` 反向背压 |
| `mem.d` | 内存或 L2 / DUT | 输入 | 完成 | `d_valid` 有效即接收一拍 256 位数据 |
| `mmu.port0.req` | 端口 0 请求方 / DUT | 输入 | 产生/接受 | `ready` 与 `valid` 同拍接受，未接受保持 payload |
| `mmu.port0.resp` | DUT / 端口 0 请求方 | 输出 | 完成 | 有 `resp_ready`；未 ready 时 valid 与 payload 保持 |
| `mmu.port1.req` | 端口 1 请求方 / DUT | 输入 | 产生/接受 | 端口 0 无请求时才可接受；未接受保持 payload |
| `mmu.port1.resp` | DUT / 端口 1 请求方 | 输出 | 完成 | 无 ready，DUT 视为每拍恒接受 |
| `tlb.sfence` | 控制模块 / DUT | 控制 | 取消/恢复 | 有效即触发刷新；无 ready |
| `tlb.wfi` | 控制模块 / DUT | 控制 | 取消/恢复 | 请求经延迟阻塞内存请求，安全点回送 |
| `csr.tlb_config` | CSR / DUT | 控制 | 处理 | 经一拍延迟后实时使用；变化可触发刷新 |
| `csr.distribute` | CSR / DUT | 控制 | 处理 | 写 PMP 配置；无握手返回 |
| `perf.counters` | DUT / 观察者 | 输出 | 观察 | 寄存器输出；无背压 |
| `dft.sram_bist` | DFT 控制器 / DUT | 控制 | 观察/测试 | SRAM 旁路 BIST 访问，功能模式下不参与翻译 |
| `dft.sram_sideband` | SRAM 宏 / DUT | 输入 | 测试/时钟 | 保持、旁路、辅助时钟输入，透传给存储宏 |
| `dft.clockgate` | DFT 控制器 / DUT | 控制 | 测试/时钟 | 时钟门控测试使能，透传 |

正常路径为 `mmu.port*.req` → arb1 → arb2 → PtwCache → 命中或未命中分派 → PTW/LLPTW/HPTW/MissQueue → `mem.a`/`mem.d` → Arbiter3 → `mmu.port*.resp`。控制路径为 sfence/WFI/CSR 对缓存、队列与内存请求的门控；错误路径体现为响应中的 `pf`、`af`、`gpf`、`gaf` 标志；被刷新取消的事务通过 `flush_latch` 丢弃其迟到内存响应。

### 关键资源与冲突

| 资源 | 类型 / 容量 | 写入 / 产生 | 读取 / 消费 | 冲突 / 优先级 | 观测点 |
| --- | --- | --- | --- | --- | --- |
| PtwCache 条目 | SRAM/entry，l0、l1、l2、l3 与 SP | refill 写入 `io_refill_valid` | 查表请求 `io_req_*` | refill 与 wakeup 冲突时阻塞新请求 | `mmu.port*.resp` 的 hit/bypassed |
| MissQueue | Queue/40 项 | mq_arb 入队 | arb2 输入 2 出队 | 满时反压 mq_arb；flush 清空 | `mmu.port*.resp` 缺失与重试 |
| tlbCounter | 6 位计数/上限 40 | 接受客户端请求递增 | 消费响应递减 | 达 40 阻塞两端口准入 | `mmu.port*.req` ready |
| 预取历史 | 4 项 | 每次预取推进 | 去重比较 | 与主请求同路径竞争；flush 清空 | `mem.a` 预取地址 |
| refill 数据 | 2×256 位 | `auto_out_d` 两拍写入 | 512 位扇区拼装 | 按拍交替写入 `refill_data_0/1` | `mem.d` 与 cache refill |
| LLPTW 内存槽 | 6 个内存源 ID 0 到 5 | LLPTW 发起 | 响应按 `source<6` 回收 | 与 PTW/HPTW/Bitmap 竞争 mem_arb | `mem.a_bits_source` |
| PTW/HPTW | 单次遍历状态 | 请求进入 | 响应返回 | PTW 单未完成，HPTW 由 PTW/LLPTW 共享 | `mem.a`/`mem.d` |

### 时序与状态

请求准入是当拍组合判断：端口 0 的 ready 等于 `tlbCounter<40` 与 arb2 输入 3 ready 的与；端口 1 还要求端口 0 无请求。被接受请求写入 PtwCache 流水，响应 valid 在至少两级后出现。PtwCache refill 与 bitmap wakeup 会阻塞新请求受理；命中为稳定条目，`bypassed` 表示请求与在途 refill 数据重叠而从 refill 数据旁路返回，此时不按稳定命中处理。响应以 8 项扇区由 Arbiter3 汇聚，端口 0 可被 `resp_ready` 反压，端口 1 恒接受。复位为高有效并同步清空缓存有效位、队列、计数器、预取历史与所有 valid；复位释放后输出 valid 保持低，直到新请求产生。无公开控制状态机编码，状态表只列出 `s2xlate` 与内存源 ID 等外部可见编码。

```mermaid
flowchart LR
    P0[Port0 requester]
    P1[Port1 requester]
    C[Consumer]
    MEM[Memory or L2]
    CSR[CSR and control]
    subgraph DUT["DUT: L2TLB"]
        ARB[arb1 and arb2]
        CACHE[PtwCache]
        WALK[PTW LLPTW HPTW MissQueue]
        RESP[Arbiter3 and Arbiter1]
        FLUSH[flush and wfi]
        CACHE --> WALK
        WALK --> CACHE
    end
    P0 -->|mmu.port0.req| ARB
    P1 -->|mmu.port1.req| ARB
    ARB --> CACHE
    WALK -->|mem.a| MEM
    MEM -->|mem.d| CACHE
    RESP -->|mmu.port0.resp| P0
    RESP -->|mmu.port1.resp| P1
    CSR -.->|flush wfi csr| FLUSH
    FLUSH -.-> CACHE
    CACHE --> RESP
    WALK --> RESP
    RESP --> C
```

## 功能行为

### P-REQUEST-ADMIT：双端口请求准入与在途计数

本行为描述两个客户端端口如何被仲裁并进入下游请求路径，是全部翻译事务的入口。

**激励条件**：`io_tlb_0_req_0_valid` 或 `io_tlb_1_req_0_valid` 为高，payload `vpn[37:0]` 与 `s2xlate[1:0]` 稳定；`tlbCounter` 小于 40；arb2 输入 3 可用，即更高优先级的 HPTW、PTW 转 LLPTW、MissQueue 请求未占用且 PtwCache 请求入口可接受。

**处理过程**：arb1 对端口 0、端口 1 做固定优先仲裁，端口 0 有效时屏蔽端口 1；被选中请求作为 arb2 的输入 3，源标识取仲裁选择位，端口 0 为 0、端口 1 为 1。arb2 再按 HPTW、PTW 转 LLPTW、MissQueue、客户端请求、预取的固定优先级把请求送往 PtwCache。

**输出与状态结果**：`io_tlb_0_req_0_ready` 直接反映端口 0 的接受条件，`io_tlb_1_req_0_ready` 在端口 0 无效且下游可接受时为高；被接受请求在下一拍使 `tlbCounter` 加 1，并把请求送入 PtwCache 请求流水。

**时延与顺序**：arb1 为纯组合仲裁，ready 与接受在同一拍完成；DUT 不在 arb1 内缓存未接受请求，故请求方必须在 `valid` 期间保持 payload。端口 0 对端口 1 为固定优先，不保证端口间公平。

**边界与恢复**：`tlbCounter` 达到 40 时两端口均不再接受新请求，形成入口背压；`flush` 在时钟沿把 `tlbCounter` 清零并丢弃未消费事务；`reset` 同样清零。端口 1 在端口 0 持续有效时可能长期等待，这是优先级仲裁的直接结果。

**配置裁剪**：本路径没有可覆盖参数；`s2xlate` 原样传给下游，不在准入阶段做裁剪。Bitmap 特性只在响应组装阶段通过 `bitmap_enable` 影响字段，不改变准入条件。

**证据**：E-RTL-ADMIT、E-REL-B0B90182CAD0、E-REL-9C106C1B3AF2。完整位置见附录 C。

### P-LOOKUP-SECTOR：PTE 缓存查找与命中分类

本行为描述 PtwCache 如何把一次请求转换为 8 项 PTE 扇区或未命中分类。

**激励条件**：PtwCache 请求入口 `io_req_valid` 有效且 `io_req_ready` 为高，即当前不处于 refill 写入或 bitmap wakeup 冲突；请求携带 `vpn`、`s2xlate`、源标识、`isFirst`、`isHptwReq` 与 hptwId。

**处理过程**：PtwCache 在 l0、l1、l2、l3 与 SP 级别并行查找，依据请求的 `s2xlate` 和页表级别选择有效命中；命中时给出 8 项 stage1 条目、`ppn_low`、`valididx` 与 `pteidx`；未命中时给出 `toFsm` 的级别命中信息与 `bitmapCheck` 分类，供后续决定走 PTW、LLPTW、HPTW 或 MissQueue。

**输出与状态结果**：`io_resp_valid` 有效时输出 `hit`、`bypassed`、`prefetch`、`toFsm_l1Hit/l2Hit/l3Hit/stage1Hit`、`ppn` 与 8 项条目字段；`bypassed` 表示请求所需条目与在途 refill 数据重叠，响应来自 refill 数据而非稳定条目。

**时延与顺序**：查找是至少两级流水，`io_req_ready` 为组合的 `stageReq_ready`，响应在 `valid_2` 有效时出现；同一拍只处理一个 PtwCache 请求，因此端口间请求在缓存入口串行化。精确命中周期取决于流水级数，未运行仿真，登记为 OPEN-DETAIL-02。

**边界与恢复**：refill 或 bitmap wakeup 冲突会阻止新请求进入，形成缓存入口背压；`bypassed` 不被当作稳定命中，避免把未完成写入当作一致条目。`flush` 使各级 refill 与有效条目失效；sfence 地址可选择清除 l0 对应组。未命中不阻止请求已进入缓存流水。

**配置裁剪**：`io_csr_mPBMTE` 与 `io_csr_hPBMTE` 控制 PBMT 相关处理；顶层 `bitmap_enable = mbmc_BME & ~mbmc_CMODE` 选择是否使用 Bitmap 的连续 PTE 信息组装响应。无 RTL 参数可覆盖缓存几何。

**证据**：E-RTL-LOOKUP、E-REL-9055DDAEAC4A。完整位置见附录 C。

### P-MISS-DISPATCH：未命中分派与页表遍历

本行为描述缓存未命中后如何在 PTW、LLPTW、HPTW、MissQueue 与预取之间分派。

**激励条件**：PtwCache 响应 `valid` 且 `hit` 为低；分类信号给出 `bypassed`、`isFirst`、`isHptwReq`、`toFsm_l1Hit` 与 `bitmapCheck` 跳转信息；相关遍历器或队列的 ready 有效。

**处理过程**：需要完整页表遍历的请求进入 PTW；`l1Hit` 或 `bitmapCheck` 指向大页连续填充的请求进入 LLPTW；G-stage 翻译请求经 hptw_req_arb 进入 HPTW，PTW 与 LLPTW 共享该请求仲裁，HPTW 响应按 id 返回原请求方；需要等待后续探针的请求进入 40 项 MissQueue 并在稍后重新注入缓存请求路径。预取在缓存响应有效、`source` 不为 2、且未命中或预取命中、且 `isFirst` 时产生下一行 VPN 的预取请求。

**输出与状态结果**：PTW 在空闲时接受请求并最终返回 8 项扇区与 `source`；LLPTW 维护内存槽并输出 id 0 到 5 的读请求；HPTW 返回单条目 G-stage 结果；MissQueue 占用随入队增加、随 arb2 输入 2 出队减少；预取请求进入 arb2 输入 4，源标识固定为 2。

**时延与顺序**：遍历路径时延可变，取决于页表级数、内存响应和遍历器占用；PTW 单未完成，LLPTW 与 HPTW 有各自在途槽；arb2 固定优先级为 HPTW 高于 PTW 转 LLPTW、高于 MissQueue、高于客户端、高于预取。

**边界与恢复**：MissQueue 满时反压 mq_arb；`flush` 清空 MissQueue 与预取历史并使遍历状态复位；G-stage 与 VS-stage 的 `s2xlate` 编码决定是否请求 HPTW；预取去重保留最近 4 个请求，避免重复行。

**配置裁剪**：`mbmc_BME` 与 `mbmc_CMODE` 决定 Bitmap 加速是否启用；`vsatp_mode`、`hgatp_mode` 与 `priv_virt` 决定 `s2xlate` 取值；`mPBMTE`、`hPBMTE` 参与遍历中的 PBMT 处理。无参数化裁剪分支。

**证据**：E-RTL-MISS、E-REL-71A05DA06852、E-REL-8CA9D4D53FFA、E-REL-18599BE90BC0、E-REL-2E90F37D54AF、E-REL-1C595D6C88B2。完整位置见附录 C。

### P-MEM-REQUEST：内存读请求格式与仲裁

本行为描述 L2TLB 如何向内存发起 PTE 读取。

**激励条件**：PTW、LLPTW、HPTW 或 Bitmap 的 `mem_req_valid` 有效；`flush` 为低；WFI 请求延迟未阻塞；`auto_out_a_ready` 为高。

**处理过程**：mem_arb 对四类请求做固定优先仲裁，PTW 最高、其次 LLPTW、其次 HPTW、最后 Bitmap；PTW 请求的源 ID 固定为 6，HPTW 固定为 7，LLPTW 与 Bitmap 使用各自 4 位 id。输出地址取 `addr[47:6]` 并拼接 6 位零，保证 64 字节对齐。

**输出与状态结果**：`auto_out_a_valid` 为仲裁有效且未刷新且未被 WFI 阻塞；`auto_out_a_bits_source` 为选中源 ID；`auto_out_a_bits_address` 为 64 字节对齐地址。`mem_arb_io_out_ready = auto_out_a_ready & ~flush & ~wfiReq_delay`。

**时延与顺序**：仲裁为组合选择，无额外存储；同一拍最多一个内存读请求。源 ID 决定返回数据去向，因此请求与响应通过 `source` 关联。

**边界与恢复**：`flush` 或 WFI 延迟期间新请求被阻塞，`a_valid` 拉低；外部 `a_ready` 为低时形成背压，选中请求与未选中请求都需保持。flush 后迟到响应由 `flush_latch` 丢弃。

**配置裁剪**：该路径无参数；不同来源的 ID 由 Arbiter4 固定赋值，不随 CSR 变化。

**证据**：E-RTL-MEM-REQ、E-REL-D7C6FCE24A5A。完整位置见附录 C。

### P-MEM-RESPONSE：内存响应接收与扇区拼装

本行为描述 256 位内存数据如何拼成 512 位 PTE 扇区并分发给缓存、PTW、HPTW 与 Bitmap。

**激励条件**：`auto_out_d_valid` 有效，给出 `opcode[3:0]`、`size[2:0]`、`source[3:0]` 与 `data[255:0]`；对于读响应，`opcode[0]` 表示数据有效，`size` 参与拍数解码。

**处理过程**：`refill_helper_beats1` 依据 `opcode[0]` 与 `size` 判断是否需要第二拍；`refill_helper_counter` 在两拍之间切换；`refill_data_0` 与 `refill_data_1` 交替锁存，`{refill_data_1, refill_data_0}` 形成 512 位扇区。源 ID 解码为：0 到 5 属于 LLPTW，6 属于 PTW，7 属于 HPTW，`source[3]` 为 1 属于 Bitmap。

**输出与状态结果**：`ptw_io_mem_resp_valid` 在 PTW 源且扇区完成时有效，锁存 `resp_pte_r_6` 与扇区数据；`hptw_io_mem_resp_valid` 在 HPTW 源完成时有效，锁存 `resp_pte_r_7`；LLPTW 各槽分别锁存扇区；Bitmap 使用 `source[3]` 与对应 `data`。`waiting_resp_0..15` 跟踪在途内存响应。

**时延与顺序**：每个 `d_valid` 接收一拍 256 位，64 字节扇区需要两拍完成；响应按 `source` 分发，同一 `source` 的返回顺序由外部内存决定。`refill_helper_counter` 在拍间翻转，完成后回到初值。

**边界与恢复**：`flush` 时 `flush_latch` 记录仍有 `waiting_resp` 的源；对应迟到响应被丢弃，不写入缓存。响应 `source` 超出已知编码属于环境错误，未定义行为登记为 OPEN-ASSUME-02。复位清空 `refill_data`、计数器与等待位。

**配置裁剪**：无参数；扇区固定为 512 位，数据拍固定为 256 位。

**证据**：E-RTL-MEM-RESP。完整位置见附录 C。

### P-RESPONSE-ARBITRATION：响应汇聚与端口完成

本行为描述 cache、PTW、LLPTW 的响应如何汇聚成每端口 8 项扇区并完成事务。

**激励条件**：Arbiter3 输入 0 的 cache 响应、输入 1 的 PTW 响应、输入 2 的 LLPTW 响应中至少一个 `valid`；对应端口的响应消费者 `io_tlb_0_resp_ready` 有效，端口 1 恒接受。

**处理过程**：Arbiter3 按输入 0、1、2 的固定优先级选择一个 8 项扇区；两个 Arbiter3 实例分别服务端口 0 与端口 1，按 cache 响应的 `source` 与 `isHptwReq` 选择端口。Arbiter1 在每端口为单输入直通，`io_out_valid` 直接等于所选输入 valid。端口 0 的 `io_out_ready` 接 `io_tlb_0_resp_ready`，端口 1 的 `io_out_ready` 固定为 1。

**输出与状态结果**：`io_tlb_*_resp_valid` 与完整 `s1_entry`、`s1_addr_low`、`s1_ppn_low`、`s1_valididx`、`s1_pteidx`、`s1_pf`、`s1_af`、`s2_entry`、`s2_gpf`、`s2_gaf` 字段输出；响应被消费时 `tlbCounter` 递减，端口 0 按 `resp_ready` 与 valid 的与，端口 1 按 valid。

**时延与顺序**：Arbiter3 为组合仲裁，响应在生产者 valid 后同拍可见；扇区数据来自 cache 或遍历器寄存器。响应顺序不等同于请求顺序，端口响应没有请求 ID 字段，消费者需按返回的 tag/entry 关联；该关联假设登记为 OPEN-ASSUME-01。

**边界与恢复**：端口 0 反压时 valid 与 payload 必须保持；端口 1 无法反压，若消费者不能及时接收将丢帧，这是接口设计约束。`flush` 期间迟到响应被丢弃，且 `tlbCounter` 清零；同拍响应消费与新请求接受可同时发生，计数按两者差值更新。

**配置裁剪**：`bitmap_enable` 为高时按 Bitmap 信息选择 PTE 条目，为低时直接取扇区条目；该选择只影响响应字段组装，不改变仲裁优先级。

**证据**：E-RTL-RESP、E-REL-163656791E7F。完整位置见附录 C。

### P-FLUSH-WFI：刷新、排空与等待安全点

本行为描述 sfence、CSR 变化与 WFI 如何影响在途事务与内存请求。

**激励条件**：`io_sfence_valid` 有效，或 `satp_changed`、`vsatp_changed`、`hgatp_changed`、`priv_virt_changed` 任一为高；或 `io_wfi_wfiReq` 有效。

**处理过程**：`flush` 为上述五者之或，送到 PtwCache 各级、MissQueue、Bitmap、BitmapCache、预取与 PMP 相关逻辑；sfence 的 `rs1`、`rs2`、`addr`、`hv`、`hg` 先经一拍延迟再用于选择清除范围，l0 可按 `sfence_bits_addr[20:15]` 选择组。`wfiReq` 经一拍延迟后阻塞 `mem.a_valid`；`wfiSafe` 为 `wfiReq_delay & 无 waiting_resp` 再经一拍延迟。

**输出与状态结果**：`flush` 在下一时钟沿使 `tlbCounter` 清零、队列清空、缓存有效位失效，并把在途内存响应登记到 `flush_latch`；`io_wfi_wfiSafe` 在 WFI 请求后且所有在途响应结束后两拍输出。`mem.a_valid` 在 WFI 延迟期间为低。

**时延与顺序**：sfence 与 CSR 变化先经 DelayN 模块一拍锁存再使用；WFI 请求到 `wfiSafe` 至少两拍，并额外等待 `waiting_resp` 全零。flush 与正常请求同拍时 flush 优先，内存请求被阻塞。

**边界与恢复**：flush 后到达的旧内存响应通过 `flush_latch` 丢弃，新请求在 flush 释放后重新进入；若 flush 与响应同拍，按源码的 `~_GEN_384 & (flush & waiting_resp | flush_latch)` 更新，旧响应不写回。WFI 期间不会发起新页表读，但已发出的读仍需返回或被 flush 丢弃。复位清空所有等待位与 flush 锁存。

**配置裁剪**：sfence 的 rs1/rs2/addr/hv/hg 与 CSR 变化位决定刷新范围；无参数。`priv_fenceVirt` 与 `priv_virt_changed` 参与刷新来源。

**证据**：E-RTL-FLUSH、E-REL-BB35E59F83E1、E-REL-79A0577F65BE。完整位置见附录 C。

### P-CSR-PERMISSION：CSR 配置、PMP 与权限结果

本行为描述 CSR 配置如何实时影响翻译、PMP 检查与响应异常标志。

**激励条件**：`io_csr_tlb_*` 配置有效，包括 satp/vsatp/hgatp 的 mode、asid、ppn/vmid，mbmc 的 BME、CMODE、BCLEAR、BMA，priv 的 mxr、sum、vmxr、vsum、virt、virt_changed、fenceVirt、spvp、imode、dmode、debug，PBMTE 与 pmm 配置；`io_csr_distribute_csr_w_valid` 有效时写 PMP。

**处理过程**：CSR 先经 `DelayN_1` 一拍锁存，再分发给 PtwCache、PTW、HPTW、LLPTW、Bitmap、BitmapCache 与预取。PMP 模块由 distribute 写配置，PMPChecker 对 PTW、HPTW、LLPTW 与 Bitmap 的 PTE 读地址做 load/mmio 检查。pmm 配置与 PBMTE 参与权限与内存类型处理；`priv_virt` 与 vsatp/hgatp mode 共同决定 `s2xlate`。

**输出与状态结果**：翻译响应中的 `s1_pf`、`s1_af`、`s2_gpf`、`s2_gaf` 反映页错误、访问错误与 G-stage 错误；PMP 拒绝会体现为访问错误或 mmio 处理；`mPBMTE` 与 `hPBMTE` 影响 PBMT 字段解释。

**时延与顺序**：CSR 配置经一拍延迟后在同一拍用于所有子模块；`satp_changed` 等变化同时触发 flush，因此配置更新与缓存失效在同一时钟沿生效。PMP 写为 distribute 单拍写，无返回握手。

**边界与恢复**：配置变化触发 flush，旧的翻译结果不应在新配置下继续使用；`mbmc_BCLEAR` 清 Bitmap 缓存；`priv_fenceVirt` 参与虚拟化刷新。未提供 CSR 默认值，特性是否启用依赖运行时写入，登记为 OPEN-CONFIG-01。PMP 条目数量与地址匹配细节未在本文枚举，登记为 OPEN-DETAIL-01。

**配置裁剪**：`mbmc_BME` 与 `mbmc_CMODE` 控制 Bitmap 加速；`mPBMTE`、`hPBMTE` 控制 PBMT；`pmm_*` 控制内存类型；`vsatp_mode`、`hgatp_mode` 与 `priv_virt` 控制二级翻译。

**证据**：E-RTL-CSR、E-REL-E32C77CDB5CD。完整位置见附录 C。

### P-DFT-PASSTHROUGH：SRAM 测试与时钟旁路

本行为描述存储宏测试与时钟门控旁路端口如何透传，不影响正常翻译。

**激励条件**：`boreChildrenBd_bore_*`、`boreChildrenBd_bore_1_*`、`boreChildrenBd_bore_2_*`、`sigFromSrams_bore_*` 至 `sigFromSrams_bore_20_*` 以及 `cg_bore_cgen`、`cg_bore_1_cgen` 由 DFT/时钟控制驱动。

**处理过程**：这些端口在顶层连接到 BitmapCache 的 SRAM 测试与时钟旁路引脚，包括 array、all、req、ack、writeen、be、addr、indata、readen、addr_rd、outdata、ram_hold、ram_bypass、bp_clken、aux_clk、aux_ckbp、mcp_hold 与 cgen。

**输出与状态结果**：`bore_*_ack` 与 `bore_*_outdata` 由 BitmapCache 返回；其余为输入控制。功能模式下这些信号不参与 PTE 查找或翻译结果。

**时延与顺序**：时序由 SRAM 宏和时钟门控定义，顶层仅连线；本文不声明具体建立/保持或 BIST 时序。

**边界与恢复**：DFT 模式与功能模式的互斥、BIST 期间的数据破坏与恢复不在本文验证范围；登记为 OPEN-DFT-01。复位不改变测试旁路语义。

**配置裁剪**：无顶层参数；DFT 使能由外部控制，未在 CSR 中建模。

**证据**：E-RTL-DFT、E-REL-FA566EC47B45。完整位置见附录 C。

### P-PERF：性能计数观测

本行为描述 19 个 6 位性能计数如何对子模块事件进行寄存输出。

**激励条件**：时钟运行且复位释放；PTW、PtwCache、LLPTW 等子模块产生各自的性能事件。

**处理过程**：顶层把 LLPTW 的 4 个计数、PtwCache 的 8 个计数和 PTW 的 7 个计数分别先写入一个寄存器 `io_perf_*_value_REG`，再写入第二级寄存器 `io_perf_*_value_REG_1`。

**输出与状态结果**：`io_perf_0_value` 至 `io_perf_18_value` 输出二级寄存器的 6 位值；计数器只用于观察，不反馈到翻译控制。

**时延与顺序**：从子模块事件到输出经过两级寄存器，至少两拍；各计数相互独立，复位后为 0。

**边界与恢复**：6 位计数会自然回绕；复位清空两级寄存器。计数溢出与饱和策略未定义，登记为 OPEN-VERIFY-01。

**配置裁剪**：无参数；计数通道数量固定为 19。

**证据**：E-RTL-PERF。完整位置见附录 C。

## 验证策略与 Testplan

### 验证策略

采用分层策略：对入口和出口协议使用 assume/assert 约束；对命中/未命中与响应内容使用参考模型和 scoreboard；对多级遍历与内存交互使用序列检查；对刷新和 WFI 使用恢复序列与计数检查；对边界和在途上限使用覆盖点。由于未运行仿真、formal 或覆盖率工具，所有动态结果保持 Planned/Unrun/Open。

**优先级原则**

- `P0`：请求准入、响应完成、在途计数、内存请求格式、刷新的数据与死锁风险。
- `P1`：命中/未命中分类、遍历分派、CSR 权限、边界与恢复覆盖。
- `P2`：性能计数与 DFT 旁路等可观测性风险。

### 验证架构与采样点

| 组件 | 责任 | 输入 / 输出 | 采样点或工件 |
| --- | --- | --- | --- |
| `stimulus` | 产生合法、背压与边界请求 | `mmu.port0.req`、`mmu.port1.req`、`mem.d`、csr 与 sfence/WFI | 输入采样条件 |
| `monitor` | 采集接受、完成、刷新与内存事务 | `mmu.port*.req/resp`、`mem.a/d` | 事务记录与事件 |
| `checker` | 比较扇区内容、端口、计数与异常标志 | monitor 与参考模型 | 断言、scoreboard 日志 |
| `formal harness` | 绑定时钟复位、约束输入并观察响应 | DUT 与 assumptions | 未编译的属性草稿 |

### 功能分组

`<FG-API>`

- FC-INPUT-CONTRACT：请求 valid/ready、payload 保持与双端口优先级。
- FC-OUTPUT-CONTRACT：响应 valid/payload 保持与端口消费约束。

`<FG-CORE>`

- FC-LOOKUP：PtwCache 命中、旁路与未命中分类。
- FC-MISS-WALK：PTW、LLPTW、HPTW、MissQueue 分派与返回。
- FC-MEMORY：内存读地址、源 ID、两拍扇区拼装。
- FC-RESPONSE：响应汇聚、端口选择与在途计数。

`<FG-RECOVERY>`

- FC-FLUSH：sfence、CSR 变化、WFI 与在途响应丢弃。
- FC-CSR：配置实时使用、PMP/PMM 与异常标志。

`<FG-DFT>`

- FC-DFT：SRAM 测试与时钟旁路透传。

### Testplan

| 优先级 | FC | CK | Style | 关联行为 | 检查机制 | 激励 / 前置条件 | 可观察结果 | Coverage / 场景 | 关闭标准 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| P0 | `FC-INPUT-CONTRACT` | `CK-API-REQ` | Assume | `P-REQUEST-ADMIT` | Assertion | 两端口 valid 与 payload 稳定，`tlbCounter<40` | `mmu.port*.req` ready 与接受 | `COV-NORMAL` / `CASE-NORMAL` | 所有接受事件前 payload 稳定且无 X |
| P0 | `FC-OUTPUT-CONTRACT` | `CK-API-RESP-READY` | Assume | `P-RESPONSE-ARBITRATION` | Assertion | 端口 0 ready 有效时 valid/payload 保持；端口 1 恒接受 | `mmu.port*.resp` | `COV-NORMAL` / `CASE-NORMAL` | 反压期间 payload 不变且端口 1 无丢帧 |
| P0 | `FC-RESPONSE` | `CK-ADMIT-COUNT` | Seq | `P-REQUEST-ADMIT`、`P-RESPONSE-ARBITRATION` | Scoreboard | 随机并发请求与响应 | `tlbCounter` 与 ready 变化 | `COV-OUTSTANDING` / `CASE-BOUNDARY` | 计数始终 0 到 40 且与接受/消费差一致 |
| P1 | `FC-LOOKUP` | `CK-LOOKUP-HIT` | Seq | `P-LOOKUP-SECTOR` | Scoreboard | 预置命中条目后发请求 | 命中扇区与 tag/entry | `COV-NORMAL` / `CASE-NORMAL` | 命中字段与参考模型一致 |
| P1 | `FC-LOOKUP` | `CK-LOOKUP-MISS` | Seq | `P-LOOKUP-SECTOR`、`P-MISS-DISPATCH` | Scoreboard | 未命中 VPN 与 refill 重叠 | `bypassed` 与分派目标 | `COV-BOUNDARY` / `CASE-BOUNDARY` | 旁路不误判命中且分派正确 |
| P0 | `FC-MISS-WALK` | `CK-MISS-DISPATCH` | Seq | `P-MISS-DISPATCH` | Scoreboard | 多级页表、G-stage、大页请求 | PTW/LLPTW/HPTW/MissQueue 请求 | `COV-NORMAL` / `CASE-NORMAL` | 每类未命中进入预期遍历器并返回 |
| P0 | `FC-MEMORY` | `CK-MEM-REQ-FORMAT` | Assert | `P-MEM-REQUEST` | Assertion | walker 请求与 `a_ready` | `mem.a` valid/source/address | `COV-NORMAL` / `CASE-NORMAL` | 地址 64 字节对齐且源 ID 正确 |
| P0 | `FC-MEMORY` | `CK-MEM-RESP-ASSEMBLE` | Seq | `P-MEM-RESPONSE` | Scoreboard | 两拍 256 位读响应 | 512 位扇区与目标锁存 | `COV-NORMAL` / `CASE-NORMAL` | 拼装顺序与 source 分发正确 |
| P0 | `FC-RESPONSE` | `CK-RESP-COMPLETE` | Scoreboard | `P-RESPONSE-ARBITRATION` | Scoreboard | 三类响应并发 | 端口 valid 与字段 | `COV-NORMAL` / `CASE-NORMAL` | 每事务在正确端口完成且计数递减 |
| P0 | `FC-FLUSH` | `CK-FLUSH-DRAIN` | Seq | `P-FLUSH-WFI` | Assertion + scoreboard | sfence 或 CSR 变化时存在在途响应 | `flush_latch`、计数与响应 | `COV-RECOVERY` / `CASE-RECOVERY` | flush 后无旧响应写回且计数清零 |
| P1 | `FC-FLUSH` | `CK-WFI-SAFE` | Assert | `P-FLUSH-WFI` | Assertion | WFI 请求与在途响应 | `io_wfi_wfiSafe`、`mem.a_valid` | `COV-RECOVERY` / `CASE-RECOVERY` | 无在途响应后两拍内 wfiSafe 有效 |
| P1 | `FC-CSR` | `CK-CSR-PERM` | Seq | `P-CSR-PERMISSION` | Scoreboard | satp/vsatp/hgatp、PMP、pmm 配置 | 响应 pf/af/gpf/gaf 与 mem 请求 | `COV-CSR` / `CASE-CSR` | 权限与异常标志和模型一致 |
| P2 | `FC-RESPONSE` | `CK-PERF-COUNTER` | Cover | `P-PERF` | Coverage | 正常与背压流量 | `perf.counters` | `COV-PERF` / `CASE-NORMAL` | 19 个计数均有非零采样 |
| P2 | `FC-DFT` | `CK-DFT-PASS` | Cover | `P-DFT-PASSTHROUGH` | Coverage | DFT 旁路激励 | `bore_*_ack` 与 `outdata` | `COV-DFT` / `CASE-DFT` | 旁路路径可达且不影响翻译 |
| P1 | `FC-LOOKUP` | `CK-COVER-BOUNDARY` | Cover | `P-LOOKUP-SECTOR` | Coverage | refill 重叠、满队列、端口 0 持续优先 | 边界事件 | `COV-BOUNDARY` / `CASE-BOUNDARY` | 各边界分箱在检查通过后命中 |
| P1 | `FC-FLUSH` | `CK-COVER-RECOVERY` | Cover | `P-FLUSH-WFI` | Coverage | flush 与 WFI 组合 | 恢复事件 | `COV-RECOVERY` / `CASE-RECOVERY` | 各恢复分箱在检查通过后命中 |

### Coverage Summary

| Coverage ID | 目标行为 | 观察事件 | 重要取值 / 分箱 | 依赖 / 交叉 | 非法 / 忽略条件 | 有效性保护 | 关闭标准 | 状态 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `COV-NORMAL` | 正常翻译与响应 | 请求接受且响应完成 | 端口 0、端口 1、命中、未命中 | 端口 × 命中类型 | 含 X 或不合法 ready 采样 | 对应 CK 通过 | 端口与命中类型交叉均命中 | Planned |
| `COV-OUTSTANDING` | 在途计数与上限 | 接受或消费事件 | 0、1、39、40 | 端口 × 计数 | 计数越界不采样 | CK-ADMIT-COUNT 通过 | 四个计数分箱均命中 | Planned |
| `COV-BOUNDARY` | 背压、旁路、满队列 | 等待或旁路事件 | refill 重叠、MissQueue 满、端口 0 阻塞端口 1 | 边界类型 × 端口 | 非法激励不采样 | 边界检查通过 | 各分箱命中 | Planned |
| `COV-RECOVERY` | flush 与 WFI 恢复 | flush 后新请求完成或 wfiSafe | sfence、CSR 变化、WFI | 恢复类型 × 在途数 | 非法激励不采样 | CK-FLUSH-DRAIN、CK-WFI-SAFE 通过 | 各恢复分箱命中 | Planned |
| `COV-CSR` | CSR 权限与异常 | 响应含 pf/af/gpf/gaf 或正常 | 配置组合与异常类型 | 配置 × 异常 | 未写入配置不采样 | CK-CSR-PERM 通过 | 主要组合命中 | Planned |
| `COV-PERF` | 性能计数可观测 | 计数非零采样 | 19 个计数 | 计数 × 流量类型 | 复位期间不采样 | CK-PERF-COUNTER 通过 | 所有计数至少一次非零 | Planned |
| `COV-DFT` | SRAM 旁路可达 | bore ack 或 outdata | 三个 bore 通道 | 通道 × 读/写 | 功能模式不采样 | CK-DFT-PASS 通过 | 三通道均命中 | Planned |

## 形式化属性契约

### 契约边界与执行条件

| 项目 | 约束或定义 | 依据 / 状态 |
| --- | --- | --- |
| 时钟与复位 | `clock` 上升沿采样，`reset` 高有效同步复位；复位释放后 valid 为低 | `E-RTL-PORTS`、`E-RTL-FLUSH` |
| X 态与未知值 | 请求、响应与 CSR 输入在采样时不得含 X/Z | `OPEN-VERIFY-01` |
| 公平性与等待界限 | 端口 0 固定优先于端口 1；不声明端口 1 最大等待上界 | `E-RTL-ADMIT`、`OPEN-ASSUME-01` |
| Harness 边界 | 绑定顶层 381 端口，假设内存按 source 返回合法数据 | `E-RTL-PORTS`、`OPEN-ASSUME-02` |

### 属性实现状态

| CK | 类型 | 契约 | 当前实现 | 属性状态 | 签核状态 |
| --- | --- | --- | --- | --- | --- |
| `CK-API-REQ` | Assume | 接受时 payload 稳定且无 X | 未实现 | Planned | OPEN |
| `CK-API-RESP-READY` | Assume | 端口 0 反压时 valid/payload 保持 | 未实现 | Planned | OPEN |
| `CK-ADMIT-COUNT` | Assert | `tlbCounter` 等于接受减消费且不超过 40 | 未实现 | Planned | OPEN |
| `CK-LOOKUP-HIT` | Assert | 命中扇区与参考模型一致 | 未实现 | Planned | OPEN |
| `CK-LOOKUP-MISS` | Assert | 未命中不被当作稳定命中 | 未实现 | Planned | OPEN |
| `CK-MISS-DISPATCH` | Assert | 未命中进入预期遍历器 | 未实现 | Planned | OPEN |
| `CK-MEM-REQ-FORMAT` | Assert | `mem.a` 地址 64 字节对齐且源 ID 合法 | 未实现 | Planned | OPEN |
| `CK-MEM-RESP-ASSEMBLE` | Assert | 两拍数据按序拼成 512 位扇区 | 未实现 | Planned | OPEN |
| `CK-RESP-COMPLETE` | Assert | 每事务在正确端口完成一次 | 未实现 | Planned | OPEN |
| `CK-FLUSH-DRAIN` | Assert | flush 后旧响应不写回 | 未实现 | Planned | OPEN |
| `CK-WFI-SAFE` | Assert | 无在途响应后两拍内 wfiSafe | 未实现 | Planned | OPEN |
| `CK-CSR-PERM` | Assert | 权限与异常标志与配置一致 | 未实现 | Planned | OPEN |
| `CK-PERF-COUNTER` | Cover | 19 个计数可达非零 | 未实现 | Planned | OPEN |
| `CK-DFT-PASS` | Cover | 三个 bore 通道可达 | 未实现 | Planned | OPEN |
| `CK-COVER-BOUNDARY` | Cover | 旁路、满队列、端口阻塞可达 | 未实现 | Planned | OPEN |
| `CK-COVER-RECOVERY` | Cover | flush/WFI 恢复路径可达 | 未实现 | Planned | OPEN |

### Assume

`CK-API-REQ`：在 `req_valid && req_ready` 成立时，`vpn`、`s2xlate` 在该拍保持稳定且不含 X/Z。`CK-API-RESP-READY`：端口 0 在 `resp_valid && !resp_ready` 期间必须保持 `resp_valid` 与 payload；端口 1 没有 ready，环境必须在 valid 拍消费。内存侧假设 `d_valid` 的 source 属于 0 到 15 且数据完整，`a_ready` 不带组合环路。

### Assert

`CK-ADMIT-COUNT`：`tlbCounter` 的次态等于当前值加本拍两端口接受数减本拍两端口完成数，且始终在 0 到 40。`CK-LOOKUP-HIT`：命中时输出扇区的 8 项条目、tag、level、permission 与参考模型一致。`CK-LOOKUP-MISS`：`bypassed` 或 `hit=0` 时不产生稳定命中字段。`CK-MISS-DISPATCH`：每种未命中分类在对应遍历器 ready 时进入其请求通道。`CK-MEM-REQ-FORMAT`：`a_valid` 时 `a_address[5:0]==0` 且 `a_source` 属于合法来源。`CK-MEM-RESP-ASSEMBLE`：两拍完成后 `{refill_data_1, refill_data_0}` 等于两拍数据的拼接。`CK-RESP-COMPLETE`：一个被接受请求在对应端口产生且仅产生一次响应。`CK-FLUSH-DRAIN`：flush 后 `flush_latch` 覆盖的在途 source 响应不进入缓存写入。`CK-WFI-SAFE`：`wfiReq` 后无 `waiting_resp` 时，`wfiSafe` 在两个时钟沿内为高。`CK-CSR-PERM`：PMP/PMM 拒绝时对应 `af`/`pf`/`gpf`/`gaf` 置位且数据不返回。上述属性均未实现或运行。

### Cover

`CK-PERF-COUNTER`：在正常流量和背压下分别采样 19 个 `perf` 输出，要求每个计数至少一次非零。`CK-DFT-PASS`：三个 bore 通道各产生一次 req/ack 或读数据。`CK-COVER-BOUNDARY`：refill 与请求重叠、MissQueue 满、端口 0 连续阻塞端口 1 三类事件各命中一次。`CK-COVER-RECOVERY`：sfence、CSR 变化、WFI 三类恢复各命中一次，且对应检查通过后才计入。当前无覆盖结果。

## Sign-off 与开放项

### 开放项

| ID | 缺口或问题 | 影响 | 关闭动作与所需证据 | 状态 |
| --- | --- | --- | --- | --- |
| `OPEN-VERIFY-01` | 未运行仿真、综合、回归、断言编译、formal 与覆盖率工具 | 全部动态与形式化结论 | 编译并运行动态/形式化环境，保存日志与覆盖数据库 | Open |
| `OPEN-DETAIL-01` | PtwCache 组相联几何、替换策略与 PMP 条目数量未完全枚举 | 容量与冲突分析 | 读取 SRAM 参数并补充结构表或给出仿真测量 | Open |
| `OPEN-DETAIL-02` | `bypassed` 精确触发与缓存命中周期未仿真确认 | 时延与旁路判定 | 用定向仿真测量命中、旁路与未命中周期 | Open |
| `OPEN-ASSUME-01` | 端口响应无请求 ID，响应顺序与请求顺序不必一致 | 消费者关联与顺序检查 | 明确消费者按 tag/entry 关联的协议文档与检查 | Open |
| `OPEN-ASSUME-02` | 内存 AXI 式协议合规性与 source 返回规则依赖环境 | 内存接口正确性 | 增加协议检查器并约束 source 合法 | Open |
| `OPEN-CONFIG-01` | CSR 默认值与特性门控的实际启用状态未提供 | 配置裁剪结论 | 提供复位后 CSR 值或配置脚本 | Open |
| `OPEN-DFT-01` | SRAM BIST/旁路与功能模式互斥未验证 | DFT 端口行为 | 提供 DFT 模式说明与 BIST 序列 | Open |

### 签核状态

| 项目 | 状态 | 依据 |
| --- | --- | --- |
| I/O mapping | Pass | `E-RTL-PORTS`、附录 A 381 端口 |
| Testplan | Review | `FC-*`、`CK-*` 追溯 |
| Formal / assertion | Unrun | `OPEN-VERIFY-01` |
| Regression / coverage | Unrun | `OPEN-VERIFY-01` |
| 当前文档状态 | Draft | `OPEN-VERIFY-01`、`OPEN-DETAIL-02` |

## 附录 A：I/O 定义与接口约束

| IO-ID | 正文逻辑接口 | 源字段 / 端口分组 | 定义位置 | 方向 / 位宽 | 配置状态 | 精确 RTL I/O | 协议 / 对端 | 证据 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `IO-000` | `control.clock` | 时钟/复位 | `inputs/L2TLB/L2TLB.sv:47` | `I/1` | Generated | `clock` | 时钟输入，上升沿采样 | `E-RTL-PORTS` |
| `IO-001` | `control.reset` | 时钟/复位 | `inputs/L2TLB/L2TLB.sv:48` | `I/1` | Generated | `reset` | 高有效同步复位 | `E-RTL-PORTS` |
| `IO-002` | `mem.a` | 内存读请求 | `inputs/L2TLB/L2TLB.sv:49` | `I/1` | Generated | `auto_out_a_ready` | AXI 式读请求 ready，反向背压 | `E-RTL-PORTS` |
| `IO-003` | `mem.a` | 内存读请求 | `inputs/L2TLB/L2TLB.sv:50` | `O/1` | Generated | `auto_out_a_valid` | AXI 式读请求 valid，受 flush/WFI 门控 | `E-RTL-PORTS` |
| `IO-004` | `mem.a` | 内存读请求 | `inputs/L2TLB/L2TLB.sv:51` | `O/4` | Generated | `auto_out_a_bits_source` | 源 ID：0 到 5 LLPTW、6 PTW、7 HPTW、8 到 15 Bitmap | `E-RTL-PORTS` |
| `IO-005` | `mem.a` | 内存读请求 | `inputs/L2TLB/L2TLB.sv:52` | `O/48` | Generated | `auto_out_a_bits_address` | 64 字节对齐读地址 | `E-RTL-PORTS` |
| `IO-006` | `mem.d` | 内存读响应 | `inputs/L2TLB/L2TLB.sv:53` | `I/1` | Generated | `auto_out_d_valid` | 读响应 valid | `E-RTL-PORTS` |
| `IO-007` | `mem.d` | 内存读响应 | `inputs/L2TLB/L2TLB.sv:54` | `I/4` | Generated | `auto_out_d_bits_opcode` | 响应 opcode，bit0 表示数据有效 | `E-RTL-PORTS` |
| `IO-008` | `mem.d` | 内存读响应 | `inputs/L2TLB/L2TLB.sv:55` | `I/3` | Generated | `auto_out_d_bits_size` | 响应尺寸，参与拍数解码 | `E-RTL-PORTS` |
| `IO-009` | `mem.d` | 内存读响应 | `inputs/L2TLB/L2TLB.sv:56` | `I/4` | Generated | `auto_out_d_bits_source` | 响应源 ID，决定数据去向 | `E-RTL-PORTS` |
| `IO-010` | `mem.d` | 内存读响应 | `inputs/L2TLB/L2TLB.sv:57` | `I/256` | Generated | `auto_out_d_bits_data` | 256 位读数据，一拍 | `E-RTL-PORTS` |
| `IO-011` | `mmu.port0.req` | 端口0 请求 | `inputs/L2TLB/L2TLB.sv:58` | `O/1` | Generated | `io_tlb_0_req_0_ready` | 端口0 请求 ready，端口0 优先 | `E-RTL-PORTS` |
| `IO-012` | `mmu.port0.req` | 端口0 请求 | `inputs/L2TLB/L2TLB.sv:59` | `I/1` | Generated | `io_tlb_0_req_0_valid` | 端口0 请求 valid | `E-RTL-PORTS` |
| `IO-013` | `mmu.port0.req` | 端口0 请求 | `inputs/L2TLB/L2TLB.sv:60` | `I/38` | Generated | `io_tlb_0_req_0_bits_vpn` | 38 位虚拟页号 | `E-RTL-PORTS` |
| `IO-014` | `mmu.port0.req` | 端口0 请求 | `inputs/L2TLB/L2TLB.sv:61` | `I/2` | Generated | `io_tlb_0_req_0_bits_s2xlate` | 二级翻译类型 | `E-RTL-PORTS` |
| `IO-015` | `mmu.port0.resp` | 端口0 响应 | `inputs/L2TLB/L2TLB.sv:62` | `I/1` | Generated | `io_tlb_0_resp_ready` | 端口0 响应 ready，可反压 | `E-RTL-PORTS` |
| `IO-016` | `mmu.port0.resp` | 端口0 响应 | `inputs/L2TLB/L2TLB.sv:63` | `O/1` | Generated | `io_tlb_0_resp_valid` | 端口0 响应 valid | `E-RTL-PORTS` |
| `IO-017` | `mmu.port0.resp` | 端口0 响应 | `inputs/L2TLB/L2TLB.sv:64` | `O/2` | Generated | `io_tlb_0_resp_bits_s2xlate` | 响应二级翻译类型 | `E-RTL-PORTS` |
| `IO-018` | `mmu.port0.resp` | 端口0 响应 | `inputs/L2TLB/L2TLB.sv:65` | `O/35` | Generated | `io_tlb_0_resp_bits_s1_entry_tag` | 阶段1 条目 tag | `E-RTL-PORTS` |
| `IO-019` | `mmu.port0.resp` | 端口0 响应 | `inputs/L2TLB/L2TLB.sv:66` | `O/16` | Generated | `io_tlb_0_resp_bits_s1_entry_asid` | 阶段1 ASID | `E-RTL-PORTS` |
| `IO-020` | `mmu.port0.resp` | 端口0 响应 | `inputs/L2TLB/L2TLB.sv:67` | `O/14` | Generated | `io_tlb_0_resp_bits_s1_entry_vmid` | 阶段1 VMID | `E-RTL-PORTS` |
| `IO-021` | `mmu.port0.resp` | 端口0 响应 | `inputs/L2TLB/L2TLB.sv:68` | `O/1` | Generated | `io_tlb_0_resp_bits_s1_entry_n` | 阶段1 N 位 | `E-RTL-PORTS` |
| `IO-022` | `mmu.port0.resp` | 端口0 响应 | `inputs/L2TLB/L2TLB.sv:69` | `O/2` | Generated | `io_tlb_0_resp_bits_s1_entry_pbmt` | 阶段1 PBMT | `E-RTL-PORTS` |
| `IO-023` | `mmu.port0.resp` | 端口0 响应 | `inputs/L2TLB/L2TLB.sv:70` | `O/1` | Generated | `io_tlb_0_resp_bits_s1_entry_perm_d` | 阶段1 权限 D | `E-RTL-PORTS` |
| `IO-024` | `mmu.port0.resp` | 端口0 响应 | `inputs/L2TLB/L2TLB.sv:71` | `O/1` | Generated | `io_tlb_0_resp_bits_s1_entry_perm_a` | 阶段1 权限 A | `E-RTL-PORTS` |
| `IO-025` | `mmu.port0.resp` | 端口0 响应 | `inputs/L2TLB/L2TLB.sv:72` | `O/1` | Generated | `io_tlb_0_resp_bits_s1_entry_perm_g` | 阶段1 权限 G | `E-RTL-PORTS` |
| `IO-026` | `mmu.port0.resp` | 端口0 响应 | `inputs/L2TLB/L2TLB.sv:73` | `O/1` | Generated | `io_tlb_0_resp_bits_s1_entry_perm_u` | 阶段1 权限 U | `E-RTL-PORTS` |
| `IO-027` | `mmu.port0.resp` | 端口0 响应 | `inputs/L2TLB/L2TLB.sv:74` | `O/1` | Generated | `io_tlb_0_resp_bits_s1_entry_perm_x` | 阶段1 权限 X | `E-RTL-PORTS` |
| `IO-028` | `mmu.port0.resp` | 端口0 响应 | `inputs/L2TLB/L2TLB.sv:75` | `O/1` | Generated | `io_tlb_0_resp_bits_s1_entry_perm_w` | 阶段1 权限 W | `E-RTL-PORTS` |
| `IO-029` | `mmu.port0.resp` | 端口0 响应 | `inputs/L2TLB/L2TLB.sv:76` | `O/1` | Generated | `io_tlb_0_resp_bits_s1_entry_perm_r` | 阶段1 权限 R | `E-RTL-PORTS` |
| `IO-030` | `mmu.port0.resp` | 端口0 响应 | `inputs/L2TLB/L2TLB.sv:77` | `O/2` | Generated | `io_tlb_0_resp_bits_s1_entry_level` | 阶段1 页表级别 | `E-RTL-PORTS` |
| `IO-031` | `mmu.port0.resp` | 端口0 响应 | `inputs/L2TLB/L2TLB.sv:78` | `O/1` | Generated | `io_tlb_0_resp_bits_s1_entry_v` | 阶段1 有效位 | `E-RTL-PORTS` |
| `IO-032` | `mmu.port0.resp` | 端口0 响应 | `inputs/L2TLB/L2TLB.sv:79` | `O/41` | Generated | `io_tlb_0_resp_bits_s1_entry_ppn` | 阶段1 PPN | `E-RTL-PORTS` |
| `IO-033` | `mmu.port0.resp` | 端口0 响应 | `inputs/L2TLB/L2TLB.sv:80` | `O/3` | Generated | `io_tlb_0_resp_bits_s1_addr_low` | 低 3 位地址 | `E-RTL-PORTS` |
| `IO-034` | `mmu.port0.resp` | 端口0 响应 | `inputs/L2TLB/L2TLB.sv:81` | `O/3` | Generated | `io_tlb_0_resp_bits_s1_ppn_low_0` | PPN 低段 0 | `E-RTL-PORTS` |
| `IO-035` | `mmu.port0.resp` | 端口0 响应 | `inputs/L2TLB/L2TLB.sv:82` | `O/3` | Generated | `io_tlb_0_resp_bits_s1_ppn_low_1` | PPN 低段 1 | `E-RTL-PORTS` |
| `IO-036` | `mmu.port0.resp` | 端口0 响应 | `inputs/L2TLB/L2TLB.sv:83` | `O/3` | Generated | `io_tlb_0_resp_bits_s1_ppn_low_2` | PPN 低段 2 | `E-RTL-PORTS` |
| `IO-037` | `mmu.port0.resp` | 端口0 响应 | `inputs/L2TLB/L2TLB.sv:84` | `O/3` | Generated | `io_tlb_0_resp_bits_s1_ppn_low_3` | PPN 低段 3 | `E-RTL-PORTS` |
| `IO-038` | `mmu.port0.resp` | 端口0 响应 | `inputs/L2TLB/L2TLB.sv:85` | `O/3` | Generated | `io_tlb_0_resp_bits_s1_ppn_low_4` | PPN 低段 4 | `E-RTL-PORTS` |
| `IO-039` | `mmu.port0.resp` | 端口0 响应 | `inputs/L2TLB/L2TLB.sv:86` | `O/3` | Generated | `io_tlb_0_resp_bits_s1_ppn_low_5` | PPN 低段 5 | `E-RTL-PORTS` |
| `IO-040` | `mmu.port0.resp` | 端口0 响应 | `inputs/L2TLB/L2TLB.sv:87` | `O/3` | Generated | `io_tlb_0_resp_bits_s1_ppn_low_6` | PPN 低段 6 | `E-RTL-PORTS` |
| `IO-041` | `mmu.port0.resp` | 端口0 响应 | `inputs/L2TLB/L2TLB.sv:88` | `O/3` | Generated | `io_tlb_0_resp_bits_s1_ppn_low_7` | PPN 低段 7 | `E-RTL-PORTS` |
| `IO-042` | `mmu.port0.resp` | 端口0 响应 | `inputs/L2TLB/L2TLB.sv:89` | `O/1` | Generated | `io_tlb_0_resp_bits_s1_valididx_0` | 有效索引 0 | `E-RTL-PORTS` |
| `IO-043` | `mmu.port0.resp` | 端口0 响应 | `inputs/L2TLB/L2TLB.sv:90` | `O/1` | Generated | `io_tlb_0_resp_bits_s1_valididx_1` | 有效索引 1 | `E-RTL-PORTS` |
| `IO-044` | `mmu.port0.resp` | 端口0 响应 | `inputs/L2TLB/L2TLB.sv:91` | `O/1` | Generated | `io_tlb_0_resp_bits_s1_valididx_2` | 有效索引 2 | `E-RTL-PORTS` |
| `IO-045` | `mmu.port0.resp` | 端口0 响应 | `inputs/L2TLB/L2TLB.sv:92` | `O/1` | Generated | `io_tlb_0_resp_bits_s1_valididx_3` | 有效索引 3 | `E-RTL-PORTS` |
| `IO-046` | `mmu.port0.resp` | 端口0 响应 | `inputs/L2TLB/L2TLB.sv:93` | `O/1` | Generated | `io_tlb_0_resp_bits_s1_valididx_4` | 有效索引 4 | `E-RTL-PORTS` |
| `IO-047` | `mmu.port0.resp` | 端口0 响应 | `inputs/L2TLB/L2TLB.sv:94` | `O/1` | Generated | `io_tlb_0_resp_bits_s1_valididx_5` | 有效索引 5 | `E-RTL-PORTS` |
| `IO-048` | `mmu.port0.resp` | 端口0 响应 | `inputs/L2TLB/L2TLB.sv:95` | `O/1` | Generated | `io_tlb_0_resp_bits_s1_valididx_6` | 有效索引 6 | `E-RTL-PORTS` |
| `IO-049` | `mmu.port0.resp` | 端口0 响应 | `inputs/L2TLB/L2TLB.sv:96` | `O/1` | Generated | `io_tlb_0_resp_bits_s1_valididx_7` | 有效索引 7 | `E-RTL-PORTS` |
| `IO-050` | `mmu.port0.resp` | 端口0 响应 | `inputs/L2TLB/L2TLB.sv:97` | `O/1` | Generated | `io_tlb_0_resp_bits_s1_pteidx_0` | PTE 索引 0 | `E-RTL-PORTS` |
| `IO-051` | `mmu.port0.resp` | 端口0 响应 | `inputs/L2TLB/L2TLB.sv:98` | `O/1` | Generated | `io_tlb_0_resp_bits_s1_pteidx_1` | PTE 索引 1 | `E-RTL-PORTS` |
| `IO-052` | `mmu.port0.resp` | 端口0 响应 | `inputs/L2TLB/L2TLB.sv:99` | `O/1` | Generated | `io_tlb_0_resp_bits_s1_pteidx_2` | PTE 索引 2 | `E-RTL-PORTS` |
| `IO-053` | `mmu.port0.resp` | 端口0 响应 | `inputs/L2TLB/L2TLB.sv:100` | `O/1` | Generated | `io_tlb_0_resp_bits_s1_pteidx_3` | PTE 索引 3 | `E-RTL-PORTS` |
| `IO-054` | `mmu.port0.resp` | 端口0 响应 | `inputs/L2TLB/L2TLB.sv:101` | `O/1` | Generated | `io_tlb_0_resp_bits_s1_pteidx_4` | PTE 索引 4 | `E-RTL-PORTS` |
| `IO-055` | `mmu.port0.resp` | 端口0 响应 | `inputs/L2TLB/L2TLB.sv:102` | `O/1` | Generated | `io_tlb_0_resp_bits_s1_pteidx_5` | PTE 索引 5 | `E-RTL-PORTS` |
| `IO-056` | `mmu.port0.resp` | 端口0 响应 | `inputs/L2TLB/L2TLB.sv:103` | `O/1` | Generated | `io_tlb_0_resp_bits_s1_pteidx_6` | PTE 索引 6 | `E-RTL-PORTS` |
| `IO-057` | `mmu.port0.resp` | 端口0 响应 | `inputs/L2TLB/L2TLB.sv:104` | `O/1` | Generated | `io_tlb_0_resp_bits_s1_pteidx_7` | PTE 索引 7 | `E-RTL-PORTS` |
| `IO-058` | `mmu.port0.resp` | 端口0 响应 | `inputs/L2TLB/L2TLB.sv:105` | `O/1` | Generated | `io_tlb_0_resp_bits_s1_pf` | 阶段1 页错误 | `E-RTL-PORTS` |
| `IO-059` | `mmu.port0.resp` | 端口0 响应 | `inputs/L2TLB/L2TLB.sv:106` | `O/1` | Generated | `io_tlb_0_resp_bits_s1_af` | 阶段1 访问错误 | `E-RTL-PORTS` |
| `IO-060` | `mmu.port0.resp` | 端口0 响应 | `inputs/L2TLB/L2TLB.sv:107` | `O/38` | Generated | `io_tlb_0_resp_bits_s2_entry_tag` | 阶段2 条目 tag | `E-RTL-PORTS` |
| `IO-061` | `mmu.port0.resp` | 端口0 响应 | `inputs/L2TLB/L2TLB.sv:108` | `O/14` | Generated | `io_tlb_0_resp_bits_s2_entry_vmid` | 阶段2 VMID | `E-RTL-PORTS` |
| `IO-062` | `mmu.port0.resp` | 端口0 响应 | `inputs/L2TLB/L2TLB.sv:109` | `O/1` | Generated | `io_tlb_0_resp_bits_s2_entry_n` | 阶段2 N 位 | `E-RTL-PORTS` |
| `IO-063` | `mmu.port0.resp` | 端口0 响应 | `inputs/L2TLB/L2TLB.sv:110` | `O/2` | Generated | `io_tlb_0_resp_bits_s2_entry_pbmt` | 阶段2 PBMT | `E-RTL-PORTS` |
| `IO-064` | `mmu.port0.resp` | 端口0 响应 | `inputs/L2TLB/L2TLB.sv:111` | `O/38` | Generated | `io_tlb_0_resp_bits_s2_entry_ppn` | 阶段2 PPN | `E-RTL-PORTS` |
| `IO-065` | `mmu.port0.resp` | 端口0 响应 | `inputs/L2TLB/L2TLB.sv:112` | `O/1` | Generated | `io_tlb_0_resp_bits_s2_entry_perm_d` | 阶段2 权限 D | `E-RTL-PORTS` |
| `IO-066` | `mmu.port0.resp` | 端口0 响应 | `inputs/L2TLB/L2TLB.sv:113` | `O/1` | Generated | `io_tlb_0_resp_bits_s2_entry_perm_a` | 阶段2 权限 A | `E-RTL-PORTS` |
| `IO-067` | `mmu.port0.resp` | 端口0 响应 | `inputs/L2TLB/L2TLB.sv:114` | `O/1` | Generated | `io_tlb_0_resp_bits_s2_entry_perm_x` | 阶段2 权限 X | `E-RTL-PORTS` |
| `IO-068` | `mmu.port0.resp` | 端口0 响应 | `inputs/L2TLB/L2TLB.sv:115` | `O/1` | Generated | `io_tlb_0_resp_bits_s2_entry_perm_w` | 阶段2 权限 W | `E-RTL-PORTS` |
| `IO-069` | `mmu.port0.resp` | 端口0 响应 | `inputs/L2TLB/L2TLB.sv:116` | `O/1` | Generated | `io_tlb_0_resp_bits_s2_entry_perm_r` | 阶段2 权限 R | `E-RTL-PORTS` |
| `IO-070` | `mmu.port0.resp` | 端口0 响应 | `inputs/L2TLB/L2TLB.sv:117` | `O/2` | Generated | `io_tlb_0_resp_bits_s2_entry_level` | 阶段2 页表级别 | `E-RTL-PORTS` |
| `IO-071` | `mmu.port0.resp` | 端口0 响应 | `inputs/L2TLB/L2TLB.sv:118` | `O/1` | Generated | `io_tlb_0_resp_bits_s2_gpf` | G-stage 页错误 | `E-RTL-PORTS` |
| `IO-072` | `mmu.port0.resp` | 端口0 响应 | `inputs/L2TLB/L2TLB.sv:119` | `O/1` | Generated | `io_tlb_0_resp_bits_s2_gaf` | G-stage 访问错误 | `E-RTL-PORTS` |
| `IO-073` | `mmu.port1.req` | 端口1 请求 | `inputs/L2TLB/L2TLB.sv:120` | `O/1` | Generated | `io_tlb_1_req_0_ready` | 端口1 请求 ready，端口0 优先 | `E-RTL-PORTS` |
| `IO-074` | `mmu.port1.req` | 端口1 请求 | `inputs/L2TLB/L2TLB.sv:121` | `I/1` | Generated | `io_tlb_1_req_0_valid` | 端口1 请求 valid | `E-RTL-PORTS` |
| `IO-075` | `mmu.port1.req` | 端口1 请求 | `inputs/L2TLB/L2TLB.sv:122` | `I/38` | Generated | `io_tlb_1_req_0_bits_vpn` | 38 位虚拟页号 | `E-RTL-PORTS` |
| `IO-076` | `mmu.port1.req` | 端口1 请求 | `inputs/L2TLB/L2TLB.sv:123` | `I/2` | Generated | `io_tlb_1_req_0_bits_s2xlate` | 二级翻译类型 | `E-RTL-PORTS` |
| `IO-077` | `mmu.port1.resp` | 端口1 响应 | `inputs/L2TLB/L2TLB.sv:124` | `O/1` | Generated | `io_tlb_1_resp_valid` | 端口1 响应 valid，无 ready | `E-RTL-PORTS` |
| `IO-078` | `mmu.port1.resp` | 端口1 响应 | `inputs/L2TLB/L2TLB.sv:125` | `O/2` | Generated | `io_tlb_1_resp_bits_s2xlate` | 响应二级翻译类型 | `E-RTL-PORTS` |
| `IO-079` | `mmu.port1.resp` | 端口1 响应 | `inputs/L2TLB/L2TLB.sv:126` | `O/35` | Generated | `io_tlb_1_resp_bits_s1_entry_tag` | 阶段1 条目 tag | `E-RTL-PORTS` |
| `IO-080` | `mmu.port1.resp` | 端口1 响应 | `inputs/L2TLB/L2TLB.sv:127` | `O/16` | Generated | `io_tlb_1_resp_bits_s1_entry_asid` | 阶段1 ASID | `E-RTL-PORTS` |
| `IO-081` | `mmu.port1.resp` | 端口1 响应 | `inputs/L2TLB/L2TLB.sv:128` | `O/14` | Generated | `io_tlb_1_resp_bits_s1_entry_vmid` | 阶段1 VMID | `E-RTL-PORTS` |
| `IO-082` | `mmu.port1.resp` | 端口1 响应 | `inputs/L2TLB/L2TLB.sv:129` | `O/1` | Generated | `io_tlb_1_resp_bits_s1_entry_n` | 阶段1 N 位 | `E-RTL-PORTS` |
| `IO-083` | `mmu.port1.resp` | 端口1 响应 | `inputs/L2TLB/L2TLB.sv:130` | `O/2` | Generated | `io_tlb_1_resp_bits_s1_entry_pbmt` | 阶段1 PBMT | `E-RTL-PORTS` |
| `IO-084` | `mmu.port1.resp` | 端口1 响应 | `inputs/L2TLB/L2TLB.sv:131` | `O/1` | Generated | `io_tlb_1_resp_bits_s1_entry_perm_d` | 阶段1 权限 D | `E-RTL-PORTS` |
| `IO-085` | `mmu.port1.resp` | 端口1 响应 | `inputs/L2TLB/L2TLB.sv:132` | `O/1` | Generated | `io_tlb_1_resp_bits_s1_entry_perm_a` | 阶段1 权限 A | `E-RTL-PORTS` |
| `IO-086` | `mmu.port1.resp` | 端口1 响应 | `inputs/L2TLB/L2TLB.sv:133` | `O/1` | Generated | `io_tlb_1_resp_bits_s1_entry_perm_g` | 阶段1 权限 G | `E-RTL-PORTS` |
| `IO-087` | `mmu.port1.resp` | 端口1 响应 | `inputs/L2TLB/L2TLB.sv:134` | `O/1` | Generated | `io_tlb_1_resp_bits_s1_entry_perm_u` | 阶段1 权限 U | `E-RTL-PORTS` |
| `IO-088` | `mmu.port1.resp` | 端口1 响应 | `inputs/L2TLB/L2TLB.sv:135` | `O/1` | Generated | `io_tlb_1_resp_bits_s1_entry_perm_x` | 阶段1 权限 X | `E-RTL-PORTS` |
| `IO-089` | `mmu.port1.resp` | 端口1 响应 | `inputs/L2TLB/L2TLB.sv:136` | `O/1` | Generated | `io_tlb_1_resp_bits_s1_entry_perm_w` | 阶段1 权限 W | `E-RTL-PORTS` |
| `IO-090` | `mmu.port1.resp` | 端口1 响应 | `inputs/L2TLB/L2TLB.sv:137` | `O/1` | Generated | `io_tlb_1_resp_bits_s1_entry_perm_r` | 阶段1 权限 R | `E-RTL-PORTS` |
| `IO-091` | `mmu.port1.resp` | 端口1 响应 | `inputs/L2TLB/L2TLB.sv:138` | `O/2` | Generated | `io_tlb_1_resp_bits_s1_entry_level` | 阶段1 页表级别 | `E-RTL-PORTS` |
| `IO-092` | `mmu.port1.resp` | 端口1 响应 | `inputs/L2TLB/L2TLB.sv:139` | `O/1` | Generated | `io_tlb_1_resp_bits_s1_entry_v` | 阶段1 有效位 | `E-RTL-PORTS` |
| `IO-093` | `mmu.port1.resp` | 端口1 响应 | `inputs/L2TLB/L2TLB.sv:140` | `O/41` | Generated | `io_tlb_1_resp_bits_s1_entry_ppn` | 阶段1 PPN | `E-RTL-PORTS` |
| `IO-094` | `mmu.port1.resp` | 端口1 响应 | `inputs/L2TLB/L2TLB.sv:141` | `O/3` | Generated | `io_tlb_1_resp_bits_s1_addr_low` | 低 3 位地址 | `E-RTL-PORTS` |
| `IO-095` | `mmu.port1.resp` | 端口1 响应 | `inputs/L2TLB/L2TLB.sv:142` | `O/3` | Generated | `io_tlb_1_resp_bits_s1_ppn_low_0` | PPN 低段 0 | `E-RTL-PORTS` |
| `IO-096` | `mmu.port1.resp` | 端口1 响应 | `inputs/L2TLB/L2TLB.sv:143` | `O/3` | Generated | `io_tlb_1_resp_bits_s1_ppn_low_1` | PPN 低段 1 | `E-RTL-PORTS` |
| `IO-097` | `mmu.port1.resp` | 端口1 响应 | `inputs/L2TLB/L2TLB.sv:144` | `O/3` | Generated | `io_tlb_1_resp_bits_s1_ppn_low_2` | PPN 低段 2 | `E-RTL-PORTS` |
| `IO-098` | `mmu.port1.resp` | 端口1 响应 | `inputs/L2TLB/L2TLB.sv:145` | `O/3` | Generated | `io_tlb_1_resp_bits_s1_ppn_low_3` | PPN 低段 3 | `E-RTL-PORTS` |
| `IO-099` | `mmu.port1.resp` | 端口1 响应 | `inputs/L2TLB/L2TLB.sv:146` | `O/3` | Generated | `io_tlb_1_resp_bits_s1_ppn_low_4` | PPN 低段 4 | `E-RTL-PORTS` |
| `IO-100` | `mmu.port1.resp` | 端口1 响应 | `inputs/L2TLB/L2TLB.sv:147` | `O/3` | Generated | `io_tlb_1_resp_bits_s1_ppn_low_5` | PPN 低段 5 | `E-RTL-PORTS` |
| `IO-101` | `mmu.port1.resp` | 端口1 响应 | `inputs/L2TLB/L2TLB.sv:148` | `O/3` | Generated | `io_tlb_1_resp_bits_s1_ppn_low_6` | PPN 低段 6 | `E-RTL-PORTS` |
| `IO-102` | `mmu.port1.resp` | 端口1 响应 | `inputs/L2TLB/L2TLB.sv:149` | `O/3` | Generated | `io_tlb_1_resp_bits_s1_ppn_low_7` | PPN 低段 7 | `E-RTL-PORTS` |
| `IO-103` | `mmu.port1.resp` | 端口1 响应 | `inputs/L2TLB/L2TLB.sv:150` | `O/1` | Generated | `io_tlb_1_resp_bits_s1_valididx_0` | 有效索引 0 | `E-RTL-PORTS` |
| `IO-104` | `mmu.port1.resp` | 端口1 响应 | `inputs/L2TLB/L2TLB.sv:151` | `O/1` | Generated | `io_tlb_1_resp_bits_s1_valididx_1` | 有效索引 1 | `E-RTL-PORTS` |
| `IO-105` | `mmu.port1.resp` | 端口1 响应 | `inputs/L2TLB/L2TLB.sv:152` | `O/1` | Generated | `io_tlb_1_resp_bits_s1_valididx_2` | 有效索引 2 | `E-RTL-PORTS` |
| `IO-106` | `mmu.port1.resp` | 端口1 响应 | `inputs/L2TLB/L2TLB.sv:153` | `O/1` | Generated | `io_tlb_1_resp_bits_s1_valididx_3` | 有效索引 3 | `E-RTL-PORTS` |
| `IO-107` | `mmu.port1.resp` | 端口1 响应 | `inputs/L2TLB/L2TLB.sv:154` | `O/1` | Generated | `io_tlb_1_resp_bits_s1_valididx_4` | 有效索引 4 | `E-RTL-PORTS` |
| `IO-108` | `mmu.port1.resp` | 端口1 响应 | `inputs/L2TLB/L2TLB.sv:155` | `O/1` | Generated | `io_tlb_1_resp_bits_s1_valididx_5` | 有效索引 5 | `E-RTL-PORTS` |
| `IO-109` | `mmu.port1.resp` | 端口1 响应 | `inputs/L2TLB/L2TLB.sv:156` | `O/1` | Generated | `io_tlb_1_resp_bits_s1_valididx_6` | 有效索引 6 | `E-RTL-PORTS` |
| `IO-110` | `mmu.port1.resp` | 端口1 响应 | `inputs/L2TLB/L2TLB.sv:157` | `O/1` | Generated | `io_tlb_1_resp_bits_s1_valididx_7` | 有效索引 7 | `E-RTL-PORTS` |
| `IO-111` | `mmu.port1.resp` | 端口1 响应 | `inputs/L2TLB/L2TLB.sv:158` | `O/1` | Generated | `io_tlb_1_resp_bits_s1_pteidx_0` | PTE 索引 0 | `E-RTL-PORTS` |
| `IO-112` | `mmu.port1.resp` | 端口1 响应 | `inputs/L2TLB/L2TLB.sv:159` | `O/1` | Generated | `io_tlb_1_resp_bits_s1_pteidx_1` | PTE 索引 1 | `E-RTL-PORTS` |
| `IO-113` | `mmu.port1.resp` | 端口1 响应 | `inputs/L2TLB/L2TLB.sv:160` | `O/1` | Generated | `io_tlb_1_resp_bits_s1_pteidx_2` | PTE 索引 2 | `E-RTL-PORTS` |
| `IO-114` | `mmu.port1.resp` | 端口1 响应 | `inputs/L2TLB/L2TLB.sv:161` | `O/1` | Generated | `io_tlb_1_resp_bits_s1_pteidx_3` | PTE 索引 3 | `E-RTL-PORTS` |
| `IO-115` | `mmu.port1.resp` | 端口1 响应 | `inputs/L2TLB/L2TLB.sv:162` | `O/1` | Generated | `io_tlb_1_resp_bits_s1_pteidx_4` | PTE 索引 4 | `E-RTL-PORTS` |
| `IO-116` | `mmu.port1.resp` | 端口1 响应 | `inputs/L2TLB/L2TLB.sv:163` | `O/1` | Generated | `io_tlb_1_resp_bits_s1_pteidx_5` | PTE 索引 5 | `E-RTL-PORTS` |
| `IO-117` | `mmu.port1.resp` | 端口1 响应 | `inputs/L2TLB/L2TLB.sv:164` | `O/1` | Generated | `io_tlb_1_resp_bits_s1_pteidx_6` | PTE 索引 6 | `E-RTL-PORTS` |
| `IO-118` | `mmu.port1.resp` | 端口1 响应 | `inputs/L2TLB/L2TLB.sv:165` | `O/1` | Generated | `io_tlb_1_resp_bits_s1_pteidx_7` | PTE 索引 7 | `E-RTL-PORTS` |
| `IO-119` | `mmu.port1.resp` | 端口1 响应 | `inputs/L2TLB/L2TLB.sv:166` | `O/1` | Generated | `io_tlb_1_resp_bits_s1_pf` | 阶段1 页错误 | `E-RTL-PORTS` |
| `IO-120` | `mmu.port1.resp` | 端口1 响应 | `inputs/L2TLB/L2TLB.sv:167` | `O/1` | Generated | `io_tlb_1_resp_bits_s1_af` | 阶段1 访问错误 | `E-RTL-PORTS` |
| `IO-121` | `mmu.port1.resp` | 端口1 响应 | `inputs/L2TLB/L2TLB.sv:168` | `O/38` | Generated | `io_tlb_1_resp_bits_s2_entry_tag` | 阶段2 条目 tag | `E-RTL-PORTS` |
| `IO-122` | `mmu.port1.resp` | 端口1 响应 | `inputs/L2TLB/L2TLB.sv:169` | `O/14` | Generated | `io_tlb_1_resp_bits_s2_entry_vmid` | 阶段2 VMID | `E-RTL-PORTS` |
| `IO-123` | `mmu.port1.resp` | 端口1 响应 | `inputs/L2TLB/L2TLB.sv:170` | `O/1` | Generated | `io_tlb_1_resp_bits_s2_entry_n` | 阶段2 N 位 | `E-RTL-PORTS` |
| `IO-124` | `mmu.port1.resp` | 端口1 响应 | `inputs/L2TLB/L2TLB.sv:171` | `O/2` | Generated | `io_tlb_1_resp_bits_s2_entry_pbmt` | 阶段2 PBMT | `E-RTL-PORTS` |
| `IO-125` | `mmu.port1.resp` | 端口1 响应 | `inputs/L2TLB/L2TLB.sv:172` | `O/38` | Generated | `io_tlb_1_resp_bits_s2_entry_ppn` | 阶段2 PPN | `E-RTL-PORTS` |
| `IO-126` | `mmu.port1.resp` | 端口1 响应 | `inputs/L2TLB/L2TLB.sv:173` | `O/1` | Generated | `io_tlb_1_resp_bits_s2_entry_perm_d` | 阶段2 权限 D | `E-RTL-PORTS` |
| `IO-127` | `mmu.port1.resp` | 端口1 响应 | `inputs/L2TLB/L2TLB.sv:174` | `O/1` | Generated | `io_tlb_1_resp_bits_s2_entry_perm_a` | 阶段2 权限 A | `E-RTL-PORTS` |
| `IO-128` | `mmu.port1.resp` | 端口1 响应 | `inputs/L2TLB/L2TLB.sv:175` | `O/1` | Generated | `io_tlb_1_resp_bits_s2_entry_perm_x` | 阶段2 权限 X | `E-RTL-PORTS` |
| `IO-129` | `mmu.port1.resp` | 端口1 响应 | `inputs/L2TLB/L2TLB.sv:176` | `O/1` | Generated | `io_tlb_1_resp_bits_s2_entry_perm_w` | 阶段2 权限 W | `E-RTL-PORTS` |
| `IO-130` | `mmu.port1.resp` | 端口1 响应 | `inputs/L2TLB/L2TLB.sv:177` | `O/1` | Generated | `io_tlb_1_resp_bits_s2_entry_perm_r` | 阶段2 权限 R | `E-RTL-PORTS` |
| `IO-131` | `mmu.port1.resp` | 端口1 响应 | `inputs/L2TLB/L2TLB.sv:178` | `O/2` | Generated | `io_tlb_1_resp_bits_s2_entry_level` | 阶段2 页表级别 | `E-RTL-PORTS` |
| `IO-132` | `mmu.port1.resp` | 端口1 响应 | `inputs/L2TLB/L2TLB.sv:179` | `O/1` | Generated | `io_tlb_1_resp_bits_s2_gpf` | G-stage 页错误 | `E-RTL-PORTS` |
| `IO-133` | `mmu.port1.resp` | 端口1 响应 | `inputs/L2TLB/L2TLB.sv:180` | `O/1` | Generated | `io_tlb_1_resp_bits_s2_gaf` | G-stage 访问错误 | `E-RTL-PORTS` |
| `IO-134` | `tlb.sfence` | SFENCE | `inputs/L2TLB/L2TLB.sv:181` | `I/1` | Generated | `io_sfence_valid` | 刷新请求有效 | `E-RTL-PORTS` |
| `IO-135` | `tlb.sfence` | SFENCE | `inputs/L2TLB/L2TLB.sv:182` | `I/1` | Generated | `io_sfence_bits_rs1` | 刷新 rs1 选择 | `E-RTL-PORTS` |
| `IO-136` | `tlb.sfence` | SFENCE | `inputs/L2TLB/L2TLB.sv:183` | `I/1` | Generated | `io_sfence_bits_rs2` | 刷新 rs2 选择 | `E-RTL-PORTS` |
| `IO-137` | `tlb.sfence` | SFENCE | `inputs/L2TLB/L2TLB.sv:184` | `I/50` | Generated | `io_sfence_bits_addr` | 刷新地址 | `E-RTL-PORTS` |
| `IO-138` | `tlb.sfence` | SFENCE | `inputs/L2TLB/L2TLB.sv:185` | `I/16` | Generated | `io_sfence_bits_id` | 刷新事务 ID | `E-RTL-PORTS` |
| `IO-139` | `tlb.sfence` | SFENCE | `inputs/L2TLB/L2TLB.sv:186` | `I/1` | Generated | `io_sfence_bits_hv` | VS-stage 刷新标志 | `E-RTL-PORTS` |
| `IO-140` | `tlb.sfence` | SFENCE | `inputs/L2TLB/L2TLB.sv:187` | `I/1` | Generated | `io_sfence_bits_hg` | G-stage 刷新标志 | `E-RTL-PORTS` |
| `IO-141` | `tlb.wfi` | WFI | `inputs/L2TLB/L2TLB.sv:188` | `I/1` | Generated | `io_wfi_wfiReq` | WFI 请求 | `E-RTL-PORTS` |
| `IO-142` | `tlb.wfi` | WFI | `inputs/L2TLB/L2TLB.sv:189` | `O/1` | Generated | `io_wfi_wfiSafe` | 无在途响应后的安全点 | `E-RTL-PORTS` |
| `IO-143` | `csr.tlb_config` | TLB CSR 配置 | `inputs/L2TLB/L2TLB.sv:190` | `I/4` | Generated | `io_csr_tlb_satp_mode` | satp 模式 | `E-RTL-PORTS` |
| `IO-144` | `csr.tlb_config` | TLB CSR 配置 | `inputs/L2TLB/L2TLB.sv:191` | `I/16` | Generated | `io_csr_tlb_satp_asid` | satp ASID | `E-RTL-PORTS` |
| `IO-145` | `csr.tlb_config` | TLB CSR 配置 | `inputs/L2TLB/L2TLB.sv:192` | `I/44` | Generated | `io_csr_tlb_satp_ppn` | satp 根 PPN | `E-RTL-PORTS` |
| `IO-146` | `csr.tlb_config` | TLB CSR 配置 | `inputs/L2TLB/L2TLB.sv:193` | `I/1` | Generated | `io_csr_tlb_satp_changed` | satp 变化，触发刷新 | `E-RTL-PORTS` |
| `IO-147` | `csr.tlb_config` | TLB CSR 配置 | `inputs/L2TLB/L2TLB.sv:194` | `I/4` | Generated | `io_csr_tlb_vsatp_mode` | vsatp 模式 | `E-RTL-PORTS` |
| `IO-148` | `csr.tlb_config` | TLB CSR 配置 | `inputs/L2TLB/L2TLB.sv:195` | `I/16` | Generated | `io_csr_tlb_vsatp_asid` | vsatp ASID | `E-RTL-PORTS` |
| `IO-149` | `csr.tlb_config` | TLB CSR 配置 | `inputs/L2TLB/L2TLB.sv:196` | `I/44` | Generated | `io_csr_tlb_vsatp_ppn` | vsatp 根 PPN | `E-RTL-PORTS` |
| `IO-150` | `csr.tlb_config` | TLB CSR 配置 | `inputs/L2TLB/L2TLB.sv:197` | `I/1` | Generated | `io_csr_tlb_vsatp_changed` | vsatp 变化，触发刷新 | `E-RTL-PORTS` |
| `IO-151` | `csr.tlb_config` | TLB CSR 配置 | `inputs/L2TLB/L2TLB.sv:198` | `I/4` | Generated | `io_csr_tlb_hgatp_mode` | hgatp 模式 | `E-RTL-PORTS` |
| `IO-152` | `csr.tlb_config` | TLB CSR 配置 | `inputs/L2TLB/L2TLB.sv:199` | `I/16` | Generated | `io_csr_tlb_hgatp_vmid` | hgatp VMID | `E-RTL-PORTS` |
| `IO-153` | `csr.tlb_config` | TLB CSR 配置 | `inputs/L2TLB/L2TLB.sv:200` | `I/44` | Generated | `io_csr_tlb_hgatp_ppn` | hgatp 根 PPN | `E-RTL-PORTS` |
| `IO-154` | `csr.tlb_config` | TLB CSR 配置 | `inputs/L2TLB/L2TLB.sv:201` | `I/1` | Generated | `io_csr_tlb_hgatp_changed` | hgatp 变化，触发刷新 | `E-RTL-PORTS` |
| `IO-155` | `csr.tlb_config` | TLB CSR 配置 | `inputs/L2TLB/L2TLB.sv:202` | `I/1` | Generated | `io_csr_tlb_mbmc_BME` | Bitmap 使能 | `E-RTL-PORTS` |
| `IO-156` | `csr.tlb_config` | TLB CSR 配置 | `inputs/L2TLB/L2TLB.sv:203` | `I/1` | Generated | `io_csr_tlb_mbmc_CMODE` | Bitmap 模式选择 | `E-RTL-PORTS` |
| `IO-157` | `csr.tlb_config` | TLB CSR 配置 | `inputs/L2TLB/L2TLB.sv:204` | `I/1` | Generated | `io_csr_tlb_mbmc_BCLEAR` | Bitmap 清除 | `E-RTL-PORTS` |
| `IO-158` | `csr.tlb_config` | TLB CSR 配置 | `inputs/L2TLB/L2TLB.sv:205` | `I/58` | Generated | `io_csr_tlb_mbmc_BMA` | Bitmap 基址 | `E-RTL-PORTS` |
| `IO-159` | `csr.tlb_config` | TLB CSR 配置 | `inputs/L2TLB/L2TLB.sv:206` | `I/1` | Generated | `io_csr_tlb_priv_mxr` | MXR 权限 | `E-RTL-PORTS` |
| `IO-160` | `csr.tlb_config` | TLB CSR 配置 | `inputs/L2TLB/L2TLB.sv:207` | `I/1` | Generated | `io_csr_tlb_priv_sum` | SUM 权限 | `E-RTL-PORTS` |
| `IO-161` | `csr.tlb_config` | TLB CSR 配置 | `inputs/L2TLB/L2TLB.sv:208` | `I/1` | Generated | `io_csr_tlb_priv_vmxr` | VS MXR | `E-RTL-PORTS` |
| `IO-162` | `csr.tlb_config` | TLB CSR 配置 | `inputs/L2TLB/L2TLB.sv:209` | `I/1` | Generated | `io_csr_tlb_priv_vsum` | VS SUM | `E-RTL-PORTS` |
| `IO-163` | `csr.tlb_config` | TLB CSR 配置 | `inputs/L2TLB/L2TLB.sv:210` | `I/1` | Generated | `io_csr_tlb_priv_virt` | 虚拟化模式 | `E-RTL-PORTS` |
| `IO-164` | `csr.tlb_config` | TLB CSR 配置 | `inputs/L2TLB/L2TLB.sv:211` | `I/1` | Generated | `io_csr_tlb_priv_virt_changed` | 虚拟化变化，触发刷新 | `E-RTL-PORTS` |
| `IO-165` | `csr.tlb_config` | TLB CSR 配置 | `inputs/L2TLB/L2TLB.sv:212` | `I/1` | Generated | `io_csr_tlb_priv_fenceVirt` | 虚拟化 fence | `E-RTL-PORTS` |
| `IO-166` | `csr.tlb_config` | TLB CSR 配置 | `inputs/L2TLB/L2TLB.sv:213` | `I/1` | Generated | `io_csr_tlb_priv_spvp` | SPVP 位 | `E-RTL-PORTS` |
| `IO-167` | `csr.tlb_config` | TLB CSR 配置 | `inputs/L2TLB/L2TLB.sv:214` | `I/2` | Generated | `io_csr_tlb_priv_imode` | 中断模式 | `E-RTL-PORTS` |
| `IO-168` | `csr.tlb_config` | TLB CSR 配置 | `inputs/L2TLB/L2TLB.sv:215` | `I/2` | Generated | `io_csr_tlb_priv_dmode` | 调试模式 | `E-RTL-PORTS` |
| `IO-169` | `csr.tlb_config` | TLB CSR 配置 | `inputs/L2TLB/L2TLB.sv:216` | `I/1` | Generated | `io_csr_tlb_priv_debug` | 调试使能 | `E-RTL-PORTS` |
| `IO-170` | `csr.tlb_config` | TLB CSR 配置 | `inputs/L2TLB/L2TLB.sv:217` | `I/1` | Generated | `io_csr_tlb_mPBMTE` | M 模式 PBMT 使能 | `E-RTL-PORTS` |
| `IO-171` | `csr.tlb_config` | TLB CSR 配置 | `inputs/L2TLB/L2TLB.sv:218` | `I/1` | Generated | `io_csr_tlb_hPBMTE` | HS 模式 PBMT 使能 | `E-RTL-PORTS` |
| `IO-172` | `csr.tlb_config` | TLB CSR 配置 | `inputs/L2TLB/L2TLB.sv:219` | `I/2` | Generated | `io_csr_tlb_pmm_mseccfg` | PMM MSEECFG | `E-RTL-PORTS` |
| `IO-173` | `csr.tlb_config` | TLB CSR 配置 | `inputs/L2TLB/L2TLB.sv:220` | `I/2` | Generated | `io_csr_tlb_pmm_menvcfg` | PMM MENVCFG | `E-RTL-PORTS` |
| `IO-174` | `csr.tlb_config` | TLB CSR 配置 | `inputs/L2TLB/L2TLB.sv:221` | `I/2` | Generated | `io_csr_tlb_pmm_henvcfg` | PMM HENVCFG | `E-RTL-PORTS` |
| `IO-175` | `csr.tlb_config` | TLB CSR 配置 | `inputs/L2TLB/L2TLB.sv:222` | `I/2` | Generated | `io_csr_tlb_pmm_hstatus` | PMM HSTATUS | `E-RTL-PORTS` |
| `IO-176` | `csr.tlb_config` | TLB CSR 配置 | `inputs/L2TLB/L2TLB.sv:223` | `I/2` | Generated | `io_csr_tlb_pmm_senvcfg` | PMM SENVCFG | `E-RTL-PORTS` |
| `IO-177` | `csr.distribute` | CSR 分发写 | `inputs/L2TLB/L2TLB.sv:224` | `I/1` | Generated | `io_csr_distribute_csr_w_valid` | CSRRW 写有效 | `E-RTL-PORTS` |
| `IO-178` | `csr.distribute` | CSR 分发写 | `inputs/L2TLB/L2TLB.sv:225` | `I/12` | Generated | `io_csr_distribute_csr_w_bits_addr` | CSR 地址 | `E-RTL-PORTS` |
| `IO-179` | `csr.distribute` | CSR 分发写 | `inputs/L2TLB/L2TLB.sv:226` | `I/64` | Generated | `io_csr_distribute_csr_w_bits_data` | CSR 写数据 | `E-RTL-PORTS` |
| `IO-180` | `perf.counters` | 性能计数 | `inputs/L2TLB/L2TLB.sv:227` | `O/6` | Generated | `io_perf_0_value` | LLPTW 计数 0 | `E-RTL-PORTS` |
| `IO-181` | `perf.counters` | 性能计数 | `inputs/L2TLB/L2TLB.sv:228` | `O/6` | Generated | `io_perf_1_value` | LLPTW 计数 1 | `E-RTL-PORTS` |
| `IO-182` | `perf.counters` | 性能计数 | `inputs/L2TLB/L2TLB.sv:229` | `O/6` | Generated | `io_perf_2_value` | LLPTW 计数 2 | `E-RTL-PORTS` |
| `IO-183` | `perf.counters` | 性能计数 | `inputs/L2TLB/L2TLB.sv:230` | `O/6` | Generated | `io_perf_3_value` | LLPTW 计数 3 | `E-RTL-PORTS` |
| `IO-184` | `perf.counters` | 性能计数 | `inputs/L2TLB/L2TLB.sv:231` | `O/6` | Generated | `io_perf_4_value` | PtwCache 计数 0 | `E-RTL-PORTS` |
| `IO-185` | `perf.counters` | 性能计数 | `inputs/L2TLB/L2TLB.sv:232` | `O/6` | Generated | `io_perf_5_value` | PtwCache 计数 1 | `E-RTL-PORTS` |
| `IO-186` | `perf.counters` | 性能计数 | `inputs/L2TLB/L2TLB.sv:233` | `O/6` | Generated | `io_perf_6_value` | PtwCache 计数 2 | `E-RTL-PORTS` |
| `IO-187` | `perf.counters` | 性能计数 | `inputs/L2TLB/L2TLB.sv:234` | `O/6` | Generated | `io_perf_7_value` | PtwCache 计数 3 | `E-RTL-PORTS` |
| `IO-188` | `perf.counters` | 性能计数 | `inputs/L2TLB/L2TLB.sv:235` | `O/6` | Generated | `io_perf_8_value` | PtwCache 计数 4 | `E-RTL-PORTS` |
| `IO-189` | `perf.counters` | 性能计数 | `inputs/L2TLB/L2TLB.sv:236` | `O/6` | Generated | `io_perf_9_value` | PtwCache 计数 5 | `E-RTL-PORTS` |
| `IO-190` | `perf.counters` | 性能计数 | `inputs/L2TLB/L2TLB.sv:237` | `O/6` | Generated | `io_perf_10_value` | PtwCache 计数 6 | `E-RTL-PORTS` |
| `IO-191` | `perf.counters` | 性能计数 | `inputs/L2TLB/L2TLB.sv:238` | `O/6` | Generated | `io_perf_11_value` | PtwCache 计数 7 | `E-RTL-PORTS` |
| `IO-192` | `perf.counters` | 性能计数 | `inputs/L2TLB/L2TLB.sv:239` | `O/6` | Generated | `io_perf_12_value` | PTW 计数 0 | `E-RTL-PORTS` |
| `IO-193` | `perf.counters` | 性能计数 | `inputs/L2TLB/L2TLB.sv:240` | `O/6` | Generated | `io_perf_13_value` | PTW 计数 1 | `E-RTL-PORTS` |
| `IO-194` | `perf.counters` | 性能计数 | `inputs/L2TLB/L2TLB.sv:241` | `O/6` | Generated | `io_perf_14_value` | PTW 计数 2 | `E-RTL-PORTS` |
| `IO-195` | `perf.counters` | 性能计数 | `inputs/L2TLB/L2TLB.sv:242` | `O/6` | Generated | `io_perf_15_value` | PTW 计数 3 | `E-RTL-PORTS` |
| `IO-196` | `perf.counters` | 性能计数 | `inputs/L2TLB/L2TLB.sv:243` | `O/6` | Generated | `io_perf_16_value` | PTW 计数 4 | `E-RTL-PORTS` |
| `IO-197` | `perf.counters` | 性能计数 | `inputs/L2TLB/L2TLB.sv:244` | `O/6` | Generated | `io_perf_17_value` | PTW 计数 5 | `E-RTL-PORTS` |
| `IO-198` | `perf.counters` | 性能计数 | `inputs/L2TLB/L2TLB.sv:245` | `O/6` | Generated | `io_perf_18_value` | PTW 计数 6 | `E-RTL-PORTS` |
| `IO-199` | `dft.sram_bist` | SRAM BIST 通道0 | `inputs/L2TLB/L2TLB.sv:246` | `I/6` | Generated | `boreChildrenBd_bore_array` | SRAM BIST array 选择 | `E-RTL-PORTS` |
| `IO-200` | `dft.sram_bist` | SRAM BIST 通道0 | `inputs/L2TLB/L2TLB.sv:247` | `I/1` | Generated | `boreChildrenBd_bore_all` | SRAM 全选 | `E-RTL-PORTS` |
| `IO-201` | `dft.sram_bist` | SRAM BIST 通道0 | `inputs/L2TLB/L2TLB.sv:248` | `I/1` | Generated | `boreChildrenBd_bore_req` | SRAM 请求 | `E-RTL-PORTS` |
| `IO-202` | `dft.sram_bist` | SRAM BIST 通道0 | `inputs/L2TLB/L2TLB.sv:249` | `O/1` | Generated | `boreChildrenBd_bore_ack` | SRAM 应答 | `E-RTL-PORTS` |
| `IO-203` | `dft.sram_bist` | SRAM BIST 通道0 | `inputs/L2TLB/L2TLB.sv:250` | `I/1` | Generated | `boreChildrenBd_bore_writeen` | SRAM 写使能 | `E-RTL-PORTS` |
| `IO-204` | `dft.sram_bist` | SRAM BIST 通道0 | `inputs/L2TLB/L2TLB.sv:251` | `I/2` | Generated | `boreChildrenBd_bore_be` | SRAM 字节使能 | `E-RTL-PORTS` |
| `IO-205` | `dft.sram_bist` | SRAM BIST 通道0 | `inputs/L2TLB/L2TLB.sv:252` | `I/6` | Generated | `boreChildrenBd_bore_addr` | SRAM 写地址 | `E-RTL-PORTS` |
| `IO-206` | `dft.sram_bist` | SRAM BIST 通道0 | `inputs/L2TLB/L2TLB.sv:253` | `I/90` | Generated | `boreChildrenBd_bore_indata` | SRAM 写数据 | `E-RTL-PORTS` |
| `IO-207` | `dft.sram_bist` | SRAM BIST 通道0 | `inputs/L2TLB/L2TLB.sv:254` | `I/1` | Generated | `boreChildrenBd_bore_readen` | SRAM 读使能 | `E-RTL-PORTS` |
| `IO-208` | `dft.sram_bist` | SRAM BIST 通道0 | `inputs/L2TLB/L2TLB.sv:255` | `I/6` | Generated | `boreChildrenBd_bore_addr_rd` | SRAM 读地址 | `E-RTL-PORTS` |
| `IO-209` | `dft.sram_bist` | SRAM BIST 通道0 | `inputs/L2TLB/L2TLB.sv:256` | `O/90` | Generated | `boreChildrenBd_bore_outdata` | SRAM 读数据 | `E-RTL-PORTS` |
| `IO-210` | `dft.sram_bist` | SRAM BIST 通道1 | `inputs/L2TLB/L2TLB.sv:257` | `I/6` | Generated | `boreChildrenBd_bore_1_array` | SRAM BIST array 选择 | `E-RTL-PORTS` |
| `IO-211` | `dft.sram_bist` | SRAM BIST 通道1 | `inputs/L2TLB/L2TLB.sv:258` | `I/1` | Generated | `boreChildrenBd_bore_1_all` | SRAM 全选 | `E-RTL-PORTS` |
| `IO-212` | `dft.sram_bist` | SRAM BIST 通道1 | `inputs/L2TLB/L2TLB.sv:259` | `I/1` | Generated | `boreChildrenBd_bore_1_req` | SRAM 请求 | `E-RTL-PORTS` |
| `IO-213` | `dft.sram_bist` | SRAM BIST 通道1 | `inputs/L2TLB/L2TLB.sv:260` | `O/1` | Generated | `boreChildrenBd_bore_1_ack` | SRAM 应答 | `E-RTL-PORTS` |
| `IO-214` | `dft.sram_bist` | SRAM BIST 通道1 | `inputs/L2TLB/L2TLB.sv:261` | `I/1` | Generated | `boreChildrenBd_bore_1_writeen` | SRAM 写使能 | `E-RTL-PORTS` |
| `IO-215` | `dft.sram_bist` | SRAM BIST 通道1 | `inputs/L2TLB/L2TLB.sv:262` | `I/1` | Generated | `boreChildrenBd_bore_1_be` | SRAM 字节使能 | `E-RTL-PORTS` |
| `IO-216` | `dft.sram_bist` | SRAM BIST 通道1 | `inputs/L2TLB/L2TLB.sv:263` | `I/3` | Generated | `boreChildrenBd_bore_1_addr` | SRAM 写地址 | `E-RTL-PORTS` |
| `IO-217` | `dft.sram_bist` | SRAM BIST 通道1 | `inputs/L2TLB/L2TLB.sv:264` | `I/131` | Generated | `boreChildrenBd_bore_1_indata` | SRAM 写数据 | `E-RTL-PORTS` |
| `IO-218` | `dft.sram_bist` | SRAM BIST 通道1 | `inputs/L2TLB/L2TLB.sv:265` | `I/1` | Generated | `boreChildrenBd_bore_1_readen` | SRAM 读使能 | `E-RTL-PORTS` |
| `IO-219` | `dft.sram_bist` | SRAM BIST 通道1 | `inputs/L2TLB/L2TLB.sv:266` | `I/3` | Generated | `boreChildrenBd_bore_1_addr_rd` | SRAM 读地址 | `E-RTL-PORTS` |
| `IO-220` | `dft.sram_bist` | SRAM BIST 通道1 | `inputs/L2TLB/L2TLB.sv:267` | `O/131` | Generated | `boreChildrenBd_bore_1_outdata` | SRAM 读数据 | `E-RTL-PORTS` |
| `IO-221` | `dft.sram_bist` | SRAM BIST 通道2 | `inputs/L2TLB/L2TLB.sv:268` | `I/7` | Generated | `boreChildrenBd_bore_2_array` | SRAM BIST array 选择 | `E-RTL-PORTS` |
| `IO-222` | `dft.sram_bist` | SRAM BIST 通道2 | `inputs/L2TLB/L2TLB.sv:269` | `I/1` | Generated | `boreChildrenBd_bore_2_all` | SRAM 全选 | `E-RTL-PORTS` |
| `IO-223` | `dft.sram_bist` | SRAM BIST 通道2 | `inputs/L2TLB/L2TLB.sv:270` | `I/1` | Generated | `boreChildrenBd_bore_2_req` | SRAM 请求 | `E-RTL-PORTS` |
| `IO-224` | `dft.sram_bist` | SRAM BIST 通道2 | `inputs/L2TLB/L2TLB.sv:271` | `O/1` | Generated | `boreChildrenBd_bore_2_ack` | SRAM 应答 | `E-RTL-PORTS` |
| `IO-225` | `dft.sram_bist` | SRAM BIST 通道2 | `inputs/L2TLB/L2TLB.sv:272` | `I/1` | Generated | `boreChildrenBd_bore_2_writeen` | SRAM 写使能 | `E-RTL-PORTS` |
| `IO-226` | `dft.sram_bist` | SRAM BIST 通道2 | `inputs/L2TLB/L2TLB.sv:273` | `I/2` | Generated | `boreChildrenBd_bore_2_be` | SRAM 字节使能 | `E-RTL-PORTS` |
| `IO-227` | `dft.sram_bist` | SRAM BIST 通道2 | `inputs/L2TLB/L2TLB.sv:274` | `I/7` | Generated | `boreChildrenBd_bore_2_addr` | SRAM 写地址 | `E-RTL-PORTS` |
| `IO-228` | `dft.sram_bist` | SRAM BIST 通道2 | `inputs/L2TLB/L2TLB.sv:275` | `I/114` | Generated | `boreChildrenBd_bore_2_indata` | SRAM 写数据 | `E-RTL-PORTS` |
| `IO-229` | `dft.sram_bist` | SRAM BIST 通道2 | `inputs/L2TLB/L2TLB.sv:276` | `I/1` | Generated | `boreChildrenBd_bore_2_readen` | SRAM 读使能 | `E-RTL-PORTS` |
| `IO-230` | `dft.sram_bist` | SRAM BIST 通道2 | `inputs/L2TLB/L2TLB.sv:277` | `I/7` | Generated | `boreChildrenBd_bore_2_addr_rd` | SRAM 读地址 | `E-RTL-PORTS` |
| `IO-231` | `dft.sram_bist` | SRAM BIST 通道2 | `inputs/L2TLB/L2TLB.sv:278` | `O/114` | Generated | `boreChildrenBd_bore_2_outdata` | SRAM 读数据 | `E-RTL-PORTS` |
| `IO-232` | `dft.sram_sideband` | SRAM 旁路通道0 | `inputs/L2TLB/L2TLB.sv:279` | `I/1` | Generated | `sigFromSrams_bore_ram_hold` | SRAM 保持 | `E-RTL-PORTS` |
| `IO-233` | `dft.sram_sideband` | SRAM 旁路通道0 | `inputs/L2TLB/L2TLB.sv:280` | `I/1` | Generated | `sigFromSrams_bore_ram_bypass` | SRAM 旁路 | `E-RTL-PORTS` |
| `IO-234` | `dft.sram_sideband` | SRAM 旁路通道0 | `inputs/L2TLB/L2TLB.sv:281` | `I/1` | Generated | `sigFromSrams_bore_ram_bp_clken` | 旁路时钟使能 | `E-RTL-PORTS` |
| `IO-235` | `dft.sram_sideband` | SRAM 旁路通道0 | `inputs/L2TLB/L2TLB.sv:282` | `I/1` | Generated | `sigFromSrams_bore_ram_aux_clk` | 辅助时钟 | `E-RTL-PORTS` |
| `IO-236` | `dft.sram_sideband` | SRAM 旁路通道0 | `inputs/L2TLB/L2TLB.sv:283` | `I/1` | Generated | `sigFromSrams_bore_ram_aux_ckbp` | 辅助反相时钟 | `E-RTL-PORTS` |
| `IO-237` | `dft.sram_sideband` | SRAM 旁路通道0 | `inputs/L2TLB/L2TLB.sv:284` | `I/1` | Generated | `sigFromSrams_bore_ram_mcp_hold` | 多周期保持 | `E-RTL-PORTS` |
| `IO-238` | `dft.sram_sideband` | SRAM 旁路通道0 | `inputs/L2TLB/L2TLB.sv:285` | `I/1` | Generated | `sigFromSrams_bore_cgen` | 时钟门控使能 | `E-RTL-PORTS` |
| `IO-239` | `dft.sram_sideband` | SRAM 旁路通道1 | `inputs/L2TLB/L2TLB.sv:286` | `I/1` | Generated | `sigFromSrams_bore_1_ram_hold` | SRAM 保持 | `E-RTL-PORTS` |
| `IO-240` | `dft.sram_sideband` | SRAM 旁路通道1 | `inputs/L2TLB/L2TLB.sv:287` | `I/1` | Generated | `sigFromSrams_bore_1_ram_bypass` | SRAM 旁路 | `E-RTL-PORTS` |
| `IO-241` | `dft.sram_sideband` | SRAM 旁路通道1 | `inputs/L2TLB/L2TLB.sv:288` | `I/1` | Generated | `sigFromSrams_bore_1_ram_bp_clken` | 旁路时钟使能 | `E-RTL-PORTS` |
| `IO-242` | `dft.sram_sideband` | SRAM 旁路通道1 | `inputs/L2TLB/L2TLB.sv:289` | `I/1` | Generated | `sigFromSrams_bore_1_ram_aux_clk` | 辅助时钟 | `E-RTL-PORTS` |
| `IO-243` | `dft.sram_sideband` | SRAM 旁路通道1 | `inputs/L2TLB/L2TLB.sv:290` | `I/1` | Generated | `sigFromSrams_bore_1_ram_aux_ckbp` | 辅助反相时钟 | `E-RTL-PORTS` |
| `IO-244` | `dft.sram_sideband` | SRAM 旁路通道1 | `inputs/L2TLB/L2TLB.sv:291` | `I/1` | Generated | `sigFromSrams_bore_1_ram_mcp_hold` | 多周期保持 | `E-RTL-PORTS` |
| `IO-245` | `dft.sram_sideband` | SRAM 旁路通道1 | `inputs/L2TLB/L2TLB.sv:292` | `I/1` | Generated | `sigFromSrams_bore_1_cgen` | 时钟门控使能 | `E-RTL-PORTS` |
| `IO-246` | `dft.sram_sideband` | SRAM 旁路通道2 | `inputs/L2TLB/L2TLB.sv:293` | `I/1` | Generated | `sigFromSrams_bore_2_ram_hold` | SRAM 保持 | `E-RTL-PORTS` |
| `IO-247` | `dft.sram_sideband` | SRAM 旁路通道2 | `inputs/L2TLB/L2TLB.sv:294` | `I/1` | Generated | `sigFromSrams_bore_2_ram_bypass` | SRAM 旁路 | `E-RTL-PORTS` |
| `IO-248` | `dft.sram_sideband` | SRAM 旁路通道2 | `inputs/L2TLB/L2TLB.sv:295` | `I/1` | Generated | `sigFromSrams_bore_2_ram_bp_clken` | 旁路时钟使能 | `E-RTL-PORTS` |
| `IO-249` | `dft.sram_sideband` | SRAM 旁路通道2 | `inputs/L2TLB/L2TLB.sv:296` | `I/1` | Generated | `sigFromSrams_bore_2_ram_aux_clk` | 辅助时钟 | `E-RTL-PORTS` |
| `IO-250` | `dft.sram_sideband` | SRAM 旁路通道2 | `inputs/L2TLB/L2TLB.sv:297` | `I/1` | Generated | `sigFromSrams_bore_2_ram_aux_ckbp` | 辅助反相时钟 | `E-RTL-PORTS` |
| `IO-251` | `dft.sram_sideband` | SRAM 旁路通道2 | `inputs/L2TLB/L2TLB.sv:298` | `I/1` | Generated | `sigFromSrams_bore_2_ram_mcp_hold` | 多周期保持 | `E-RTL-PORTS` |
| `IO-252` | `dft.sram_sideband` | SRAM 旁路通道2 | `inputs/L2TLB/L2TLB.sv:299` | `I/1` | Generated | `sigFromSrams_bore_2_cgen` | 时钟门控使能 | `E-RTL-PORTS` |
| `IO-253` | `dft.sram_sideband` | SRAM 旁路通道3 | `inputs/L2TLB/L2TLB.sv:300` | `I/1` | Generated | `sigFromSrams_bore_3_ram_hold` | SRAM 保持 | `E-RTL-PORTS` |
| `IO-254` | `dft.sram_sideband` | SRAM 旁路通道3 | `inputs/L2TLB/L2TLB.sv:301` | `I/1` | Generated | `sigFromSrams_bore_3_ram_bypass` | SRAM 旁路 | `E-RTL-PORTS` |
| `IO-255` | `dft.sram_sideband` | SRAM 旁路通道3 | `inputs/L2TLB/L2TLB.sv:302` | `I/1` | Generated | `sigFromSrams_bore_3_ram_bp_clken` | 旁路时钟使能 | `E-RTL-PORTS` |
| `IO-256` | `dft.sram_sideband` | SRAM 旁路通道3 | `inputs/L2TLB/L2TLB.sv:303` | `I/1` | Generated | `sigFromSrams_bore_3_ram_aux_clk` | 辅助时钟 | `E-RTL-PORTS` |
| `IO-257` | `dft.sram_sideband` | SRAM 旁路通道3 | `inputs/L2TLB/L2TLB.sv:304` | `I/1` | Generated | `sigFromSrams_bore_3_ram_aux_ckbp` | 辅助反相时钟 | `E-RTL-PORTS` |
| `IO-258` | `dft.sram_sideband` | SRAM 旁路通道3 | `inputs/L2TLB/L2TLB.sv:305` | `I/1` | Generated | `sigFromSrams_bore_3_ram_mcp_hold` | 多周期保持 | `E-RTL-PORTS` |
| `IO-259` | `dft.sram_sideband` | SRAM 旁路通道3 | `inputs/L2TLB/L2TLB.sv:306` | `I/1` | Generated | `sigFromSrams_bore_3_cgen` | 时钟门控使能 | `E-RTL-PORTS` |
| `IO-260` | `dft.sram_sideband` | SRAM 旁路通道4 | `inputs/L2TLB/L2TLB.sv:307` | `I/1` | Generated | `sigFromSrams_bore_4_ram_hold` | SRAM 保持 | `E-RTL-PORTS` |
| `IO-261` | `dft.sram_sideband` | SRAM 旁路通道4 | `inputs/L2TLB/L2TLB.sv:308` | `I/1` | Generated | `sigFromSrams_bore_4_ram_bypass` | SRAM 旁路 | `E-RTL-PORTS` |
| `IO-262` | `dft.sram_sideband` | SRAM 旁路通道4 | `inputs/L2TLB/L2TLB.sv:309` | `I/1` | Generated | `sigFromSrams_bore_4_ram_bp_clken` | 旁路时钟使能 | `E-RTL-PORTS` |
| `IO-263` | `dft.sram_sideband` | SRAM 旁路通道4 | `inputs/L2TLB/L2TLB.sv:310` | `I/1` | Generated | `sigFromSrams_bore_4_ram_aux_clk` | 辅助时钟 | `E-RTL-PORTS` |
| `IO-264` | `dft.sram_sideband` | SRAM 旁路通道4 | `inputs/L2TLB/L2TLB.sv:311` | `I/1` | Generated | `sigFromSrams_bore_4_ram_aux_ckbp` | 辅助反相时钟 | `E-RTL-PORTS` |
| `IO-265` | `dft.sram_sideband` | SRAM 旁路通道4 | `inputs/L2TLB/L2TLB.sv:312` | `I/1` | Generated | `sigFromSrams_bore_4_ram_mcp_hold` | 多周期保持 | `E-RTL-PORTS` |
| `IO-266` | `dft.sram_sideband` | SRAM 旁路通道4 | `inputs/L2TLB/L2TLB.sv:313` | `I/1` | Generated | `sigFromSrams_bore_4_cgen` | 时钟门控使能 | `E-RTL-PORTS` |
| `IO-267` | `dft.sram_sideband` | SRAM 旁路通道5 | `inputs/L2TLB/L2TLB.sv:314` | `I/1` | Generated | `sigFromSrams_bore_5_ram_hold` | SRAM 保持 | `E-RTL-PORTS` |
| `IO-268` | `dft.sram_sideband` | SRAM 旁路通道5 | `inputs/L2TLB/L2TLB.sv:315` | `I/1` | Generated | `sigFromSrams_bore_5_ram_bypass` | SRAM 旁路 | `E-RTL-PORTS` |
| `IO-269` | `dft.sram_sideband` | SRAM 旁路通道5 | `inputs/L2TLB/L2TLB.sv:316` | `I/1` | Generated | `sigFromSrams_bore_5_ram_bp_clken` | 旁路时钟使能 | `E-RTL-PORTS` |
| `IO-270` | `dft.sram_sideband` | SRAM 旁路通道5 | `inputs/L2TLB/L2TLB.sv:317` | `I/1` | Generated | `sigFromSrams_bore_5_ram_aux_clk` | 辅助时钟 | `E-RTL-PORTS` |
| `IO-271` | `dft.sram_sideband` | SRAM 旁路通道5 | `inputs/L2TLB/L2TLB.sv:318` | `I/1` | Generated | `sigFromSrams_bore_5_ram_aux_ckbp` | 辅助反相时钟 | `E-RTL-PORTS` |
| `IO-272` | `dft.sram_sideband` | SRAM 旁路通道5 | `inputs/L2TLB/L2TLB.sv:319` | `I/1` | Generated | `sigFromSrams_bore_5_ram_mcp_hold` | 多周期保持 | `E-RTL-PORTS` |
| `IO-273` | `dft.sram_sideband` | SRAM 旁路通道5 | `inputs/L2TLB/L2TLB.sv:320` | `I/1` | Generated | `sigFromSrams_bore_5_cgen` | 时钟门控使能 | `E-RTL-PORTS` |
| `IO-274` | `dft.sram_sideband` | SRAM 旁路通道6 | `inputs/L2TLB/L2TLB.sv:321` | `I/1` | Generated | `sigFromSrams_bore_6_ram_hold` | SRAM 保持 | `E-RTL-PORTS` |
| `IO-275` | `dft.sram_sideband` | SRAM 旁路通道6 | `inputs/L2TLB/L2TLB.sv:322` | `I/1` | Generated | `sigFromSrams_bore_6_ram_bypass` | SRAM 旁路 | `E-RTL-PORTS` |
| `IO-276` | `dft.sram_sideband` | SRAM 旁路通道6 | `inputs/L2TLB/L2TLB.sv:323` | `I/1` | Generated | `sigFromSrams_bore_6_ram_bp_clken` | 旁路时钟使能 | `E-RTL-PORTS` |
| `IO-277` | `dft.sram_sideband` | SRAM 旁路通道6 | `inputs/L2TLB/L2TLB.sv:324` | `I/1` | Generated | `sigFromSrams_bore_6_ram_aux_clk` | 辅助时钟 | `E-RTL-PORTS` |
| `IO-278` | `dft.sram_sideband` | SRAM 旁路通道6 | `inputs/L2TLB/L2TLB.sv:325` | `I/1` | Generated | `sigFromSrams_bore_6_ram_aux_ckbp` | 辅助反相时钟 | `E-RTL-PORTS` |
| `IO-279` | `dft.sram_sideband` | SRAM 旁路通道6 | `inputs/L2TLB/L2TLB.sv:326` | `I/1` | Generated | `sigFromSrams_bore_6_ram_mcp_hold` | 多周期保持 | `E-RTL-PORTS` |
| `IO-280` | `dft.sram_sideband` | SRAM 旁路通道6 | `inputs/L2TLB/L2TLB.sv:327` | `I/1` | Generated | `sigFromSrams_bore_6_cgen` | 时钟门控使能 | `E-RTL-PORTS` |
| `IO-281` | `dft.sram_sideband` | SRAM 旁路通道7 | `inputs/L2TLB/L2TLB.sv:328` | `I/1` | Generated | `sigFromSrams_bore_7_ram_hold` | SRAM 保持 | `E-RTL-PORTS` |
| `IO-282` | `dft.sram_sideband` | SRAM 旁路通道7 | `inputs/L2TLB/L2TLB.sv:329` | `I/1` | Generated | `sigFromSrams_bore_7_ram_bypass` | SRAM 旁路 | `E-RTL-PORTS` |
| `IO-283` | `dft.sram_sideband` | SRAM 旁路通道7 | `inputs/L2TLB/L2TLB.sv:330` | `I/1` | Generated | `sigFromSrams_bore_7_ram_bp_clken` | 旁路时钟使能 | `E-RTL-PORTS` |
| `IO-284` | `dft.sram_sideband` | SRAM 旁路通道7 | `inputs/L2TLB/L2TLB.sv:331` | `I/1` | Generated | `sigFromSrams_bore_7_ram_aux_clk` | 辅助时钟 | `E-RTL-PORTS` |
| `IO-285` | `dft.sram_sideband` | SRAM 旁路通道7 | `inputs/L2TLB/L2TLB.sv:332` | `I/1` | Generated | `sigFromSrams_bore_7_ram_aux_ckbp` | 辅助反相时钟 | `E-RTL-PORTS` |
| `IO-286` | `dft.sram_sideband` | SRAM 旁路通道7 | `inputs/L2TLB/L2TLB.sv:333` | `I/1` | Generated | `sigFromSrams_bore_7_ram_mcp_hold` | 多周期保持 | `E-RTL-PORTS` |
| `IO-287` | `dft.sram_sideband` | SRAM 旁路通道7 | `inputs/L2TLB/L2TLB.sv:334` | `I/1` | Generated | `sigFromSrams_bore_7_cgen` | 时钟门控使能 | `E-RTL-PORTS` |
| `IO-288` | `dft.sram_sideband` | SRAM 旁路通道8 | `inputs/L2TLB/L2TLB.sv:335` | `I/1` | Generated | `sigFromSrams_bore_8_ram_hold` | SRAM 保持 | `E-RTL-PORTS` |
| `IO-289` | `dft.sram_sideband` | SRAM 旁路通道8 | `inputs/L2TLB/L2TLB.sv:336` | `I/1` | Generated | `sigFromSrams_bore_8_ram_bypass` | SRAM 旁路 | `E-RTL-PORTS` |
| `IO-290` | `dft.sram_sideband` | SRAM 旁路通道8 | `inputs/L2TLB/L2TLB.sv:337` | `I/1` | Generated | `sigFromSrams_bore_8_ram_bp_clken` | 旁路时钟使能 | `E-RTL-PORTS` |
| `IO-291` | `dft.sram_sideband` | SRAM 旁路通道8 | `inputs/L2TLB/L2TLB.sv:338` | `I/1` | Generated | `sigFromSrams_bore_8_ram_aux_clk` | 辅助时钟 | `E-RTL-PORTS` |
| `IO-292` | `dft.sram_sideband` | SRAM 旁路通道8 | `inputs/L2TLB/L2TLB.sv:339` | `I/1` | Generated | `sigFromSrams_bore_8_ram_aux_ckbp` | 辅助反相时钟 | `E-RTL-PORTS` |
| `IO-293` | `dft.sram_sideband` | SRAM 旁路通道8 | `inputs/L2TLB/L2TLB.sv:340` | `I/1` | Generated | `sigFromSrams_bore_8_ram_mcp_hold` | 多周期保持 | `E-RTL-PORTS` |
| `IO-294` | `dft.sram_sideband` | SRAM 旁路通道8 | `inputs/L2TLB/L2TLB.sv:341` | `I/1` | Generated | `sigFromSrams_bore_8_cgen` | 时钟门控使能 | `E-RTL-PORTS` |
| `IO-295` | `dft.sram_sideband` | SRAM 旁路通道9 | `inputs/L2TLB/L2TLB.sv:342` | `I/1` | Generated | `sigFromSrams_bore_9_ram_hold` | SRAM 保持 | `E-RTL-PORTS` |
| `IO-296` | `dft.sram_sideband` | SRAM 旁路通道9 | `inputs/L2TLB/L2TLB.sv:343` | `I/1` | Generated | `sigFromSrams_bore_9_ram_bypass` | SRAM 旁路 | `E-RTL-PORTS` |
| `IO-297` | `dft.sram_sideband` | SRAM 旁路通道9 | `inputs/L2TLB/L2TLB.sv:344` | `I/1` | Generated | `sigFromSrams_bore_9_ram_bp_clken` | 旁路时钟使能 | `E-RTL-PORTS` |
| `IO-298` | `dft.sram_sideband` | SRAM 旁路通道9 | `inputs/L2TLB/L2TLB.sv:345` | `I/1` | Generated | `sigFromSrams_bore_9_ram_aux_clk` | 辅助时钟 | `E-RTL-PORTS` |
| `IO-299` | `dft.sram_sideband` | SRAM 旁路通道9 | `inputs/L2TLB/L2TLB.sv:346` | `I/1` | Generated | `sigFromSrams_bore_9_ram_aux_ckbp` | 辅助反相时钟 | `E-RTL-PORTS` |
| `IO-300` | `dft.sram_sideband` | SRAM 旁路通道9 | `inputs/L2TLB/L2TLB.sv:347` | `I/1` | Generated | `sigFromSrams_bore_9_ram_mcp_hold` | 多周期保持 | `E-RTL-PORTS` |
| `IO-301` | `dft.sram_sideband` | SRAM 旁路通道9 | `inputs/L2TLB/L2TLB.sv:348` | `I/1` | Generated | `sigFromSrams_bore_9_cgen` | 时钟门控使能 | `E-RTL-PORTS` |
| `IO-302` | `dft.sram_sideband` | SRAM 旁路通道10 | `inputs/L2TLB/L2TLB.sv:349` | `I/1` | Generated | `sigFromSrams_bore_10_ram_hold` | SRAM 保持 | `E-RTL-PORTS` |
| `IO-303` | `dft.sram_sideband` | SRAM 旁路通道10 | `inputs/L2TLB/L2TLB.sv:350` | `I/1` | Generated | `sigFromSrams_bore_10_ram_bypass` | SRAM 旁路 | `E-RTL-PORTS` |
| `IO-304` | `dft.sram_sideband` | SRAM 旁路通道10 | `inputs/L2TLB/L2TLB.sv:351` | `I/1` | Generated | `sigFromSrams_bore_10_ram_bp_clken` | 旁路时钟使能 | `E-RTL-PORTS` |
| `IO-305` | `dft.sram_sideband` | SRAM 旁路通道10 | `inputs/L2TLB/L2TLB.sv:352` | `I/1` | Generated | `sigFromSrams_bore_10_ram_aux_clk` | 辅助时钟 | `E-RTL-PORTS` |
| `IO-306` | `dft.sram_sideband` | SRAM 旁路通道10 | `inputs/L2TLB/L2TLB.sv:353` | `I/1` | Generated | `sigFromSrams_bore_10_ram_aux_ckbp` | 辅助反相时钟 | `E-RTL-PORTS` |
| `IO-307` | `dft.sram_sideband` | SRAM 旁路通道10 | `inputs/L2TLB/L2TLB.sv:354` | `I/1` | Generated | `sigFromSrams_bore_10_ram_mcp_hold` | 多周期保持 | `E-RTL-PORTS` |
| `IO-308` | `dft.sram_sideband` | SRAM 旁路通道10 | `inputs/L2TLB/L2TLB.sv:355` | `I/1` | Generated | `sigFromSrams_bore_10_cgen` | 时钟门控使能 | `E-RTL-PORTS` |
| `IO-309` | `dft.sram_sideband` | SRAM 旁路通道11 | `inputs/L2TLB/L2TLB.sv:356` | `I/1` | Generated | `sigFromSrams_bore_11_ram_hold` | SRAM 保持 | `E-RTL-PORTS` |
| `IO-310` | `dft.sram_sideband` | SRAM 旁路通道11 | `inputs/L2TLB/L2TLB.sv:357` | `I/1` | Generated | `sigFromSrams_bore_11_ram_bypass` | SRAM 旁路 | `E-RTL-PORTS` |
| `IO-311` | `dft.sram_sideband` | SRAM 旁路通道11 | `inputs/L2TLB/L2TLB.sv:358` | `I/1` | Generated | `sigFromSrams_bore_11_ram_bp_clken` | 旁路时钟使能 | `E-RTL-PORTS` |
| `IO-312` | `dft.sram_sideband` | SRAM 旁路通道11 | `inputs/L2TLB/L2TLB.sv:359` | `I/1` | Generated | `sigFromSrams_bore_11_ram_aux_clk` | 辅助时钟 | `E-RTL-PORTS` |
| `IO-313` | `dft.sram_sideband` | SRAM 旁路通道11 | `inputs/L2TLB/L2TLB.sv:360` | `I/1` | Generated | `sigFromSrams_bore_11_ram_aux_ckbp` | 辅助反相时钟 | `E-RTL-PORTS` |
| `IO-314` | `dft.sram_sideband` | SRAM 旁路通道11 | `inputs/L2TLB/L2TLB.sv:361` | `I/1` | Generated | `sigFromSrams_bore_11_ram_mcp_hold` | 多周期保持 | `E-RTL-PORTS` |
| `IO-315` | `dft.sram_sideband` | SRAM 旁路通道11 | `inputs/L2TLB/L2TLB.sv:362` | `I/1` | Generated | `sigFromSrams_bore_11_cgen` | 时钟门控使能 | `E-RTL-PORTS` |
| `IO-316` | `dft.sram_sideband` | SRAM 旁路通道12 | `inputs/L2TLB/L2TLB.sv:363` | `I/1` | Generated | `sigFromSrams_bore_12_ram_hold` | SRAM 保持 | `E-RTL-PORTS` |
| `IO-317` | `dft.sram_sideband` | SRAM 旁路通道12 | `inputs/L2TLB/L2TLB.sv:364` | `I/1` | Generated | `sigFromSrams_bore_12_ram_bypass` | SRAM 旁路 | `E-RTL-PORTS` |
| `IO-318` | `dft.sram_sideband` | SRAM 旁路通道12 | `inputs/L2TLB/L2TLB.sv:365` | `I/1` | Generated | `sigFromSrams_bore_12_ram_bp_clken` | 旁路时钟使能 | `E-RTL-PORTS` |
| `IO-319` | `dft.sram_sideband` | SRAM 旁路通道12 | `inputs/L2TLB/L2TLB.sv:366` | `I/1` | Generated | `sigFromSrams_bore_12_ram_aux_clk` | 辅助时钟 | `E-RTL-PORTS` |
| `IO-320` | `dft.sram_sideband` | SRAM 旁路通道12 | `inputs/L2TLB/L2TLB.sv:367` | `I/1` | Generated | `sigFromSrams_bore_12_ram_aux_ckbp` | 辅助反相时钟 | `E-RTL-PORTS` |
| `IO-321` | `dft.sram_sideband` | SRAM 旁路通道12 | `inputs/L2TLB/L2TLB.sv:368` | `I/1` | Generated | `sigFromSrams_bore_12_ram_mcp_hold` | 多周期保持 | `E-RTL-PORTS` |
| `IO-322` | `dft.sram_sideband` | SRAM 旁路通道12 | `inputs/L2TLB/L2TLB.sv:369` | `I/1` | Generated | `sigFromSrams_bore_12_cgen` | 时钟门控使能 | `E-RTL-PORTS` |
| `IO-323` | `dft.sram_sideband` | SRAM 旁路通道13 | `inputs/L2TLB/L2TLB.sv:370` | `I/1` | Generated | `sigFromSrams_bore_13_ram_hold` | SRAM 保持 | `E-RTL-PORTS` |
| `IO-324` | `dft.sram_sideband` | SRAM 旁路通道13 | `inputs/L2TLB/L2TLB.sv:371` | `I/1` | Generated | `sigFromSrams_bore_13_ram_bypass` | SRAM 旁路 | `E-RTL-PORTS` |
| `IO-325` | `dft.sram_sideband` | SRAM 旁路通道13 | `inputs/L2TLB/L2TLB.sv:372` | `I/1` | Generated | `sigFromSrams_bore_13_ram_bp_clken` | 旁路时钟使能 | `E-RTL-PORTS` |
| `IO-326` | `dft.sram_sideband` | SRAM 旁路通道13 | `inputs/L2TLB/L2TLB.sv:373` | `I/1` | Generated | `sigFromSrams_bore_13_ram_aux_clk` | 辅助时钟 | `E-RTL-PORTS` |
| `IO-327` | `dft.sram_sideband` | SRAM 旁路通道13 | `inputs/L2TLB/L2TLB.sv:374` | `I/1` | Generated | `sigFromSrams_bore_13_ram_aux_ckbp` | 辅助反相时钟 | `E-RTL-PORTS` |
| `IO-328` | `dft.sram_sideband` | SRAM 旁路通道13 | `inputs/L2TLB/L2TLB.sv:375` | `I/1` | Generated | `sigFromSrams_bore_13_ram_mcp_hold` | 多周期保持 | `E-RTL-PORTS` |
| `IO-329` | `dft.sram_sideband` | SRAM 旁路通道13 | `inputs/L2TLB/L2TLB.sv:376` | `I/1` | Generated | `sigFromSrams_bore_13_cgen` | 时钟门控使能 | `E-RTL-PORTS` |
| `IO-330` | `dft.sram_sideband` | SRAM 旁路通道14 | `inputs/L2TLB/L2TLB.sv:377` | `I/1` | Generated | `sigFromSrams_bore_14_ram_hold` | SRAM 保持 | `E-RTL-PORTS` |
| `IO-331` | `dft.sram_sideband` | SRAM 旁路通道14 | `inputs/L2TLB/L2TLB.sv:378` | `I/1` | Generated | `sigFromSrams_bore_14_ram_bypass` | SRAM 旁路 | `E-RTL-PORTS` |
| `IO-332` | `dft.sram_sideband` | SRAM 旁路通道14 | `inputs/L2TLB/L2TLB.sv:379` | `I/1` | Generated | `sigFromSrams_bore_14_ram_bp_clken` | 旁路时钟使能 | `E-RTL-PORTS` |
| `IO-333` | `dft.sram_sideband` | SRAM 旁路通道14 | `inputs/L2TLB/L2TLB.sv:380` | `I/1` | Generated | `sigFromSrams_bore_14_ram_aux_clk` | 辅助时钟 | `E-RTL-PORTS` |
| `IO-334` | `dft.sram_sideband` | SRAM 旁路通道14 | `inputs/L2TLB/L2TLB.sv:381` | `I/1` | Generated | `sigFromSrams_bore_14_ram_aux_ckbp` | 辅助反相时钟 | `E-RTL-PORTS` |
| `IO-335` | `dft.sram_sideband` | SRAM 旁路通道14 | `inputs/L2TLB/L2TLB.sv:382` | `I/1` | Generated | `sigFromSrams_bore_14_ram_mcp_hold` | 多周期保持 | `E-RTL-PORTS` |
| `IO-336` | `dft.sram_sideband` | SRAM 旁路通道14 | `inputs/L2TLB/L2TLB.sv:383` | `I/1` | Generated | `sigFromSrams_bore_14_cgen` | 时钟门控使能 | `E-RTL-PORTS` |
| `IO-337` | `dft.sram_sideband` | SRAM 旁路通道15 | `inputs/L2TLB/L2TLB.sv:384` | `I/1` | Generated | `sigFromSrams_bore_15_ram_hold` | SRAM 保持 | `E-RTL-PORTS` |
| `IO-338` | `dft.sram_sideband` | SRAM 旁路通道15 | `inputs/L2TLB/L2TLB.sv:385` | `I/1` | Generated | `sigFromSrams_bore_15_ram_bypass` | SRAM 旁路 | `E-RTL-PORTS` |
| `IO-339` | `dft.sram_sideband` | SRAM 旁路通道15 | `inputs/L2TLB/L2TLB.sv:386` | `I/1` | Generated | `sigFromSrams_bore_15_ram_bp_clken` | 旁路时钟使能 | `E-RTL-PORTS` |
| `IO-340` | `dft.sram_sideband` | SRAM 旁路通道15 | `inputs/L2TLB/L2TLB.sv:387` | `I/1` | Generated | `sigFromSrams_bore_15_ram_aux_clk` | 辅助时钟 | `E-RTL-PORTS` |
| `IO-341` | `dft.sram_sideband` | SRAM 旁路通道15 | `inputs/L2TLB/L2TLB.sv:388` | `I/1` | Generated | `sigFromSrams_bore_15_ram_aux_ckbp` | 辅助反相时钟 | `E-RTL-PORTS` |
| `IO-342` | `dft.sram_sideband` | SRAM 旁路通道15 | `inputs/L2TLB/L2TLB.sv:389` | `I/1` | Generated | `sigFromSrams_bore_15_ram_mcp_hold` | 多周期保持 | `E-RTL-PORTS` |
| `IO-343` | `dft.sram_sideband` | SRAM 旁路通道15 | `inputs/L2TLB/L2TLB.sv:390` | `I/1` | Generated | `sigFromSrams_bore_15_cgen` | 时钟门控使能 | `E-RTL-PORTS` |
| `IO-344` | `dft.sram_sideband` | SRAM 旁路通道16 | `inputs/L2TLB/L2TLB.sv:391` | `I/1` | Generated | `sigFromSrams_bore_16_ram_hold` | SRAM 保持 | `E-RTL-PORTS` |
| `IO-345` | `dft.sram_sideband` | SRAM 旁路通道16 | `inputs/L2TLB/L2TLB.sv:392` | `I/1` | Generated | `sigFromSrams_bore_16_ram_bypass` | SRAM 旁路 | `E-RTL-PORTS` |
| `IO-346` | `dft.sram_sideband` | SRAM 旁路通道16 | `inputs/L2TLB/L2TLB.sv:393` | `I/1` | Generated | `sigFromSrams_bore_16_ram_bp_clken` | 旁路时钟使能 | `E-RTL-PORTS` |
| `IO-347` | `dft.sram_sideband` | SRAM 旁路通道16 | `inputs/L2TLB/L2TLB.sv:394` | `I/1` | Generated | `sigFromSrams_bore_16_ram_aux_clk` | 辅助时钟 | `E-RTL-PORTS` |
| `IO-348` | `dft.sram_sideband` | SRAM 旁路通道16 | `inputs/L2TLB/L2TLB.sv:395` | `I/1` | Generated | `sigFromSrams_bore_16_ram_aux_ckbp` | 辅助反相时钟 | `E-RTL-PORTS` |
| `IO-349` | `dft.sram_sideband` | SRAM 旁路通道16 | `inputs/L2TLB/L2TLB.sv:396` | `I/1` | Generated | `sigFromSrams_bore_16_ram_mcp_hold` | 多周期保持 | `E-RTL-PORTS` |
| `IO-350` | `dft.sram_sideband` | SRAM 旁路通道16 | `inputs/L2TLB/L2TLB.sv:397` | `I/1` | Generated | `sigFromSrams_bore_16_cgen` | 时钟门控使能 | `E-RTL-PORTS` |
| `IO-351` | `dft.sram_sideband` | SRAM 旁路通道17 | `inputs/L2TLB/L2TLB.sv:398` | `I/1` | Generated | `sigFromSrams_bore_17_ram_hold` | SRAM 保持 | `E-RTL-PORTS` |
| `IO-352` | `dft.sram_sideband` | SRAM 旁路通道17 | `inputs/L2TLB/L2TLB.sv:399` | `I/1` | Generated | `sigFromSrams_bore_17_ram_bypass` | SRAM 旁路 | `E-RTL-PORTS` |
| `IO-353` | `dft.sram_sideband` | SRAM 旁路通道17 | `inputs/L2TLB/L2TLB.sv:400` | `I/1` | Generated | `sigFromSrams_bore_17_ram_bp_clken` | 旁路时钟使能 | `E-RTL-PORTS` |
| `IO-354` | `dft.sram_sideband` | SRAM 旁路通道17 | `inputs/L2TLB/L2TLB.sv:401` | `I/1` | Generated | `sigFromSrams_bore_17_ram_aux_clk` | 辅助时钟 | `E-RTL-PORTS` |
| `IO-355` | `dft.sram_sideband` | SRAM 旁路通道17 | `inputs/L2TLB/L2TLB.sv:402` | `I/1` | Generated | `sigFromSrams_bore_17_ram_aux_ckbp` | 辅助反相时钟 | `E-RTL-PORTS` |
| `IO-356` | `dft.sram_sideband` | SRAM 旁路通道17 | `inputs/L2TLB/L2TLB.sv:403` | `I/1` | Generated | `sigFromSrams_bore_17_ram_mcp_hold` | 多周期保持 | `E-RTL-PORTS` |
| `IO-357` | `dft.sram_sideband` | SRAM 旁路通道17 | `inputs/L2TLB/L2TLB.sv:404` | `I/1` | Generated | `sigFromSrams_bore_17_cgen` | 时钟门控使能 | `E-RTL-PORTS` |
| `IO-358` | `dft.sram_sideband` | SRAM 旁路通道18 | `inputs/L2TLB/L2TLB.sv:405` | `I/1` | Generated | `sigFromSrams_bore_18_ram_hold` | SRAM 保持 | `E-RTL-PORTS` |
| `IO-359` | `dft.sram_sideband` | SRAM 旁路通道18 | `inputs/L2TLB/L2TLB.sv:406` | `I/1` | Generated | `sigFromSrams_bore_18_ram_bypass` | SRAM 旁路 | `E-RTL-PORTS` |
| `IO-360` | `dft.sram_sideband` | SRAM 旁路通道18 | `inputs/L2TLB/L2TLB.sv:407` | `I/1` | Generated | `sigFromSrams_bore_18_ram_bp_clken` | 旁路时钟使能 | `E-RTL-PORTS` |
| `IO-361` | `dft.sram_sideband` | SRAM 旁路通道18 | `inputs/L2TLB/L2TLB.sv:408` | `I/1` | Generated | `sigFromSrams_bore_18_ram_aux_clk` | 辅助时钟 | `E-RTL-PORTS` |
| `IO-362` | `dft.sram_sideband` | SRAM 旁路通道18 | `inputs/L2TLB/L2TLB.sv:409` | `I/1` | Generated | `sigFromSrams_bore_18_ram_aux_ckbp` | 辅助反相时钟 | `E-RTL-PORTS` |
| `IO-363` | `dft.sram_sideband` | SRAM 旁路通道18 | `inputs/L2TLB/L2TLB.sv:410` | `I/1` | Generated | `sigFromSrams_bore_18_ram_mcp_hold` | 多周期保持 | `E-RTL-PORTS` |
| `IO-364` | `dft.sram_sideband` | SRAM 旁路通道18 | `inputs/L2TLB/L2TLB.sv:411` | `I/1` | Generated | `sigFromSrams_bore_18_cgen` | 时钟门控使能 | `E-RTL-PORTS` |
| `IO-365` | `dft.sram_sideband` | SRAM 旁路通道19 | `inputs/L2TLB/L2TLB.sv:412` | `I/1` | Generated | `sigFromSrams_bore_19_ram_hold` | SRAM 保持 | `E-RTL-PORTS` |
| `IO-366` | `dft.sram_sideband` | SRAM 旁路通道19 | `inputs/L2TLB/L2TLB.sv:413` | `I/1` | Generated | `sigFromSrams_bore_19_ram_bypass` | SRAM 旁路 | `E-RTL-PORTS` |
| `IO-367` | `dft.sram_sideband` | SRAM 旁路通道19 | `inputs/L2TLB/L2TLB.sv:414` | `I/1` | Generated | `sigFromSrams_bore_19_ram_bp_clken` | 旁路时钟使能 | `E-RTL-PORTS` |
| `IO-368` | `dft.sram_sideband` | SRAM 旁路通道19 | `inputs/L2TLB/L2TLB.sv:415` | `I/1` | Generated | `sigFromSrams_bore_19_ram_aux_clk` | 辅助时钟 | `E-RTL-PORTS` |
| `IO-369` | `dft.sram_sideband` | SRAM 旁路通道19 | `inputs/L2TLB/L2TLB.sv:416` | `I/1` | Generated | `sigFromSrams_bore_19_ram_aux_ckbp` | 辅助反相时钟 | `E-RTL-PORTS` |
| `IO-370` | `dft.sram_sideband` | SRAM 旁路通道19 | `inputs/L2TLB/L2TLB.sv:417` | `I/1` | Generated | `sigFromSrams_bore_19_ram_mcp_hold` | 多周期保持 | `E-RTL-PORTS` |
| `IO-371` | `dft.sram_sideband` | SRAM 旁路通道19 | `inputs/L2TLB/L2TLB.sv:418` | `I/1` | Generated | `sigFromSrams_bore_19_cgen` | 时钟门控使能 | `E-RTL-PORTS` |
| `IO-372` | `dft.sram_sideband` | SRAM 旁路通道20 | `inputs/L2TLB/L2TLB.sv:419` | `I/1` | Generated | `sigFromSrams_bore_20_ram_hold` | SRAM 保持 | `E-RTL-PORTS` |
| `IO-373` | `dft.sram_sideband` | SRAM 旁路通道20 | `inputs/L2TLB/L2TLB.sv:420` | `I/1` | Generated | `sigFromSrams_bore_20_ram_bypass` | SRAM 旁路 | `E-RTL-PORTS` |
| `IO-374` | `dft.sram_sideband` | SRAM 旁路通道20 | `inputs/L2TLB/L2TLB.sv:421` | `I/1` | Generated | `sigFromSrams_bore_20_ram_bp_clken` | 旁路时钟使能 | `E-RTL-PORTS` |
| `IO-375` | `dft.sram_sideband` | SRAM 旁路通道20 | `inputs/L2TLB/L2TLB.sv:422` | `I/1` | Generated | `sigFromSrams_bore_20_ram_aux_clk` | 辅助时钟 | `E-RTL-PORTS` |
| `IO-376` | `dft.sram_sideband` | SRAM 旁路通道20 | `inputs/L2TLB/L2TLB.sv:423` | `I/1` | Generated | `sigFromSrams_bore_20_ram_aux_ckbp` | 辅助反相时钟 | `E-RTL-PORTS` |
| `IO-377` | `dft.sram_sideband` | SRAM 旁路通道20 | `inputs/L2TLB/L2TLB.sv:424` | `I/1` | Generated | `sigFromSrams_bore_20_ram_mcp_hold` | 多周期保持 | `E-RTL-PORTS` |
| `IO-378` | `dft.sram_sideband` | SRAM 旁路通道20 | `inputs/L2TLB/L2TLB.sv:425` | `I/1` | Generated | `sigFromSrams_bore_20_cgen` | 时钟门控使能 | `E-RTL-PORTS` |
| `IO-379` | `dft.clockgate` | 时钟门控测试 | `inputs/L2TLB/L2TLB.sv:426` | `I/1` | Generated | `cg_bore_cgen` | 时钟门控测试使能 0 | `E-RTL-PORTS` |
| `IO-380` | `dft.clockgate` | 时钟门控测试 | `inputs/L2TLB/L2TLB.sv:427` | `I/1` | Generated | `cg_bore_1_cgen` | 时钟门控测试使能 1 | `E-RTL-PORTS` |

附录 A 覆盖 `ports.csv` 的全部 381 个端口：236 个 input、145 个 output、0 个 inout。端口 0 响应有 `io_tlb_0_resp_ready` 反压；端口 1 响应没有 ready，DUT 内部把其 `io_out_ready` 固定为 1。`mem.a` 为读请求通道（a_valid、a_bits_source、a_bits_address 与 a_ready），`mem.d` 为读响应通道（d_valid、d_bits_opcode、d_bits_size、d_bits_source、d_bits_data）。`boreChildrenBd_*`、`sigFromSrams_*` 与 `cg_*` 为 BitmapCache 的 SRAM 测试、旁路与时钟门控侧带，不参与翻译数据通路。

## 附录 B：参数、编码、状态与复位

### 参数与配置

| 参数 ID | 参数 / 派生常量 | 配置值 | 约束或裁剪 | 证据 |
| --- | --- | --- | --- | --- |
| `PARAM-01` | 客户端端口数 | `2` | 顶层仅实例化端口 0 与端口 1 两套请求/响应 | `E-RTL-ADMIT` |
| `PARAM-02` | 客户端在途事务上限 | `40` | `tlbCounter < 6'h28`，达到后两端口停止接受 | `E-RTL-ADMIT` |
| `PARAM-03` | 响应扇区 PTE 项数 | `8` | 每个响应携带 8 项 s1 条目与 8 组索引 | `E-RTL-RESP` |
| `PARAM-04` | 内存读粒度 | `64 字节` | `a_address[5:0]` 固定为 0 | `E-RTL-MEM-REQ` |
| `PARAM-05` | 内存响应数据宽度 | `256 位` | `auto_out_d_bits_data[255:0]` | `E-RTL-PORTS` |
| `PARAM-06` | refill 扇区宽度 | `512 位` | 两拍 256 位拼成 64 字节扇区 | `E-RTL-MEM-RESP` |
| `PARAM-07` | 内存源 ID 编码 | `4 位` | 0 到 5 LLPTW、6 PTW、7 HPTW、8 到 15 Bitmap | `E-RTL-MEM-RESP` |
| `PARAM-08` | 预取历史深度 | `4` | 保留最近 4 个预取行用于去重 | `E-REL-8CA9D4D53FFA` |
| `PARAM-09` | 性能计数通道数 | `19` | 每通道 6 位，两级寄存 | `E-RTL-PERF` |
| `PARAM-10` | `s2xlate` 宽度 | `2` | 请求与响应均携带 2 位 | `E-RTL-PORTS` |
| `PARAM-11` | MissQueue 深度 | `40` | Queue40 存储，flush 清空 | `E-REL-229BF20867BC` |
| `PARAM-12` | RTL 参数 | 无 | `rtl2spec.json` 的 `parameters` 为空，几何在生成时固定 | `E-RTL-PORTS` |

### 编码、状态与复位

| 状态/编码 ID | 名称或编码 | 进入条件 | 退出条件 | reset 值 / 复位行为 | 证据 |
| --- | --- | --- | --- | --- | --- |
| `STATE-01` | `s2xlate=0` 无二级翻译 | 请求方给出 0 | 请求完成 | 输入，复位不定义 | `E-RTL-MISS` |
| `STATE-02` | `s2xlate=1` 仅 VS-stage | `priv_virt=1` 且 `vsatp_mode!=0` | 请求完成 | 输入，复位不定义 | `E-REL-8CA9D4D53FFA` |
| `STATE-03` | `s2xlate=2` G-stage | HPTW 请求或 `priv_virt=1` 且仅 `hgatp_mode!=0` | 请求完成 | 输入，复位不定义 | `E-REL-9C106C1B3AF2` |
| `STATE-04` | `s2xlate=3` 两阶段 | `priv_virt=1` 且 `vsatp_mode!=0` 且 `hgatp_mode!=0` | 请求完成 | 输入，复位不定义 | `E-REL-8CA9D4D53FFA` |
| `STATE-05` | `auto_out_a_bits_source` 源 ID | 选中 PTW、LLPTW、HPTW 或 Bitmap | `a_valid` 握手完成 | 复位后无请求时 `a_valid=0`，源 ID 不具意义 | `E-RTL-MEM-RESP` |

`s2xlate` 为外部请求协议编码，`auto_out_a_bits_source` 为内存请求协议编码；两者均可由端口观察。其余内部控制状态机名称、编码与转换不在本文定义。

## 附录 C：范围、文档控制、证据与版本变更

### 范围与文档控制

| 项目 | 内容 |
| --- | --- |
| 使用模板版本 | v6.0.0 |
| DUT / 顶层模块 | `L2TLB` |
| Elaborated RTL 顶层 | `L2TLB` |
| 文档状态 | Draft |
| RTL/source 基线 | `50a8673de0148181878bf18599334efa146068b35db3bf66cef8540ca44862ce` |
| 适用配置 | `Generic` |
| RTL 生成状态 | `provided` |
| RTL 证据 | `outputs/evidence/manifest.json`；`rtl_sha256=6d7e3796eaff20575eeb3ccba527a0771d57e9418deef3e36e7565b3f5cc2183`；381 ports |
| Mermaid 图形源码 | `1` |
| 生成日期 | `2026-12-10` |

| 范围或条件 | 裁定 | 理由 / 证据 |
| --- | --- | --- |
| DUT 边界 | `included` | `inputs/L2TLB/L2TLB.sv:46-19784`，包含顶层端口、PtwCache、PTW、HPTW、LLPTW、Bitmap、MissQueue、预取、PMP 与性能计数 |
| 相关模块源码（支撑正文的） | `16 个已登记相关文件` | 见下方 `E-REL-*` 表 |
| 未覆盖验证 | `仿真、综合、formal、回归、coverage` | `OPEN-VERIFY-01` |
| 特性门控 | `applied` | `bitmap_enable = mbmc_BME & ~mbmc_CMODE`；`mPBMTE`、`hPBMTE`、`pmm_*` 与 `s2xlate` 由 CSR 运行时决定 |

### 证据与版本变更

| Evidence ID | 类型 | 来源位置 | Commit / 配置 | 支持内容 |
| --- | --- | --- | --- | --- |
| `E-RTL-PORTS` | RTL/ports | `inputs/L2TLB/L2TLB.sv:46-427` | `Generic`；`rtl_sha256=6d7e...c2183` | 381 端口、方向与位宽，`outputs/evidence/ports.csv` |
| `E-RTL-ADMIT` | RTL | `inputs/L2TLB/L2TLB.sv:2094-2098`、`inputs/L2TLB/L2TLB.sv:7642-7651`、`inputs/L2TLB/L2TLB.sv:13820-13834`、`outputs/evidence/L2TLB.preprocessed.sv:9045-9049`、`outputs/evidence/L2TLB.preprocessed.sv:14593-14602`、`outputs/evidence/L2TLB.preprocessed.sv:20771-20785` | `Generic` | 双端口仲裁、40 在途上限、计数更新 |
| `E-RTL-LOOKUP` | RTL | `inputs/L2TLB/L2TLB.sv:3027-3043`、`inputs/L2TLB/L2TLB.sv:12408-12432` | `Generic` | PtwCache 请求接受、响应与 refill/wakeup 冲突 |
| `E-RTL-MISS` | RTL | `inputs/L2TLB/L2TLB.sv:19658-19685`、`inputs/L2TLB/L2TLB.sv:13086-13111`、`inputs/L2TLB/L2TLB.sv:13529-13560`、`inputs/L2TLB/L2TLB.sv:13623-13645` | `Generic` | MissQueue 仲裁、PTW/LLPTW/HPTW 分派 |
| `E-RTL-MEM-REQ` | RTL | `inputs/L2TLB/L2TLB.sv:19701-19722`、`inputs/L2TLB/L2TLB.sv:19758-19760`、`outputs/evidence/L2TLB.preprocessed.sv:26652-26673`、`outputs/evidence/L2TLB.preprocessed.sv:26709-26711` | `Generic` | 内存读请求仲裁、源 ID、64 字节对齐与门控 |
| `E-RTL-MEM-RESP` | RTL | `inputs/L2TLB/L2TLB.sv:3114-3136`、`inputs/L2TLB/L2TLB.sv:7456-7499`、`inputs/L2TLB/L2TLB.sv:7652-7686`、`outputs/evidence/L2TLB.preprocessed.sv:10065-10087`、`outputs/evidence/L2TLB.preprocessed.sv:14407-14450`、`outputs/evidence/L2TLB.preprocessed.sv:14603-14637` | `Generic` | 两拍拼装、source 解码、waiting_resp 与 flush_latch |
| `E-RTL-RESP` | RTL | `inputs/L2TLB/L2TLB.sv:17639-17710`、`inputs/L2TLB/L2TLB.sv:13935-13960`、`inputs/L2TLB/L2TLB.sv:15727-15764`、`inputs/L2TLB/L2TLB.sv:17580-17582` | `Generic` | 响应汇聚、端口选择、端口 0/1 ready |
| `E-RTL-FLUSH` | RTL | `inputs/L2TLB/L2TLB.sv:2091-2093`、`inputs/L2TLB/L2TLB.sv:9151-9196`、`inputs/L2TLB/L2TLB.sv:19686-19700` | `Generic` | flush 来源、复位值、WFI 延迟链 |
| `E-RTL-CSR` | RTL | `inputs/L2TLB/L2TLB.sv:4997`、`inputs/L2TLB/L2TLB.sv:9203-9291`、`inputs/L2TLB/L2TLB.sv:9778-9790`、`inputs/L2TLB/L2TLB.sv:11742-11760`、`outputs/evidence/L2TLB.preprocessed.sv:11948`、`outputs/evidence/L2TLB.preprocessed.sv:16154-16242`、`outputs/evidence/L2TLB.preprocessed.sv:16729-16741`、`outputs/evidence/L2TLB.preprocessed.sv:18693-18711` | `Generic` | bitmap_enable 配置实时使用、sfence/CSR 一拍延迟、PMP 与 PMPChecker |
| `E-RTL-DFT` | RTL | `inputs/L2TLB/L2TLB.sv:12316-12384` | `Generic` | boreChildren、sigFromSrams、cg 与 BitmapCache 连接 |
| `E-RTL-PERF` | RTL | `inputs/L2TLB/L2TLB.sv:7500-7537`、`inputs/L2TLB/L2TLB.sv:19765-19783`、`outputs/evidence/L2TLB.preprocessed.sv:14451-14488`、`outputs/evidence/L2TLB.preprocessed.sv:26716-26734` | `Generic` | 19 个 6 位计数的两级寄存输出 |
| `E-REL-9055DDAEAC4A` | Related source | `inputs/L2TLB/PtwCache.sv:3024-3043`、`inputs/L2TLB/PtwCache.sv:44430-44456` | `Generic`；sha256 `4e315378e1da6bdcc735c76b8ef53a773a771dd1b4fb00d955f83f1b81c8912f` | 多级缓存、refill、hit/bypassed |
| `E-REL-1C595D6C88B2` | Related source | `inputs/L2TLB/PTW.sv:46-105`、`inputs/L2TLB/PTW.sv:790-825`、`inputs/L2TLB/PTW.sv:1600-1604` | `Generic`；sha256 `d5cf267adbac5fac3872a53a214925852beef0463349b52bce371d4f6f453289` | PTW 请求/响应、LLPTW 交棒 |
| `E-REL-2E90F37D54AF` | Related source | `inputs/L2TLB/HPTW.sv:46-95` | `Generic`；sha256 `18ed1faa77e2c45bc2d4553a0668169b48b1ccba0c531fa51461f5b8e1776690` | HPTW G-stage 请求与响应 |
| `E-REL-18599BE90BC0` | Related source | `inputs/L2TLB/LLPTW.sv:46-90`、`inputs/L2TLB/LLPTW.sv:4426-4432`、`inputs/L2TLB/LLPTW.sv:4482-4484` | `Generic`；sha256 `aa15db28f0e78a7797ec989b38c957034a5e4840d700fd7158155fa4b596b73b` | LLPTW 输入/输出与 cache 端口 |
| `E-REL-AE3E29006BC4` | Related source | `inputs/L2TLB/Bitmap.sv:46-85` | `Generic`；sha256 `18fe08dc7d700880d03901aa4a56abca0f4d03238e631266671e08a09cd0570e` | Bitmap 请求、响应与内存接口 |
| `E-REL-FA566EC47B45` | Related source | `inputs/L2TLB/BitmapCache.sv:46-85` | `Generic`；sha256 `fab63a96efcb249b1baaf56d0667ddd4bc7c43340aa3dde22e4cbb24ce9c8f1f` | BitmapCache 与 SRAM 旁路端口 |
| `E-REL-71A05DA06852` | Related source | `inputs/L2TLB/L2TlbMissQueue.sv:1-48` | `Generic`；sha256 `45e06483e64375e7afb45778c0d55178b209c2e2bfc2c8f0ca04572ef8fd968d` | 40 深 MissQueue 与 flush |
| `E-REL-8CA9D4D53FFA` | Related source | `inputs/L2TLB/L2TlbPrefetch.sv:46-168` | `Generic`；sha256 `4ce16aa49e26f7848ad3f7a700d86b067f485f637bb9e325f1a2175554a5887b` | 预取下一行、4 项历史、s2xlate 生成 |
| `E-REL-229BF20867BC` | Related source | `inputs/L2TLB/Queue40_L2TlbMQBundle.sv:46-70` | `Generic`；sha256 `5dfd6d1d64cbfa46efcdaf073dfcdc430759c302182f791563c9a0ee0651ad66` | 40 项队列结构 |
| `E-REL-E32C77CDB5CD` | Related source | `inputs/L2TLB/PMP.sv:46-85` | `Generic`；sha256 `35177a5266568b7f3a6adf2723fc22b788ba21e078fe8e1abe015552ef3135d5` | PMP 配置与 16 条地址/掩码 |
| `E-REL-BB35E59F83E1` | Related source | `inputs/L2TLB/DelayN_153.sv:46-113` | `Generic`；sha256 `100b58a2840904841db2ee05d3c2049caff4b6c5f39b125be53b3d862f4b99d9` | sfence 单拍延迟 |
| `E-REL-79A0577F65BE` | Related source | `inputs/L2TLB/DelayN_8.sv:46-74` | `Generic`；sha256 `58f26f16ec61dcd4697f279f16651a4d65003d8284c594cd30b37c7841f990c9` | WFI 单拍延迟 |
| `E-REL-D7C6FCE24A5A` | Related source | `inputs/L2TLB/Arbiter4_L2TlbMemReqBundle.sv:1-45` | `Generic`；sha256 `8f1c632b9144565ba1fc50091577e4dad2020530d36cfbd6b9e2f4a0f3cc6fee` | 内存请求优先级与源 ID |
| `E-REL-9C106C1B3AF2` | Related source | `inputs/L2TLB/Arbiter5_L2TlbWithHptwIdBundle.sv:1-85` | `Generic`；sha256 `3bb4cbe98a55607e00703603bb3f54e680e37aa3da123caec2e66ed50d827eb7` | arb2 优先级、HPTW 源与预取源 |
| `E-REL-163656791E7F` | Related source | `inputs/L2TLB/Arbiter1_L2TLBImp_Anon.sv:1-180` | `Generic`；sha256 `0ea2263a0d51c9ed204cb62a2650817b9b13d15c262d3519b2db79f40c924804` | 端口响应单输入直通 |
| `E-REL-B0B90182CAD0` | Related source | `inputs/L2TLB/Arbiter2_PtwReq.sv:1-26` | `Generic`；sha256 `4a2ed470f8cfb360e075a6055b5d7271acd1a0d8e11a88bc935847109baa345d` | 端口 0 固定优先于端口 1 |

| 版本变更 ID | 变更类型 | 本次变更 | 影响范围 | 依据 |
| --- | --- | --- | --- | --- |
| `CHANGE-01` | Initial | 初始设计文档，覆盖 10 个 P-*、16 个 CK、7 个 COV 与 381 端口映射 | 全部章节 | `E-RTL-*`、`E-REL-*`、`OPEN-*` |

## 附录 D：CK 追溯矩阵

### 功能组与 FC

| FC | 所属 FG | 验证目标 | 关联行为 | Testplan 行 |
| --- | --- | --- | --- | --- |
| `FC-INPUT-CONTRACT` | `FG-API` | 请求 valid/ready、payload 稳定与双端口优先级 | `P-REQUEST-ADMIT` | 1 |
| `FC-OUTPUT-CONTRACT` | `FG-API` | 响应 valid/payload 保持与端口消费 | `P-RESPONSE-ARBITRATION` | 2 |
| `FC-LOOKUP` | `FG-CORE` | 命中、旁路与未命中分类正确 | `P-LOOKUP-SECTOR`、`P-MISS-DISPATCH` | 4,5,15 |
| `FC-MISS-WALK` | `FG-CORE` | 未命中分派到正确遍历器并返回 | `P-MISS-DISPATCH` | 6 |
| `FC-MEMORY` | `FG-CORE` | 内存地址、源 ID 与扇区拼装正确 | `P-MEM-REQUEST`、`P-MEM-RESPONSE` | 7,8 |
| `FC-RESPONSE` | `FG-CORE` | 响应汇聚、端口完成与在途计数正确 | `P-REQUEST-ADMIT`、`P-RESPONSE-ARBITRATION`、`P-PERF` | 3,9,13 |
| `FC-FLUSH` | `FG-RECOVERY` | flush 与 WFI 恢复、旧响应丢弃 | `P-FLUSH-WFI` | 10,11,16 |
| `FC-CSR` | `FG-RECOVERY` | CSR/PMP/PMM 配置实时生效并产生正确异常 | `P-CSR-PERMISSION` | 12 |
| `FC-DFT` | `FG-DFT` | SRAM 测试旁路透传 | `P-DFT-PASSTHROUGH` | 14 |

### CK 追溯

| CK | FC | 检查目标 | Style | 属性状态 | Test Case | Coverage | 签核状态 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `CK-API-REQ` | `FC-INPUT-CONTRACT` | 接受时 payload 稳定无 X | Assume | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-API-RESP-READY` | `FC-OUTPUT-CONTRACT` | 端口 0 反压保持，端口 1 恒接受 | Assume | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-ADMIT-COUNT` | `FC-RESPONSE` | 计数等于接受减消费且 0 到 40 | Seq | Planned | `CASE-BOUNDARY` | `COV-OUTSTANDING` | OPEN |
| `CK-LOOKUP-HIT` | `FC-LOOKUP` | 命中字段与模型一致 | Seq | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-LOOKUP-MISS` | `FC-LOOKUP` | 旁路不误判命中 | Seq | Planned | `CASE-BOUNDARY` | `COV-BOUNDARY` | OPEN |
| `CK-MISS-DISPATCH` | `FC-MISS-WALK` | 分派目标与返回正确 | Seq | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-MEM-REQ-FORMAT` | `FC-MEMORY` | 地址对齐与源 ID 正确 | Assert | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-MEM-RESP-ASSEMBLE` | `FC-MEMORY` | 两拍拼装与分发正确 | Seq | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-RESP-COMPLETE` | `FC-RESPONSE` | 每事务在正确端口完成一次 | Assert/Seq | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-FLUSH-DRAIN` | `FC-FLUSH` | flush 后旧响应不写回 | Seq | Planned | `CASE-RECOVERY` | `COV-RECOVERY` | OPEN |
| `CK-WFI-SAFE` | `FC-FLUSH` | 无在途响应后 wfiSafe 有效 | Assert | Planned | `CASE-RECOVERY` | `COV-RECOVERY` | OPEN |
| `CK-CSR-PERM` | `FC-CSR` | 权限与异常标志正确 | Seq | Planned | `CASE-CSR` | `COV-CSR` | OPEN |
| `CK-PERF-COUNTER` | `FC-RESPONSE` | 19 个计数可观测 | Cover | Planned | `CASE-NORMAL` | `COV-PERF` | OPEN |
| `CK-DFT-PASS` | `FC-DFT` | 三通道旁路可达 | Cover | Planned | `CASE-DFT` | `COV-DFT` | OPEN |
| `CK-COVER-BOUNDARY` | `FC-LOOKUP` | 边界路径可达 | Cover | Planned | `CASE-BOUNDARY` | `COV-BOUNDARY` | OPEN |
| `CK-COVER-RECOVERY` | `FC-FLUSH` | 恢复路径可达 | Cover | Planned | `CASE-RECOVERY` | `COV-RECOVERY` | OPEN |

## 附录 E：场景视角 Test Case

### CASE-NORMAL：双端口翻译与命中/未命中完成

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| 端口请求方、DUT、响应消费者 | 复位释放，`tlbCounter<40`，内存可返回 64 字节读 | 端口 0 与端口 1 的合法 `vpn`、`s2xlate` | 对应端口返回 8 项 PTE 扇区 | `FC-INPUT-CONTRACT`、`FC-LOOKUP`、`FC-RESPONSE`、`CK-API-REQ`、`CK-LOOKUP-HIT`、`CK-RESP-COMPLETE` |

**参与者与前置条件**：请求方按 ready/valid 发送合法请求；消费者在响应 valid 时接收；DUT 内部缓存可为空。

1. 端口 0 与端口 1 同时给出合法请求并保持 payload。
2. DUT 接受端口 0 请求，端口 1 在端口 0 无请求后接受。
3. 缓存命中时直接返回扇区；未命中时经遍历器和内存读返回扇区。
4. 消费者在对应端口观察 valid 与扇区字段，并确认 `tlbCounter` 递减。

**验收标准**：`P-REQUEST-ADMIT`、`P-LOOKUP-SECTOR`、`P-RESPONSE-ARBITRATION` 行为符合；`CK-API-REQ`、`CK-LOOKUP-HIT`、`CK-RESP-COMPLETE` 通过；`COV-NORMAL` 的端口与命中类型分箱命中。

### CASE-BOUNDARY：在途上限、端口阻塞与非阻塞旁路

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| 端口请求方、DUT、响应消费者 | 在途计数接近 40，端口 0 持续有效，部分请求与 refill 重叠 | 端口 1 请求、未命中 VPN、refill 数据 | 入口背压、端口 1 等待、`bypassed` 响应 | `FC-RESPONSE`、`FC-LOOKUP`、`CK-ADMIT-COUNT`、`CK-LOOKUP-MISS`、`CK-COVER-BOUNDARY` |

**参与者与前置条件**：先填满在途计数至 39 或 40，再制造端口 0 持续请求与 refill 重叠。

1. 发送请求把 `tlbCounter` 推至 40，观察两端口 ready 拉低。
2. 释放一个响应后观察 ready 恢复，确认计数不越界。
3. 在 refill 进行中对同一行发请求，观察 `bypassed` 与不误判命中。
4. 端口 0 持续有效时观察端口 1 的等待，不要求端口 1 完成握手。

**验收标准**：`CK-ADMIT-COUNT` 与 `CK-LOOKUP-MISS` 通过；`COV-OUTSTANDING` 的 0/1/39/40 分箱与 `COV-BOUNDARY` 的各分箱命中。

### CASE-RECOVERY：sfence、CSR 变化与 WFI 恢复

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| 控制模块、DUT、响应消费者 | 存在在途请求与内存响应 | sfence 有效、CSR changed、WFI 请求 | 旧响应被丢弃，计数清零，之后新请求成功 | `FC-FLUSH`、`CK-FLUSH-DRAIN`、`CK-WFI-SAFE`、`CK-COVER-RECOVERY` |

**参与者与前置条件**：先发起未命中请求使内存读在途，再施加恢复事件。

1. 发起读请求，确认 `waiting_resp` 非零。
2. 施加 sfence 或 CSR changed，观察 `flush_latch` 记录与迟到响应不写回。
3. 释放 WFI 请求，等待 `waiting_resp` 清零，观察两拍内 `wfiSafe`。
4. flush 释放后发起新请求，确认能够完成。

**验收标准**：`CK-FLUSH-DRAIN`、`CK-WFI-SAFE` 通过；`COV-RECOVERY` 的 sfence、CSR、WFI 分箱命中。

### CASE-CSR：CSR 权限与异常

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| CSR、DUT、响应消费者 | 复位释放，PMP 与 pmm 已写 | satp/vsatp/hgatp、PMP 条目、pmm 配置 | 响应 pf/af/gpf/gaf 与允许/拒绝结果 | `FC-CSR`、`CK-CSR-PERM` |

**参与者与前置条件**：配置一组允许和一组拒绝地址，确保 PTE 读地址落在不同 PMP 区间。

1. 写入合法 CSR 与 PMP 配置。
2. 发起允许地址请求，观察正常扇区。
3. 发起被拒绝地址请求，观察 `af` 或 mmio 处理且无越权数据。
4. 切换 satp/vsatp/hgatp，观察 flush 与后续翻译使用新配置。

**验收标准**：`CK-CSR-PERM` 通过；`COV-CSR` 的配置与异常组合命中；`P-CSR-PERMISSION` 结论成立。

### CASE-DFT：SRAM 测试与时钟旁路

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| DFT 控制器、DUT、观察者 | DFT 模式使能，功能请求静默 | boreChildrenBd 通道 0/1/2 的 req、addr、indata | ack 与 outdata，翻译输出不受影响 | `FC-DFT`、`CK-DFT-PASS` |

**参与者与前置条件**：切换到 DFT 模式并停止客户端请求。

1. 对三个 bore 通道分别发起写和读。
2. 观察 `bore_*_ack` 与 `bore_*_outdata`。
3. 返回功能模式后发起合法翻译，确认功能路径正常。

**验收标准**：`CK-DFT-PASS` 通过；`COV-DFT` 的三个通道分箱命中；`OPEN-DFT-01` 仍为 Open，因为 BIST 数据完整性与模式互斥未验证。

<!-- rtl2spec: {"config": "Generic", "date": "2026-12-10", "generation_status": "provided", "module": "L2TLB", "rtl_sha256": "6d7e3796eaff20575eeb3ccba527a0771d57e9418deef3e36e7565b3f5cc2183", "source_baseline": "50a8673de0148181878bf18599334efa146068b35db3bf66cef8540ca44862ce", "template_version": "v6.0.0"} -->
