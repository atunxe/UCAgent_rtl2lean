
# Bitmap 设计与功能检测点文档

> 模板结构版本：v6.0.0

## 文档摘要

**模块职责**

Bitmap 位于页表遍历请求与 Cache、内存子系统之间，维护 8 个页表遍历请求记录，对页表项查找请求进行缓存命中判断、未命中内存读取、重复请求合并和结果回送，并向 HPTW 提供唤醒信息。模块不负责页表合法性判断、TLB 替换或最终权限裁决。

**输入与生产者**

- `req`：由页表遍历请求方提供，携带基准 PPN、VPN、层级、编号、方式信息、HPTW 旁路标志、地址翻译阶段和 `n` 指示。
- `cache.resp`：由 Cache 提供，携带查找顺序号、命中位和 8 位缓存状态。
- `mem.resp`：由内存子系统提供，携带 4 位请求编号和 512 位读数据。
- `pmp.resp`：由 PMP 检查器提供，返回读访问和 MMIO 属性；`flush`、`config.bma` 由控制与 CSR 提供。

**输出与消费者**

- `resp`：由页表遍历请求方消费，回送 `cf`、8 位 `cfs` 和 3 位请求编号。
- `refill`：由 TLB 或页表缓存消费，未命中时回送页表项标签与 64 位数据。
- `wakeup`：由 HPTW 消费，仅在特定请求属性下给出页表项标签、方式信息和检查结果。
- `cache.req`、`mem.req`、`pmp`：分别驱动 Cache 查找、内存读和 PMP 地址检查。

**关键概念**

- **请求记录**：8 个并行记录槽，每槽保存一次页表遍历的 PPN、VPN、编号和查找结果；槽位占用决定入口是否可接受。
- **缓存旁路**：Cache 查找命中时直接使用响应中的缓存状态形成结果，不产生内存读。
- **重复合并**：PPN 高位相同的请求共享一次内存读，响应按各自的低位从 512 位数据中提取。
- **唤醒旁路**：0 级、`n=0` 且未被 HPTW 旁路的请求在回送结果时额外产生 `wakeup`。

**关键延迟与容量**

- 典型时延：Cache 命中路径为“接受—缓存请求—缓存响应—结果输出”的可变多拍；未命中路径再经过一次内存读和内存响应，延迟由外部响应决定。
- 吞吐与容量：最多 8 个在途请求记录；每拍最多接受 1 个请求、发出 1 个缓存查找请求、发出 1 个内存读请求、回送 1 个结果、产生 1 个唤醒。

**验证范围**

本次覆盖入口接受、缓存命中与未命中、内存地址与编号生成、重复合并、结果与 refill、唤醒及背压、PMP 访问错误、flush 和复位。未执行仿真、综合、回归、断言编译、formal 和覆盖率收集。

**开放项**

OPEN-FORMAL-01、OPEN-SIM-01、OPEN-SYNTH-01、OPEN-COV-01、OPEN-PMP-01、OPEN-FLUSH-01、OPEN-FLUSH-02、OPEN-CFG-01、OPEN-ENV-01。

## 设计概览

### 职责与边界

Bitmap 接受页表遍历阶段的请求，按请求携带的层级和 `n` 把基准 PPN 与 VPN 组合成待查找的 PPN，使用 Cache 查找结果或内存读结果形成页表项数据，并把结果回送给请求方。模块内部维护 8 个请求记录和两个仲裁器，不包含页表项权限判断、异常优先级裁决、TLB 填充或 Cache 一致性维护。请求方、Cache、内存和 PMP 的协议合法性属于外部环境前提。

P-REQ-ACCEPT、P-CACHE-LOOKUP、P-MEM-READ、P-RESP-EGRESS、E-RTL-PORTS。

### 事务模型

1. **产生**：请求方在 `req.valid` 为高时提供完整请求负载；`flush` 有效期间请求方应保持静默。
2. **接受**：`req.valid` 与 `req.ready` 同拍为高即接受；`req.ready` 只在 8 个记录中存在空闲槽时为高。未接受时请求方必须保持 `valid` 与负载稳定。
3. **处理**：接受后记录参与 Cache 查找；命中直接形成结果，未命中经内存读取得 512 位数据后形成结果；PPN 高位相同的请求合并到同一次内存读。
4. **完成**：结果通过 `resp.valid` 与 `resp.ready` 交付；未命中结果同时通过无 ready 的 `refill` 输出；符合条件的 0 级请求同时产生 `wakeup`。
5. **取消与恢复**：`flush` 使缓存与内存请求停止有效、释放全部记录，已在途的外部响应被忽略；异步复位清空记录和唤醒保持状态。外部必须重新发起被取消的请求。

### 数据与控制通路

| 逻辑接口 | 生产者 / 消费者 | 方向 | 事务阶段 | 有效与背压约束 |
| --- | --- | --- | --- | --- |
| `control.clock` | 测试控制 / DUT | 输入 | 采样 | 上升沿采样；无门控时钟 |
| `control.reset` | 测试控制 / DUT | 输入 | 恢复 | 异步高有效；释放需外部同步 |
| `flush` | 测试控制 / DUT | 输入 | 取消 | 单拍或持续高有效；有效时停止新缓存/内存请求 |
| `req` | 请求方 / DUT | 输入 | 产生、接受 | `valid/ready`；未接受保持负载 |
| `pmp` | PMP 检查器 / DUT | 双向 | 检查 | 地址输出为寄存值；`ld/mmio` 为输入 |
| `cache.req` | DUT / Cache | 输出 | 目标接受 | `valid/ready`；`order` 为记录序号 |
| `cache.resp` | Cache / DUT | 输入 | 响应消费 | `valid/ready`；DUT 有待响应记录时 `ready` 为高 |
| `mem.req` | DUT / 内存子系统 | 输出 | 目标接受 | `valid/ready`；每槽 mask 可屏蔽仲裁 |
| `mem.mask` | 控制或 CSR / DUT | 输入 | 配置 | 8 位实时屏蔽，无握手 |
| `mem.resp` | 内存子系统 / DUT | 输入 | 响应消费 | 只有 `valid`，无 `ready`；按编号匹配 |
| `resp` | DUT / 请求方 | 输出 | 完成 | `valid/ready`；未接受保持负载 |
| `refill` | DUT / TLB 或页表缓存 | 输出 | 旁路完成 | 只有 `valid`，无 `ready` |
| `wakeup` | DUT / HPTW | 输出 | 完成 | `valid/ready`；未接受时保持并抑制 `resp` |
| `config.bma` | CSR / DUT | 控制 | 配置 | 参与地址组合；建议在接受至内存请求期间保持稳定 |

`req` 接受后按槽位占用进入缓存查找；命中结果经 `resp` 回送，未命中经 `mem.req` 和 `mem.resp` 后回送并驱动 `refill`。`pmp` 检查结果写回对应记录。`wakeup` 是 `resp` 的伴随输出，其背压可反过来抑制 `resp`。`flush` 同时抑制 `cache.req`、`mem.req` 和 `cache.resp` 接受。

### 关键资源与冲突

| 资源 | 类型 / 容量 | 写入 / 产生 | 读取 / 消费 | 冲突 / 优先级 | 观测点 |
| --- | --- | --- | --- | --- | --- |
| 请求记录组 | `entry` / 8 槽 | 接受时选最低空闲槽写入 | 缓存查找、内存读、结果输出 | 响应释放槽位在下一拍才反映；同拍多响应由 Cache 单口串行 | `req.ready`、`resp` |
| 缓存查找仲裁 | `arbiter` / 8 入 1 出 | 有待查找记录时产生 `cache.req` | Cache 接受 | 固定优先级 0 到 7，低序号恒优先，不保证公平 | `cache.req.order` |
| 内存读仲裁 | `arbiter` / 8 入 1 出 | 有未命中记录且未被 mask | 内存接受 | 轮询仲裁，`lastGrant` 在握手后推进；mask 有效时排除该槽 | `mem.req.id`、`mem.mask` |
| 结果输出选择 | `mux` / 8 选 1 | 记录待输出 | `resp` 接受 | 固定优先级 0 到 7，低序号先输出 | `resp.id` |
| 唤醒保持 | `register` / 1 项 | 合格结果产生时写入 | `wakeup` 接受 | 未接受时保持并抑制 `resp`，深度为 1 | `wakeup.valid` |
| PMP 地址寄存器 | `register` / 1 项 | 每次接受新请求时覆盖 | PMP 检查 | 后接受请求覆盖先接受请求，只保留最近一次 | `pmp.addr` |

### 时序与状态

入口 `req.ready` 由当前槽位占用组合产生，接受发生在时钟上升沿；结果 `resp.valid` 与负载由记录内容组合产生，接受后槽位在下一拍释放。Cache 与内存请求均需目标 `ready` 才能推进；内存响应没有 ready，按编号在有效拍消费。`wakeup` 的 1 拍直通和保持寄存器共用同一输出，未接受时通过 `wakeup_stall` 抑制 `resp`。模块没有外部协议公开状态编码，相关表不适用。复位为异步高有效，释放后输出由记录与输入组合决定。E-RTL-PORTS、E-RTL-REQ-READY、E-RTL-FREE。

```mermaid
flowchart LR
    P[请求方]
    C[Cache]
    M[内存子系统]
    PM[PMP]
    W[HPTW]
    T[TLB 或页表缓存]
    subgraph DUT["DUT: Bitmap"]
        IN[req 入口与记录]
        CORE[查找、合并与提取]
        OUT[resp/refill/wakeup]
        IN --> CORE --> OUT
    end
    P -->|logical ingress| IN
    IN -->|cache.req| C
    C -->|cache.resp| CORE
    CORE -->|mem.req| M
    M -->|mem.resp| CORE
    IN -->|pmp.addr| PM
    PM -->|pmp.resp| CORE
    OUT -->|logical egress| P
    OUT -->|refill| T
    OUT -->|wakeup| W
```

## 功能行为

### P-REQ-ACCEPT：请求接受与记录分配

请求在入口完成接受并写入一个请求记录，记录内容供后续缓存查找、内存读和结果回送使用。

**激励条件**：`req.valid` 为高；8 个记录中至少一个空闲；`flush` 为低是推荐环境条件，因为 `req.ready` 本身不包含 `flush`。

**处理过程**：`req.ready` 为高时，按记录序号从低到高选择首个空闲槽，写入按 `level` 与 `n` 组合得到的 36 位 PPN、`vpn`、`s2xlate`、3 位请求编号、`level`、`way_info`、`hptw_bypassed` 和 `n`。PPN 组合规则为：3 级时低 27 位取 `vpn[26:0]`，2 级时低 18 位取 `vpn[17:0]`，1 级时低 9 位取 `vpn[8:0]`，0 级时 `n=1` 取 `vpn[3:0]`、`n=0` 直接使用 `bmppn`。

**输出与状态结果**：被选槽位由空闲变为占用并保存完整请求属性；`req.ready` 随占用数变化。

**时延与顺序**：接受发生在时钟上升沿；`req.ready` 为组合输出，不接受时请求负载必须保持。同一拍结果被接受所释放的槽位在下一拍才使 `req.ready` 重新为高。

**边界与恢复**：8 槽全占用时 `req.ready` 为低。`flush` 不拉低 `req.ready`，flush 期间被接受的请求只写入负载而不保留记录，列为 OPEN-FLUSH-01。复位后全部槽位空闲。

**配置裁剪**：无模块参数；记录数和字段宽度固定。`config.bma` 不在接受时锁存，仅 PPN 与请求属性写入记录。

**证据**：E-RTL-PORTS、E-RTL-REQ-READY、E-RTL-PPN、E-RTL-ACCEPT。完整位置见附录 C。

### P-PMP-CHECK：PMP 地址生成与访问错误写回

对非重复的已接受请求产生 PMP 检查地址，并把访问错误写入对应记录的结果位。

**激励条件**：新请求被接受且不参与重复合并；`flush` 为低时设置待检查标志。

**处理过程**：接受当拍把 64 位地址寄存为 `{BMA, 6'b0}` 与 `{ppn[35:6], 3'b0}` 之和，下一拍 `pmp.addr` 输出该寄存值。再下一拍按接受时记录的槽位把 `pmp.resp.ld` 与 `pmp.resp.mmio` 的逻辑或写入该槽的 `cf` 和 8 位 `cfs`。

**输出与状态结果**：`pmp.addr[47:0]` 为最近一次接受请求的地址；访问错误时该记录的全部结果位为 1，正常时为缓存或内存结果。

**时延与顺序**：地址在接受的下一拍有效，错误写回再晚一拍。PMP 地址寄存器只保留最近一次接受请求，连续接受会覆盖前一次地址。

**边界与恢复**：若缓存响应先于或同拍于 PMP 错误写回，缓存结果分支优先，PMP 错误可能不反映在该记录上，列为 OPEN-PMP-01。`flush` 有效时仍可能覆盖 PMP 地址寄存器，但不会启动新的检查。

**配置裁剪**：`config.bma` 实时参与地址组合；PMP 地址寄存器不随 flush 清除。

**证据**：E-RTL-PMP-SETUP、E-RTL-PMP-ADDR、E-RTL-PMP-FAULT、E-RTL-PMP-WB、E-RTL-IDLE。

### P-CACHE-LOOKUP：缓存查找请求与命中响应

需要查找的记录通过固定优先级仲裁向 Cache 发出查找请求，并消费缓存响应形成命中结果或转入内存读。

**激励条件**：至少一个记录尚未得到查找结果；`cache.req.ready` 为高；`flush` 为低。

**处理过程**：8 个待查找记录按序号 0 到 7 固定优先级仲裁，`cache.req.order` 为选中记录序号，`cache.req.tag` 为该记录的 36 位 PPN。`cache.req.valid` 与仲裁输出相与并受 `flush` 抑制。目标接受后，该记录等待响应。`cache.resp.ready` 在任一记录等待响应且 `flush` 为低时为高；响应的 `order` 与记录序号相等时匹配，`hit` 位为高则把响应中的 `cfs_0` 到 `cfs_7` 写入记录，并按记录 PPN 低 3 位选择 `cf`；`hit` 为低则记录继续进入内存读。

**输出与状态结果**：命中记录直接具备输出结果；未命中记录保留查找信息等待内存读。

**时延与顺序**：查找请求顺序固定为低序号优先；缓存响应按 `order` 单口匹配，同一拍只有一个响应被消费。

**边界与恢复**：`cache.resp.ready` 与具体 `order` 无关，未匹配 `order` 的响应也会被消费且不更新任何记录，列为 OPEN-ENV-01 的合法响应前提。`flush` 时 `cache.req.valid` 与 `cache.resp.ready` 均为低，Cache 必须保持响应直到 flush 撤销。

**配置裁剪**：查找仲裁为固定优先级，没有公平性配置；记录数固定为 8。

**证据**：E-RTL-CACHE-RESP、E-RTL-CACHE-ARB、E-REL-A65CC6EDBEA7。

### P-MEM-READ：内存读请求与响应提取

未命中的记录通过轮询仲裁发出内存读请求，并按编号消费内存响应，从 512 位数据中提取页表项、`cf` 和 `cfs`。

**激励条件**：记录需要内存读且对应 `mem.mask` 为低；`mem.req.ready` 为高；`flush` 为低。

**处理过程**：8 个需要内存读的记录经轮询仲裁选择一路，`mem.req.valid` 受 `flush` 抑制。地址为 `BMA[41:0]` 左移 6 位加 `ppn[35:6]` 左移 3 位；编号为选中序号减 8，因此范围为 8 到 15。目标接受后记录保存该 3 位选中序号。内存响应有效时，按 `id` 等于保存序号减 8 匹配记录，以记录 PPN 的 `[8:6]` 选择 512 位中的 64 位字，以 `[5:0]` 选择 `cf` 位，以 `[5:3]` 选择 `cfs` 字节，并把 64 位字保存为 `refill` 数据。

**输出与状态结果**：匹配记录获得 64 位页表项数据、`cf` 和 `cfs`，进入结果输出；未匹配编号的响应不改变记录。

**时延与顺序**：每拍最多一个内存请求；轮询 `lastGrant` 在请求握手后推进，复位清零。内存响应可乱序返回，按编号匹配。

**边界与恢复**：mask 为实时输入，仲裁逐拍采样；mask 全高时该槽不参与。已发出但未返回的内存读在 flush 后无法取消，晚到响应不会匹配任何记录。一个响应只应出现一次，重复编号属于非法环境激励。

**配置裁剪**：内存请求编号固定偏移 8，宽度固定 4 位；地址拼接不使用可覆盖参数。

**证据**：E-RTL-MEM-REQ、E-RTL-MEM-ARB、E-RTL-EXTRACT、E-RTL-EXTRACT-HOLD、E-RTL-MASK、E-REL-172632292FBB。

### P-DUP-COALESCE：重复请求合并

PPN 高位相同的请求共享同一次内存读，避免对同一页表项重复发起内存访问。

**激励条件**：新接受的请求其组合后 PPN 的 `[35:5]` 与某个等待内存响应的记录相同，或与同一拍发出的内存请求 PPN `[35:5]` 相同。

**处理过程**：若匹配已有等待记录，新记录复用该记录的 3 位内存请求编号；若匹配同拍发出的内存请求，则使用当前仲裁选中序号；若匹配记录的内存响应恰在同拍返回，则新记录直接得到该响应提取结果。否则新请求按普通流程参与缓存查找。

**输出与状态结果**：一次内存读可服务多个记录，每个记录保留自己的请求编号、PPN 低位和结果位；结果回送时分别输出。

**时延与顺序**：合并发生在接受拍；响应到达时所有等待同一 PPN 高位的记录被同一响应更新。

**边界与恢复**：合并只比较 PPN `[35:5]`，不比较 `level`、`s2xlate`、`vpn` 低位或请求编号。低 5 位不同不阻止合并，提取时按各自 PPN 低位计算。`flush` 同时清除所有记录，合并关系随之消失。

**配置裁剪**：合并键和掩码位数固定，无参数可关闭。

**证据**：E-RTL-DUP、E-RTL-DUP-WAIT、E-RTL-PPN、E-RTL-EXTRACT。

### P-RESP-EGRESS：结果输出与 refill

具备结果的记录通过单口按序号回送，未命中结果同时驱动 refill。

**激励条件**：至少一个记录具备结果；`wakeup_stall` 为低；`resp.ready` 为高时完成握手。

**处理过程**：按记录序号 0 到 7 的固定优先级选择一个具备结果的记录，`resp.valid` 为高并输出该记录的 `cf`、8 位 `cfs` 和 3 位请求编号。`resp.ready` 与 `resp.valid` 同拍为高时，该记录在下一拍释放。`refill.valid` 为 `resp.valid` 与该记录命中位的逻辑与取反，即未命中结果为高；`refill` 同时输出该记录的 36 位 PPN 和 64 位数据。

**输出与状态结果**：结果交付后槽位释放；未命中结果伴随 refill；命中结果 refill 为低。

**时延与顺序**：结果由记录内容组合产生，背压期间 `valid`、`cf`、`cfs`、`id`、refill 均保持。每拍最多一个结果和一个 refill。

**边界与恢复**：refill 没有 ready，只要 `resp.valid` 保持就持续有效，可能跨越多个周期；消费方必须在 `resp.valid` 期间采样。`resp.ready` 为低时记录不释放。flush 后记录释放，下一拍不再输出。

**配置裁剪**：输出优先级和位宽固定，无参数。

**证据**：E-RTL-RESP-SEL、E-RTL-RESP-VALID、E-RTL-RESP-OUT、E-RTL-REFILL、E-RTL-FREE。

### P-WAKEUP：HPTW 唤醒输出与背压

对满足属性的 0 级请求生成唤醒信息，并在 HPTW 未接受时保持并抑制结果输出。

**激励条件**：某记录具备结果，且该记录的 `hptw_bypassed` 为 0、`level` 为 0、`n` 为 0；`wakeup.ready` 决定是否接受。

**处理过程**：满足条件时当拍产生 `wakeup.valid`，`setIndex` 取记录 VPN 的 `[8:3]`，`tag` 为 38 位 VPN，`way_info` 取记录值，`pte_index` 取 VPN 的 `[2:0]`，`check_success` 为 `cf` 取反，`s2xlate` 取记录值。`wakeup.ready` 为低时，负载写入保持寄存器；之后 `wakeup.valid` 与负载由寄存器维持。存在未接受的唤醒时，`wakeup_stall` 抑制 `resp.valid`，结果与 refill 一并暂停。

**输出与状态结果**：唤醒接受后保持状态清除，结果输出恢复；唤醒未接受时结果记录保持占用。

**时延与顺序**：合格结果可 1 拍直通 `wakeup`；未接受时转入保持，保持深度为 1。`wakeup` 与 `resp` 的有效拍可重合，但 `resp` 在唤醒未完成时被抑制。

**边界与恢复**：`wakeup` 与 `resp` 的接受相互独立；若 `wakeup.ready` 长期为低，结果通道被阻塞。flush 不直接清除唤醒保持寄存器，已挂起唤醒需消费方接受，列为 OPEN-FLUSH-02。复位清除保持状态。非 0 级、`n=1` 或 HPTW 旁路请求不产生唤醒。

**配置裁剪**：唤醒资格由请求属性实时判断，无参数开关。

**证据**：E-RTL-WAKEUP-SRC、E-RTL-WAKEUP-HOLD、E-RTL-WAKEUP-OUT、E-RTL-RESP-VALID、E-RTL-RESET。

### P-FLUSH：全局取消

flush 取消当前记录并停止对外发起新的 Cache 与内存请求。

**激励条件**：`flush` 由 `sfence` 有效或 satp、vsatp、hgatp、priv_virt 改变之一产生，单拍或持续高有效。

**处理过程**：`flush` 为高时 `cache.req.valid`、`mem.req.valid`、`cache.resp.ready` 均为低。flush 所在时钟沿清除全部请求记录；同一拍已具备的结果仍可被接受，但下一拍全部消失。已在途的 Cache 响应和内存响应在 flush 后不再匹配记录。

**输出与状态结果**：记录释放后 `req.ready` 反映空闲；`resp.valid` 在清除后为低；`refill` 随之撤销。

**时延与顺序**：flush 对请求有效性的抑制是组合的，对记录的清除在时钟沿生效。flush 与结果接受的同拍竞争由 flush 优先清除。

**边界与恢复**：flush 不拉低 `req.ready`，flush 期间接受的请求只写负载不保留，列为 OPEN-FLUSH-01。flush 不取消外部已在途响应，外部队列需自行排空。唤醒保持不被 flush 清除，列为 OPEN-FLUSH-02。

**配置裁剪**：flush 源固定为五个输入的逻辑或，无参数屏蔽。

**证据**：E-RTL-FLUSH-SRC、E-RTL-FLUSH-CLEAR、E-RTL-FLUSH-GATE、E-RTL-FREE、E-RTL-CACHE-RESP。

### P-RESET：异步复位

异步复位清空全部请求记录和唤醒保持状态，使模块回到全空闲。

**激励条件**：`reset` 为高，异步于时钟。

**处理过程**：复位有效时 8 个请求记录的 PPN、VPN、属性、结果和数据全部清零，唤醒抑制与保持有效位清零；轮询仲裁的 `lastGrant` 同时清零。复位撤销后模块按输入重新接受请求。

**输出与状态结果**：`req.ready` 为高表示全部槽位空闲；`resp.valid`、`wakeup.valid`、`cache.req.valid`、`mem.req.valid` 为低；`refill.valid` 为低。

**时延与顺序**：复位异步生效，撤销后第一个时钟沿开始正常采样。唤醒负载寄存器不复位，但在有效位为低时不参与输出。

**边界与恢复**：复位期间输入可任意；外部应同步复位释放并保证释放后输入合法。复位丢弃所有在途事务，不产生完成响应。

**配置裁剪**：复位极性固定为高有效，无参数。

**证据**：E-RTL-RESET、E-RTL-IDLE、E-REL-172632292FBB。

### P-CONFIG：运行时配置与掩码

BMA 基准地址与内存请求掩码在运行时参与地址和仲裁，不改变记录结构。

**激励条件**：`config.bma` 或 8 位 `mem.mask` 在运行中变化。

**处理过程**：内存读地址组合使用当前 `BMA[41:0]`；PMP 地址在接受时把当前 BMA 锁存到地址寄存器。`mem.mask` 第 i 位为高时，该记录不参与内存读仲裁；mask 为组合输入，每拍采样。

**输出与状态结果**：`mem.req.addr` 随当前 BMA 与选中记录 PPN 变化；`pmp.addr` 使用接受时捕获的 BMA；mask 改变可立即改变仲裁候选。

**时延与顺序**：BMA 对内存地址是实时的，对 PMP 地址是接受时锁存的。mask 无锁存。

**边界与恢复**：若 BMA 在请求接受与内存请求发出之间变化，同一记录可能使用不同的 BMA 基址，形成混合地址，列为 OPEN-CFG-01；环境应在相关事务期间保持 BMA 稳定。mask 在仲裁期间变化会改变候选集合，属于实时配置行为。

**配置裁剪**：模块没有可覆盖参数；BMA 宽度 58 位、地址输出 48 位、掩码 8 位固定。

**证据**：E-RTL-CFG-BMA、E-RTL-CFG-ADDR、E-RTL-MASK、E-RTL-PMP-ADDR。

## 验证策略与 Testplan

### 验证策略

以参考模型记录每个接受请求的属性，按 PPN 组合规则预测缓存标签、内存地址、内存编号和提取结果；用 scoreboard 比较入口接受、结果回送、refill 与 wakeup。Cache 与内存响应使用受控延迟和乱序返回验证编号匹配；对重复合并、mask、flush 和复位构造交叉场景。断言用于静态约束和顺序检查，覆盖用于确认边界可达。

**优先级原则**

- `P0`：接受/完成一致性、PPN 与地址生成、命中/未命中结果、重复合并和结果顺序，错误会导致页表项错误或事务丢失。
- `P1`：refill、wakeup 背压、PMP 错误、flush/复位和配置实时性，影响边界和恢复行为。
- `P2`：额外随机交叉与可观测性覆盖，不改变主要结论。

### 验证架构与采样点

| 组件 | 责任 | 输入 / 输出 | 采样点或工件 |
| --- | --- | --- | --- |
| `stimulus` | 产生合法请求、Cache/内存/PMP 响应和 flush | `req`、`cache.resp`、`mem.resp`、`pmp.resp`、`flush` | 请求与响应事务记录 |
| `monitor` | 采集接受、请求发出、响应消费和完成事件 | 全部逻辑接口 | 按拍事件日志 |
| `checker` | 预测 PPN、地址、编号、提取结果和输出顺序 | monitor / reference model | scoreboard 差异报告 |
| `formal harness` | 约束复位、输入稳定性和合法响应 | DUT / assumptions | 未编译属性源码 |

### 功能分组

`<FG-API>`

- FC-REQ-CONTRACT：入口有效、接受和背压契约。
- FC-PMP：PMP 地址与访问错误契约。
- FC-CONFIG：BMA 与 mask 的实时配置契约。

`<FG-CORE>`

- FC-CACHE：缓存查找请求与命中响应。
- FC-MEM：内存读请求、编号匹配与数据提取。
- FC-DUP：重复请求合并。
- FC-RESP：结果输出、顺序与 refill。
- FC-WAKEUP：HPTW 唤醒与背压耦合。

`<FG-RECOVERY>`

- FC-RECOVERY：flush 与复位对在途事务的取消和清理。

### Testplan

| 优先级 | FC | CK | Style | 关联行为 | 检查机制 | 激励 / 前置条件 | 可观察结果 | Coverage / 场景 | 关闭标准 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| P0 | `FC-REQ-CONTRACT` | `CK-REQ-READY` | Assume | `P-REQ-ACCEPT` | Assertion | 复位释放且无 flush，槽位占用逐次变化 | `req.ready` 与空闲槽存在性一致 | `COV-BOUNDARY` / `CASE-BOUNDARY` | 全空闲与全占用两种状态下断言均成立 |
| P0 | `FC-REQ-CONTRACT` | `CK-REQ-ACCEPT` | Seq | `P-REQ-ACCEPT` | Scoreboard | 任意合法请求且 `req.ready=1` | 记录内容与输入逐项匹配 | `COV-ACCEPT` / `CASE-NORMAL` | 接受记录的 PPN、VPN、编号和属性全部匹配 |
| P0 | `FC-PMP` | `CK-PMP-FAULT` | Seq | `P-PMP-CHECK` | Scoreboard | 构造 `pmp.resp.ld=1` 或 `pmp.resp.mmio=1` | `pmp.addr` 正确且该记录 `cf/cfs` 为 1 | `COV-PMP` / `CASE-PMP` | 地址公式匹配且错误结果在响应中可见 |
| P0 | `FC-CACHE` | `CK-CACHE-HIT` | Seq | `P-CACHE-LOOKUP` | Scoreboard | Cache 响应 `order` 匹配且 `hit=1` | `cache.req` 的 `order/tag` 与响应结果一致 | `COV-HIT` / `CASE-NORMAL` | 查找请求字段正确且记录结果取自缓存响应 |
| P0 | `FC-CACHE` | `CK-CACHE-MISS` | Seq | `P-CACHE-LOOKUP` | Scoreboard | Cache 响应 `order` 匹配且 `hit=0` | 该记录转入内存读并产生对应 `mem.req` | `COV-MISS` / `CASE-MISS` | miss 后内存请求的 PPN 与记录一致 |
| P0 | `FC-MEM` | `CK-MEM-ADDR-ID` | Seq | `P-MEM-READ` | Scoreboard | 内存请求被接受 | 地址为 BMA 基址加 PPN 偏移，编号为选中序号减 8 | `COV-MISS` / `CASE-MISS` | 每笔接受的内存请求地址和编号匹配预测 |
| P0 | `FC-MEM` | `CK-MEM-RESP-DATA` | Seq | `P-MEM-READ` | Scoreboard | 内存响应编号匹配且数据有效 | 64 位数据、`cf` 位和 `cfs` 字节提取正确 | `COV-MISS` / `CASE-MISS` | 按 PPN 低位提取结果与参考模型一致 |
| P0 | `FC-DUP` | `CK-DUP-MERGE` | Seq | `P-DUP-COALESCE` | Scoreboard | 新请求与等待记录 PPN 高位相同 | 内存请求数不增加，所有记录均得到结果 | `COV-DUP` / `CASE-DUP` | 请求数与响应数匹配且无遗漏或重复完成 |
| P0 | `FC-RESP` | `CK-RESP-ORDER` | Seq | `P-RESP-EGRESS` | Scoreboard | 多个记录同时具备结果 | 结果按记录序号 0 到 7 输出 | `COV-HIT` / `CASE-NORMAL` | 输出顺序与最低序号优先一致 |
| P0 | `FC-RESP` | `CK-RESP-PAYLOAD` | Seq | `P-RESP-EGRESS` | Scoreboard | `resp.ready` 随机拉低形成背压 | `valid` 与负载保持到接受 | `COV-HIT` / `CASE-NORMAL` | 背压期间负载稳定且接受后只释放一次 |
| P1 | `FC-RESP` | `CK-REFILL` | Seq | `P-RESP-EGRESS` | Scoreboard | 未命中记录输出结果 | `refill.valid` 与 `resp.valid` 同拍且 `tag/data` 对应 | `COV-MISS` / `CASE-MISS` | 未命中 refill 有效、命中 refill 无效且数据一致 |
| P1 | `FC-WAKEUP` | `CK-WAKEUP-QUALIFY` | Seq | `P-WAKEUP` | Scoreboard | 0 级、`n=0`、`hptw_bypassed=0` 请求完成 | `wakeup.valid` 和负载与 VPN、`cf`、`s2xlate` 一致 | `COV-WAKEUP` / `CASE-WAKEUP` | 合格请求产生唤醒且不合格请求不产生 |
| P1 | `FC-WAKEUP` | `CK-WAKEUP-HOLD` | Seq | `P-WAKEUP` | Scoreboard | `wakeup.ready=0` 持续若干拍 | 唤醒负载保持且 `resp.valid` 被抑制 | `COV-WAKEUP` / `CASE-WAKEUP` | 接受唤醒后结果恢复且只输出一次 |
| P1 | `FC-RECOVERY` | `CK-FLUSH-CLEAR` | Seq | `P-FLUSH` | Scoreboard | 事务进行中施加 `sfence` 或 CSR 改变 | 缓存/内存请求无效且后续无匹配响应 | `COV-RECOVERY` / `CASE-RECOVERY` | flush 后下一拍所有请求输出为低且记录清空 |
| P1 | `FC-RECOVERY` | `CK-RESET-CLEAR` | Seq | `P-RESET` | Scoreboard | 在任意事务中拉高 `reset` | 输出复位且 `req.ready` 反映全空闲 | `COV-RECOVERY` / `CASE-RECOVERY` | 复位期间输出有效位为低，释放后可重新接受 |
| P1 | `FC-CONFIG` | `CK-CFG-BMA` | Seq | `P-CONFIG` | Scoreboard | 改变 `config.bma` 和 `mem.mask` | 内存地址、PMP 地址和内存仲裁随配置改变 | `COV-BOUNDARY` / `CASE-BOUNDARY` | 地址公式与 mask 屏蔽均符合预测 |
| P1 | `FC-REQ-CONTRACT` | `CK-COVER-FULL` | Cover | `P-REQ-ACCEPT` | Coverage | 填满 8 个记录并持续施加有效请求 | `req.ready=0` 且无事务丢失 | `COV-BOUNDARY` / `CASE-BOUNDARY` | 满槽分箱在有效等待条件下命中 |

### Coverage Summary

| Coverage ID | 目标行为 | 观察事件 | 重要取值 / 分箱 | 依赖 / 交叉 | 非法 / 忽略条件 | 有效性保护 | 关闭标准 | 状态 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `COV-ACCEPT` | 请求接受与记录内容 | `req.valid & req.ready` 的时钟沿 | 槽位 0 到 7、4 个层级、`n=0/1` | 层级 × 槽位 | `flush=1` 时不采样 | 接受记录与参考模型一致 | 每个层级和首末槽位均命中 | Planned |
| `COV-HIT` | 缓存命中与结果输出 | 匹配 `order` 且 `hit=1` 的响应消费 | `order` 0 到 7、`cf=0/1` | 槽位 × `cf` | 非法 `order` 不采样 | 结果与缓存响应一致 | 每个 `order` 至少一次命中 | Planned |
| `COV-MISS` | 未命中到内存读与 refill | 匹配 `order` 且 `hit=0`，随后内存握手 | 内存编号 8 到 15、单笔与多笔在途 | 编号 × 在途数 | 无匹配编号的响应不采样 | 地址、编号、提取和 refill 检查通过 | 每个内存编号至少一次且 refill 命中 | Planned |
| `COV-DUP` | 重复请求合并 | 新请求 PPN 高位与等待记录相同的接受事件 | 已有等待、同拍发出、同拍响应三种时机 | 合并时机 × 槽位 | 合并键不同不采样 | 无额外内存请求且所有记录完成 | 三种合并时机均命中 | Planned |
| `COV-WAKEUP` | 唤醒资格与保持 | `wakeup.valid` 有效或 `wakeup.ready=0` 的等待事件 | 资格三种属性、直通与保持 | 属性组合 × `wakeup.ready` | 无合格结果不采样 | 唤醒负载和结果恢复检查通过 | 直通、保持和恢复均命中 | Planned |
| `COV-BOUNDARY` | 容量、mask 与配置边界 | `req.ready=0` 的等待、mask 排除、BMA 变化 | 全空闲、全占用、mask 全 0/全 1 | 占用 × mask | 无合法请求不采样 | 无丢失、地址预测通过 | 空、满、mask 两端均命中 | Planned |
| `COV-RECOVERY` | flush 与复位恢复 | `flush` 有效沿、`reset` 有效沿 | flush 类型、复位时在途数 0 到 8 | 恢复类型 × 在途历史 | 复位期间不检查完成 | 恢复后请求输出为低且可重新接受 | 每种恢复类型至少一次 | Planned |
| `COV-PMP` | PMP 访问错误 | PMP 结果写回事件 | `ld`、`mmio`、两者同时 | 错误类型 × 层级 | 无待检查记录不采样 | 地址与错误结果检查通过 | 三种错误组合均命中 | Planned |

## 形式化属性契约

### 契约边界与执行条件

| 项目 | 约束或定义 | 依据 / 状态 |
| --- | --- | --- |
| 时钟与复位 | 上升沿采样，异步高有效复位清空记录和仲裁历史 | `E-RTL-RESET` |
| X 态与未知值 | 采样时输入应为已知值；复位释放后需等待输入稳定 | `OPEN-FORMAL-01` |
| 公平性与等待界限 | 缓存查找为固定优先级，内存读为轮询；无最大等待保证 | `OPEN-ENV-01` |
| Harness 边界 | 绑定顶层端口，约束 Cache/内存/PMP 只返回已请求编号的合法响应 | `E-RTL-PORTS` |

### 属性实现状态

| CK | 类型 | 契约 | 当前实现 | 属性状态 | 签核状态 |
| --- | --- | --- | --- | --- | --- |
| `CK-REQ-READY` | Assume | `req.ready` 与空闲槽存在性一致 | 未实现 | Planned | OPEN |
| `CK-REQ-ACCEPT` | Assert | 接受记录字段等于输入组合 | 未实现 | Planned | OPEN |
| `CK-PMP-FAULT` | Assert | 访问错误写回对应记录 | 未实现 | Planned | OPEN |
| `CK-CACHE-HIT` | Assert | 命中响应形成对应结果 | 未实现 | Planned | OPEN |
| `CK-CACHE-MISS` | Assert | 未命中转入内存读 | 未实现 | Planned | OPEN |
| `CK-MEM-ADDR-ID` | Assert | 内存地址与编号符合公式 | 未实现 | Planned | OPEN |
| `CK-MEM-RESP-DATA` | Assert | 响应提取符合 PPN 低位 | 未实现 | Planned | OPEN |
| `CK-DUP-MERGE` | Assert | 合并请求共享一次内存读 | 未实现 | Planned | OPEN |
| `CK-RESP-ORDER` | Assert | 结果按记录序号输出 | 未实现 | Planned | OPEN |
| `CK-RESP-PAYLOAD` | Assert | 背压期间负载保持 | 未实现 | Planned | OPEN |
| `CK-REFILL` | Assert | refill 与未命中结果同拍一致 | 未实现 | Planned | OPEN |
| `CK-WAKEUP-QUALIFY` | Assert | 仅合格请求产生唤醒 | 未实现 | Planned | OPEN |
| `CK-WAKEUP-HOLD` | Assert | 未接受唤醒保持并抑制结果 | 未实现 | Planned | OPEN |
| `CK-FLUSH-CLEAR` | Assert | flush 后请求输出无效且记录清空 | 未实现 | Planned | OPEN |
| `CK-RESET-CLEAR` | Assert | 复位后全空闲且输出无效 | 未实现 | Planned | OPEN |
| `CK-CFG-BMA` | Assert | 地址与 mask 随配置实时变化 | 未实现 | Planned | OPEN |
| `CK-COVER-FULL` | Cover | 8 槽全占用可达 | 未实现 | Planned | OPEN |

### Assume

`CK-REQ-READY`：在复位释放后、无 flush 的稳定采样点检查 `req.ready` 只由当前槽位占用决定。环境约束：请求方在 `valid` 高而 `ready` 低时保持负载；Cache、内存和 PMP 只对已发出的请求返回合法响应；`config.bma` 在同一事务的接受至内存请求期间保持稳定；flush 期间请求方保持静默。

### Assert

`CK-REQ-ACCEPT` 检查接受记录的 PPN、VPN、编号和属性等于输入组合。`CK-PMP-FAULT` 检查访问错误写回。`CK-CACHE-HIT` 与 `CK-CACHE-MISS` 检查命中结果或转入内存读。`CK-MEM-ADDR-ID` 与 `CK-MEM-RESP-DATA` 检查地址、编号和提取。`CK-DUP-MERGE` 检查合并请求不增加内存读。`CK-RESP-ORDER` 与 `CK-RESP-PAYLOAD` 检查输出顺序和背压保持。`CK-REFILL` 检查未命中 refill。`CK-WAKEUP-QUALIFY` 与 `CK-WAKEUP-HOLD` 检查唤醒资格与保持。`CK-FLUSH-CLEAR` 与 `CK-RESET-CLEAR` 检查恢复。`CK-CFG-BMA` 检查实时配置。以上属性均未编译或运行。

### Cover

`CK-COVER-FULL` 在 8 个记录全部占用且请求方持续有效的条件下采样 `req.ready=0`；该分箱不要求任何完成握手。其余覆盖目标由 COV-* 定义，当前没有覆盖结果。

## Sign-off 与开放项

### 开放项

| ID | 缺口或问题 | 影响 | 关闭动作与所需证据 | 状态 |
| --- | --- | --- | --- | --- |
| `OPEN-FORMAL-01` | 未运行形式化工具 | Formal / assertion | 编译并运行属性，保存工件 | Open |
| `OPEN-SIM-01` | 未运行仿真 | 行为 | 建立测试平台并保存回归结果 | Open |
| `OPEN-SYNTH-01` | 未运行综合 | 时序与资源 | 运行综合并保存报告 | Open |
| `OPEN-COV-01` | 未运行覆盖率收集 | Coverage | 运行覆盖率并保存数据库 | Open |
| `OPEN-PMP-01` | 缓存响应可能优先于 PMP 错误写回，错误可能不反映 | 行为与验证 | 构造同拍竞争场景确认优先级并修订文档或 RTL | Open |
| `OPEN-FLUSH-01` | flush 不拉低 `req.ready`，flush 期间接受的请求不保留 | 协议与恢复 | 确认环境是否保证 flush 静默，或修订接受条件 | Open |
| `OPEN-FLUSH-02` | flush 不清除唤醒保持寄存器 | 恢复 | 构造 flush 与未接受唤醒交叉场景确认行为 | Open |
| `OPEN-CFG-01` | BMA 实时参与内存地址，接受至请求间变化会混合基址 | 配置与行为 | 确认环境稳定性约束或增加锁存 | Open |
| `OPEN-ENV-01` | 未匹配 `order` 的缓存响应会被静默消费，内存响应编号需合法 | 协议假设 | 确认外部只在合法时返回响应 | Open |

### 签核状态

| 项目 | 状态 | 依据 |
| --- | --- | --- |
| I/O mapping | Pass | 附录 A / `E-RTL-PORTS` |
| Testplan | Review | `FC-REQ-CONTRACT` 至 `FC-RECOVERY` |
| Formal / assertion | Unrun | `OPEN-FORMAL-01` |
| Regression / coverage | Unrun | `OPEN-SIM-01`、`OPEN-COV-01` |
| 当前文档状态 | Draft | `OPEN-FORMAL-01` 等开放项 |

## 附录 A：I/O 定义与接口约束

| IO-ID | 正文逻辑接口 | 源字段 / 端口分组 | 定义位置 | 方向 / 位宽 | 配置状态 | 精确 RTL I/O | 协议 / 对端 | 证据 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `IO-000` | `control.clock` | 控制 | `inputs/Bitmap/Bitmap.sv:47` | `I/1` | Generated | `clock` | 时钟，上升沿采样 | `E-RTL-PORTS` |
| `IO-001` | `control.reset` | 控制 | `inputs/Bitmap/Bitmap.sv:48` | `I/1` | Generated | `reset` | 异步高有效复位 | `E-RTL-PORTS` |
| `IO-002` | `flush` | Flush | `inputs/Bitmap/Bitmap.sv:49` | `I/1` | Generated | `io_sfence_valid` | sfence 触发，单拍或持续 | `E-RTL-PORTS` |
| `IO-003` | `flush` | Flush | `inputs/Bitmap/Bitmap.sv:50` | `I/1` | Generated | `io_csr_satp_changed` | satp 改变触发 | `E-RTL-PORTS` |
| `IO-004` | `flush` | Flush | `inputs/Bitmap/Bitmap.sv:51` | `I/1` | Generated | `io_csr_vsatp_changed` | vsatp 改变触发 | `E-RTL-PORTS` |
| `IO-005` | `flush` | Flush | `inputs/Bitmap/Bitmap.sv:52` | `I/1` | Generated | `io_csr_hgatp_changed` | hgatp 改变触发 | `E-RTL-PORTS` |
| `IO-006` | `config.bma` | 配置 | `inputs/Bitmap/Bitmap.sv:53` | `I/58` | Generated | `io_csr_mbmc_BMA` | BMA 基准地址 | `E-RTL-PORTS` |
| `IO-007` | `flush` | Flush | `inputs/Bitmap/Bitmap.sv:54` | `I/1` | Generated | `io_csr_priv_virt_changed` | priv/virt 改变触发 | `E-RTL-PORTS` |
| `IO-008` | `mem.req` | 内存请求 | `inputs/Bitmap/Bitmap.sv:55` | `I/1` | Generated | `io_mem_req_ready` | 内存接受 | `E-RTL-PORTS` |
| `IO-009` | `mem.req` | 内存请求 | `inputs/Bitmap/Bitmap.sv:56` | `O/1` | Generated | `io_mem_req_valid` | 内存请求有效 | `E-RTL-PORTS` |
| `IO-010` | `mem.req` | 内存请求 | `inputs/Bitmap/Bitmap.sv:57` | `O/48` | Generated | `io_mem_req_bits_addr` | 内存读地址 | `E-RTL-PORTS` |
| `IO-011` | `mem.req` | 内存请求 | `inputs/Bitmap/Bitmap.sv:58` | `O/4` | Generated | `io_mem_req_bits_id` | 请求编号 8 到 15 | `E-RTL-PORTS` |
| `IO-012` | `mem.resp` | 内存响应 | `inputs/Bitmap/Bitmap.sv:59` | `I/1` | Generated | `io_mem_resp_valid` | 响应有效，无 ready | `E-RTL-PORTS` |
| `IO-013` | `mem.resp` | 内存响应 | `inputs/Bitmap/Bitmap.sv:60` | `I/4` | Generated | `io_mem_resp_bits_id` | 响应编号 | `E-RTL-PORTS` |
| `IO-014` | `mem.resp` | 内存响应 | `inputs/Bitmap/Bitmap.sv:61` | `I/512` | Generated | `io_mem_resp_bits_value` | 512 位读数据 | `E-RTL-PORTS` |
| `IO-015` | `mem.mask` | 内存请求 | `inputs/Bitmap/Bitmap.sv:62` | `I/1` | Generated | `io_mem_req_mask_0` | 槽 0 内存请求屏蔽 | `E-RTL-PORTS` |
| `IO-016` | `mem.mask` | 内存请求 | `inputs/Bitmap/Bitmap.sv:63` | `I/1` | Generated | `io_mem_req_mask_1` | 槽 1 内存请求屏蔽 | `E-RTL-PORTS` |
| `IO-017` | `mem.mask` | 内存请求 | `inputs/Bitmap/Bitmap.sv:64` | `I/1` | Generated | `io_mem_req_mask_2` | 槽 2 内存请求屏蔽 | `E-RTL-PORTS` |
| `IO-018` | `mem.mask` | 内存请求 | `inputs/Bitmap/Bitmap.sv:65` | `I/1` | Generated | `io_mem_req_mask_3` | 槽 3 内存请求屏蔽 | `E-RTL-PORTS` |
| `IO-019` | `mem.mask` | 内存请求 | `inputs/Bitmap/Bitmap.sv:66` | `I/1` | Generated | `io_mem_req_mask_4` | 槽 4 内存请求屏蔽 | `E-RTL-PORTS` |
| `IO-020` | `mem.mask` | 内存请求 | `inputs/Bitmap/Bitmap.sv:67` | `I/1` | Generated | `io_mem_req_mask_5` | 槽 5 内存请求屏蔽 | `E-RTL-PORTS` |
| `IO-021` | `mem.mask` | 内存请求 | `inputs/Bitmap/Bitmap.sv:68` | `I/1` | Generated | `io_mem_req_mask_6` | 槽 6 内存请求屏蔽 | `E-RTL-PORTS` |
| `IO-022` | `mem.mask` | 内存请求 | `inputs/Bitmap/Bitmap.sv:69` | `I/1` | Generated | `io_mem_req_mask_7` | 槽 7 内存请求屏蔽 | `E-RTL-PORTS` |
| `IO-023` | `req` | 请求入口 | `inputs/Bitmap/Bitmap.sv:70` | `O/1` | Generated | `io_req_ready` | 入口接受 | `E-RTL-PORTS` |
| `IO-024` | `req` | 请求入口 | `inputs/Bitmap/Bitmap.sv:71` | `I/1` | Generated | `io_req_valid` | 入口请求有效 | `E-RTL-PORTS` |
| `IO-025` | `req` | 请求入口 | `inputs/Bitmap/Bitmap.sv:72` | `I/36` | Generated | `io_req_bits_bmppn` | 基准 PPN | `E-RTL-PORTS` |
| `IO-026` | `req` | 请求入口 | `inputs/Bitmap/Bitmap.sv:73` | `I/3` | Generated | `io_req_bits_id` | 请求编号 | `E-RTL-PORTS` |
| `IO-027` | `req` | 请求入口 | `inputs/Bitmap/Bitmap.sv:74` | `I/38` | Generated | `io_req_bits_vpn` | 虚拟页号 | `E-RTL-PORTS` |
| `IO-028` | `req` | 请求入口 | `inputs/Bitmap/Bitmap.sv:75` | `I/2` | Generated | `io_req_bits_level` | 页表层级 | `E-RTL-PORTS` |
| `IO-029` | `req` | 请求入口 | `inputs/Bitmap/Bitmap.sv:76` | `I/4` | Generated | `io_req_bits_way_info` | 方式信息 | `E-RTL-PORTS` |
| `IO-030` | `req` | 请求入口 | `inputs/Bitmap/Bitmap.sv:77` | `I/1` | Generated | `io_req_bits_hptw_bypassed` | HPTW 旁路标志 | `E-RTL-PORTS` |
| `IO-031` | `req` | 请求入口 | `inputs/Bitmap/Bitmap.sv:78` | `I/2` | Generated | `io_req_bits_s2xlate` | 第二阶段翻译属性 | `E-RTL-PORTS` |
| `IO-032` | `req` | 请求入口 | `inputs/Bitmap/Bitmap.sv:79` | `I/1` | Generated | `io_req_bits_n` | `n` 指示 | `E-RTL-PORTS` |
| `IO-033` | `resp` | 结果输出 | `inputs/Bitmap/Bitmap.sv:80` | `I/1` | Generated | `io_resp_ready` | 结果接受 | `E-RTL-PORTS` |
| `IO-034` | `resp` | 结果输出 | `inputs/Bitmap/Bitmap.sv:81` | `O/1` | Generated | `io_resp_valid` | 结果有效 | `E-RTL-PORTS` |
| `IO-035` | `resp` | 结果输出 | `inputs/Bitmap/Bitmap.sv:82` | `O/1` | Generated | `io_resp_bits_cf` | 检查失败位 | `E-RTL-PORTS` |
| `IO-036` | `resp` | 结果输出 | `inputs/Bitmap/Bitmap.sv:83` | `O/1` | Generated | `io_resp_bits_cfs_0` | 缓存状态位 0 | `E-RTL-PORTS` |
| `IO-037` | `resp` | 结果输出 | `inputs/Bitmap/Bitmap.sv:84` | `O/1` | Generated | `io_resp_bits_cfs_1` | 缓存状态位 1 | `E-RTL-PORTS` |
| `IO-038` | `resp` | 结果输出 | `inputs/Bitmap/Bitmap.sv:85` | `O/1` | Generated | `io_resp_bits_cfs_2` | 缓存状态位 2 | `E-RTL-PORTS` |
| `IO-039` | `resp` | 结果输出 | `inputs/Bitmap/Bitmap.sv:86` | `O/1` | Generated | `io_resp_bits_cfs_3` | 缓存状态位 3 | `E-RTL-PORTS` |
| `IO-040` | `resp` | 结果输出 | `inputs/Bitmap/Bitmap.sv:87` | `O/1` | Generated | `io_resp_bits_cfs_4` | 缓存状态位 4 | `E-RTL-PORTS` |
| `IO-041` | `resp` | 结果输出 | `inputs/Bitmap/Bitmap.sv:88` | `O/1` | Generated | `io_resp_bits_cfs_5` | 缓存状态位 5 | `E-RTL-PORTS` |
| `IO-042` | `resp` | 结果输出 | `inputs/Bitmap/Bitmap.sv:89` | `O/1` | Generated | `io_resp_bits_cfs_6` | 缓存状态位 6 | `E-RTL-PORTS` |
| `IO-043` | `resp` | 结果输出 | `inputs/Bitmap/Bitmap.sv:90` | `O/1` | Generated | `io_resp_bits_cfs_7` | 缓存状态位 7 | `E-RTL-PORTS` |
| `IO-044` | `resp` | 结果输出 | `inputs/Bitmap/Bitmap.sv:91` | `O/3` | Generated | `io_resp_bits_id` | 结果编号 | `E-RTL-PORTS` |
| `IO-045` | `pmp` | PMP | `inputs/Bitmap/Bitmap.sv:92` | `O/48` | Generated | `io_pmp_req_bits_addr` | PMP 检查地址 | `E-RTL-PORTS` |
| `IO-046` | `pmp` | PMP | `inputs/Bitmap/Bitmap.sv:93` | `I/1` | Generated | `io_pmp_resp_ld` | 读访问错误 | `E-RTL-PORTS` |
| `IO-047` | `pmp` | PMP | `inputs/Bitmap/Bitmap.sv:94` | `I/1` | Generated | `io_pmp_resp_mmio` | MMIO 访问错误 | `E-RTL-PORTS` |
| `IO-048` | `wakeup` | 唤醒 | `inputs/Bitmap/Bitmap.sv:95` | `I/1` | Generated | `io_wakeup_ready` | 唤醒接受 | `E-RTL-PORTS` |
| `IO-049` | `wakeup` | 唤醒 | `inputs/Bitmap/Bitmap.sv:96` | `O/1` | Generated | `io_wakeup_valid` | 唤醒有效 | `E-RTL-PORTS` |
| `IO-050` | `wakeup` | 唤醒 | `inputs/Bitmap/Bitmap.sv:97` | `O/6` | Generated | `io_wakeup_bits_setIndex` | 写索引 | `E-RTL-PORTS` |
| `IO-051` | `wakeup` | 唤醒 | `inputs/Bitmap/Bitmap.sv:98` | `O/38` | Generated | `io_wakeup_bits_tag` | VPN 标签 | `E-RTL-PORTS` |
| `IO-052` | `wakeup` | 唤醒 | `inputs/Bitmap/Bitmap.sv:99` | `O/4` | Generated | `io_wakeup_bits_way_info` | 方式信息 | `E-RTL-PORTS` |
| `IO-053` | `wakeup` | 唤醒 | `inputs/Bitmap/Bitmap.sv:100` | `O/3` | Generated | `io_wakeup_bits_pte_index` | 页表项索引 | `E-RTL-PORTS` |
| `IO-054` | `wakeup` | 唤醒 | `inputs/Bitmap/Bitmap.sv:101` | `O/1` | Generated | `io_wakeup_bits_check_success` | 检查成功 | `E-RTL-PORTS` |
| `IO-055` | `wakeup` | 唤醒 | `inputs/Bitmap/Bitmap.sv:102` | `O/2` | Generated | `io_wakeup_bits_s2xlate` | 第二阶段翻译属性 | `E-RTL-PORTS` |
| `IO-056` | `cache.req` | Cache 请求 | `inputs/Bitmap/Bitmap.sv:103` | `I/1` | Generated | `io_cache_req_ready` | Cache 查找接受 | `E-RTL-PORTS` |
| `IO-057` | `cache.req` | Cache 请求 | `inputs/Bitmap/Bitmap.sv:104` | `O/1` | Generated | `io_cache_req_valid` | 查找请求有效 | `E-RTL-PORTS` |
| `IO-058` | `cache.req` | Cache 请求 | `inputs/Bitmap/Bitmap.sv:105` | `O/8` | Generated | `io_cache_req_bits_order` | 记录序号 | `E-RTL-PORTS` |
| `IO-059` | `cache.req` | Cache 请求 | `inputs/Bitmap/Bitmap.sv:106` | `O/36` | Generated | `io_cache_req_bits_tag` | 查找 PPN 标签 | `E-RTL-PORTS` |
| `IO-060` | `cache.resp` | Cache 响应 | `inputs/Bitmap/Bitmap.sv:107` | `O/1` | Generated | `io_cache_resp_ready` | 响应接受 | `E-RTL-PORTS` |
| `IO-061` | `cache.resp` | Cache 响应 | `inputs/Bitmap/Bitmap.sv:108` | `I/1` | Generated | `io_cache_resp_valid` | 响应有效 | `E-RTL-PORTS` |
| `IO-062` | `cache.resp` | Cache 响应 | `inputs/Bitmap/Bitmap.sv:109` | `I/1` | Generated | `io_cache_resp_bits_hit` | 命中位 | `E-RTL-PORTS` |
| `IO-063` | `cache.resp` | Cache 响应 | `inputs/Bitmap/Bitmap.sv:110` | `I/1` | Generated | `io_cache_resp_bits_cfs_0` | 缓存状态 0 | `E-RTL-PORTS` |
| `IO-064` | `cache.resp` | Cache 响应 | `inputs/Bitmap/Bitmap.sv:111` | `I/1` | Generated | `io_cache_resp_bits_cfs_1` | 缓存状态 1 | `E-RTL-PORTS` |
| `IO-065` | `cache.resp` | Cache 响应 | `inputs/Bitmap/Bitmap.sv:112` | `I/1` | Generated | `io_cache_resp_bits_cfs_2` | 缓存状态 2 | `E-RTL-PORTS` |
| `IO-066` | `cache.resp` | Cache 响应 | `inputs/Bitmap/Bitmap.sv:113` | `I/1` | Generated | `io_cache_resp_bits_cfs_3` | 缓存状态 3 | `E-RTL-PORTS` |
| `IO-067` | `cache.resp` | Cache 响应 | `inputs/Bitmap/Bitmap.sv:114` | `I/1` | Generated | `io_cache_resp_bits_cfs_4` | 缓存状态 4 | `E-RTL-PORTS` |
| `IO-068` | `cache.resp` | Cache 响应 | `inputs/Bitmap/Bitmap.sv:115` | `I/1` | Generated | `io_cache_resp_bits_cfs_5` | 缓存状态 5 | `E-RTL-PORTS` |
| `IO-069` | `cache.resp` | Cache 响应 | `inputs/Bitmap/Bitmap.sv:116` | `I/1` | Generated | `io_cache_resp_bits_cfs_6` | 缓存状态 6 | `E-RTL-PORTS` |
| `IO-070` | `cache.resp` | Cache 响应 | `inputs/Bitmap/Bitmap.sv:117` | `I/1` | Generated | `io_cache_resp_bits_cfs_7` | 缓存状态 7 | `E-RTL-PORTS` |
| `IO-071` | `cache.resp` | Cache 响应 | `inputs/Bitmap/Bitmap.sv:118` | `I/8` | Generated | `io_cache_resp_bits_order` | 响应序号 | `E-RTL-PORTS` |
| `IO-072` | `refill` | Refill | `inputs/Bitmap/Bitmap.sv:119` | `O/1` | Generated | `io_refill_valid` | 填充有效，无 ready | `E-RTL-PORTS` |
| `IO-073` | `refill` | Refill | `inputs/Bitmap/Bitmap.sv:120` | `O/36` | Generated | `io_refill_bits_tag` | 填充 PPN 标签 | `E-RTL-PORTS` |
| `IO-074` | `refill` | Refill | `inputs/Bitmap/Bitmap.sv:121` | `O/64` | Generated | `io_refill_bits_data` | 填充页表项数据 | `E-RTL-PORTS` |

端口表覆盖当前 RTL 的全部 75 个端口，方向与位宽与 ports.csv 一致；没有额外状态或错误接口。

## 附录 B：参数、编码、状态与复位

### 参数与配置

| 参数 ID | 参数 / 派生常量 | 配置值 | 约束或裁剪 | 证据 |
| --- | --- | --- | --- | --- |
| `PARAM-01` | 请求记录数 | `8` | 固定，不可覆盖 | `E-RTL-PORTS` |
| `PARAM-02` | PPN 位宽 | `36` | 固定，参与 Cache 标签与内存地址 | `E-RTL-PPN` |
| `PARAM-03` | 页表层级宽度 | `2` | 固定，支持 0 到 3 级组合 | `E-RTL-PPN` |
| `PARAM-04` | 内存响应数据宽度 | `512` | 固定，提取为 64 位页表项 | `E-RTL-EXTRACT` |
| `PARAM-05` | BMA 宽度 | `58` | 固定运行时输入，不是模块参数 | `E-RTL-CFG` |

### 编码、状态与复位

| 状态/编码 ID | 名称或编码 | 进入条件 | 退出条件 | reset 值 / 复位行为 | 证据 |
| --- | --- | --- | --- | --- | --- |

模块没有外部协议公开的状态或编码；内部记录占用不作为外部状态暴露，本表不适用。复位为异步高有效，清空记录和仲裁历史，依据 E-RTL-RESET。

## 附录 C：范围、文档控制、证据与版本变更

### 范围与文档控制

| 项目 | 内容 |
| --- | --- |
| 使用模板版本 | v6.0.0 |
| DUT / 顶层模块 | `Bitmap` |
| Elaborated RTL 顶层 | `Bitmap` |
| 文档状态 | Draft |
| RTL/source 基线 | `9c3499f5724f24f0c816fefff72a2b1ab5ce689d9eff6eb51a8257313f3c83de` |
| 适用配置 | `Generic` |
| RTL 生成状态 | `provided` |
| RTL 证据 | `outputs_v2/evidence/manifest.json；75 ports` |
| Mermaid 图形源码 | `1` |
| 生成日期 | `2026-12-09` |

| 范围或条件 | 裁定 | 理由 / 证据 |
| --- | --- | --- |
| DUT 边界 | `包含请求记录、查找、合并、结果与唤醒输出` | `E-RTL-PORTS` |
| 相关模块源码（支撑正文的） | `RRArbiterInit.sv、Arbiter8_bitmapCacheReqBundle.sv` | `E-REL-172632292FBB、E-REL-A65CC6EDBEA7` |
| 未覆盖验证 | `仿真、综合、回归、断言编译、formal、coverage` | `OPEN-SIM-01、OPEN-SYNTH-01、OPEN-FORMAL-01、OPEN-COV-01` |
| 特性门控 | `not applicable` | `无模块参数或行为条件编译` |

### 证据与版本变更

| Evidence ID | 类型 | 来源位置 | Commit / 配置 | 支持内容 |
| --- | --- | --- | --- | --- |
| `E-RTL-PORTS` | RTL/ports | `inputs/Bitmap/Bitmap.sv:46-122` | `18fe08dc/Generic` | `端口、方向与位宽` |
| `E-RTL-REQ-READY` | RTL | `inputs/Bitmap/Bitmap.sv:339-347` | `18fe08dc/Generic` | `入口 ready 与槽位选择` |
| `E-RTL-PPN` | RTL | `inputs/Bitmap/Bitmap.sv:355-361` | `18fe08dc/Generic` | `层级 PPN 组合` |
| `E-RTL-ACCEPT` | RTL | `inputs/Bitmap/Bitmap.sv:1473-1482` | `18fe08dc/Generic` | `接受写入记录字段` |
| `E-RTL-PMP-SETUP` | RTL | `inputs/Bitmap/Bitmap.sv:407-409` | `18fe08dc/Generic` | `PMP 检查启动条件` |
| `E-RTL-PMP-ADDR` | RTL | `inputs/Bitmap/Bitmap.sv:2487-2492` | `18fe08dc/Generic` | `PMP 地址捕获` |
| `E-RTL-PMP-FAULT` | RTL | `inputs/Bitmap/Bitmap.sv:663` | `18fe08dc/Generic` | `访问错误组合` |
| `E-RTL-PMP-WB` | RTL | `inputs/Bitmap/Bitmap.sv:1536-1557` | `18fe08dc/Generic` | `错误写回记录` |
| `E-RTL-CACHE-RESP` | RTL | `inputs/Bitmap/Bitmap.sv:410-425` | `18fe08dc/Generic` | `缓存响应消费与命中` |
| `E-RTL-CACHE-ARB` | RTL | `inputs/Bitmap/Bitmap.sv:2873-2918` | `18fe08dc/Generic` | `查找与内存仲裁实例化` |
| `E-RTL-MEM-REQ` | RTL | `inputs/Bitmap/Bitmap.sv:2919-2922` | `18fe08dc/Generic` | `内存地址与编号` |
| `E-RTL-MEM-ARB` | RTL | `inputs/Bitmap/Bitmap.sv:2873-2896` | `18fe08dc/Generic` | `内存轮询仲裁与 mask` |
| `E-RTL-EXTRACT` | RTL | `inputs/Bitmap/Bitmap.sv:641-661` | `18fe08dc/Generic` | `新请求的 512 位数据提取` |
| `E-RTL-EXTRACT-HOLD` | RTL | `inputs/Bitmap/Bitmap.sv:1027-1039` | `18fe08dc/Generic` | `记录数据的提取` |
| `E-RTL-DUP` | RTL | `inputs/Bitmap/Bitmap.sv:362-405` | `18fe08dc/Generic` | `重复合并条件` |
| `E-RTL-DUP-WAIT` | RTL | `inputs/Bitmap/Bitmap.sv:674-700` | `18fe08dc/Generic` | `已有等待记录的合并匹配` |
| `E-RTL-RESP-SEL` | RTL | `inputs/Bitmap/Bitmap.sv:348-354` | `18fe08dc/Generic` | `结果记录选择` |
| `E-RTL-RESP-VALID` | RTL | `inputs/Bitmap/Bitmap.sv:588-602` | `18fe08dc/Generic` | `结果有效与唤醒抑制` |
| `E-RTL-RESP-OUT` | RTL | `inputs/Bitmap/Bitmap.sv:2924-2934` | `18fe08dc/Generic` | `结果负载输出` |
| `E-RTL-REFILL` | RTL | `inputs/Bitmap/Bitmap.sv:2951-2953` | `18fe08dc/Generic` | `refill 输出` |
| `E-RTL-WAKEUP-SRC` | RTL | `inputs/Bitmap/Bitmap.sv:597-610` | `18fe08dc/Generic` | `唤醒资格判断` |
| `E-RTL-WAKEUP-HOLD` | RTL | `inputs/Bitmap/Bitmap.sv:2481-2500` | `18fe08dc/Generic` | `唤醒保持与结果抑制寄存器` |
| `E-RTL-WAKEUP-OUT` | RTL | `inputs/Bitmap/Bitmap.sv:2936-2948` | `18fe08dc/Generic` | `唤醒负载输出` |
| `E-RTL-FLUSH-SRC` | RTL | `inputs/Bitmap/Bitmap.sv:130-132` | `18fe08dc/Generic` | `flush 来源组合` |
| `E-RTL-FLUSH-CLEAR` | RTL | `inputs/Bitmap/Bitmap.sv:2369-2372` | `18fe08dc/Generic` | `flush 清除记录` |
| `E-RTL-FLUSH-GATE` | RTL | `inputs/Bitmap/Bitmap.sv:2949-2950` | `18fe08dc/Generic` | `flush 抑制请求输出` |
| `E-RTL-FREE` | RTL | `inputs/Bitmap/Bitmap.sv:2369-2382` | `18fe08dc/Generic` | `结果接受或 flush 释放记录` |
| `E-RTL-RESET` | RTL | `inputs/Bitmap/Bitmap.sv:1299-1300,1461-1470` | `18fe08dc/Generic` | `异步复位清空记录` |
| `E-RTL-IDLE` | RTL | `inputs/Bitmap/Bitmap.sv:1299-1470` | `18fe08dc/Generic` | `复位全空闲` |
| `E-RTL-CFG` | RTL | `inputs/Bitmap/Bitmap.sv:53,2920-2922` | `18fe08dc/Generic` | `BMA 配置与地址` |
| `E-RTL-MASK` | RTL | `inputs/Bitmap/Bitmap.sv:2876-2891` | `18fe08dc/Generic` | `内存请求掩码` |
| `E-REL-172632292FBB` | Related source | `inputs/Bitmap/RRArbiterInit.sv:71-148` | `add4fe95/Generic` | `轮询仲裁与 lastGrant` |
| `E-REL-A65CC6EDBEA7` | Related source | `inputs/Bitmap/Arbiter8_bitmapCacheReqBundle.sv:25-61` | `85730ddf/Generic` | `固定优先级查找仲裁` |

| 版本变更 ID | 变更类型 | 本次变更 | 影响范围 | 依据 |
| --- | --- | --- | --- | --- |
| `CHANGE-01` | Initial | `初始中文设计文档` | `全部章节` | `E-RTL-PORTS / OPEN-FORMAL-01` |

## 附录 D：CK 追溯矩阵

### 功能组与 FC

| FC | 所属 FG | 验证目标 | 关联行为 | Testplan 行 |
| --- | --- | --- | --- | --- |
| `FC-REQ-CONTRACT` | `FG-API` | 入口接受与背压 | `P-REQ-ACCEPT` | 1,2,17 |
| `FC-PMP` | `FG-API` | PMP 地址与错误 | `P-PMP-CHECK` | 3 |
| `FC-CONFIG` | `FG-API` | 配置实时性 | `P-CONFIG` | 16 |
| `FC-CACHE` | `FG-CORE` | 缓存查找与命中 | `P-CACHE-LOOKUP` | 4,5 |
| `FC-MEM` | `FG-CORE` | 内存读与提取 | `P-MEM-READ` | 6,7 |
| `FC-DUP` | `FG-CORE` | 重复合并 | `P-DUP-COALESCE` | 8 |
| `FC-RESP` | `FG-CORE` | 结果与 refill | `P-RESP-EGRESS` | 9,10,11 |
| `FC-WAKEUP` | `FG-CORE` | 唤醒与背压 | `P-WAKEUP` | 12,13 |
| `FC-RECOVERY` | `FG-RECOVERY` | flush 与复位 | `P-FLUSH`、`P-RESET` | 14,15 |

### CK 追溯

| CK | FC | 检查目标 | Style | 属性状态 | Test Case | Coverage | 签核状态 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `CK-REQ-READY` | `FC-REQ-CONTRACT` | ready 与空闲槽一致 | Assume | Planned | `CASE-BOUNDARY` | `COV-BOUNDARY` | OPEN |
| `CK-REQ-ACCEPT` | `FC-REQ-CONTRACT` | 接受字段正确 | Assert/Seq | Planned | `CASE-NORMAL` | `COV-ACCEPT` | OPEN |
| `CK-PMP-FAULT` | `FC-PMP` | 访问错误写回 | Assert/Seq | Planned | `CASE-PMP` | `COV-PMP` | OPEN |
| `CK-CACHE-HIT` | `FC-CACHE` | 命中形成结果 | Assert/Seq | Planned | `CASE-NORMAL` | `COV-HIT` | OPEN |
| `CK-CACHE-MISS` | `FC-CACHE` | 未命中转入内存读 | Assert/Seq | Planned | `CASE-MISS` | `COV-MISS` | OPEN |
| `CK-MEM-ADDR-ID` | `FC-MEM` | 地址与编号正确 | Assert/Seq | Planned | `CASE-MISS` | `COV-MISS` | OPEN |
| `CK-MEM-RESP-DATA` | `FC-MEM` | 数据提取正确 | Assert/Seq | Planned | `CASE-MISS` | `COV-MISS` | OPEN |
| `CK-DUP-MERGE` | `FC-DUP` | 合并共享一次读 | Assert/Seq | Planned | `CASE-DUP` | `COV-DUP` | OPEN |
| `CK-RESP-ORDER` | `FC-RESP` | 输出顺序 | Assert/Seq | Planned | `CASE-NORMAL` | `COV-HIT` | OPEN |
| `CK-RESP-PAYLOAD` | `FC-RESP` | 背压保持 | Assert/Seq | Planned | `CASE-NORMAL` | `COV-HIT` | OPEN |
| `CK-REFILL` | `FC-RESP` | refill 与未命中一致 | Assert/Seq | Planned | `CASE-MISS` | `COV-MISS` | OPEN |
| `CK-WAKEUP-QUALIFY` | `FC-WAKEUP` | 唤醒资格 | Assert/Seq | Planned | `CASE-WAKEUP` | `COV-WAKEUP` | OPEN |
| `CK-WAKEUP-HOLD` | `FC-WAKEUP` | 唤醒保持与结果抑制 | Assert/Seq | Planned | `CASE-WAKEUP` | `COV-WAKEUP` | OPEN |
| `CK-FLUSH-CLEAR` | `FC-RECOVERY` | flush 清理 | Assert/Seq | Planned | `CASE-RECOVERY` | `COV-RECOVERY` | OPEN |
| `CK-RESET-CLEAR` | `FC-RECOVERY` | 复位清理 | Assert/Seq | Planned | `CASE-RECOVERY` | `COV-RECOVERY` | OPEN |
| `CK-CFG-BMA` | `FC-CONFIG` | 配置实时性 | Assert/Seq | Planned | `CASE-BOUNDARY` | `COV-BOUNDARY` | OPEN |
| `CK-COVER-FULL` | `FC-REQ-CONTRACT` | 满槽可达 | Cover | Planned | `CASE-BOUNDARY` | `COV-BOUNDARY` | OPEN |

## 附录 E：场景视角 Test Case

### CASE-NORMAL：接受、缓存命中与结果回送

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| 请求方、DUT、Cache | 槽位空闲，Cache 可返回命中响应 | 一个合法 `req`，随后匹配 `order` 且 `hit=1` 的响应 | `resp.valid` 回送对应 `cf/cfs/id`，`refill.valid=0` | `FC-REQ-CONTRACT`、`FC-CACHE`、`CK-REQ-ACCEPT`、`CK-CACHE-HIT` |

**参与者与前置条件**：请求方驱动合法请求并保持到 `ready`；Cache 对 `cache.req` 返回匹配 `order` 的命中响应。

1. 驱动 `req.valid` 并使 `req.ready=1`。
2. 观察 `cache.req` 的 `order` 与 `tag`。
3. 返回 `cache.resp.valid=1`、匹配 `order`、`hit=1`。
4. 在 `resp.ready=1` 时采样 `resp`。

**验收标准**：`resp` 的 `cf`、`cfs` 和 `id` 与缓存响应及请求记录一致；`refill.valid=0`。引用 P-REQ-ACCEPT、P-CACHE-LOOKUP、P-RESP-EGRESS、CK-CACHE-HIT、COV-HIT。

### CASE-MISS：缓存未命中、内存读与 refill

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| 请求方、DUT、Cache、内存 | 槽位空闲 | `hit=0` 响应，随后匹配 `id` 的内存响应 | `resp` 与 `refill` 携带提取数据 | `FC-CACHE`、`FC-MEM`、`FC-RESP`、`CK-CACHE-MISS`、`CK-MEM-ADDR-ID`、`CK-MEM-RESP-DATA`、`CK-REFILL` |

**参与者与前置条件**：Cache 返回未命中响应；内存对 `mem.req` 返回同编号 512 位数据。

1. 接受请求并观察未命中响应。
2. 检查 `mem.req.addr` 与 `id`。
3. 返回对应 `mem.resp.valid` 和 512 位数据。
4. 采样 `resp` 与 `refill`。

**验收标准**：地址为 BMA 基址加 PPN 偏移，编号为选中序号减 8；64 位数据、`cf` 和 `cfs` 按 PPN 低位提取；`refill.valid` 与 `resp.valid` 同拍。引用 P-MEM-READ、P-RESP-EGRESS、CK-MEM-RESP-DATA、COV-MISS。

### CASE-DUP：重复请求合并

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| 请求方、DUT、Cache、内存 | 已有记录等待内存响应 | 第二个 PPN 高位相同的请求 | 不再发起额外内存读，两条记录均得到结果 | `FC-DUP`、`CK-DUP-MERGE` |

**参与者与前置条件**：第一条记录已发出内存请求并等待；第二条请求的 PPN `[35:5]` 与第一条相同。

1. 接受第一条请求并等待内存响应。
2. 接受第二条同 PPN 高位请求。
3. 返回一次内存响应。
4. 采样两条结果。

**验收标准**：内存请求计数只增加一次，两条记录分别输出各自编号与提取结果。引用 P-DUP-COALESCE、CK-DUP-MERGE、COV-DUP。

### CASE-WAKEUP：唤醒与背压

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| 请求方、DUT、HPTW | 0 级、`n=0`、`hptw_bypassed=0` | 完成结果且 `wakeup.ready` 先低后高 | `wakeup` 保持，`resp` 被抑制后恢复 | `FC-WAKEUP`、`CK-WAKEUP-QUALIFY`、`CK-WAKEUP-HOLD` |

**参与者与前置条件**：请求属性满足唤醒资格；HPTW 初始不接受。

1. 完成一个合格请求。
2. 保持 `wakeup.ready=0`，观察 `wakeup.valid` 与负载保持，`resp.valid` 为低。
3. 拉高 `wakeup.ready`。
4. 观察 `resp` 恢复。

**验收标准**：唤醒负载与 VPN、`cf`、`s2xlate` 一致；接受后 `resp` 只输出一次。引用 P-WAKEUP、CK-WAKEUP-HOLD、COV-WAKEUP。

### CASE-BOUNDARY：满槽、mask 与配置

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| 请求方、DUT | 8 槽逐步占满 | 持续有效请求、mask 全 1、BMA 变化 | `req.ready=0` 且无事务丢失，mask 排除内存仲裁 | `FC-REQ-CONTRACT`、`FC-CONFIG`、`CK-REQ-READY`、`CK-CFG-BMA`、`CK-COVER-FULL` |

**参与者与前置条件**：依次接受 8 个请求；改变 mask 和 BMA 后观察请求生成。

1. 填满 8 个记录并保持请求有效。
2. 采样 `req.ready=0`，确认请求未丢失。
3. 设置 mask 和 BMA，检查内存请求。
4. 释放记录后确认 `req.ready` 恢复。

**验收标准**：满槽分箱在有效等待条件下命中；mask 为 1 的槽不参与仲裁；BMA 改变按公式反映到地址。引用 P-REQ-ACCEPT、P-CONFIG、CK-REQ-READY、COV-BOUNDARY。

### CASE-RECOVERY：flush 与复位

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| 请求方、DUT、Cache、内存 | 有在途请求和记录 | `sfence` 或 CSR 改变，然后异步复位 | 请求输出无效，晚到响应被忽略，复位后全空闲 | `FC-RECOVERY`、`CK-FLUSH-CLEAR`、`CK-RESET-CLEAR` |

**参与者与前置条件**：一个请求处于缓存或内存等待阶段。

1. 拉高 `flush`，观察 `cache.req.valid`、`mem.req.valid`、`cache.resp.ready` 为低。
2. 返回晚到的内存响应，确认无结果输出。
3. 拉高 `reset` 后释放，检查 `req.ready`。
4. 重新发起请求并确认可接受。

**验收标准**：flush 后下一拍无请求输出；晚到响应不产生完成；复位后全空闲且可重新接受。引用 P-FLUSH、P-RESET、CK-FLUSH-CLEAR、COV-RECOVERY。

### CASE-PMP：PMP 访问错误

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| 请求方、DUT、PMP | 有非重复请求被接受 | `pmp.resp.ld=1` 或 `pmp.resp.mmio=1` | `pmp.addr` 正确，结果 `cf/cfs` 全 1 | `FC-PMP`、`CK-PMP-FAULT` |

**参与者与前置条件**：请求不参与重复合并；PMP 在地址有效后返回访问错误。

1. 接受一个普通请求。
2. 观察下一拍 `pmp.addr`。
3. 驱动 `pmp.resp.ld` 或 `pmp.resp.mmio`。
4. 采样该记录的结果。

**验收标准**：`pmp.addr` 等于 BMA 基址加 PPN 偏移；该记录 `cf` 和全部 `cfs` 位为 1。引用 P-PMP-CHECK、CK-PMP-FAULT、COV-PMP。

<!-- rtl2spec: {"config": "Generic", "date": "2026-12-09", "generation_status": "provided", "module": "Bitmap", "rtl_sha256": "18fe08dc7d700880d03901aa4a56abca0f4d03238e631266671e08a09cd0570e", "source_baseline": "9c3499f5724f24f0c816fefff72a2b1ab5ce689d9eff6eb51a8257313f3c83de", "template_version": "v6.0.0"} -->
