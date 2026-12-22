
# LLPTW 设计与功能检测点文档

> 模板结构版本：v6.0.0

## 文档摘要

**模块职责**

LLPTW 是页表遍历（Page Table Walker）子系统中的多路在途请求引擎，接收下级 TLB/PTW 发来的缺页遍历请求（虚拟页号、源标识、上下文与物理页号信息），对最多 6 个在途请求并行推进，按需经二级页表内存读取、HPTW（硬件页表遍历）请求、位图（bitmap）检查与 cache 通知等接口完成地址翻译，并把翻译结果（PPN、权限、GPF/GAF、访问故障、首级翻译故障及 bitmap 检查载荷）在结果通道返回给发起方。DUT 不实现 TLB 替换或最终权限裁决，也不产生实际的物理内存访问数据通路，只发起页表读取并消费其结果。

**输入与生产者**

- `ptw.req`：由下级 PTW/TLB 提供，携带待翻译请求及可选的 bitmap 检查载荷。
- `control.flush`、`control.config`：由 CSR/特权控制提供 flush 脉冲和页表工作模式配置。
- `mem.req`/`mem.resp`、`mem.req` 屏蔽与 `mem.resp` flush 标记：由存储/缓存子系统提供页表读取完成与缓冲状态。
- `hptw.req`/`hptw.resp`：由 HPTW 引擎负责 G-stage 与末级遍历请求的完成。
- `bitmap.req`/`bitmap.resp`：由位图检查器提供页表项位图检查结果。
- `pmp0.req`/`pmp0.resp`、`pmp1.req`/`pmp1.resp`：由 PMP 单元提供地址检查结果。
- `l0.way`：由 L0 缓存提供命中路信息。

**输出与消费者**

- `ptw.resp`：由下级 PTW/TLB 接收，用于获得翻译结果并释放请求。
- `mem.req`、`hptw.req`、`bitmap.req`、`cache.req`：由存储、HPTW、位图检查器和 cache 分别接收，用于发起读取、遍历、检查与命中通知。
- `pmp0.req`、`pmp1.req`：由 PMP 接收，用于物理地址检查。
- `perf`：由性能监测接收，用于统计接收、阻塞、内存请求与等待事件。

**关键概念**

- **在途记录槽**：DUT 维护 6 个记录槽，每个记录槽承载一个在途翻译请求的请求信息、待返回标识、PTE 字段与 bitmap 检查状态。
- **重复请求合并**：当新请求与某在途请求的 VPN（高 35 位）及 S2xlate 相同时，DUT 将其合并为同一记录槽并记录等待标识，避免重复发起页表读取。
- **位图检查**：当 `io_csr_mbmc_BME & ~io_csr_mbmc_CMODE` 为真时，DUT 在通过内存读取拿到 PTE 且未发生页错误时转入位图检查接口，并用返回的 cf/cfs 与命中路更新结果。
- **阶段页错误**：DUT 依据 PTE 有效位、权限位、PBMTE 配置与 `hgatp_mode` 判定 VS-stage 与 G-stage 页错误（GPF/GAF），并随结果返回。

**关键延迟与容量**

- 典型时延：入口接收到结果输出为可变多拍，取决于需经历的页表内存读取、HPTW 往返、位图检查往返与 PMP 检查次数；无固定拍数。
- 吞吐与容量：最多 6 个在途记录槽并发；每个记录槽每次仅持有一个在途子事务；结果通道与 cache 通道可各自独立保持 payload 直到被消费。

**验证范围**

本次覆盖入口接受与记录槽分配、输入请求重复合并、PMP 地址检查、页表内存读取请求与响应消费、HPTW 请求/响应、位图检查、结果输出握手与保持、cache 通知、实时 CSR 配置作用、flush/reset 恢复和性能计数。未覆盖：仿真、综合、形式化证明、覆盖率统计（均为 Unrun/Open）。

**开放项**

- `OPEN-SEM-01`：`ptw.req` 的 `req_info_source` 2 位编码语义与源值 `2'h2` 的处理未在输入中给出规范。
- `OPEN-EDA-01`：RTL 为 firtool 自动生成的单文件，未运行综合/时序分析。
- `OPEN-FORMAL-01`：未运行形式化与断言编译。
- `OPEN-SIM-01`：未运行仿真、回归与覆盖率统计。
- `OPEN-CFG-01`：CSR 配置输入的合法取值范围与跨模块时序假设无规范佐证。

## 设计概览

### 职责与边界

LLPTW 负责把下级翻译请求推进为页表读取、HPTW 遍历、位图检查，并最终在结果通道返回翻译结果。它接受带请求信息和基准物理页号的请求，内部维护有限数量的在途记录槽，通过 `mem.req` 读取页表项、通过 `hptw.req` 请求 G-stage/末级遍历、通过 `bitmap.req` 做位图检查，并通过 `cache.req` 向上层通知可缓存命中。它不负责 TLB 命中裁决、物理数据访问、最终异常注入或替换策略。边界以逻辑接口 `ptw.req`、`ptw.resp` 和上述从接口刻画。相关证据见 E-RTL-01、E-ACCEPT-01、E-OUT-01。

### 事务模型

1. **产生**：下级 PTW 在 `ptw.req` 上置 `io_in_valid`，并给出请求信息、上下文、基准 PPN 及可选 bitmap 检查载荷。
2. **接受**：当 DUT 至少有一个空闲记录槽时，`ptw.req.io_in_ready` 为高；在 `io_in_valid & io_in_ready` 的时钟沿接受请求并写入记录槽。未接受时发起方须保持 payload 稳定。
3. **处理**：接受后的请求可能经历 PMP 地址检查、页表内存读取、HPTW 请求/响应、位图检查与 PTE 阶段页错误判定；同一 VPN/S2xlate 的新请求被合并进已有记录槽。
4. **完成**：当某个记录槽具备结果时，DUT 在 `ptw.resp.io_out_valid` 上置高并给出结果；下级在 `io_out_ready` 上确认后完成一次消费。
5. **取消与恢复**：`control.flush` 任一来源置起时，DUT 丢弃全部在途记录槽，撤销 `mem.req`/`hptw.req`/`bitmap.req` 有效请求并清空 `ptw.resp`/`cache.req`；`control.reset` 异步把全部记录槽与内部状态复位为空闲。被 flush 的事务不产生结果。

### 数据与控制通路

| 逻辑接口 | 生产者 / 消费者 | 方向 | 事务阶段 | 有效与背压约束 |
| --- | --- | --- | --- | --- |
| `control.clock` | 时钟源 / DUT | 控制 | 采样 | 上升沿采样 |
| `control.reset` | 控制模块 / DUT | 控制 | 恢复 | 异步高有效，复位清空全部记录槽 |
| `control.flush` | CSR/特权控制 / DUT | 控制 | 取消 | 单拍脉冲，置起即丢弃在途事务 |
| `control.config` | CSR / DUT | 控制 | 实时配置 | 实时输入，非锁存 |
| `ptw.req` | 下级 PTW/TLB / DUT | 输入 | 产生/接受 | ready/valid 握手；未接受时 payload 由发起方保持 |
| `ptw.resp` | DUT / 下级 PTW/TLB | 输出 | 完成 | ready/valid 握手；`valid` 保持到 `ready` |
| `mem.req` | DUT / 存储子系统 | 输出 | 处理 | ready/valid 读请求；`valid` 受 flush 与逐槽屏蔽约束 |
| `mem.resp` | 存储子系统 / DUT | 输入 | 处理 | valid/id/value 响应，无 ready；按 id 匹配在途请求 |
| `mem.refill` | DUT / 观察者 | 输出 | 观测 | 无握手，跟随最近内存响应 |
| `cache.req` | DUT / cache | 输出 | 完成 | ready/valid 通知；`valid` 保持到 `ready` |
| `pmp0.req` | DUT / PMP 单元 | 输出 | 处理 | 地址广播无握手 |
| `pmp0.resp` | PMP 单元 / DUT | 输入 | 处理 | 组合响应，无 ready |
| `pmp1.req` | DUT / PMP 单元 | 输出 | 处理 | 地址广播无握手 |
| `pmp1.resp` | PMP 单元 / DUT | 输入 | 处理 | 组合响应，无 ready |
| `hptw.req` | DUT / HPTW 引擎 | 输出 | 处理 | ready/valid；`valid` 由 `ready` 与 flush 限定 |
| `hptw.resp` | HPTW 引擎 / DUT | 输入 | 处理 | valid/id 响应，无 ready；按 id 与 PPN 匹配 |
| `bitmap.req` | DUT / 位图检查器 | 输出 | 处理 | ready/valid；`valid` 受 flush 限定 |
| `bitmap.resp` | 位图检查器 / DUT | 输入 | 处理 | DUT 给 ready、消费 valid；按 id 匹配 |
| `l0.way` | L0 缓存 / DUT | 输入 | 处理 | 伴随 `mem.resp` 的命中路数据 |
| `perf` | DUT / 性能监测 | 输出 | 观测 | 无握手，寄存后观测 |

正常数据路径：`ptw.req` 接受后，请求信息进入记录槽；若需要地址检查则先经 `pmp0.req` 检查基准地址，再经 `mem.req` 发起页表读取。`mem.resp` 返回 PTE 后，DUT 触发阶段页错误判定，并按结果选择经 `ptw.resp` 返回、经 `bitmap.req` 进一步检查或经 `hptw.req` 继续遍历。G-stage 请求经 `hptw.req`（首级）遍历，末级结果经 `hptw.req`（末级）请求并由 `hptw.resp` 返回。控制路径由 `control.flush`/`control.reset` 主导，错误路径表现为结果中置位的 `af`、`gpf`、`gaf`、`first_s2xlate_fault`。被取消事务在 flush/reset 后不进入 `ptw.resp`。

### 关键资源与冲突

| 资源 | 类型 / 容量 | 写入 / 产生 | 读取 / 消费 | 冲突 / 优先级 | 观测点 |
| --- | --- | --- | --- | --- | --- |
| 在途记录槽 | `entry` / 6 | 入口接受新请求或重复合并 | 结果输出、cache 通知或 flush 释放 | 入口/重复合并/输出消费同周期竞争由各记录槽独立推进 | `io_in_ready`、`io_out_valid` |
| 页表读取仲裁 | `RR arbiter` / 6 选 1 | 具备读取条件的记录槽 | `mem.req` 输出 | 轮询；被 `io_mem_req_mask_i` 屏蔽的槽不参与 | `io_mem_req_valid`、`io_mem_req_bits_id` |
| HPTW 请求仲裁 | `RR arbiter` / 6 选 1，两路再 2 选 1 | 首级/末级遍历记录槽 | `hptw.req` 输出 | 首级优先于末级（2:1 选择器） | `io_hptw_req_valid`、`io_hptw_req_bits_id` |
| 位图请求仲裁 | `TwoLevelRR` / 3+3 两级 | 位图检查记录槽 | `bitmap.req` 输出 | 两级轮询 | `io_bitmap_req_valid`、`io_bitmap_req_bits_id` |
| 结果选择 | `mux` / 6 选 1 | 具备结果的记录槽 | `ptw.resp` | 固定优先级选择最早具备结果的记录槽 | `io_out_valid`、`io_out_bits_id` |
| 地址/等待标识寄存器 | `reg` | 入口接受、HPTW 响应 | PMP 地址、refill 查询 | 每周期更新 | `io_pmp_0_req_bits_addr`、`io_mem_refill_*` |

### 时序与状态

入口 `io_in_ready` 为记录槽可用性的组合函数，接受发生在 `io_in_valid & io_in_ready` 的时钟沿；接受后请求信息与基准 PPN 在下一周期可见于内部记录槽并驱动 PMP/内存地址。内存读取为多拍往返：`io_mem_req_valid` 与 `io_mem_req_bits_addr`/`io_mem_req_bits_id` 同拍给出，`io_mem_resp_valid` 通过 `io_mem_resp_bits_id` 匹配记录槽。HPTW 请求的 `io_hptw_req_valid` 同时受 `io_hptw_req_ready` 与 flush 限定，即 DUT 在可被接收时才拉高有效。结果 `io_out_valid` 由存在结果的记录槽决定，`io_out_bits_*` 在 `io_out_ready` 到来前保持不变。`cache.req` 的 `io_cache_valid` 由可缓存记录槽决定，同样保持到 `io_cache_ready`。`perf` 输出为事件经两级寄存器后的观测值。复位释放后（无在途请求）`io_in_ready` 为高、`io_out_valid`/`io_mem_req_valid`/`io_hptw_req_valid`/`io_bitmap_req_valid`/`io_cache_valid` 为低。无公开输出状态编码，`s2xlate`、`pbmt`、`perm` 等为透传协议字段。

```mermaid
flowchart LR
    P[下级 PTW/TLB]
    C[下级 PTW/TLB 结果接收]
    R[CSR / flush 控制]
    subgraph DUT[LLPTW]
        IN[ptw.req 接受与记录槽]
        CORE[页表读取 / HPTW / 位图 / PMP 处理]
        OUT[ptw.resp 结果]
        IN --> CORE --> OUT
    end
    MEM[存储子系统]
    HPTW[HPTW 引擎]
    BM[位图检查器]
    PMP[PMP 单元]
    CA[cache]
    P -->|ptw.req| IN
    OUT -->|ptw.resp| C
    CORE -->|mem.req / mem.resp| MEM
    CORE -->|hptw.req / hptw.resp| HPTW
    CORE -->|bitmap.req / bitmap.resp| BM
    CORE -->|pmp0/pmp1 req/resp| PMP
    CORE -->|cache.req| CA
    R -.->|flush / reset| CORE
```

## 功能行为

### P-ACCEPT：入口接受与记录槽分配

DUT 在入口接受新翻译请求，把请求信息、上下文、基准 PPN 和 bitmap 检查载荷登记到空闲记录槽。

**激励条件**：`ptw.req.io_in_valid` 为高，且至少存在一个空闲记录槽；`control.flush`/`control.reset` 未置起。

**处理过程**：DUT 依据记录槽空闲情况驱动 `io_in_ready`；在 `io_in_valid & io_in_ready` 的时钟沿，记录槽写入 `req_info_vpn`、`req_info_s2xlate`、`req_info_source`、`ppn` 及 `bitmapCheck_*` 载荷，并按最早空闲槽确定入队指针；重复合并判定与入队指针选择同周期协同。

**输出与状态结果**：接受后占用一个记录槽；`io_in_ready` 在仍有空闲槽时为高。`io_in_bits_req_info_*` 与 `io_in_bits_ppn` 被锁存到记录槽，供后续 PMP/内存读取使用。

**时延与顺序**：接受为单拍握手；`io_in_ready` 为组合输出，无固定延迟承诺。`io_in_valid` 未同时得到 `io_in_ready` 时，发起方须保持 payload 稳定，DUT 不缓存未接受的值。

**边界与恢复**：6 个记录槽全被占用时 `io_in_ready` 为低，入口背压；flush/reset 会释放全部记录槽（见 P-FLUSH）。同一周期内结果消费释放的槽与入口接受的新请求互不覆盖，各自独立推进。

**配置裁剪**：无入口专用参数；`req_info_source` 的不同取值可能改变后续处理走向，其完整语义见 `OPEN-SEM-01`。

**证据**：E-ACCEPT-01、E-ACCEPT-02。完整位置见附录 C。

### P-PMPCHECK：地址检查请求与访问故障

DUT 在需要地址检查时，把页表访问地址广播给 PMP，并把 PMP 返回的 ld/mmio 响应归并为访问故障。

**激励条件**：某记录槽进入需要物理地址检查的处理阶段；`pmp0.resp` 或 `pmp1.resp` 给出对应地址的检查响应。

**处理过程**：DUT 在入口接受后把 `{ppn[35:0], vpn[8:0], 3'b0}` 形式的页表访问地址寄存到 `io_pmp_0_req_bits_addr`；在 HPTW 响应后把 `{level, vpn[8:0], 3'b0}` 形式的超页地址寄存到 `io_pmp_1_req_bits_addr`。`io_pmp_0_resp_ld | io_pmp_0_resp_mmio` 与 `io_pmp_1_resp_ld | io_pmp_1_resp_mmio` 分别归并为对应用例的访问故障。

**输出与状态结果**：`io_pmp_0_req_bits_addr`、`io_pmp_1_req_bits_addr` 向外给出待检查地址；访问故障使记录槽不发起内存读取而直接以 `af` 置位的结果输出。

**时延与顺序**：PMP 请求为地址广播、无 valid/ready 握手的组合输出；地址在入口接受或 HPTW 响应后一拍更新。PMP 响应被视为对应当前广播地址的组合结果，DUT 不维护 PMP 请求计数。

**边界与恢复**：访问故障优先于内存读取；一旦置位 `af`，该记录槽不再发起新的页表读取。flush/reset 丢弃携带故障判定的记录槽。PMP 响应必须在地址有效期间稳定，属环境假设（见 P-PMPCHECK 的假设与 `OPEN-CFG-01`）。

**配置裁剪**：无 PMP 专用配置；行为对所有请求一致。

**证据**：E-PMP-01、E-PMP-02。完整位置见附录 C。

### P-MEMREQ：页表读取请求发送

DUT 对具备读取条件的记录槽，经 6 选 1 轮询仲裁在 `mem.req` 上发起页表读取。

**激励条件**：记录槽需要读取页表且未被 `io_mem_req_mask_i` 屏蔽；`control.flush` 未置起。

**处理过程**：DUT 在 6 个候选间做轮询仲裁，选出记录槽后在 `io_mem_req_valid` 上置高，并给出 `io_mem_req_bits_addr`（由 PPN 高段、VPN 低段与 3 位对齐拼接，两级翻译时改写高段）、`io_mem_req_bits_id`（记录槽编号）。`io_mem_req_valid` 受 flush 清除。

**输出与状态结果**：`io_mem_req_valid`、`io_mem_req_bits_addr`、`io_mem_req_bits_id` 发往存储子系统；`io_mem_enq_ptr` 同步给出当前入队指针，`io_mem_buffer_it_i` 反映各记录槽是否命中内存缓冲。

**时延与顺序**：请求为单拍 valid/id/addr；`io_mem_req_ready` 由存储侧给出背压，未 ready 时同一请求保持。轮询保证候选间公平，单次仅一个请求胜出。

**边界与恢复**：`io_mem_req_mask_i` 为真的槽当拍不参与仲裁；flush 当拍撤销 `io_mem_req_valid`。`io_mem_flush_latch_i` 标记该 id 的缓冲已被 flush，用于后续抑制过期响应（见 P-MEMRESP）。

**配置裁剪**：无专用配置；两级翻译（`s2xlate` 全 1）时地址高段来自 HPTW 响应 PPN。

**证据**：E-MEMREQ-01、E-MEMREQ-02、E-PP-MEMREQ、E-REL-D4EB0529ACC3。完整位置见附录 C。

### P-MEMRESP：页表内存响应消费与阶段页错误

DUT 消费 `mem.resp` 返回的页表项数据，提取目标 PTE，判定 VS-stage/G-stage 页错误，并决定下一步去向。

**激励条件**：`io_mem_resp_valid` 为高且 `io_mem_resp_bits_id` 匹配某在途记录槽的等待标识；该 id 未被 `io_mem_flush_latch` 标记。

**处理过程**：DUT 用 `vpn[2:0]` 从 512 位响应中选出 64 位 PTE，并据此更新记录槽 PPN、N 位等字段；依据 PTE 有效位、权限位、`mPBMTE`/`hPBMTE` 与 `hgatp_mode` 计算 VS-stage 与 G-stage 页错误。根据错误与 bitmap 使能，DUT 选择把结果直接置为可输出、转入位图检查、转入末级 HPTW，或等待同一 PTE 的其他在途请求合并。

**输出与状态结果**：命中无效/权限失败时在结果中置 `gpf`/`gaf`（G-stage）或经 `af` 路径报告；正常时更新记录槽 PTE 并推进到后续接口。`l0_way` 在命中时随响应锁存到 `way_info`。

**时延与顺序**：响应处理在匹配的后一拍完成；同一响应可同时服务多个相同 VPN/S2xlate 的等待记录槽（重复合并）。响应无 ready，DUT 以 `io_mem_resp_bits_id` 匹配。

**边界与恢复**：若 `io_mem_flush_latch_i` 已标记该 id，过期响应被抑制而不更新记录槽。flush/reset 丢弃正在等待的记录槽及其响应。

**配置裁剪**：`bitmap_enable` 决定正常 PTE 是否转位图检查；`hgatp_mode` 与 PBMTE 决定 G-stage 页错误判定细节。

**证据**：E-MEMRESP-01、E-MEMRESP-02、E-CSR-01。完整位置见附录 C。

### P-HPTWREQ：HPTW 遍历请求发送

DUT 对需要 G-stage 或末级遍历的记录槽，经首级/末级两路 6 选 1 轮询再 2 选 1，在 `hptw.req` 上发起遍历请求。

**激励条件**：记录槽需要 HPTW 遍历且未处于等待状态；`control.flush` 未置起。

**处理过程**：首级遍历与末级遍历分别经 6 选 1 轮询仲裁，两个胜出请求再经 2:1 选择（首级优先）汇入 `hptw.req`；DUT 输出 `io_hptw_req_bits_source`（请求源）、`io_hptw_req_bits_id`（记录槽编号）与 `io_hptw_req_bits_gvpn`（遍历基准地址）。

**输出与状态结果**：`io_hptw_req_valid` 仅在 `io_hptw_req_ready` 为高且无 flush 时拉高，因此每次有效请求都伴随一次可接收的握手；`bits_source/id/gvpn` 同拍给出。

**时延与顺序**：`valid` 与 `ready` 同拍成立（valid 被 ready 限定）；单拍仅一个请求胜出。首级优先于末级。

**边界与恢复**：flush 当拍撤销 `io_hptw_req_valid`；在被 ready 限定下，未 ready 时不会出现悬空 valid。被 flush 的遍历请求不再等待响应。

**配置裁剪**：仅 `s2xlate` 全 1 的请求进入 G-stage 遍历；其余走内存读取路径。

**证据**：E-HPTWREQ-01、E-HPTWREQ-02、E-PP-HPTWREQ、E-REL-D4EB0529ACC3、E-REL-CD25EB4636D3。完整位置见附录 C。

### P-HPTWRESP：HPTW 响应消费与结果记录

DUT 消费 `hptw.resp` 返回的遍历结果，按 id 与 PPN 匹配记录槽，记录 PTE 字段并决定后续处理。

**激励条件**：`io_hptw_resp_valid` 为高且 `io_hptw_resp_bits_id` 匹配在途记录槽；对末级响应还要求 `h_resp_entry_tag` 与记录槽 PPN 匹配。

**处理过程**：DUT 依据 `io_hptw_resp_bits_id` 选中记录槽，将其 `h_resp_entry_tag/vmid/n/pbmt/ppn/perm/level` 与 `gpf/gaf` 写入记录槽；计算 G-stage 页错误并决定该记录槽是转入结果输出、转入末级遍历、还是进入等待合并。

**输出与状态结果**：记录槽获得 HPTW 返回的 PTE 字段；发生 G-stage 页错误时在结果中置 `gpf`/`gaf`，并为首次两阶段翻译故障置 `first_s2xlate_fault`。超页场景下高段 PPN 在后续地址计算中被改写。

**时延与顺序**：响应在匹配后在下一拍生效；`hptw.resp` 无 ready，DUT 以 id 与 PPN 双条件匹配，未匹配的响应被忽略。

**边界与恢复**：flush 期间到达的响应不更新记录槽（`hptw_need_addr_check` 等使能受 flush 抑制）。reset 清空全部 HPTW 相关记录槽字段。

**配置裁剪**：`hgatp_mode`（如 8/9）与 `hPBMTE` 影响 G-stage 页错误与 PPN 拼接。

**证据**：E-HPTWRESP-01、E-HPTWRESP-02、E-CSR-01。完整位置见附录 C。

### P-BITMAP：位图检查请求与响应

DUT 在 `bitmap_enable` 为真且 PTE 未发生页错误时，经 `bitmap.req`/`bitmap.resp` 做页表项位图检查并记录 cf/cfs。

**激励条件**：`io_csr_mbmc_BME & ~io_csr_mbmc_CMODE` 为真；记录槽已取得 PTE 且无 VS/G-stage 页错误；`io_bitmap_req_ready` 给出。

**处理过程**：DUT 在两级轮询仲裁（3+3）后于 `bitmap.req` 给出 `bmppn`、`vpn`、`way_info`、`s2xlate`、`n`；记录槽等待 `bitmap.resp`。响应到达时按 `io_bitmap_resp_bits_id` 匹配，写入 `cf` 与 `cfs_0..7`。

**输出与状态结果**：`io_bitmap_req_valid` 受 flush 限定；`io_bitmap_resp_ready` 在存在等待位图响应的记录槽时为高。位图结果参与最终输出：结果 `af` 由 `bitmap_enable & cf` 与访问故障合并。

**时延与顺序**：请求为单拍 valid/id/payload；响应为带 ready 的 valid/id 握手，DUT 按 id 匹配后生效。

**边界与恢复**：`bitmap_enable` 为假时该路径整体不激活，无位图请求副作用；flush 撤销 `io_bitmap_req_valid` 并清空等待位图响应的记录槽。

**配置裁剪**：完全由 `io_csr_mbmc_BME` 与 `io_csr_mbmc_CMODE` 实时门控（见 P-CSR）。

**证据**：E-BITMAP-01、E-BITMAP-02、E-BITMAP-03、E-PP-BITMAP、E-REL-ABF7984ACED5、E-REL-A9D06F7C1C8E。完整位置见附录 C。

### P-DUP：重复请求检测与合并

DUT 对相同 VPN（高 35 位）与相同 S2xlate 的请求进行重复检测，并把它合并到已有在途记录槽，避免重复发起页表读取。

**激励条件**：新请求在入口被接受，或其 VPN/S2xlate 与某正在进行的页表读取匹配；或 `mem.req` 当拍握手而新请求与之匹配。

**处理过程**：DUT 并行比较新请求与 6 个记录槽的 VPN 高位和 S2xlate；对处于等待状态的匹配槽，记录其等待标识并跳过独立处理；对已具备结果的匹配槽或位图/末级遍历中的匹配槽，则把请求归入可缓存合并路径。等待标识随合并结果传播，使一次内存响应可服务于多个匹配请求。

**输出与状态结果**：合并后的请求不额外占用记录槽、不重复发起内存读取；其最终结果随源记录槽的结果一起输出。`io_mem_buffer_it_i` 与 refill 观测可反映缓冲命中。

**时延与顺序**：重复检测为组合比较，与入口接受同拍完成；合并请求的结果时序跟随被合并记录槽，而非独立时延。

**边界与恢复**：无匹配时不发生合并；flush/reset 同时清除所有记录槽及合并关系。`io_mem_flush_latch_i` 标记的过期缓冲不被用于合并。

**配置裁剪**：无专用配置；比较键固定为 VPN 高 35 位与 S2xlate。

**证据**：E-DUP-01。完整位置见附录 C。

### P-OUT：结果输出握手与载荷保持

DUT 把具备结果的记录槽经 6 选 1 结果选择送到 `ptw.resp`，并在被消费前保持载荷。

**激励条件**：至少一个记录槽具备可输出结果；`control.flush` 未置起。消费方在 `io_out_ready` 上确认。

**处理过程**：DUT 汇总各记录槽结果，`io_out_valid` 为存在结果时置高；结果选择器选出记录槽，并在 `io_out_bits_*` 上给出 VPN、S2xlate、源、记录槽编号、HPTW 返回的 PTE 字段、GPF/GAF、首级翻译故障、bitmap 检查载荷与访问故障。访问故障 `af` 由 `bitmap_enable & cf` 与记录槽访问故障合并。`io_out_ready & io_out_valid` 时该记录槽被释放。

**输出与状态结果**：`io_out_valid`、`io_out_bits_*` 构成完整翻译结果；`io_out_bits_id` 标识记录槽。被消费后释放对应记录槽并使 `io_in_ready` 可能回升（若因此出现空闲槽）。

**时延与顺序**：结果在记录槽具备结果后的下一拍可被观测；`io_out_bits_*` 在 `io_out_ready` 到来前保持不变。多记录槽同时具备结果时由结果选择器固定优先级输出，逐个消费。

**边界与恢复**：消费方未 ready 时结果保持；flush/reset 撤销 `io_out_valid` 并丢弃未消费结果。单周期内消费释放与入口接受互不影响。

**配置裁剪**：`bitmap_enable` 影响 `af` 的组合；其余字段来自记录槽存储。

**证据**：E-OUT-01、E-OUT-02、E-PP-OUT。完整位置见附录 C。

### P-CACHE：cache 命中通知

DUT 把可缓存的翻译结果经 `cache.req` 通知上层 cache，并在被消费前保持载荷。

**激励条件**：存在可缓存记录槽（与在途请求重复命中而进入可缓存路径）；`control.flush` 未置起。

**处理过程**：DUT 汇总可缓存记录槽，`io_cache_valid` 在存在此类记录槽时置高，并在 `io_cache_bits_vpn/s2xlate/source` 上给出对应 VPN、S2xlate 与源；选择指针在多个可缓存槽间确定。`io_cache_ready & io_cache_valid` 时完成一次 cache 通知并释放该记录槽。

**输出与状态结果**：`io_cache_valid`、`io_cache_bits_*` 提供给 cache；被消费后释放记录槽。

**时延与顺序**：`io_cache_valid` 与 `io_cache_bits_*` 同拍给出并在 `io_cache_ready` 前保持；单拍通知一个可缓存槽。

**边界与恢复**：无可缓存槽时 `io_cache_valid` 为低；flush/reset 撤销 `io_cache_valid` 并丢弃。

**配置裁剪**：无专用配置；是否进入可缓存路径由重复命中判定决定。

**证据**：E-CACHE-01、E-CACHE-02、E-PP-CACHE。完整位置见附录 C。

### P-CSR：实时配置作用

DUT 将 CSR 配置作为实时输入作用于位图检查、阶段页错误与地址改写。

**激励条件**：`control.config` 中各 CSR 字段在运行期改变或保持稳定，直接参与当前组合/时序判定。

**处理过程**：`io_csr_mbmc_BME & ~io_csr_mbmc_CMODE` 实时决定 `bitmap_enable`；`io_csr_hgatp_mode`（取值 8/9 时）参与 G-stage 页错误与 PPN 拼接；`io_csr_mPBMTE`/`io_csr_hPBMTE` 参与 VS/G-stage 的 PBMT 相关页错误判定；`io_csr_satp_changed`/`vsatp_changed`/`hgatp_changed`/`priv_virt_changed`/`sfence_valid` 参与 flush。配置不被锁存，等待期间对判定实时生效。

**输出与状态结果**：配置改变会即时影响后续位图请求的发起、结果中 `af`/`gpf`/`gaf` 的取值和地址高段改写，从而影响可观察结果。

**时延与顺序**：配置为组合输入，无独立握手；其效果在下一拍结果或请求上可观测，取决于所影响路径的寄存层级。

**边界与恢复**：flush 类配置立即丢弃在途事务；`bitmap_enable` 变化会立即开启/关闭位图请求路径（见 P-BITMAP）。

**配置裁剪**：本 DUT 无编译期参数，行为完全由运行期 CSR 输入门控；合法取值范围见 `OPEN-CFG-01`。

**证据**：E-CSR-01、E-CSR-02、E-FLUSH-01。完整位置见附录 C。

### P-FLUSH：flush 与复位恢复

DUT 在 flush 或复位时丢弃全部在途事务，并撤销对外有效请求与结果。

**激励条件**：`control.flush`（任一 flush 源）置起，或 `control.reset` 异步置起。

**处理过程**：flush 当拍使 `io_mem_req_valid`、`io_hptw_req_valid`、`io_bitmap_req_valid` 失效，并清空结果与 cache 有效；`control.reset` 异步把 6 个记录槽及其请求信息、PTE 字段、等待标识、访问故障等全部复位为空闲/零。复位同时复位各仲裁器选路状态。

**输出与状态结果**：flush/reset 后 `io_out_valid`、`io_mem_req_valid`、`io_hptw_req_valid`、`io_bitmap_req_valid`、`io_cache_valid` 为低；复位释放且无在途请求时 `io_in_ready` 为高。被取消事务不产生结果，存活事务需由外部重新发起。

**时延与顺序**：flush 为当拍生效（同步于时钟）；reset 为异步高有效，复位沿立即清空。两者优先级高于常规处理。

**边界与恢复**：`io_mem_flush_latch_i`/HPTW 相关使能在 flush 期间抑制过期响应更新记录槽；DUT 不要求消费方在复位期间清零 ready。

**配置裁剪**：flush 源集合由 `control.flush` 与 CSR change 信号固定；无参数裁剪。

**证据**：E-FLUSH-01、E-FLUSH-02、E-RTL-01。完整位置见附录 C。

### P-PERF：性能计数观测

DUT 通过 `perf` 输出四组性能事件计数，供性能监测观测。

**激励条件**：每个时钟沿对入口接受、入口阻塞、内存请求握手与等待记录槽数量进行采样。

**处理过程**：`perf_0` 统计入口接受事件、`perf_1` 统计入口阻塞（`io_in_valid & ~io_in_ready`）、`perf_2` 统计 `mem.req` 握手、`perf_3` 统计当前处于等待的记录槽数量；计数在两级寄存器后输出，形成固定两拍观测延迟。

**输出与状态结果**：`io_perf_0_value`..`io_perf_3_value` 为对应事件的两拍延迟观测值；`perf_3` 反映等待槽数量。

**时延与顺序**：相对被观测事件固定两拍延迟；每拍更新。

**边界与恢复**：复位清空计数器寄存器；flush 影响接受/等待事件从而间接反映在计数上。计数为观测用途，不影响功能路径。

**配置裁剪**：无专用配置；四路计数固定启用。

**证据**：E-PERF-01、E-PERF-02、E-PP-PERF。完整位置见附录 C。

## 验证策略与 Testplan

### 验证策略

针对入口接受与背压、重复合并、PMP 访问故障、内存读取请求/响应、HPTW 请求/响应、位图检查、结果输出保持、cache 通知、实时配置、flush/reset 恢复和性能观测分别设计检查。优先用 assertion 约束握手协议与环境假设，用 scoreboard/reference model 比较翻译结果与字段，用 coverage 统计边界与恢复分箱。未运行仿真、formal 与覆盖工具，以下各项均为 Planned。

**优先级原则**

- `P0`：入口/结果握手正确性、翻译结果字段、flush 隔离与死锁风险。
- `P1`：重复合并、PMP 故障、位图路径、资源满/背压、配置门控。
- `P2`：性能计数与非关键可观测性覆盖。

### 验证架构与采样点

| 组件 | 责任 | 输入 / 输出 | 采样点或工件 |
| --- | --- | --- | --- |
| `stimulus` | 产生合法与边界翻译请求、flush、CSR 变化 | `ptw.req`、`control.*` | `io_in_valid & io_in_ready` |
| `monitor` | 采集接受、内存/HPTW/位图往返、输出与 cache 事件 | 各逻辑接口 | 各 valid/ready 握手事件 |
| `checker` | 比较结果字段、顺序、故障与合并行为 | monitor / reference model | 结果断言与 scoreboard |
| `formal harness` | 定义时钟、复位、输入约束与观察点 | DUT / assumptions | 属性编译工件（未执行） |

### 功能分组

`<FG-API>`

- FC-INPUT-CONTRACT：入口/结果/从接口握手与环境假设一致。

`<FG-CORE>`

- FC-BEHAVIOR：翻译请求经内存/HPTW/位图/合并后产生正确结果。

`<FG-RECOVERY>`

- FC-RECOVERY：flush/reset 丢弃在途事务并撤销有效输出。

`<FG-CONFIG>`

- FC-CONFIG：实时 CSR 配置正确门控位图、阶段页错误与地址改写。

### Testplan

| 优先级 | FC | CK | Style | 关联行为 | 检查机制 | 激励 / 前置条件 | 可观察结果 | Coverage / 场景 | 关闭标准 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| P0 | `FC-INPUT-CONTRACT` | `CK-API-INPUT` | Assume | `P-ACCEPT` | Assertion | `io_in_valid` 且有空闲槽，payload 稳定 | `io_in_ready`/`io_in_valid` 握手 | `COV-NORMAL` / `CASE-NORMAL` | 握手合法且 payload 稳定约束成立 |
| P0 | `FC-BEHAVIOR` | `CK-EVENT-RESULT` | Seq | `P-MEMRESP` | Scoreboard | 页表读取响应按 id 返回 | `ptw.resp` 结果字段匹配 reference | `COV-NORMAL` / `CASE-NORMAL` | 结果与参考模型逐字段一致 |
| P0 | `FC-BEHAVIOR` | `CK-OUT-HANDSHAKE` | Assert | `P-OUT` | Assertion | 结果具备且消费方 ready | `io_out_valid`/`io_out_bits_*` 保持 | `COV-NORMAL` / `CASE-NORMAL` | valid 保持至 ready，消费后撤销 |
| P0 | `FC-RECOVERY` | `CK-RECOVERY` | Seq | `P-FLUSH` | Assertion + scoreboard | 在途事务中置 flush/reset | 输出/请求 valid 撤销 | `COV-RECOVERY` / `CASE-RECOVERY` | flush 后无残留结果与有效请求 |
| P1 | `FC-BEHAVIOR` | `CK-DUP-MERGE` | Seq | `P-DUP` | Scoreboard | 相同 VPN/S2xlate 的并发请求 | 仅一次内存读取，多次结果一致 | `COV-NORMAL` / `CASE-NORMAL` | 合并计数与结果正确 |
| P1 | `FC-BEHAVIOR` | `CK-PMP-FAULT` | Seq | `P-PMPCHECK` | Scoreboard | `pmp*.resp_ld/mmio` 置位 | 结果 `af` 置位且不再读内存 | `COV-BOUNDARY` / `CASE-BOUNDARY` | 故障请求结果 `af` 正确 |
| P1 | `FC-CONFIG` | `CK-BITMAP-CFG` | Seq | `P-BITMAP` | Assertion | `BME=1,CMODE=0` 或 `CMODE=1` | `io_bitmap_req_valid` 门控 | `COV-NORMAL` / `CASE-NORMAL` | 位图请求仅在内使能时出现 |
| P1 | `FC-INPUT-CONTRACT` | `CK-BACKPRESSURE` | Assert | `P-ACCEPT` | Assertion | 6 槽占满 | `io_in_ready` 为低 | `COV-BOUNDARY` / `CASE-BOUNDARY` | 满槽时背压且无丢失 |
| P1 | `FC-BEHAVIOR` | `CK-COVER-BOUNDARY` | Cover | `P-MEMREQ` | Coverage | 屏蔽位、满槽、同周期入出队 | 请求/屏蔽/背压组合命中 | `COV-BOUNDARY` / `CASE-BOUNDARY` | 边界分箱命中 |
| P2 | `FC-CONFIG` | `CK-PERF-OBS` | Cover | `P-PERF` | Coverage | 接受/阻塞/读请求/等待事件 | `perf` 两拍延迟观测 | `COV-NORMAL` / `CASE-NORMAL` | 四路计数观测命中 |
| P1 | `FC-BEHAVIOR` | `CK-HPTW-REQ` | Assert | `P-HPTWREQ` | Assertion | 记录槽需 HPTW 遍历且 ready 有效 | `io_hptw_req_valid` 与 ready 同拍 | `COV-NORMAL` / `CASE-NORMAL` | valid 不悬空且单请求胜出 |
| P1 | `FC-BEHAVIOR` | `CK-HPTW-RESP` | Seq | `P-HPTWRESP` | Scoreboard | HPTW 响应按 id/PPN 返回 | 记录槽 PTE 字段与故障正确 | `COV-NORMAL` / `CASE-NORMAL` | 结果字段与参考一致 |
| P1 | `FC-BEHAVIOR` | `CK-CACHE` | Assert | `P-CACHE` | Assertion | 存在可缓存记录槽 | `io_cache_valid`/`bits_*` 保持至 ready | `COV-NORMAL` / `CASE-NORMAL` | 通知保持且消费后释放 |
| P1 | `FC-CONFIG` | `CK-CSR` | Seq | `P-CSR` | Assertion | CSR 改变或保持稳定 | 位图/阶段页错误/地址改写随配置 | `COV-NORMAL` / `CASE-NORMAL` | 配置生效检查通过 |

### Coverage Summary

| Coverage ID | 目标行为 | 观察事件 | 重要取值 / 分箱 | 依赖 / 交叉 | 非法 / 忽略条件 | 有效性保护 | 关闭标准 | 状态 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `COV-NORMAL` | 正常翻译流程 | 结果被 `io_out_ready` 消费且检查通过 | 各级页表命中/末级/位图 | 请求类型 x 结果 | 未知输入不采样 | checker 通过 | 类型与结果组合覆盖 | Planned |
| `COV-BOUNDARY` | 背压与满槽 | `io_in_ready` 为低的有效的等待采样 | 6 槽占满、mask、同周期入出队 | 满槽 x 屏蔽 | 无 | 结果检查通过 | 边界分箱均命中 | Planned |
| `COV-RECOVERY` | flush/reset 恢复 | flush/reset 后有效输出为低 | flush 源、在途数量 | flush 类型 x 在途历史 | 非法激励 | 恢复检查通过 | 各 flush 源与在途组合命中 | Planned |

## 形式化属性契约

### 契约边界与执行条件

| 项目 | 约束或定义 | 依据 / 状态 |
| --- | --- | --- |
| 时钟与复位 | 上升沿采样，`control.reset` 异步高有效 | `E-RTL-01` |
| X 态与未知值 | 仅在输入已知且稳定时采样比较 | `OPEN-FORMAL-01` |
| 公平性与等待界限 | 仲裁为轮询，未定义最大等待周期界 | `OPEN-FORMAL-01` |
| Harness 边界 | 绑定 `ptw.req`/`ptw.resp` 与从接口，外部响应合法 | `OPEN-CFG-01` |

### 属性实现状态

| CK | 类型 | 契约 | 当前实现 | 属性状态 | 签核状态 |
| --- | --- | --- | --- | --- | --- |
| `CK-API-INPUT` | Assume | 入口握手与 payload 稳定 | 未实现 | Planned | OPEN |
| `CK-EVENT-RESULT` | Assert | 结果字段与参考一致 | 未实现 | Planned | OPEN |
| `CK-OUT-HANDSHAKE` | Assert | 结果 valid 保持至 ready | 未实现 | Planned | OPEN |
| `CK-RECOVERY` | Assert | flush/reset 后无残留有效输出 | 未实现 | Planned | OPEN |
| `CK-DUP-MERGE` | Assert | 合并仅产生一次内存读取 | 未实现 | Planned | OPEN |
| `CK-PMP-FAULT` | Assert | 访问故障置 `af` 且跳过读取 | 未实现 | Planned | OPEN |
| `CK-BITMAP-CFG` | Assert | 位图请求受 BME/CMODE 门控 | 未实现 | Planned | OPEN |
| `CK-BACKPRESSURE` | Assert | 满槽时 `io_in_ready` 为低 | 未实现 | Planned | OPEN |
| `CK-COVER-BOUNDARY` | Cover | 边界组合可达 | 未实现 | Planned | OPEN |
| `CK-PERF-OBS` | Cover | 性能事件可达 | 未实现 | Planned | OPEN |
| `CK-HPTW-REQ` | Assert | HPTW 请求不悬空 | 未实现 | Planned | OPEN |
| `CK-HPTW-RESP` | Assert | HPTW 响应字段正确 | 未实现 | Planned | OPEN |
| `CK-CACHE` | Assert | cache 通知保持至 ready | 未实现 | Planned | OPEN |
| `CK-CSR` | Assert | CSR 配置实时生效 | 未实现 | Planned | OPEN |

### Assume

CK-API-INPUT：`ptw.req` 在 `io_in_valid` 且未 `io_in_ready` 时保持 payload 稳定；`mem.resp`/`hptw.resp`/`bitmap.resp`/PMP 响应为合法且与在途请求对应；`control.config` 取值在合法范围。这些都是环境前提，不由 DUT 强制。

### Assert

CK-EVENT-RESULT：在合法响应下结果字段与参考模型一致。CK-OUT-HANDSHAKE：`io_out_valid` 一旦置高在被 `io_out_ready` 消费前保持，`io_out_bits_*` 不变。CK-RECOVERY：flush/reset 后当拍无 `io_out_valid`/`io_mem_req_valid`/`io_hptw_req_valid`/`io_bitmap_req_valid`/`io_cache_valid`。CK-DUP-MERGE：相同键的并发请求仅触发一次内存读取。CK-PMP-FAULT：PMP 故障置 `af` 且该槽不再发内存请求。CK-BITMAP-CFG：`io_bitmap_req_valid` 仅在 `bitmap_enable` 时可能出现。CK-BACKPRESSURE：6 槽占满时 `io_in_ready` 为低。以上属性均未实现或运行。

### Cover

CK-COVER-BOUNDARY：在有效等待条件下到达满槽、屏蔽、同周期入出队等边界，覆盖采样不要求完成握手。CK-PERF-OBS：四路性能事件分别可达并被观测。此处仅定义目标，尚无覆盖结果。

## Sign-off 与开放项

### 开放项

| ID | 缺口或问题 | 影响 | 关闭动作与所需证据 | 状态 |
| --- | --- | --- | --- | --- |
| `OPEN-SEM-01` | `req_info_source` 编码语义与源值 `2'h2` 处理无规范 | 行为/验证 | 获取架构规范并补充源值语义与测试 | Open |
| `OPEN-EDA-01` | 自动生成 RTL，未综合/时序分析 | 综合 | 运行综合与时序分析并保存报告 | Open |
| `OPEN-FORMAL-01` | 未运行形式化与断言编译 | 形式化 | 编译并运行属性，保存证明/反例工件 | Open |
| `OPEN-SIM-01` | 未运行仿真、回归与覆盖率 | 回归/覆盖 | 搭建 TB 运行回归并收集覆盖率 | Open |
| `OPEN-CFG-01` | CSR 配置合法范围与跨模块响应时序假设无规范 | 配置/假设 | 获取 CSR 与 PMP/mem/HPTW 接口时序规范 | Open |

### 签核状态

| 项目 | 状态 | 依据 |
| --- | --- | --- |
| I/O mapping | Pass | 附录 A / `E-RTL-PORTS` |
| Testplan | Review | `FC-*` / `CK-*` 追溯 |
| Formal / assertion | Unrun | `OPEN-FORMAL-01` |
| Regression / coverage | Unrun | `OPEN-SIM-01` |
| 当前文档状态 | Draft | `OPEN-SEM-01`、`OPEN-FORMAL-01` |

## 附录 A：I/O 定义与接口约束

| IO-ID | 正文逻辑接口 | 源字段 / 端口分组 | 定义位置 | 方向 / 位宽 | 配置状态 | 精确 RTL I/O | 协议 / 对端 | 证据 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `IO-000` | `control.clock` | 控制 | `inputs/LLPTW/LLPTW.sv:47` | `I/1` | Generated | `clock` | 时钟 | `E-RTL-PORTS` |
| `IO-001` | `control.reset` | 控制 | `inputs/LLPTW/LLPTW.sv:48` | `I/1` | Generated | `reset` | 异步高有效复位 | `E-RTL-PORTS` |
| `IO-002` | `control.flush` | 控制 | `inputs/LLPTW/LLPTW.sv:49` | `I/1` | Generated | `io_sfence_valid` | flush 脉冲 | `E-RTL-PORTS` |
| `IO-003` | `control.flush` | 控制 | `inputs/LLPTW/LLPTW.sv:50` | `I/1` | Generated | `io_csr_satp_changed` | flush 脉冲 | `E-RTL-PORTS` |
| `IO-004` | `control.flush` | 控制 | `inputs/LLPTW/LLPTW.sv:51` | `I/1` | Generated | `io_csr_vsatp_changed` | flush 脉冲 | `E-RTL-PORTS` |
| `IO-005` | `control.config` | 控制 | `inputs/LLPTW/LLPTW.sv:52` | `I/4` | Generated | `io_csr_hgatp_mode` | 实时配置 | `E-RTL-PORTS` |
| `IO-006` | `control.flush` | 控制 | `inputs/LLPTW/LLPTW.sv:53` | `I/1` | Generated | `io_csr_hgatp_changed` | flush 脉冲 | `E-RTL-PORTS` |
| `IO-007` | `control.config` | 控制 | `inputs/LLPTW/LLPTW.sv:54` | `I/1` | Generated | `io_csr_mbmc_BME` | 实时配置 | `E-RTL-PORTS` |
| `IO-008` | `control.config` | 控制 | `inputs/LLPTW/LLPTW.sv:55` | `I/1` | Generated | `io_csr_mbmc_CMODE` | 实时配置 | `E-RTL-PORTS` |
| `IO-009` | `control.flush` | 控制 | `inputs/LLPTW/LLPTW.sv:56` | `I/1` | Generated | `io_csr_priv_virt_changed` | flush 脉冲 | `E-RTL-PORTS` |
| `IO-010` | `control.config` | 控制 | `inputs/LLPTW/LLPTW.sv:57` | `I/1` | Generated | `io_csr_mPBMTE` | 实时配置 | `E-RTL-PORTS` |
| `IO-011` | `control.config` | 控制 | `inputs/LLPTW/LLPTW.sv:58` | `I/1` | Generated | `io_csr_hPBMTE` | 实时配置 | `E-RTL-PORTS` |
| `IO-012` | `ptw.req` | 入口 | `inputs/LLPTW/LLPTW.sv:59` | `O/1` | Generated | `io_in_ready` | ready/valid 握手 | `E-RTL-PORTS` |
| `IO-013` | `ptw.req` | 入口 | `inputs/LLPTW/LLPTW.sv:60` | `I/1` | Generated | `io_in_valid` | ready/valid 握手 | `E-RTL-PORTS` |
| `IO-014` | `ptw.req` | 入口 | `inputs/LLPTW/LLPTW.sv:61` | `I/38` | Generated | `io_in_bits_req_info_vpn` | 请求负载 | `E-RTL-PORTS` |
| `IO-015` | `ptw.req` | 入口 | `inputs/LLPTW/LLPTW.sv:62` | `I/2` | Generated | `io_in_bits_req_info_s2xlate` | 请求负载 | `E-RTL-PORTS` |
| `IO-016` | `ptw.req` | 入口 | `inputs/LLPTW/LLPTW.sv:63` | `I/2` | Generated | `io_in_bits_req_info_source` | 请求负载 | `E-RTL-PORTS` |
| `IO-017` | `ptw.req` | 入口 | `inputs/LLPTW/LLPTW.sv:64` | `I/44` | Generated | `io_in_bits_ppn` | 请求负载 | `E-RTL-PORTS` |
| `IO-018` | `ptw.req` | 入口 | `inputs/LLPTW/LLPTW.sv:65` | `I/1` | Generated | `io_in_bits_bitmapCheck_jmp_bitmap_check` | bitmapCheck 负载 | `E-RTL-PORTS` |
| `IO-019` | `ptw.req` | 入口 | `inputs/LLPTW/LLPTW.sv:66` | `I/64` | Generated | `io_in_bits_bitmapCheck_ptes_0` | bitmapCheck 负载 | `E-RTL-PORTS` |
| `IO-020` | `ptw.req` | 入口 | `inputs/LLPTW/LLPTW.sv:67` | `I/64` | Generated | `io_in_bits_bitmapCheck_ptes_1` | bitmapCheck 负载 | `E-RTL-PORTS` |
| `IO-021` | `ptw.req` | 入口 | `inputs/LLPTW/LLPTW.sv:68` | `I/64` | Generated | `io_in_bits_bitmapCheck_ptes_2` | bitmapCheck 负载 | `E-RTL-PORTS` |
| `IO-022` | `ptw.req` | 入口 | `inputs/LLPTW/LLPTW.sv:69` | `I/64` | Generated | `io_in_bits_bitmapCheck_ptes_3` | bitmapCheck 负载 | `E-RTL-PORTS` |
| `IO-023` | `ptw.req` | 入口 | `inputs/LLPTW/LLPTW.sv:70` | `I/64` | Generated | `io_in_bits_bitmapCheck_ptes_4` | bitmapCheck 负载 | `E-RTL-PORTS` |
| `IO-024` | `ptw.req` | 入口 | `inputs/LLPTW/LLPTW.sv:71` | `I/64` | Generated | `io_in_bits_bitmapCheck_ptes_5` | bitmapCheck 负载 | `E-RTL-PORTS` |
| `IO-025` | `ptw.req` | 入口 | `inputs/LLPTW/LLPTW.sv:72` | `I/64` | Generated | `io_in_bits_bitmapCheck_ptes_6` | bitmapCheck 负载 | `E-RTL-PORTS` |
| `IO-026` | `ptw.req` | 入口 | `inputs/LLPTW/LLPTW.sv:73` | `I/64` | Generated | `io_in_bits_bitmapCheck_ptes_7` | bitmapCheck 负载 | `E-RTL-PORTS` |
| `IO-027` | `ptw.req` | 入口 | `inputs/LLPTW/LLPTW.sv:74` | `I/1` | Generated | `io_in_bits_bitmapCheck_cfs_0` | bitmapCheck 负载 | `E-RTL-PORTS` |
| `IO-028` | `ptw.req` | 入口 | `inputs/LLPTW/LLPTW.sv:75` | `I/1` | Generated | `io_in_bits_bitmapCheck_cfs_1` | bitmapCheck 负载 | `E-RTL-PORTS` |
| `IO-029` | `ptw.req` | 入口 | `inputs/LLPTW/LLPTW.sv:76` | `I/1` | Generated | `io_in_bits_bitmapCheck_cfs_2` | bitmapCheck 负载 | `E-RTL-PORTS` |
| `IO-030` | `ptw.req` | 入口 | `inputs/LLPTW/LLPTW.sv:77` | `I/1` | Generated | `io_in_bits_bitmapCheck_cfs_3` | bitmapCheck 负载 | `E-RTL-PORTS` |
| `IO-031` | `ptw.req` | 入口 | `inputs/LLPTW/LLPTW.sv:78` | `I/1` | Generated | `io_in_bits_bitmapCheck_cfs_4` | bitmapCheck 负载 | `E-RTL-PORTS` |
| `IO-032` | `ptw.req` | 入口 | `inputs/LLPTW/LLPTW.sv:79` | `I/1` | Generated | `io_in_bits_bitmapCheck_cfs_5` | bitmapCheck 负载 | `E-RTL-PORTS` |
| `IO-033` | `ptw.req` | 入口 | `inputs/LLPTW/LLPTW.sv:80` | `I/1` | Generated | `io_in_bits_bitmapCheck_cfs_6` | bitmapCheck 负载 | `E-RTL-PORTS` |
| `IO-034` | `ptw.req` | 入口 | `inputs/LLPTW/LLPTW.sv:81` | `I/1` | Generated | `io_in_bits_bitmapCheck_cfs_7` | bitmapCheck 负载 | `E-RTL-PORTS` |
| `IO-035` | `ptw.req` | 入口 | `inputs/LLPTW/LLPTW.sv:82` | `I/4` | Generated | `io_in_bits_bitmapCheck_hitway` | bitmapCheck 负载 | `E-RTL-PORTS` |
| `IO-036` | `ptw.resp` | 出口 | `inputs/LLPTW/LLPTW.sv:83` | `I/1` | Generated | `io_out_ready` | ready/valid 握手 | `E-RTL-PORTS` |
| `IO-037` | `ptw.resp` | 出口 | `inputs/LLPTW/LLPTW.sv:84` | `O/1` | Generated | `io_out_valid` | ready/valid 握手 | `E-RTL-PORTS` |
| `IO-038` | `ptw.resp` | 出口 | `inputs/LLPTW/LLPTW.sv:85` | `O/38` | Generated | `io_out_bits_req_info_vpn` | 结果负载 | `E-RTL-PORTS` |
| `IO-039` | `ptw.resp` | 出口 | `inputs/LLPTW/LLPTW.sv:86` | `O/2` | Generated | `io_out_bits_req_info_s2xlate` | 结果负载 | `E-RTL-PORTS` |
| `IO-040` | `ptw.resp` | 出口 | `inputs/LLPTW/LLPTW.sv:87` | `O/2` | Generated | `io_out_bits_req_info_source` | 结果负载 | `E-RTL-PORTS` |
| `IO-041` | `ptw.resp` | 出口 | `inputs/LLPTW/LLPTW.sv:88` | `O/4` | Generated | `io_out_bits_id` | 结果标识 | `E-RTL-PORTS` |
| `IO-042` | `ptw.resp` | 出口 | `inputs/LLPTW/LLPTW.sv:89` | `O/38` | Generated | `io_out_bits_h_resp_entry_tag` | 结果负载 | `E-RTL-PORTS` |
| `IO-043` | `ptw.resp` | 出口 | `inputs/LLPTW/LLPTW.sv:90` | `O/14` | Generated | `io_out_bits_h_resp_entry_vmid` | 结果负载 | `E-RTL-PORTS` |
| `IO-044` | `ptw.resp` | 出口 | `inputs/LLPTW/LLPTW.sv:91` | `O/1` | Generated | `io_out_bits_h_resp_entry_n` | 结果负载 | `E-RTL-PORTS` |
| `IO-045` | `ptw.resp` | 出口 | `inputs/LLPTW/LLPTW.sv:92` | `O/2` | Generated | `io_out_bits_h_resp_entry_pbmt` | 结果负载 | `E-RTL-PORTS` |
| `IO-046` | `ptw.resp` | 出口 | `inputs/LLPTW/LLPTW.sv:93` | `O/38` | Generated | `io_out_bits_h_resp_entry_ppn` | 结果负载 | `E-RTL-PORTS` |
| `IO-047` | `ptw.resp` | 出口 | `inputs/LLPTW/LLPTW.sv:94` | `O/1` | Generated | `io_out_bits_h_resp_entry_perm_d` | 结果负载 | `E-RTL-PORTS` |
| `IO-048` | `ptw.resp` | 出口 | `inputs/LLPTW/LLPTW.sv:95` | `O/1` | Generated | `io_out_bits_h_resp_entry_perm_a` | 结果负载 | `E-RTL-PORTS` |
| `IO-049` | `ptw.resp` | 出口 | `inputs/LLPTW/LLPTW.sv:96` | `O/1` | Generated | `io_out_bits_h_resp_entry_perm_x` | 结果负载 | `E-RTL-PORTS` |
| `IO-050` | `ptw.resp` | 出口 | `inputs/LLPTW/LLPTW.sv:97` | `O/1` | Generated | `io_out_bits_h_resp_entry_perm_w` | 结果负载 | `E-RTL-PORTS` |
| `IO-051` | `ptw.resp` | 出口 | `inputs/LLPTW/LLPTW.sv:98` | `O/1` | Generated | `io_out_bits_h_resp_entry_perm_r` | 结果负载 | `E-RTL-PORTS` |
| `IO-052` | `ptw.resp` | 出口 | `inputs/LLPTW/LLPTW.sv:99` | `O/2` | Generated | `io_out_bits_h_resp_entry_level` | 结果负载 | `E-RTL-PORTS` |
| `IO-053` | `ptw.resp` | 出口 | `inputs/LLPTW/LLPTW.sv:100` | `O/1` | Generated | `io_out_bits_h_resp_gpf` | 结果负载 | `E-RTL-PORTS` |
| `IO-054` | `ptw.resp` | 出口 | `inputs/LLPTW/LLPTW.sv:101` | `O/1` | Generated | `io_out_bits_h_resp_gaf` | 结果负载 | `E-RTL-PORTS` |
| `IO-055` | `ptw.resp` | 出口 | `inputs/LLPTW/LLPTW.sv:102` | `O/1` | Generated | `io_out_bits_first_s2xlate_fault` | 结果负载 | `E-RTL-PORTS` |
| `IO-056` | `ptw.resp` | 出口 | `inputs/LLPTW/LLPTW.sv:103` | `O/1` | Generated | `io_out_bits_af` | 结果负载 | `E-RTL-PORTS` |
| `IO-057` | `ptw.resp` | 出口 | `inputs/LLPTW/LLPTW.sv:104` | `O/1` | Generated | `io_out_bits_bitmapCheck_jmp_bitmap_check` | bitmapCheck 结果 | `E-RTL-PORTS` |
| `IO-058` | `ptw.resp` | 出口 | `inputs/LLPTW/LLPTW.sv:105` | `O/64` | Generated | `io_out_bits_bitmapCheck_ptes_0` | bitmapCheck 结果 | `E-RTL-PORTS` |
| `IO-059` | `ptw.resp` | 出口 | `inputs/LLPTW/LLPTW.sv:106` | `O/64` | Generated | `io_out_bits_bitmapCheck_ptes_1` | bitmapCheck 结果 | `E-RTL-PORTS` |
| `IO-060` | `ptw.resp` | 出口 | `inputs/LLPTW/LLPTW.sv:107` | `O/64` | Generated | `io_out_bits_bitmapCheck_ptes_2` | bitmapCheck 结果 | `E-RTL-PORTS` |
| `IO-061` | `ptw.resp` | 出口 | `inputs/LLPTW/LLPTW.sv:108` | `O/64` | Generated | `io_out_bits_bitmapCheck_ptes_3` | bitmapCheck 结果 | `E-RTL-PORTS` |
| `IO-062` | `ptw.resp` | 出口 | `inputs/LLPTW/LLPTW.sv:109` | `O/64` | Generated | `io_out_bits_bitmapCheck_ptes_4` | bitmapCheck 结果 | `E-RTL-PORTS` |
| `IO-063` | `ptw.resp` | 出口 | `inputs/LLPTW/LLPTW.sv:110` | `O/64` | Generated | `io_out_bits_bitmapCheck_ptes_5` | bitmapCheck 结果 | `E-RTL-PORTS` |
| `IO-064` | `ptw.resp` | 出口 | `inputs/LLPTW/LLPTW.sv:111` | `O/64` | Generated | `io_out_bits_bitmapCheck_ptes_6` | bitmapCheck 结果 | `E-RTL-PORTS` |
| `IO-065` | `ptw.resp` | 出口 | `inputs/LLPTW/LLPTW.sv:112` | `O/64` | Generated | `io_out_bits_bitmapCheck_ptes_7` | bitmapCheck 结果 | `E-RTL-PORTS` |
| `IO-066` | `ptw.resp` | 出口 | `inputs/LLPTW/LLPTW.sv:113` | `O/1` | Generated | `io_out_bits_bitmapCheck_cfs_0` | bitmapCheck 结果 | `E-RTL-PORTS` |
| `IO-067` | `ptw.resp` | 出口 | `inputs/LLPTW/LLPTW.sv:114` | `O/1` | Generated | `io_out_bits_bitmapCheck_cfs_1` | bitmapCheck 结果 | `E-RTL-PORTS` |
| `IO-068` | `ptw.resp` | 出口 | `inputs/LLPTW/LLPTW.sv:115` | `O/1` | Generated | `io_out_bits_bitmapCheck_cfs_2` | bitmapCheck 结果 | `E-RTL-PORTS` |
| `IO-069` | `ptw.resp` | 出口 | `inputs/LLPTW/LLPTW.sv:116` | `O/1` | Generated | `io_out_bits_bitmapCheck_cfs_3` | bitmapCheck 结果 | `E-RTL-PORTS` |
| `IO-070` | `ptw.resp` | 出口 | `inputs/LLPTW/LLPTW.sv:117` | `O/1` | Generated | `io_out_bits_bitmapCheck_cfs_4` | bitmapCheck 结果 | `E-RTL-PORTS` |
| `IO-071` | `ptw.resp` | 出口 | `inputs/LLPTW/LLPTW.sv:118` | `O/1` | Generated | `io_out_bits_bitmapCheck_cfs_5` | bitmapCheck 结果 | `E-RTL-PORTS` |
| `IO-072` | `ptw.resp` | 出口 | `inputs/LLPTW/LLPTW.sv:119` | `O/1` | Generated | `io_out_bits_bitmapCheck_cfs_6` | bitmapCheck 结果 | `E-RTL-PORTS` |
| `IO-073` | `ptw.resp` | 出口 | `inputs/LLPTW/LLPTW.sv:120` | `O/1` | Generated | `io_out_bits_bitmapCheck_cfs_7` | bitmapCheck 结果 | `E-RTL-PORTS` |
| `IO-074` | `mem.req` | 内存请求 | `inputs/LLPTW/LLPTW.sv:121` | `I/1` | Generated | `io_mem_req_ready` | ready/valid 读请求 | `E-RTL-PORTS` |
| `IO-075` | `mem.req` | 内存请求 | `inputs/LLPTW/LLPTW.sv:122` | `O/1` | Generated | `io_mem_req_valid` | ready/valid 读请求 | `E-RTL-PORTS` |
| `IO-076` | `mem.req` | 内存请求 | `inputs/LLPTW/LLPTW.sv:123` | `O/48` | Generated | `io_mem_req_bits_addr` | 请求负载 | `E-RTL-PORTS` |
| `IO-077` | `mem.req` | 内存请求 | `inputs/LLPTW/LLPTW.sv:124` | `O/4` | Generated | `io_mem_req_bits_id` | 请求标识 | `E-RTL-PORTS` |
| `IO-078` | `mem.resp` | 内存响应 | `inputs/LLPTW/LLPTW.sv:125` | `I/1` | Generated | `io_mem_resp_valid` | valid/id 响应 | `E-RTL-PORTS` |
| `IO-079` | `mem.resp` | 内存响应 | `inputs/LLPTW/LLPTW.sv:126` | `I/3` | Generated | `io_mem_resp_bits_id` | 响应标识 | `E-RTL-PORTS` |
| `IO-080` | `mem.resp` | 内存响应 | `inputs/LLPTW/LLPTW.sv:127` | `I/512` | Generated | `io_mem_resp_bits_value` | 响应负载 | `E-RTL-PORTS` |
| `IO-081` | `mem.refill` | refill | `inputs/LLPTW/LLPTW.sv:128` | `O/3` | Generated | `io_mem_enq_ptr` | 无握手观测 | `E-RTL-PORTS` |
| `IO-082` | `mem.refill` | refill | `inputs/LLPTW/LLPTW.sv:129` | `O/1` | Generated | `io_mem_buffer_it_0` | 无握手观测 | `E-RTL-PORTS` |
| `IO-083` | `mem.refill` | refill | `inputs/LLPTW/LLPTW.sv:130` | `O/1` | Generated | `io_mem_buffer_it_1` | 无握手观测 | `E-RTL-PORTS` |
| `IO-084` | `mem.refill` | refill | `inputs/LLPTW/LLPTW.sv:131` | `O/1` | Generated | `io_mem_buffer_it_2` | 无握手观测 | `E-RTL-PORTS` |
| `IO-085` | `mem.refill` | refill | `inputs/LLPTW/LLPTW.sv:132` | `O/1` | Generated | `io_mem_buffer_it_3` | 无握手观测 | `E-RTL-PORTS` |
| `IO-086` | `mem.refill` | refill | `inputs/LLPTW/LLPTW.sv:133` | `O/1` | Generated | `io_mem_buffer_it_4` | 无握手观测 | `E-RTL-PORTS` |
| `IO-087` | `mem.refill` | refill | `inputs/LLPTW/LLPTW.sv:134` | `O/1` | Generated | `io_mem_buffer_it_5` | 无握手观测 | `E-RTL-PORTS` |
| `IO-088` | `mem.refill` | refill | `inputs/LLPTW/LLPTW.sv:135` | `O/38` | Generated | `io_mem_refill_vpn` | 无握手观测 | `E-RTL-PORTS` |
| `IO-089` | `mem.refill` | refill | `inputs/LLPTW/LLPTW.sv:136` | `O/2` | Generated | `io_mem_refill_s2xlate` | 无握手观测 | `E-RTL-PORTS` |
| `IO-090` | `mem.refill` | refill | `inputs/LLPTW/LLPTW.sv:137` | `O/2` | Generated | `io_mem_refill_source` | 无握手观测 | `E-RTL-PORTS` |
| `IO-091` | `mem.req` | 内存请求 | `inputs/LLPTW/LLPTW.sv:138` | `I/1` | Generated | `io_mem_req_mask_0` | 静态屏蔽位 | `E-RTL-PORTS` |
| `IO-092` | `mem.req` | 内存请求 | `inputs/LLPTW/LLPTW.sv:139` | `I/1` | Generated | `io_mem_req_mask_1` | 静态屏蔽位 | `E-RTL-PORTS` |
| `IO-093` | `mem.req` | 内存请求 | `inputs/LLPTW/LLPTW.sv:140` | `I/1` | Generated | `io_mem_req_mask_2` | 静态屏蔽位 | `E-RTL-PORTS` |
| `IO-094` | `mem.req` | 内存请求 | `inputs/LLPTW/LLPTW.sv:141` | `I/1` | Generated | `io_mem_req_mask_3` | 静态屏蔽位 | `E-RTL-PORTS` |
| `IO-095` | `mem.req` | 内存请求 | `inputs/LLPTW/LLPTW.sv:142` | `I/1` | Generated | `io_mem_req_mask_4` | 静态屏蔽位 | `E-RTL-PORTS` |
| `IO-096` | `mem.req` | 内存请求 | `inputs/LLPTW/LLPTW.sv:143` | `I/1` | Generated | `io_mem_req_mask_5` | 静态屏蔽位 | `E-RTL-PORTS` |
| `IO-097` | `mem.resp` | 内存响应 | `inputs/LLPTW/LLPTW.sv:144` | `I/1` | Generated | `io_mem_flush_latch_0` | flush 标记 | `E-RTL-PORTS` |
| `IO-098` | `mem.resp` | 内存响应 | `inputs/LLPTW/LLPTW.sv:145` | `I/1` | Generated | `io_mem_flush_latch_1` | flush 标记 | `E-RTL-PORTS` |
| `IO-099` | `mem.resp` | 内存响应 | `inputs/LLPTW/LLPTW.sv:146` | `I/1` | Generated | `io_mem_flush_latch_2` | flush 标记 | `E-RTL-PORTS` |
| `IO-100` | `mem.resp` | 内存响应 | `inputs/LLPTW/LLPTW.sv:147` | `I/1` | Generated | `io_mem_flush_latch_3` | flush 标记 | `E-RTL-PORTS` |
| `IO-101` | `mem.resp` | 内存响应 | `inputs/LLPTW/LLPTW.sv:148` | `I/1` | Generated | `io_mem_flush_latch_4` | flush 标记 | `E-RTL-PORTS` |
| `IO-102` | `mem.resp` | 内存响应 | `inputs/LLPTW/LLPTW.sv:149` | `I/1` | Generated | `io_mem_flush_latch_5` | flush 标记 | `E-RTL-PORTS` |
| `IO-103` | `cache.req` | cache | `inputs/LLPTW/LLPTW.sv:150` | `I/1` | Generated | `io_cache_ready` | ready/valid 通知 | `E-RTL-PORTS` |
| `IO-104` | `cache.req` | cache | `inputs/LLPTW/LLPTW.sv:151` | `O/1` | Generated | `io_cache_valid` | ready/valid 通知 | `E-RTL-PORTS` |
| `IO-105` | `cache.req` | cache | `inputs/LLPTW/LLPTW.sv:152` | `O/38` | Generated | `io_cache_bits_vpn` | 通知负载 | `E-RTL-PORTS` |
| `IO-106` | `cache.req` | cache | `inputs/LLPTW/LLPTW.sv:153` | `O/2` | Generated | `io_cache_bits_s2xlate` | 通知负载 | `E-RTL-PORTS` |
| `IO-107` | `cache.req` | cache | `inputs/LLPTW/LLPTW.sv:154` | `O/2` | Generated | `io_cache_bits_source` | 通知负载 | `E-RTL-PORTS` |
| `IO-108` | `pmp0.req` | PMP0 | `inputs/LLPTW/LLPTW.sv:155` | `O/48` | Generated | `io_pmp_0_req_bits_addr` | 无握手地址广播 | `E-RTL-PORTS` |
| `IO-109` | `pmp0.resp` | PMP0 | `inputs/LLPTW/LLPTW.sv:156` | `I/1` | Generated | `io_pmp_0_resp_ld` | 组合响应 | `E-RTL-PORTS` |
| `IO-110` | `pmp0.resp` | PMP0 | `inputs/LLPTW/LLPTW.sv:157` | `I/1` | Generated | `io_pmp_0_resp_mmio` | 组合响应 | `E-RTL-PORTS` |
| `IO-111` | `pmp1.req` | PMP1 | `inputs/LLPTW/LLPTW.sv:158` | `O/48` | Generated | `io_pmp_1_req_bits_addr` | 无握手地址广播 | `E-RTL-PORTS` |
| `IO-112` | `pmp1.resp` | PMP1 | `inputs/LLPTW/LLPTW.sv:159` | `I/1` | Generated | `io_pmp_1_resp_ld` | 组合响应 | `E-RTL-PORTS` |
| `IO-113` | `pmp1.resp` | PMP1 | `inputs/LLPTW/LLPTW.sv:160` | `I/1` | Generated | `io_pmp_1_resp_mmio` | 组合响应 | `E-RTL-PORTS` |
| `IO-114` | `hptw.req` | HPTW 请求 | `inputs/LLPTW/LLPTW.sv:161` | `I/1` | Generated | `io_hptw_req_ready` | ready/valid | `E-RTL-PORTS` |
| `IO-115` | `hptw.req` | HPTW 请求 | `inputs/LLPTW/LLPTW.sv:162` | `O/1` | Generated | `io_hptw_req_valid` | ready/valid | `E-RTL-PORTS` |
| `IO-116` | `hptw.req` | HPTW 请求 | `inputs/LLPTW/LLPTW.sv:163` | `O/2` | Generated | `io_hptw_req_bits_source` | 请求负载 | `E-RTL-PORTS` |
| `IO-117` | `hptw.req` | HPTW 请求 | `inputs/LLPTW/LLPTW.sv:164` | `O/3` | Generated | `io_hptw_req_bits_id` | 请求标识 | `E-RTL-PORTS` |
| `IO-118` | `hptw.req` | HPTW 请求 | `inputs/LLPTW/LLPTW.sv:165` | `O/44` | Generated | `io_hptw_req_bits_gvpn` | 请求负载 | `E-RTL-PORTS` |
| `IO-119` | `hptw.resp` | HPTW 响应 | `inputs/LLPTW/LLPTW.sv:166` | `I/1` | Generated | `io_hptw_resp_valid` | valid/id 响应 | `E-RTL-PORTS` |
| `IO-120` | `hptw.resp` | HPTW 响应 | `inputs/LLPTW/LLPTW.sv:167` | `I/3` | Generated | `io_hptw_resp_bits_id` | 响应标识 | `E-RTL-PORTS` |
| `IO-121` | `hptw.resp` | HPTW 响应 | `inputs/LLPTW/LLPTW.sv:168` | `I/38` | Generated | `io_hptw_resp_bits_h_resp_entry_tag` | 响应负载 | `E-RTL-PORTS` |
| `IO-122` | `hptw.resp` | HPTW 响应 | `inputs/LLPTW/LLPTW.sv:169` | `I/14` | Generated | `io_hptw_resp_bits_h_resp_entry_vmid` | 响应负载 | `E-RTL-PORTS` |
| `IO-123` | `hptw.resp` | HPTW 响应 | `inputs/LLPTW/LLPTW.sv:170` | `I/1` | Generated | `io_hptw_resp_bits_h_resp_entry_n` | 响应负载 | `E-RTL-PORTS` |
| `IO-124` | `hptw.resp` | HPTW 响应 | `inputs/LLPTW/LLPTW.sv:171` | `I/2` | Generated | `io_hptw_resp_bits_h_resp_entry_pbmt` | 响应负载 | `E-RTL-PORTS` |
| `IO-125` | `hptw.resp` | HPTW 响应 | `inputs/LLPTW/LLPTW.sv:172` | `I/38` | Generated | `io_hptw_resp_bits_h_resp_entry_ppn` | 响应负载 | `E-RTL-PORTS` |
| `IO-126` | `hptw.resp` | HPTW 响应 | `inputs/LLPTW/LLPTW.sv:173` | `I/1` | Generated | `io_hptw_resp_bits_h_resp_entry_perm_d` | 响应负载 | `E-RTL-PORTS` |
| `IO-127` | `hptw.resp` | HPTW 响应 | `inputs/LLPTW/LLPTW.sv:174` | `I/1` | Generated | `io_hptw_resp_bits_h_resp_entry_perm_a` | 响应负载 | `E-RTL-PORTS` |
| `IO-128` | `hptw.resp` | HPTW 响应 | `inputs/LLPTW/LLPTW.sv:175` | `I/1` | Generated | `io_hptw_resp_bits_h_resp_entry_perm_x` | 响应负载 | `E-RTL-PORTS` |
| `IO-129` | `hptw.resp` | HPTW 响应 | `inputs/LLPTW/LLPTW.sv:176` | `I/1` | Generated | `io_hptw_resp_bits_h_resp_entry_perm_w` | 响应负载 | `E-RTL-PORTS` |
| `IO-130` | `hptw.resp` | HPTW 响应 | `inputs/LLPTW/LLPTW.sv:177` | `I/1` | Generated | `io_hptw_resp_bits_h_resp_entry_perm_r` | 响应负载 | `E-RTL-PORTS` |
| `IO-131` | `hptw.resp` | HPTW 响应 | `inputs/LLPTW/LLPTW.sv:178` | `I/2` | Generated | `io_hptw_resp_bits_h_resp_entry_level` | 响应负载 | `E-RTL-PORTS` |
| `IO-132` | `hptw.resp` | HPTW 响应 | `inputs/LLPTW/LLPTW.sv:179` | `I/1` | Generated | `io_hptw_resp_bits_h_resp_gpf` | 响应负载 | `E-RTL-PORTS` |
| `IO-133` | `hptw.resp` | HPTW 响应 | `inputs/LLPTW/LLPTW.sv:180` | `I/1` | Generated | `io_hptw_resp_bits_h_resp_gaf` | 响应负载 | `E-RTL-PORTS` |
| `IO-134` | `bitmap.req` | 位图请求 | `inputs/LLPTW/LLPTW.sv:181` | `I/1` | Generated | `io_bitmap_req_ready` | ready/valid | `E-RTL-PORTS` |
| `IO-135` | `bitmap.req` | 位图请求 | `inputs/LLPTW/LLPTW.sv:182` | `O/1` | Generated | `io_bitmap_req_valid` | ready/valid | `E-RTL-PORTS` |
| `IO-136` | `bitmap.req` | 位图请求 | `inputs/LLPTW/LLPTW.sv:183` | `O/36` | Generated | `io_bitmap_req_bits_bmppn` | 请求负载 | `E-RTL-PORTS` |
| `IO-137` | `bitmap.req` | 位图请求 | `inputs/LLPTW/LLPTW.sv:184` | `O/3` | Generated | `io_bitmap_req_bits_id` | 请求标识 | `E-RTL-PORTS` |
| `IO-138` | `bitmap.req` | 位图请求 | `inputs/LLPTW/LLPTW.sv:185` | `O/38` | Generated | `io_bitmap_req_bits_vpn` | 请求负载 | `E-RTL-PORTS` |
| `IO-139` | `bitmap.req` | 位图请求 | `inputs/LLPTW/LLPTW.sv:186` | `O/4` | Generated | `io_bitmap_req_bits_way_info` | 请求负载 | `E-RTL-PORTS` |
| `IO-140` | `bitmap.req` | 位图请求 | `inputs/LLPTW/LLPTW.sv:187` | `O/2` | Generated | `io_bitmap_req_bits_s2xlate` | 请求负载 | `E-RTL-PORTS` |
| `IO-141` | `bitmap.req` | 位图请求 | `inputs/LLPTW/LLPTW.sv:188` | `O/1` | Generated | `io_bitmap_req_bits_n` | 请求负载 | `E-RTL-PORTS` |
| `IO-142` | `bitmap.resp` | 位图响应 | `inputs/LLPTW/LLPTW.sv:189` | `O/1` | Generated | `io_bitmap_resp_ready` | DUT 给出 ready | `E-RTL-PORTS` |
| `IO-143` | `bitmap.resp` | 位图响应 | `inputs/LLPTW/LLPTW.sv:190` | `I/1` | Generated | `io_bitmap_resp_valid` | valid/id 响应 | `E-RTL-PORTS` |
| `IO-144` | `bitmap.resp` | 位图响应 | `inputs/LLPTW/LLPTW.sv:191` | `I/1` | Generated | `io_bitmap_resp_bits_cf` | 响应负载 | `E-RTL-PORTS` |
| `IO-145` | `bitmap.resp` | 位图响应 | `inputs/LLPTW/LLPTW.sv:192` | `I/1` | Generated | `io_bitmap_resp_bits_cfs_0` | 响应负载 | `E-RTL-PORTS` |
| `IO-146` | `bitmap.resp` | 位图响应 | `inputs/LLPTW/LLPTW.sv:193` | `I/1` | Generated | `io_bitmap_resp_bits_cfs_1` | 响应负载 | `E-RTL-PORTS` |
| `IO-147` | `bitmap.resp` | 位图响应 | `inputs/LLPTW/LLPTW.sv:194` | `I/1` | Generated | `io_bitmap_resp_bits_cfs_2` | 响应负载 | `E-RTL-PORTS` |
| `IO-148` | `bitmap.resp` | 位图响应 | `inputs/LLPTW/LLPTW.sv:195` | `I/1` | Generated | `io_bitmap_resp_bits_cfs_3` | 响应负载 | `E-RTL-PORTS` |
| `IO-149` | `bitmap.resp` | 位图响应 | `inputs/LLPTW/LLPTW.sv:196` | `I/1` | Generated | `io_bitmap_resp_bits_cfs_4` | 响应负载 | `E-RTL-PORTS` |
| `IO-150` | `bitmap.resp` | 位图响应 | `inputs/LLPTW/LLPTW.sv:197` | `I/1` | Generated | `io_bitmap_resp_bits_cfs_5` | 响应负载 | `E-RTL-PORTS` |
| `IO-151` | `bitmap.resp` | 位图响应 | `inputs/LLPTW/LLPTW.sv:198` | `I/1` | Generated | `io_bitmap_resp_bits_cfs_6` | 响应负载 | `E-RTL-PORTS` |
| `IO-152` | `bitmap.resp` | 位图响应 | `inputs/LLPTW/LLPTW.sv:199` | `I/1` | Generated | `io_bitmap_resp_bits_cfs_7` | 响应负载 | `E-RTL-PORTS` |
| `IO-153` | `bitmap.resp` | 位图响应 | `inputs/LLPTW/LLPTW.sv:200` | `I/3` | Generated | `io_bitmap_resp_bits_id` | 响应标识 | `E-RTL-PORTS` |
| `IO-154` | `l0.way` | L0 | `inputs/LLPTW/LLPTW.sv:201` | `I/4` | Generated | `io_l0_way_info` | 伴随数据 | `E-RTL-PORTS` |
| `IO-155` | `perf` | 性能 | `inputs/LLPTW/LLPTW.sv:202` | `O/6` | Generated | `io_perf_0_value` | 无握手观测 | `E-RTL-PORTS` |
| `IO-156` | `perf` | 性能 | `inputs/LLPTW/LLPTW.sv:203` | `O/6` | Generated | `io_perf_1_value` | 无握手观测 | `E-RTL-PORTS` |
| `IO-157` | `perf` | 性能 | `inputs/LLPTW/LLPTW.sv:204` | `O/6` | Generated | `io_perf_2_value` | 无握手观测 | `E-RTL-PORTS` |
| `IO-158` | `perf` | 性能 | `inputs/LLPTW/LLPTW.sv:205` | `O/6` | Generated | `io_perf_3_value` | 无握手观测 | `E-RTL-PORTS` |

端口表覆盖 `ports.csv` 全部 159 个端口（86 输入、73 输出、0 双向），名称、方向与位宽完全一致，无 unpacked 数组维度。所有 ready/valid 接口仅在对应 `valid & ready` 时完成一次事务；`mem.resp`/`hptw.resp`/`bitmap.resp`/PMP 响应为无 ready 的输入，须由外部合法产生。

## 附录 B：参数、编码、状态与复位

### 参数与配置

| 参数 ID | 参数 / 派生常量 | 配置值 | 约束或裁剪 | 证据 |
| --- | --- | --- | --- | --- |
| `PARAM-01` | 在途记录槽数量 | `6` | 固定；无可覆盖参数 | `E-RTL-01` |
| `PARAM-02` | `req_info_vpn` 位宽 | `38` | 固定端口宽度 | `E-RTL-PORTS` |
| `PARAM-03` | `ppn` 位宽 | `44` | 固定端口宽度 | `E-RTL-PORTS` |
| `PARAM-04` | 内存响应值宽度 | `512` | 8×64 位页表项打包 | `E-RTL-PORTS` |
| `PARAM-05` | G-stage 模式取值 | `8`、`9` | 仅这两个取值参与超页级判定 | `E-CSR-01` |
| `PARAM-06` | 两级翻译标志 | `s2xlate` 全 1 | 决定走 HPTW 与地址高段改写 | `E-MEMREQ-01` |

`parameters` 为空，`defines` 为空，无编译期裁剪；行为差异全部来自运行期 CSR 与请求字段。

### 编码、状态与复位

| 状态/编码 ID | 名称或编码 | 进入条件 | 退出条件 | reset 值 / 复位行为 | 证据 |
| --- | --- | --- | --- | --- | --- |

本 DUT 没有自定义的公开输出状态或状态编码；`s2xlate`、`pbmt`、`perm_*` 为外部协议透传字段，`io_out_bits_id` 为记录槽编号而非状态机编码。因此本表不适用，依据 `E-OUT-01`、`E-RTL-01`。`control.reset` 为异步高有效，复位把全部记录槽与内部寄存器清空；复位释放且无在途请求时 `io_in_ready` 为高，其余对外 `valid` 为低。

## 附录 C：范围、文档控制、证据与版本变更

### 范围与文档控制

| 项目 | 内容 |
| --- | --- |
| 使用模板版本 | v6.0.0 |
| DUT / 顶层模块 | `LLPTW` |
| Elaborated RTL 顶层 | `LLPTW` |
| 文档状态 | Draft |
| RTL/source 基线 | `XiangShan@d64eac014d58a0c2e6accb322ab24d4a784815a1722a52d4bdd7bcd0d27cf556`（`source.json`），manifest `source_baseline d64eac014d58a0c2e6accb322ab24d4a784815a1722a52d4bdd7bcd0d27cf556` |
| 适用配置 | `Generic` |
| RTL 生成状态 | `provided` |
| RTL 证据 | `outputs/evidence/manifest.json`；`rtl_sha256 aa15db28f0e78a7797ec989b38c957034a5e4840d700fd7158155fa4b596b73b`；159 ports |
| Mermaid 图形源码 | `1` |
| 生成日期 | `2026-12-10` |

| 范围或条件 | 裁定 | 理由 / 证据 |
| --- | --- | --- |
| DUT 边界 | `included` | LLPTW 全部 159 端口与内部记录槽、仲裁逻辑 |
| 相关模块源码（支撑正文的） | `RRArbiterInit_1`、`TwoLevelRRArbiter`、`FastArbiter`、`Arbiter2_LLPTW_Anon` | `E-REL-D4EB0529ACC3`、`E-REL-ABF7984ACED5`、`E-REL-A9D06F7C1C8E`、`E-REL-CD25EB4636D3` |
| 未覆盖验证 | 仿真、综合、形式化、覆盖率 | `OPEN-SIM-01`、`OPEN-EDA-01`、`OPEN-FORMAL-01` |
| 特性门控 | `applied` | 位图/阶段页错误由运行期 CSR（`E-CSR-01`、`E-CSR-02`）门控 |

### 证据与版本变更

| Evidence ID | 类型 | 来源位置 | Commit / 配置 | 支持内容 |
| --- | --- | --- | --- | --- |
| `E-RTL-01` | RTL/ports | `outputs/evidence/LLPTW.sv:46-206` | `e716c765/Generic` | 模块端口与顶层接口 |
| `E-RTL-PORTS` | RTL/ports | `outputs/evidence/ports.csv:2-160` | `e716c765/Generic` | 159 端口精确方向/位宽 |
| `E-ACCEPT-01` | RTL | `outputs/evidence/LLPTW.sv:546-557` | `e716c765/Generic` | 入口 ready 与入队/出队指针 |
| `E-ACCEPT-02` | RTL | `outputs/evidence/LLPTW.sv:2062-2080` | `e716c765/Generic` | 接受时写入记录槽请求信息与 PPN |
| `E-PMP-01` | RTL | `outputs/evidence/LLPTW.sv:1309-1324` | `e716c765/Generic` | PMP 响应归并访问故障 |
| `E-PMP-02` | RTL | `outputs/evidence/LLPTW.sv:3552-3564` | `e716c765/Generic` | pmp 地址与 hpaddr 寄存 |
| `E-MEMREQ-01` | RTL | `outputs/evidence/LLPTW.sv:4464-4471` | `e716c765/Generic` | mem 请求 valid/addr/id |
| `E-MEMREQ-02` | RTL | `outputs/evidence/LLPTW.sv:4151-4211` | `e716c765/Generic` | mem_arb 6 选 1 实例与屏蔽 |
| `E-MEMRESP-01` | RTL | `outputs/evidence/LLPTW.sv:1023-1041` | `e716c765/Generic` | 响应匹配与 PTE 提取 |
| `E-MEMRESP-02` | RTL | `outputs/evidence/LLPTW.sv:1152-1189` | `e716c765/Generic` | 阶段页错误与去向选择 |
| `E-HPTWREQ-01` | RTL | `outputs/evidence/LLPTW.sv:4409-4425` | `e716c765/Generic` | hptw 2:1 请求选择 |
| `E-HPTWREQ-02` | RTL | `outputs/evidence/LLPTW.sv:4488` | `e716c765/Generic` | hptw_req_valid 由 ready/flush 限定 |
| `E-HPTWRESP-01` | RTL | `outputs/evidence/LLPTW.sv:2109-2136` | `e716c765/Generic` | hptw 响应写入记录槽 |
| `E-HPTWRESP-02` | RTL | `outputs/evidence/LLPTW.sv:1764-1799` | `e716c765/Generic` | G-stage 页错误去向判定 |
| `E-BITMAP-01` | RTL | `outputs/evidence/LLPTW.sv:4361-4407` | `e716c765/Generic` | bitmap 两级仲裁实例 |
| `E-BITMAP-02` | RTL | `outputs/evidence/LLPTW.sv:4489-4492` | `e716c765/Generic` | bitmap valid/ready |
| `E-BITMAP-03` | RTL | `outputs/evidence/LLPTW.sv:1537-1562` | `e716c765/Generic` | bitmap 请求/响应匹配 |
| `E-DUP-01` | RTL | `outputs/evidence/LLPTW.sv:967-1031` | `e716c765/Generic` | 重复检测与合并等待标识 |
| `E-OUT-01` | RTL | `outputs/evidence/LLPTW.sv:4426-4463` | `e716c765/Generic` | 结果输出字段与 af 组合 |
| `E-OUT-02` | RTL | `outputs/evidence/LLPTW.sv:553-557` | `e716c765/Generic` | 结果选择 mem_ptr |
| `E-CACHE-01` | RTL | `outputs/evidence/LLPTW.sv:4482-4485` | `e716c765/Generic` | cache 通知字段 |
| `E-CACHE-02` | RTL | `outputs/evidence/LLPTW.sv:932-966` | `e716c765/Generic` | cache valid 与选择 |
| `E-CSR-01` | RTL | `outputs/evidence/LLPTW.sv:1159-1160` | `e716c765/Generic` | hgatp_mode 8/9 判定 |
| `E-CSR-02` | RTL | `outputs/evidence/LLPTW.sv:236-239` | `e716c765/Generic` | bitmap_enable 与 flush 组合 |
| `E-FLUSH-01` | RTL | `outputs/evidence/LLPTW.sv:237-239` | `e716c765/Generic` | flush 源集合 |
| `E-FLUSH-02` | RTL | `outputs/evidence/LLPTW.sv:3225-3272` | `e716c765/Generic` | flush 清空记录槽 |
| `E-PERF-01` | RTL | `outputs/evidence/LLPTW.sv:4493-4496` | `e716c765/Generic` | 性能输出映射 |
| `E-PERF-02` | RTL | `outputs/evidence/LLPTW.sv:3578-3589` | `e716c765/Generic` | 性能计数二级寄存 |
| `E-PP-MEMREQ` | RTL/preprocessed | `outputs/evidence/LLPTW.preprocessed.sv:4638-4645` | `e716c765/Generic` | mem 请求 valid/id 预处理视图赋值 |
| `E-PP-HPTWREQ` | RTL/preprocessed | `outputs/evidence/LLPTW.preprocessed.sv:4662` | `e716c765/Generic` | hptw_req_valid 预处理视图赋值 |
| `E-PP-BITMAP` | RTL/preprocessed | `outputs/evidence/LLPTW.preprocessed.sv:4663-4666` | `e716c765/Generic` | bitmap req valid 与 resp ready 预处理视图 |
| `E-PP-OUT` | RTL/preprocessed | `outputs/evidence/LLPTW.preprocessed.sv:4605-4620` | `e716c765/Generic` | 输出 id/af 预处理视图赋值 |
| `E-PP-CACHE` | RTL/preprocessed | `outputs/evidence/LLPTW.preprocessed.sv:4656-4657` | `e716c765/Generic` | cache valid/vpn 预处理视图赋值 |
| `E-PP-PERF` | RTL/preprocessed | `outputs/evidence/LLPTW.preprocessed.sv:4667-4670` | `e716c765/Generic` | 性能输出预处理视图赋值 |
| `E-REL-D4EB0529ACC3` | Related source | `inputs/LLPTW/RRArbiterInit_1.sv:46-236` | `e716c765/Generic; sha256=7924a8360be6d369d16feade2252a173b79b74d6fedcb6bd306640ac7a83d835` | 6 选 1 轮询仲裁（lastGrant） |
| `E-REL-ABF7984ACED5` | Related source | `inputs/LLPTW/TwoLevelRRArbiter.sv:46-218` | `e716c765/Generic; sha256=2fafc860690dcd8e11135657a28654d633fb7faa0a00c3ddda6b905487d391ed` | 两级 3+3 轮询仲裁 |
| `E-REL-A9D06F7C1C8E` | Related source | `inputs/LLPTW/FastArbiter.sv:46-146` | `e716c765/Generic; sha256=b837cc1b556993210d1f749d04bed63e0bf2c7518130f5963ebb2ba4aa0fc8d4` | 3 输入轮询子仲裁 |
| `E-REL-CD25EB4636D3` | Related source | `inputs/LLPTW/Arbiter2_LLPTW_Anon.sv:2-27` | `e716c765/Generic; sha256=1b4bc93111deae51cb688ecec095f37abe2dac21544d44b678af557d769918e5` | 2:1 优先选择（in0 优先） |

| 版本变更 ID | 变更类型 | 本次变更 | 影响范围 | 依据 |
| --- | --- | --- | --- | --- |
| `CHANGE-01` | Initial | 初始中文设计与检测点文档 | 全部章节 | `E-RTL-01` / `OPEN-*` |

## 附录 D：CK 追溯矩阵

### 功能组与 FC

| FC | 所属 FG | 验证目标 | 关联行为 | Testplan 行 |
| --- | --- | --- | --- | --- |
| `FC-INPUT-CONTRACT` | `FG-API` | 入口/结果/从接口握手与环境假设一致 | `P-ACCEPT` | 1,8 |
| `FC-BEHAVIOR` | `FG-CORE` | 请求经内存/HPTW/位图/合并后产生正确结果 | `P-MEMRESP`、`P-OUT`、`P-DUP`、`P-PMPCHECK`、`P-MEMREQ`、`P-HPTWREQ`、`P-HPTWRESP`、`P-CACHE` | 2,3,5,6,9,11,12,13 |
| `FC-RECOVERY` | `FG-RECOVERY` | flush/reset 丢弃在途并撤销有效输出 | `P-FLUSH` | 4 |
| `FC-CONFIG` | `FG-CONFIG` | 实时 CSR 正确门控位图与阶段页错误 | `P-BITMAP`、`P-CSR`、`P-PERF` | 7,10,14 |

### CK 追溯

| CK | FC | 检查目标 | Style | 属性状态 | Test Case | Coverage | 签核状态 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `CK-API-INPUT` | `FC-INPUT-CONTRACT` | 入口握手与 payload 稳定 | Assume | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-EVENT-RESULT` | `FC-BEHAVIOR` | 结果字段与参考一致 | Seq | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-OUT-HANDSHAKE` | `FC-BEHAVIOR` | 结果 valid 保持至 ready | Assert | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-RECOVERY` | `FC-RECOVERY` | flush/reset 后无残留有效输出 | Seq | Planned | `CASE-RECOVERY` | `COV-RECOVERY` | OPEN |
| `CK-DUP-MERGE` | `FC-BEHAVIOR` | 合并仅产生一次内存读取 | Seq | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-PMP-FAULT` | `FC-BEHAVIOR` | 访问故障置 `af` 且跳过读取 | Seq | Planned | `CASE-BOUNDARY` | `COV-BOUNDARY` | OPEN |
| `CK-BITMAP-CFG` | `FC-CONFIG` | 位图请求受 BME/CMODE 门控 | Seq | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-BACKPRESSURE` | `FC-INPUT-CONTRACT` | 满槽时 `io_in_ready` 为低 | Assert | Planned | `CASE-BOUNDARY` | `COV-BOUNDARY` | OPEN |
| `CK-COVER-BOUNDARY` | `FC-BEHAVIOR` | 边界组合可达 | Cover | Planned | `CASE-BOUNDARY` | `COV-BOUNDARY` | OPEN |
| `CK-PERF-OBS` | `FC-CONFIG` | 性能事件可达 | Cover | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-HPTW-REQ` | `FC-BEHAVIOR` | HPTW 请求握手不悬空 | Assert | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-HPTW-RESP` | `FC-BEHAVIOR` | HPTW 响应写回正确 | Seq | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-CACHE` | `FC-BEHAVIOR` | cache 通知保持至 ready | Assert | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-CSR` | `FC-CONFIG` | CSR 配置实时生效 | Seq | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |

## 附录 E：场景视角 Test Case

### CASE-NORMAL：单请求正常翻译

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| 下级 PTW、DUT、存储/HPTW | 至少一个空闲记录槽，无 flush | `ptw.req` 合法请求 | `ptw.resp` 返回翻译结果 | `FC-INPUT-CONTRACT`, `FC-BEHAVIOR`, `CK-API-INPUT`, `CK-EVENT-RESULT` |

**参与者与前置条件**：下级 PTW 发起一次合法请求；存储/HPTW 按合法时序返回对应响应。

1. 在 `io_in_valid` 且 `io_in_ready` 时提交请求。
2. DUT 经内存读取（或 HPTW/位图）完成翻译。
3. 观察 `io_out_valid & io_out_ready` 的结果字段。

**验收标准**：结果字段与参考模型一致，`CK-EVENT-RESULT` 通过，`COV-NORMAL` 命中。

### CASE-BOUNDARY：满槽与屏蔽边界

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| 下级 PTW、DUT | 6 个记录槽全部占用；部分 `io_mem_req_mask_i` 置位 | 额外 `ptw.req` 与新响应 | `io_in_ready` 为低；屏蔽槽不发起读取 | `FC-INPUT-CONTRACT`, `FC-BEHAVIOR`, `CK-BACKPRESSURE`, `CK-PMP-FAULT` |

**参与者与前置条件**：填满全部记录槽并置起部分屏蔽位，再施加额外请求与 PMP 故障响应。

1. 占满 6 个记录槽。
2. 置起 `io_mem_req_mask_i` 与 PMP 故障响应。
3. 观察 `io_in_ready` 与结果 `af`。

**验收标准**：满槽时背压不丢请求，屏蔽槽不发内存请求，PMP 故障请求结果 `af` 置位；引用 `P-ACCEPT`、`P-MEMREQ`、`P-PMPCHECK`、`COV-BOUNDARY`。

### CASE-RECOVERY：flush 与复位

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| CSR 控制、DUT、观察者 | 存在多个在途记录槽 | `control.flush` 脉冲或 `control.reset` | 对外 valid 全撤销，在途事务丢弃 | `FC-RECOVERY`, `CK-RECOVERY` |

**参与者与前置条件**：在途请求处于内存读取、HPTW 或位图等待中。

1. 施加 flush 脉冲或复位。
2. 检查 `io_out_valid`、`io_mem_req_valid`、`io_hptw_req_valid`、`io_bitmap_req_valid`、`io_cache_valid`。
3. 释放后发起新请求，观察正常翻译。

**验收标准**：flush/reset 后无残留有效输出或请求，新请求可正常完成；引用 `P-FLUSH`、`CK-RECOVERY`、`COV-RECOVERY`。

<!-- rtl2spec: {"config": "Generic", "date": "2026-12-10", "generation_status": "provided", "module": "LLPTW", "rtl_sha256": "aa15db28f0e78a7797ec989b38c957034a5e4840d700fd7158155fa4b596b73b", "source_baseline": "d64eac014d58a0c2e6accb322ab24d4a784815a1722a52d4bdd7bcd0d27cf556", "template_version": "v6.0.0"} -->
