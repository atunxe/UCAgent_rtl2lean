
# TLB_1 设计与功能检测点文档

> 模板结构版本：v6.0.0

## 文档摘要

**模块职责**

TLB_1 是四请求口（requestor_0..requestor_3）的地址转换旁路缓冲。每个请求口独立提交一个虚拟地址与访问属性，TLB_1 用一份 48 项全相联存储查找一级/二级页表合并结果，输出物理地址、guest 物理地址、页属性（PBMT）、miss 指示和缺页/访存/对齐异常；未命中时向 PTW 发起页表遍历请求，并在 PTW 响应到达的同拍完成旁路，在满足写回条件时回填存储。TLB_1 不负责页表遍历本身、不负责 PMP 判定结果、不产生 CSR 值，也不做指令/数据的流水控制。

**输入与生产者**

- `req0.request` ~ `req3.request`：由前端各访存/取指请求方提供，用于提交虚拟地址、命令类型、hypervisor/HLVX/预取/不翻译属性和 ROB 调试索引。
- `config.csr`：由 CSR 模块提供，用于给出 satp/vsatp/hgatp 模式与 ASID/VMID、特权模式、mxr/sum/vmxr/vsum、virt、fenceVirt、PMM 相关配置。
- `flush.sfence`：由前端提供，用于按地址、ASID、VMID 或全局范围失效 TLB 项。
- `ptw.resp`：由 PTW 提供，用于返回一级/二级页表项、GPF/GAF/PF 标记与 getGpa 响应。
- `recovery.redirect`、`recovery.robPending`：由 ROB/重定向控制提供，用于按 ROB 索引过滤已冲刷请求并判定 GPA 请求的存活。

**输出与消费者**

- `resp0.response` ~ `resp3.response`：由原请求方接收，给出翻译后地址、miss、异常与 PBMT。
- `ptw.req0` ~ `ptw.req3`：由 PTW 接收，给出待遍历 VPN、S2 翻译要求和 getGpa 指示。
- `pmp.req0` ~ `pmp.req3`、`pmp.mode0` ~ `pmp.mode3`：由 PMP 检查逻辑接收，给出物理/不翻译地址、命令与特权模式。
- `replay.req0` ~ `replay.req3`：由原请求方接收，表示当前 miss 无法发出 PTW 请求、需要重放。
- `observe.perf0`、`observe.perf1`：由性能计数器接收，给出翻译请求数与 PTW 请求数统计。

**关键概念**

- **合并查找项**：每个存储项同时保存一级（VS/普通）与二级（G-stage）翻译的 tag、ASID/VMID、权限、PPN 与 PBMT，命中一次即可给出 paddr 与 gpaddr 所需信息。
- **同拍旁路**：PTW 响应在到达当拍即参与命中比较并锁存旁路结果，下一拍与存储结果二选一使用。
- **getGpa 事务**：当命中项的二级权限已经暴露 GPF 时，TLB 发起一次只取 guest 物理地址、不回填存储的 PTW 请求，并保证同一时刻只有一个此类事务在途。
- **两拍控制对齐**：sfence 与 CSR 输入均经两级寄存器延迟后才驱动预检查、查找与失效逻辑。

**关键延迟与容量**

- 典型时延：请求在有效拍被捕获，`respN.response.valid` 在下一拍给出，固定 1 拍；预故障（PMM/规范地址检查）在同一响应拍生效。
- 吞吐与容量：4 个请求口各自每拍可接受一个请求且互不阻塞；每口同一时刻只有一个在途响应；存储容量 48 项，替换为 6 级树形 PLRU。

**验证范围**

覆盖请求捕获与取消、有效地址/PMM 预故障、命中/未命中与地址拼接、权限与异常优先级、PTW 请求生成与 GPA 单事务仲裁、PTW 同拍旁路、回填与替换、sfence/hfence/配置变更失效、复位与重定向过滤。未执行仿真、综合、SVA 编译、formal 与 coverage。

**开放项**

`OPEN-SEM-01`~`OPEN-SEM-04`（大规模组合关系未归约为单一赋值事实）、`OPEN-ENV-01`~`OPEN-ENV-04`（复位与外部协议假设）、`OPEN-VERIFY-01`（未运行验证）。

## 设计概览

### 职责与边界

TLB_1 的边界是从 4 个请求口的虚拟地址提交，到对应响应口的物理/guest 物理地址、页属性、miss 与异常输出，以及向 PTW 的遍历请求。它包含地址预检查（PMM、规范地址、预故障）、48 项全相联查找、权限检查、替换/回填与失效，但不包含 PTW 遍历算法、PMP 最终裁决、CSR 更新和流水线冲刷控制。P-REQ-ACCEPT、P-LOOKUP、E-RTL-02、E-RTL-09。

### 事务模型

1. **产生**：请求方在 `reqN.request.valid` 为 1 的拍给出 vaddr、fullva、cmd、hyperinst/hlvx/isPrefetch/no_translate 与 ROB 索引；无 ready 握手。
2. **接受**：TLB 在 `clock` 上升沿采样该拍输入为已接受事务；`reqN.cancel`（部分请求口为 `reqN.request.kill`）与 valid 同拍出现时取消该事务，不产生响应。
3. **处理**：接受后的下一拍用存储与旁路结果给出 paddr/gpaddr/pbmt/miss/excp；未命中或被 GPF 阻断时当拍发起 PTW 请求。
4. **完成**：请求方以 `respN.response.valid` 为唯一完成指示，在该拍消费全部响应字段；DUT 不等待任何反压。
5. **取消与恢复**：`reqN.cancel`/kill 取消本拍受理或抑制对应 PTW 请求；`recovery.redirect` 按 ROB 索引过滤已冲刷请求的 miss 与重放；`replay.reqN` 要求请求方重新提交；`control.reset` 异步清零有效位与存储有效项。

### 数据与控制通路

| 逻辑接口 | 生产者 / 消费者 | 方向 | 事务阶段 | 有效与背压约束 |
| --- | --- | --- | --- | --- |
| `control.clock` | 测试控制 / DUT | 控制 | 全部 | 上升沿采样 |
| `control.reset` | 测试控制 / DUT | 控制 | 复位 | 异步高有效 |
| `flush.sfence` | 前端 / DUT | 控制 | 取消/恢复 | 单拍脉冲；经 2 拍延迟后失效存储 |
| `config.csr` | CSR / DUT | 控制 | 处理 | 准静态；经 2 拍延迟副本使用 |
| `req0.request` | 请求方 / DUT | 输入 | 产生、接受 | 无 ready；valid 同拍捕获；kill 同拍有效 |
| `req1.request` | 请求方 / DUT | 输入 | 产生、接受 | 无 ready；valid 同拍捕获；kill 同拍有效 |
| `req2.request` | 请求方 / DUT | 输入 | 产生、接受 | 无 ready；valid 同拍捕获；kill 同拍有效 |
| `req3.request` | 请求方 / DUT | 输入 | 产生、接受 | 无 ready；valid 同拍捕获；kill 同拍有效 |
| `resp0.response` | DUT / 请求方 | 输出 | 完成 | 单拍 valid，无背压 |
| `resp1.response` | DUT / 请求方 | 输出 | 完成 | 单拍 valid，无背压 |
| `resp2.response` | DUT / 请求方 | 输出 | 完成 | 单拍 valid，无背压 |
| `resp3.response` | DUT / 请求方 | 输出 | 完成 | 单拍 valid，无背压 |
| `ptw.req0` | DUT / PTW | 输出 | 处理 | 单拍脉冲，无 ready |
| `ptw.req1` | DUT / PTW | 输出 | 处理 | 单拍脉冲，无 ready |
| `ptw.req2` | DUT / PTW | 输出 | 处理 | 单拍脉冲，无 ready |
| `ptw.req3` | DUT / PTW | 输出 | 处理 | 单拍脉冲，无 ready |
| `ptw.resp` | PTW / DUT | 输入 | 完成/处理 | 单拍 valid，无 ready；DUT 同拍采样 |
| `pmp.req0` | DUT / PMP | 输出 | 完成 | 与响应同拍，无握手 |
| `pmp.req1` | DUT / PMP | 输出 | 完成 | 与响应同拍，无握手 |
| `pmp.req2` | DUT / PMP | 输出 | 完成 | 与响应同拍，无握手 |
| `pmp.req3` | DUT / PMP | 输出 | 完成 | 与响应同拍，无握手 |
| `pmp.mode0` | DUT / PMP | 输出 | 完成 | 与响应同拍，无握手 |
| `pmp.mode1` | DUT / PMP | 输出 | 完成 | 与响应同拍，无握手 |
| `pmp.mode2` | DUT / PMP | 输出 | 完成 | 与响应同拍，无握手 |
| `pmp.mode3` | DUT / PMP | 输出 | 完成 | 与响应同拍，无握手 |
| `replay.req0` | DUT / 请求方 | 输出 | 取消/恢复 | 单拍脉冲 |
| `replay.req1` | DUT / 请求方 | 输出 | 取消/恢复 | 单拍脉冲 |
| `replay.req2` | DUT / 请求方 | 输出 | 取消/恢复 | 单拍脉冲 |
| `replay.req3` | DUT / 请求方 | 输出 | 取消/恢复 | 单拍脉冲 |
| `recovery.redirect` | ROB / DUT | 控制 | 取消/恢复 | 单拍；按 ROB 索引比较 |
| `recovery.robPending` | ROB / DUT | 控制 | 接受 | 准静态 ROB 指针 |
| `observe.perf0` | DUT / 观察者 | 输出 | 完成 | 2 拍延迟计数，无握手 |
| `observe.perf1` | DUT / 观察者 | 输出 | 完成 | 2 拍延迟计数，无握手 |

正常路径为请求捕获→预检查→存储/旁路查找→权限检查→响应；未命中路径在同一响应拍发出 PTW 请求；PTW 响应路径在到达拍旁路并可能回填；失效路径经延迟后清除存储项。

### 关键资源与冲突

| 资源 | 类型 / 容量 | 写入 / 产生 | 读取 / 消费 | 冲突 / 优先级 | 观测点 |
| --- | --- | --- | --- | --- | --- |
| 翻译存储 | `entry` / 48 项全相联 | PTW 响应且非 getGpa、无 GPA 在途、无失效/配置变更 | 每拍 4 个请求口同时查找 | 同拍回填项用 refill_mask 屏蔽命中；4 口命中互不排斥 | `respN.response`、`ptw.resp` |
| 替换状态 | `PLRU state` / 47 bit 树 | 任一请求口命中时更新 | 回填时选择 victim | 多口同拍触摸优先级 requestor_3 > 2 > 1 > 0 | `pmp.reqN` 无直接观测；见 E-REL-23A0F6502983 |
| GPA 在途事务 | `entry` / 1 个 VPN+VMID/S2 组合 | getGpa PTW 响应完成或重定向/饱和清除 | 与后续请求 VPN/S2 比较 | 单事务，requestor_3 > 2 > 1 > 0 选择记录 | `ptw.reqN`、`replay.reqN` |
| 旁路结果 | `register` / 每口一组 | PTW 响应到达拍 | 下一拍响应选择 | 请求口独立；与存储结果二选一 | `respN.response` |

### 时序与状态

请求在 `clock` 上升沿被接受；`respN.response.valid` 是接受拍后一拍的有效位（接受且未 kill 才置 1），响应字段由上一拍锁存的存储命中向量、上一拍 PTW 旁路结果与当拍延迟配置共同组合得到。因此稳态吞吐为每口每拍一个请求，无等待反压。sfence 与 CSR 均经 2 级延迟后使用：失效作用于延迟域存储项，配置作用于预检查与访问属性。复位为异步高有效，清除存储有效位、请求有效位、GPA 状态与旁路有效位；延迟寄存器无复位。无公开控制状态机；对外公开的只有响应 valid 与各字段。E-RTL-02、E-RTL-03、E-RTL-07、E-RTL-08。

```mermaid
flowchart LR
    P0[requestor_0] --> RQ[请求捕获]
    P1[requestor_1] --> RQ
    P2[requestor_2] --> RQ
    P3[requestor_3] --> RQ
    CSR[config.csr] --> DLY[2 级延迟]
    SF[flush.sfence] --> DLY
    RQ --> PRE[地址预检查/PMM]
    DLY --> PRE
    PRE --> LK[48 项查找]
    LK --> CK[权限检查]
    DLY --> ST[(翻译存储 + PLRU)]
    RQ --> ST
    ST --> LK
    CK --> RS[响应/异常]
    LK -->|miss| PQ[PTW 请求]
    PQ --> PTW[PTW]
    PTW -->|ptw.resp| BY[同拍旁路]
    BY --> RS
    BY -->|满足条件| ST
    DLY -->|失效| ST
    RD[recovery.redirect] --> RS
```

## 功能行为

### P-REQ-ACCEPT：请求捕获与有效位

四个请求口各自在有效拍把输入事务锁存为在途事务，并在下一拍用锁存有效位驱动响应 valid。该行为决定"入口接受"与"响应有效"的时序边界。

**激励条件**：`reqN.request.valid` 为 1；同拍 `reqN.cancel`（requestor_0..3 的 `bits_kill` 或独立 `req_kill` 端口）可为 0 或 1；`clock` 上升沿采样。

**处理过程**：requestor_0..2 在 valid 拍锁存 vaddr、effectiveVa、cmd/hyperinst/hlvx/isPrefetch、ROB 索引与 virt 快照；requestor_3 额外锁存 frm_mabuf。有效位按 `valid & ~kill` 寄存，payload 锁存不受 kill 影响。

**输出与状态结果**：下一拍 `respN.response.valid` 等于接受拍 `valid & ~kill`；被 kill 的事务该拍 valid 为 0，其余 payload 即使已锁存也不对外呈现。

**时延与顺序**：固定 1 拍；四个请求口独立，可同拍同时接受与完成，互不阻塞。

**边界与恢复**：无 ready/反压，接受即占用该口下一拍响应槽；同一请求口连续每拍提交时，前一笔响应在新一笔接受拍的后一拍给出，响应槽不冲突。复位异步清 `respN.response.valid`。

**配置裁剪**：四个请求口字段集合不同：requestor_0 有 cmd 与 st 类异常；requestor_1/2 无 cmd（恒按 load 处理）；requestor_3 有 cmd 与 frm_mabuf，但无 `resp3` 的 gpaddr/fullva/paddr_1。逻辑接口名与精确端口见附录 A。

**证据**：E-RTL-02、E-RTL-07。

### P-ADDR-PREPARE：有效地址与预故障

在请求接受拍对 vaddr/fullva 做 PMM 指针掩码与规范地址检查，生成有效虚拟地址和三类预故障，随响应拍输出。

**激励条件**：`reqN.request.valid` 与 `checkfullva` 为 1；`config.csr` 的 satp/vsatp/hgatp 模式、特权模式、PMM 配置与 hyperinst/hlvx 决定 premode、pmm 和翻译使能；vaddr/fullva 给定位段触发规范地址越界。

**处理过程**：按 premode 与 pmm 对 fullva 选择符号扩展（bit 56 或 bit 47）或零扩展，得到 effectiveVa；一级使能时比较 Sv39/Sv48 规范范围产生 pf，二级使能且仅二级时按 Sv39x4/Sv48x4 比较高位产生 gpf，翻译未使能且高位非零产生 af。预故障只在该请求真正进入翻译时判定。

**输出与状态结果**：effectiveVa 被锁存为 `respN.response.fullva`（requestor_0..2）并作为请求捕获的 fullva 来源；预故障位在响应拍覆盖存储/权限检查的同类异常，并抑制 miss。

**时延与顺序**：与请求捕获同拍组合计算，响应拍与 valid 同拍生效；PMM 改变会直接改变 effectiveVa 的输出宽度。

**边界与恢复**：`checkfullva=0` 时不做规范检查；pmm 选择 0/1/2/3 分别对应不同扩展方式；预故障优先级高于存储缺失。无单独恢复路径，重定向/取消由 P-REQ-ACCEPT 与本行为共同的 kill 处理覆盖。

**配置裁剪**：PMM 的五个来源（mseccfg/menvcfg/henvcfg/hstatus/senvcfg）按特权/hyperinst/hlvx 选择；无参数可覆盖。

**证据**：E-RTL-03、E-REL-C4946BB640FD。

### P-LOOKUP：存储查找、命中与命中地址

对四个请求口并行查找 48 项存储，给出 hit/miss、paddr、pbmt 和页表层级相关信息。

**激励条件**：请求被接受后的下一拍，查找使用预检查产生的 query_vpn 与 query_s2xlate；同一拍 PTW 响应参与旁路比较；同拍回填的 way 被 refill_mask 屏蔽。

**处理过程**：每项按 s2xlate 相等、ASID/VMID 匹配（或一级全局位）、分级 tag 比较、valididx/pteidx 子页索引、有效位与 refill_mask 联合判定命中；命中项选出 PPN 与权限。物理地址由选中 PPN 拼接 vaddr[11:0]；不翻译请求改用请求携带的 pmp_addr 或 vaddr[47:0]。miss 由"未命中且使能翻译"或"命中但二级 GPF 且不可旁路/未在 GPA 回填"构成。

**输出与状态结果**：`respN.response.paddr_0`（requestor_0..2 另有 paddr_1）为物理地址；`respN.response.pbmt_0` 为翻译使能时的 PBMT；`respN.response.isForVSnonLeafPTE` 指示第二页为非叶/伪 PTE；`respN.response.miss` 在无预故障时为 miss 结果。

**时延与顺序**：查找在请求接受拍完成匹配并锁存命中向量，响应拍输出；存储响应与旁路结果二选一，旁路优先。48 项全相联，无索引别名。

**边界与恢复**：全部 48 项有效且无匹配即 miss；同拍回填的 way 不参与命中；预取请求（isPrefetch）不产生因 GPF 引起的 miss；上一拍重定向命中会阻断 miss。

**配置裁剪**：requestor_3 只有 paddr_0/pbmt_0，无 paddr_1/fullva/gpaddr；requestor_1/2 无 cmd，按 load 权限路径检查。

**证据**：E-RTL-04、E-RTL-09、E-REL-2FB74F83778C。

### P-PERM-CHECK：权限检查与异常生成

在命中结果上按命令类型、特权模式、mxr/sum/vmxr/s2 mxr、页权限与 PBMT 生成缺页、guest 缺页、对齐异常和 hyper 指示。

**激励条件**：响应拍的有效请求、请求锁存的 cmd/hlvx/isHyper、延迟 CSR 模式与延迟 CSR mxr/sum，以及存储或旁路的权限位。

**处理过程**：区分 load/store/instr（cmd[1:0] 与 cmd==3'h5）、S1/S2 有效域；af 同时影响两级并优先；PF 受 isFakePte（无效且无故障位）与 isNonLeaf（无 rwx 且有效）抑制；GPF 仅在 S2 有效且无 AF/PF 时给出；stUpdate/instrUpdate 把"未置 A/D"折算为对应 PF。预故障拍用锁存的预故障位覆盖检查结果，并按 cmd 类型屏蔽不适用异常。

**输出与状态结果**：`respN.response.excp_0_*` 输出对应异常；`respN.response.excp_0_isHyper` 给出 hyper 指示；`respN.response.isForVSnonLeafPTE` 来自第二页检查；`respN.response.miss` 与 `hasGpf` 联动（GPF 命中触发 GPA 事务）。

**时延与顺序**：与 lookup 同拍组合，响应拍输出；同一请求内异常按 af > gpf > pf 的使能关系互斥，伪 PTE/非叶 PTE 优先抑制 PF。

**边界与恢复**：预故障（pf/gpf/af）覆盖存储/检查结果；被 kill 的请求不输出；redirect 不影响已锁存的异常检查，仅影响 miss/PTW 路径。

**配置裁剪**：requestor_0/3 有 gpf_st/pf_st/af_st；requestor_1/2 只输出 load 异常；requestor_3 只输出 *_ld 异常且无 isHyper/vaNeedExt。

**证据**：E-RTL-10、E-RTL-12、E-REL-67A196900A22。

### P-PTW-REQUEST：PTW 请求与 GPA 单事务

miss 或 GPF 命中时向 PTW 发出遍历请求；对需要 guest 物理地址的结果维护一个在途事务，并在冲突时用 replay 通知请求方。

**激励条件**：响应拍该口存在 miss，或命中但 `hasGpf`；该口未被 kill/redirect 过滤；PTW 响应未在本拍完成同一遍历；无同 VPN/S2 的 GPA 事务在途。

**处理过程**：`ptw.reqN.valid` 在响应拍给出（requestor_0..2 额外用上一拍 valid 与 kill 抑制 kill 后的 PTW 请求；requestor_3 不附加该抑制）；VPN 取 vaddr[49:12]，s2xlate 取请求的二级翻译要求，getGpa 取 `hasGpf`。需要 GPA 时记录 VPN/S2/ROB 索引，按 requestor_3>2>1>0 选择；不同 VPN 的 GPA 请求在途时抑制新请求并置 `replay.reqN`；同一个 GPA 请求在 PTW 回 getGpa 响应且命中后清除；9 位饱和计数在条件满足时清零，防止无限重试。

**输出与状态结果**：`ptw.reqN.valid/vpn/s2xlate/getGpa`；`replay.reqN` 单拍脉冲表示 miss 因 PTW 已回或 GPA 冲突而未能发出请求。

**时延与顺序**：与响应 valid 同拍发出，组合依赖当拍 miss/GPA 判定；一次 miss 只发一个 PTW 请求，直到响应到达前不重复发（已回响应抑制）。

**边界与恢复**：redirect 命中该口 ROB 索引时抑制 miss 与 PTW 请求；上一拍重定向也阻断本周期的 miss；GPA 计数饱和强制清除；预取请求不触发 GPF 型 miss。

**配置裁剪**：requestor_0..2 的 PTW 请求受 kill 抑制，requestor_3 仅由 miss 与 GPA 冲突决定；无参数开关。

**证据**：E-RTL-04、E-RTL-05、E-RTL-12。

### P-PTW-BYPASS：PTW 响应同拍旁路

PTW 响应在到达拍立即与各请求口的待查 key 比较，命中时把结果锁存为下一拍可用的旁路结果，并在满足条件时作为回填数据。

**激励条件**：`ptw.resp.valid` 为 1；响应携带 s2xlate、一级/二级 tag、ASID/VMID、级别、n、权限、PPN、ppn_low、valididx/pteidx、PF/AF/GPF/GAF 与 getGpa；同时各请求口锁存的 query_vpn/s2xlate 与 ROB 索引可用。

**处理过程**：对每个请求口按 s1/s2 组合、层级压缩 tag、ASID/VMID（含全局位）、n 位与子页索引比较，判断 PTW 响应是否正好补上该口正在等待的遍历；命中则在本拍锁存旁路 PPN、权限、PBMT、gvpn、s1 level/isLeaf/isFakePte 与命中标志。getGpa 响应不写存储，只更新 GPA 回填寄存器与 gvpn。

**输出与状态结果**：下一拍 `readResult` 在旁路命中时优先使用旁路寄存器而非存储输出；`respN.response` 的 paddr/gpaddr/excp 相应来自旁路；回填数据与旁路数据同一来源。

**时延与顺序**：响应在 valid 拍被无条件采样；旁路结果在下一拍与已在途请求的响应对齐；无 ready，PTW 不能保持重发之外的握手。

**边界与恢复**：同一拍 PTW 响应只与当前锁存的 key 比较一次；若响应与请求 s2xlate 或 tag 不符则不命中；getGpa 响应不产生存储写入；sfence/配置变更拍仍允许旁路，但抑制回填。

**配置裁剪**：requestor_3 只用单页旁路字段（无 isForVSnonLeafPTE），requestor_1/2 用单页权限。

**证据**：E-RTL-06、E-RTL-07、E-RTL-09、E-REL-2FB74F83778C。

### P-REFILL-REPLACE：回填与替换

把非 getGpa 的 PTW 响应写入 48 项存储的 PLRU victim，并在同拍屏蔽该 way 的查找命中，避免读旧值。

**激励条件**：`ptw.resp.valid=1`、`getGpa=0`、无 GPA 事务在途（need_gpa 与 need_gpa_wire 均为 0）、且延迟域无 sfence/ satp_changed/ vsatp_changed/ hgatp_changed/ priv_virt_changed。

**处理过程**：6 级树形 PLRU 根据四个请求口的命中 way 更新状态，多个命中按 requestor_3>2>1>0 合并；回填 way 取当前 PLRU 状态的 victim 索引（6 bit，48 项内）；写入该 way 的 tag/asid/vmid/level/PPN/ppn_low/valididx/pteidx/权限/PBMT/s2 字段，并置有效位；同拍查找用 `refill_mask = 1 << way` 屏蔽该 way。

**输出与状态结果**：存储有效项增加/更新一项；下一次查找可命中新项；PLRU 状态更新；`refill_mask` 只影响同拍查找，不改变存储内容。

**时延与顺序**：写与 PLRU 更新在同一 `clock` 上升沿；victim 使用更新前的 PLRU 状态；同拍 4 口查找与写并行。

**边界与恢复**：48 项满时仍按 victim 覆盖；复位把有效位与 PLRU 状态清 0；失效/配置变更拍抑制写，PTW 响应被丢弃（不回填）；同一拍四口命中时 PLRU 只记最高优先级 way。

**配置裁剪**：容量与 way 数固定为 48/6 bit；无参数覆盖。

**证据**：E-RTL-09、E-REL-23A0F6502983、E-REL-2FB74F83778C。

### P-FLUSH-INVALIDATE：失效与配置变更

按 sfence/hfence 类型与当前 ASID/VMID 失效存储项，并在失效同拍抑制回填。

**激励条件**：延迟 2 拍的 `flush.sfence.valid`；`bits_rs1/rs2/addr/id/hv/hg`；延迟 CSR 的 satp/vsatp/hgatp ASID/VMID、fenceVirt、mbmc BME/CMODE。

**处理过程**：`hg=1` 时按 G-stage 范围失效（rs2 全清，否则按 VMID/id 匹配）；`hv=1` 时按 VS 范围失效（rs2 全清，否则按 ASID/全局位与 VMID 匹配）；普通 sfence 在 fenceVirt 或 BME&~CMODE 时按虚拟化范围失效，否则按 rs2 全清或 rs1 地址+ASID 匹配失效。失效只清除存储有效位/项内容，不回溯已锁存的流水寄存器。

**输出与状态结果**：被选中项下一拍起不再命中；未选中项保持；同拍 `ptw.resp` 不写入存储；已在本拍查找得到的命中仍可在响应拍输出。

**时延与顺序**：由于 sfence 输入经 2 级延迟，失效相对外部 sfence 拍晚 2 拍生效；该延迟与请求捕获/响应流水对齐。

**边界与恢复**：rs2=1 全清；rs1 地址比较使用层级压缩 tag 与子页索引；ASID/VMID 匹配含全局位；复位优先于失效。

**配置裁剪**：失效粒度由 hv/hg/fenceVirt/BME/CMODE 选择；无参数覆盖。

**证据**：E-REL-1B87BFA6E26B、E-REL-2FB74F83778C、E-REL-113D35DB71F3。

### P-RESPONSE-EGRESS：响应、PMP 与性能输出

在响应拍给出完整地址/异常结果，并同步驱动 PMP 请求与重放/性能输出。

**激励条件**：上一拍接受且未 kill 的请求；PMP 输出还受 no_translate 锁存值与 hlvx/cmd/isPrefetch/hyper 影响；性能计数由上一拍翻译请求与当拍 PTW 请求驱动。

**处理过程**：`respN.response.valid` 取锁存有效位；paddr_0 取查找结果或不翻译地址，paddr_1 取第二页 PPN 拼接；gpaddr_0 在 GPF 时按 S2-only 跨页地址或 {gvpn, 页内偏移} 组合；fullva 取锁存 effectiveVa；pbmt 取检查结果；miss 取查找 miss 与预故障/重定向的与；PMP 地址在不翻译时取请求 pmp_addr、否则取 paddr_0，命令在 hlvx 时为 3'h7，模式在预取或非 hyper 时为延迟 dmode、否则为 SPVP；重放脉冲与 perf 计数见 P-PTW-REQUEST。

**输出与状态结果**：`respN.response.*`、`pmp.reqN.*`、`pmp.modeN`、`replay.reqN`、`observe.perf0/1`。

**时延与顺序**：全部与响应拍对齐或由响应拍组合；perf 计数经两级寄存，比事件晚 2 拍，6 位输出仅低 3 位有效。

**边界与恢复**：no_translate 锁存值每拍无条件采样，空闲时若该位为 1 会让 `pmp.reqN.valid` 无请求而有效（见 OPEN-ENV-02）；requestor_3 无 paddr_1/gpaddr/fullva；requestor_1/2 的 pmp 命令只由 hlvx 决定。

**配置裁剪**：各口输出字段集合不同，见附录 A；perf 上三位恒 0。

**证据**：E-RTL-11、E-RTL-07。

### P-CONFIG-RESET：配置延迟、复位与环境假设

把 CSR/sfence 延迟 2 拍后用于预检查、查找、权限与失效，并在异步复位时恢复存储与有效状态。

**激励条件**：`clock`、`reset`（异步高有效）；`config.csr` 任何字段变化；复位释放后 2 拍内的首次请求。

**处理过程**：DelayN_5 对全部 CSR 字段做两级寄存，DelayN_3 对 sfence 做两级寄存；预检查、accessInfo、TlbAccessCheck 与存储失效/回填抑制均使用延迟副本。复位异步清存储有效位、PLRU 状态、请求有效位、GPA 在途状态、旁路有效位与预故障锁存；DelayN 寄存器无复位。

**输出与状态结果**：复位期间与释放后 `respN.response.valid=0`，存储不命中；延迟副本在释放后 2 拍内可能为未定义值（仿真为随机初始化），此时请求可能使用未定义配置。

**时延与顺序**：配置变化相对其生效固定 2 拍；复位优先于一切时钟沿动作。

**边界与恢复**：复位释放后需至少 2 个稳定 `config.csr`/`flush.sfence` 拍再提交依赖翻译的请求；CSR 变化需与 sfence/流水排空配合，否则请求可能使用旧配置；PTW 响应必须每 valid 拍只出现一次。

**配置裁剪**：无参数覆盖；模式常量固定为 Sv39/Sv48/Sv39x4/Sv48x4；存储 48 项。

**证据**：E-RTL-03、E-RTL-07、E-RTL-08、E-REL-113D35DB71F3、E-REL-1B87BFA6E26B。

## 验证策略与 Testplan

### 验证策略

以参考模型（页表项 + 存储状态）和 scoreboard 为主验证地址转换、miss/PTW/旁路/回填闭环；用断言约束无 ready 协议、固定 1 拍响应与 kill/redirect 行为；用覆盖率确认 hash、异常、GPA 仲裁、失效类型与复位边界可达。未执行任何仿真或 formal，故所有执行状态为 Unrun/Open。

**优先级原则**

- `P0`：翻译结果错误、响应有效丢失、PTW 死锁、GPA 单事务冲突。
- `P1`：异常优先级、旁路/回填一致性、失效范围、复位恢复。
- `P2`：性能计数与边界覆盖可观测性。

### 验证架构与采样点

| 组件 | 责任 | 输入 / 输出 | 采样点或工件 |
| --- | --- | --- | --- |
| `stimulus` | 产生请求、CSR、sfence、PTW 响应序列 | `reqN.request`、`config.csr`、`flush.sfence`、`ptw.resp` | 每拍驱动值 |
| `monitor` | 采集接受、响应、PTW 请求/响应、replay | 全部逻辑接口 | 事务记录 |
| `checker` | 参考翻译与权限、检查 miss/PTW/旁路/回填 | monitor / reference | scoreboard 差异 |
| `formal harness` | 约束无 ready 协议与复位 | DUT / assumptions | 未实现 |

### 功能分组

`<FG-API>`

- FC-INPUT-CONTRACT：请求/CSR/sfence/PTW 响应的无 ready 协议与两拍配置对齐；响应/PMP/replay/perf 的可观测性。

`<FG-CORE>`

- FC-LOOKUP：48 项全相联查找、地址拼接与 miss 判定。
- FC-PERM：权限与异常优先级、预故障覆盖。
- FC-PTW：PTW 请求、GPA 单事务、同拍旁路。

`<FG-RECOVERY>`

- FC-STORAGE：回填、PLRU 替换与同拍屏蔽。
- FC-RECOVERY：sfence/hfence 失效、kill/redirect 取消、复位恢复。

### Testplan

| 优先级 | FC | CK | Style | 关联行为 | 检查机制 | 激励 / 前置条件 | 可观察结果 | Coverage / 场景 | 关闭标准 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| P0 | `FC-INPUT-CONTRACT` | `CK-API-INPUT` | Assume | `P-REQ-ACCEPT`,`P-RESPONSE-EGRESS`,`P-CONFIG-RESET` | Assertion | 复位释放后 ≥2 拍稳定 CSR/sfence；valid 无 ready；PTW 每 valid 单次响应 | `respN.response.valid` 与输入关系 | `COV-NORMAL` / `CASE-NORMAL` | 连续 1000 拍无协议违背 |
| P0 | `FC-LOOKUP` | `CK-EVENT-HIT` | Seq | `P-LOOKUP`,`P-RESPONSE-EGRESS` | Scoreboard | 预置已知页表项后提交命中请求 | paddr/pbmt/miss | `COV-NORMAL` / `CASE-NORMAL` | 所有命中请求 paddr 等于参考 |
| P0 | `FC-PTW` | `CK-EVENT-MISS` | Seq | `P-LOOKUP`,`P-PTW-REQUEST` | Scoreboard | 提交未命中请求并回送对应 PTW 响应 | ptw.reqN 与下一拍 resp miss/地址 | `COV-MISS` / `CASE-NORMAL` | miss 只产生 1 个 PTW 请求且最终命中 |
| P1 | `FC-PTW` | `CK-GPA-WAIT` | Seq | `P-PTW-REQUEST` | Assertion + scoreboard | 命中项带 GPF，连续提交同/异 VPN | getGpa 请求、need_gpa 单事务、replay.reqN | `COV-WAIT` / `CASE-BOUNDARY` | 同 VPN 去重、异 VPN replay、计数清零可判定 |
| P0 | `FC-PERM` | `CK-EXCP` | Seq | `P-PERM-CHECK`,`P-ADDR-PREPARE` | Scoreboard | 构造 pf/gpf/af、伪 PTE、非叶 PTE、mxr/sum/vmxr 组合 | excp_0_*、miss、isForVSnonLeafPTE | `COV-EXCP` / `CASE-EXCP` | 异常集合与参考一致 |
| P1 | `FC-PTW` | `CK-BYPASS` | Seq | `P-PTW-BYPASS` | Scoreboard | PTW 响应与待查请求同拍到达 | 下一拍 paddr/perm/pbmt 来自旁路 | `COV-BYPASS` / `CASE-BYPASS` | 旁路结果与回填后查找一致 |
| P1 | `FC-STORAGE` | `CK-REFILL` | Seq | `P-REFILL-REPLACE` | Scoreboard | 48 项填满后继续回填 | 存储项数、victim、同拍 refill_mask 不命中 | `COV-REFILL` / `CASE-BOUNDARY` | victim 与 PLRU 参考一致、无旧值命中 |
| P1 | `FC-RECOVERY` | `CK-FLUSH` | Seq | `P-FLUSH-INVALIDATE` | Scoreboard | rs1/rs2/hv/hg/fenceVirt/BME 各类型 sfence | 失效后命中状况 | `COV-FLUSH` / `CASE-RECOVERY` | 仅目标项失效、失效拍回填被抑制 |
| P1 | `FC-RECOVERY` | `CK-RESET` | Seq | `P-CONFIG-RESET` | Assertion + scoreboard | 复位期间与释放后 2 拍内提交请求 | valid=0、存储不命中、无协议违背 | `COV-RESET` / `CASE-RECOVERY` | 复位后无残留有效项且 2 拍后行为恢复 |
| P2 | `FC-LOOKUP` | `CK-COVER-BOUNDARY` | Cover | `P-LOOKUP`,`P-REFILL-REPLACE` | Coverage | 全 48 项有效、同拍 4 口命中、victim 回填 | 命中/替换事件 | `COV-BOUNDARY` / `CASE-BOUNDARY` | 所有边界分箱命中 |
| P2 | `FC-PTW` | `CK-COVER-GPA` | Cover | `P-PTW-REQUEST` | Coverage | 单事务在途时提交同 VPN 与异 VPN | 去重与 replay 采样事件 | `COV-WAIT` / `CASE-BOUNDARY` | 两类等待事件均命中 |

### Coverage Summary

| Coverage ID | 目标行为 | 观察事件 | 重要取值 / 分箱 | 依赖 / 交叉 | 非法 / 忽略条件 | 有效性保护 | 关闭标准 | 状态 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `COV-NORMAL` | 命中的正常翻译 | 响应拍 address/miss 检查通过 | load/store/instr、S1/S2/both、4 口 | 请求口 × 命令 | 复位或 kill 拍不采样 | scoreboard 通过 | 全部命令×模式命中 | Planned |
| `COV-MISS` | 未命中到 PTW | ptw.reqN.valid 拍 | 每口、getGpa=0/1 | 请求口 × 是否 GPA | 被 redirect 过滤不算 | 参考模型给出对应 PTE | 每口 miss→回填闭环 | Planned |
| `COV-WAIT` | GPA 等待/冲突 | 在途期间有效等待条件采样（不要求完成握手） | 同 VPN、异 VPN、计数饱和 | 请求口 × VPN 关系 | 复位拍不采样 | 无同拍新 GPA 记录 | 三类事件各命中 | Planned |
| `COV-EXCP` | 异常优先级 | 响应拍 excp 检查 | pf/gpf/af、fake、non-leaf、stUpdate | 异常类型 × 模式 | 预故障覆盖样本单独标注 | scoreboard 通过 | 全部异常类别命中 | Planned |
| `COV-BYPASS` | 旁路结果 | 旁路有效拍 | s1/s2/s1s2、level 0/1/2、n=0/1 | 类型 × 层级 | 未匹配响应不采样 | scoreboard 通过 | 各类型/层级均命中 | Planned |
| `COV-REFILL` | 回填与替换 | 写使能拍 | 空/满、victim 0/47、同拍屏蔽 | 填充度 × way | 失效拍写被抑制不采样 | PLRU 参考一致 | 满容量与同拍屏蔽命中 | Planned |
| `COV-FLUSH` | 失效范围 | 延迟 sfence 拍 | rs1/rs2/hv/hg/fenceVirt/BME | 失效类型 × 匹配项 | 复位优先样本排除 | 失效后查找检查 | 每种类型至少一次 | Planned |
| `COV-RESET` | 复位恢复 | 复位释放后采样 | 期间请求、释放后 1/2 拍 | 复位 × 请求时刻 | 无 | 协议断言通过 | 三种时刻均命中 | Planned |
| `COV-BOUNDARY` | 资源边界 | 满项/4 口同拍/victim 边界 | 0/47、4 口同拍、全满 | 边界 × 口 | 复位拍不采样 | scoreboard 通过 | 全部分箱命中 | Planned |

## 形式化属性契约

### 契约边界与执行条件

| 项目 | 约束或定义 | 依据 / 状态 |
| --- | --- | --- |
| 时钟与复位 | 单时钟；`reset` 异步高有效；复位期间不检查响应数据 | `E-RTL-07` |
| X 态与未知值 | 复位释放后先提供 ≥2 拍稳定 CSR/sfence；采样前屏蔽未知值 | `OPEN-ENV-01` |
| 公平性与等待界限 | 无仲裁；PTW 响应在有限拍内返回，GPA 计数饱和强制清除 | `OPEN-ENV-03` |
| Harness 边界 | 绑定 TLB_1 顶层；请求方持续驱动合法输入；PTW 模型按 valid 单次响应 | `E-RTL-01` |

### 属性实现状态

| CK | 类型 | 契约 | 当前实现 | 属性状态 | 签核状态 |
| --- | --- | --- | --- | --- | --- |
| `CK-API-INPUT` | Assume | 复位后 2 拍稳定配置；valid 无 ready；PTW 单次响应 | 未实现 | Planned | OPEN |
| `CK-EVENT-HIT` | Assert | 命中请求下一拍 valid 且 paddr 与参考一致 | 未实现 | Planned | OPEN |
| `CK-EVENT-MISS` | Assert | miss 当拍恰发一个 PTW 请求，响应后闭环 | 未实现 | Planned | OPEN |
| `CK-GPA-WAIT` | Assert | 至多一个 GPA 事务；异 VPN 时 replay 且不发请求 | 未实现 | Planned | OPEN |
| `CK-EXCP` | Assert | 异常集合等于参考且 af>gpf>pf | 未实现 | Planned | OPEN |
| `CK-BYPASS` | Assert | 旁路命中结果与回填后查找一致 | 未实现 | Planned | OPEN |
| `CK-REFILL` | Assert | 写使能条件与 victim 等于参考；同拍屏蔽 | 未实现 | Planned | OPEN |
| `CK-FLUSH` | Assert | 失效集合等于参考且同拍不写 | 未实现 | Planned | OPEN |
| `CK-RESET` | Assert | 复位清除有效状态；释放后 2 拍恢复 | 未实现 | Planned | OPEN |
| `CK-COVER-BOUNDARY` | Cover | 满项/4 口同拍/victim 边界可达 | 未实现 | Planned | OPEN |
| `CK-COVER-GPA` | Cover | GPA 去重与 replay 可达 | 未实现 | Planned | OPEN |

### Assume

`CK-API-INPUT`：`clock` 稳定；`reset` 释放后至少 2 个稳定 `config.csr`/`flush.sfence` 拍才提交翻译请求；`ptw.resp.valid` 每拍至多一次且负载与对应请求匹配；请求方不依赖 ready。

### Assert

`CK-EVENT-HIT`~`CK-FLUSH` 的触发、结果与优先级见 P-* 与 Testplan；所有断言均未实现、未编译、未运行。`CK-RESET` 只检查复位清除与释放后恢复，不检查未定义延迟副本的具体值。

### Cover

`CK-COVER-BOUNDARY` 在 48 项全满、4 口同拍命中、victim=0/47 且 scoreboard 通过时采样；`CK-COVER-GPA` 在 GPA 单事务在途且发生同 VPN 去重、异 VPN replay 或计数饱和时采样，等待类分箱按"在途且请求到达"的有效等待条件采样，不要求完成握手。

## Sign-off 与开放项

### 开放项

| ID | 缺口或问题 | 影响 | 关闭动作与所需证据 | 状态 |
| --- | --- | --- | --- | --- |
| `OPEN-SEM-01` | P-LOOKUP 的 48 项分级 tag/ASID/VMID/子页匹配与 miss 组合规模大，未归约为单一赋值事实 | 行为 | 用定向仿真/形式化逐项核验匹配与 miss 条件 | Open |
| `OPEN-SEM-02` | P-PERM-CHECK 的 pf/gpf/af 使能优先级与伪 PTE/非叶抑制组合复杂，未归约 | 行为 | 用异常矩阵仿真核验 | Open |
| `OPEN-SEM-03` | P-PTW-REQUEST 的 GPA 单事务选择、饱和计数和 replay 组合复杂，未归约 | 行为 | 用 GPA 冲突序列仿真核验 | Open |
| `OPEN-SEM-04` | P-FLUSH-INVALIDATE 的 sfence/hfence 失效条件组合复杂，未归约 | 行为 | 用各失效类型仿真核验存储项集合 | Open |
| `OPEN-ENV-01` | DelayN_3/DelayN_5 无复位，复位释放后 2 拍内延迟副本可能未定义 | I/O/行为 | 复位后先驱动 2 拍稳定输入，或在验证中屏蔽该窗口 | Open |
| `OPEN-ENV-02` | `pmp.reqN.valid` 由 `req_out_v` 或 `noTranslateReg` 驱动，noTranslateReg 每拍无条件采样；空闲期 no_translate 为 1 时可能无请求而有效 | 行为 | 空闲期保持 no_translate=0，或仿真确认不采样 | Open |
| `OPEN-ENV-03` | 无 PTW ready，依赖 PTW 每次 valid 只回一次且不丢失响应 | 行为 | PTW 模型保证单次响应；形式化加入该假设 | Open |
| `OPEN-ENV-04` | CSR/sfence 经 2 拍延迟使用，配置变化与请求的相对时序依赖环境保证 | 行为 | CSR 更新后插入 sfence/排空，或在验证中限定窗口 | Open |
| `OPEN-VERIFY-01` | 未运行仿真、综合、回归、SVA 编译、formal 与 coverage | 验证 | 建立验证环境并保存工件 | Open |

### 签核状态

| 项目 | 状态 | 依据 |
| --- | --- | --- |
| I/O mapping | Pass | 附录 A / `E-RTL-01` |
| Testplan | Review | `FC-*` / `CK-*` 追溯，未执行 |
| Formal / assertion | Unrun | `OPEN-VERIFY-01` |
| Regression / coverage | Unrun | `OPEN-VERIFY-01` |
| 当前文档状态 | Draft | `OPEN-VERIFY-01` |

## 附录 A：I/O 定义与接口约束

下表按 `outputs/evidence/ports.md` 与 `outputs/evidence/ports.csv` 逐端口填写，方向/位宽为当前解析结果；`配置状态` 为当前 Generic 配置。所有端口均无 ready 反压。

| IO-ID | 正文逻辑接口 | 源字段 / 端口分组 | 定义位置 | 方向 / 位宽 | 配置状态 | 精确 RTL I/O | 协议 / 对端 | 证据 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `IO-000` | `control.clock` | `clock` | `inputs/TLB_1/TLB_1.sv:47` | `I/1` | Generated | `clock` | 时钟；上升沿采样 | `E-RTL-01` |
| `IO-001` | `control.reset` | `reset` | `inputs/TLB_1/TLB_1.sv:48` | `I/1` | Generated | `reset` | 异步高有效复位 | `E-RTL-01` |
| `IO-002` | `flush.sfence` | `sfence.valid` | `inputs/TLB_1/TLB_1.sv:49` | `I/1` | Generated | `io_sfence_valid` | 单拍；2 拍延迟后失效 | `E-RTL-01` |
| `IO-003` | `flush.sfence` | `sfence.bits_rs1` | `inputs/TLB_1/TLB_1.sv:50` | `I/1` | Generated | `io_sfence_bits_rs1` | 按地址失效 | `E-RTL-01` |
| `IO-004` | `flush.sfence` | `sfence.bits_rs2` | `inputs/TLB_1/TLB_1.sv:51` | `I/1` | Generated | `io_sfence_bits_rs2` | 全范围失效 | `E-RTL-01` |
| `IO-005` | `flush.sfence` | `sfence.bits_addr` | `inputs/TLB_1/TLB_1.sv:52` | `I/50` | Generated | `io_sfence_bits_addr` | 失效地址 | `E-RTL-01` |
| `IO-006` | `flush.sfence` | `sfence.bits_id` | `inputs/TLB_1/TLB_1.sv:53` | `I/16` | Generated | `io_sfence_bits_id` | ASID/VMID 选择 | `E-RTL-01` |
| `IO-007` | `flush.sfence` | `sfence.bits_hv` | `inputs/TLB_1/TLB_1.sv:54` | `I/1` | Generated | `io_sfence_bits_hv` | VS 级失效 | `E-RTL-01` |
| `IO-008` | `flush.sfence` | `sfence.bits_hg` | `inputs/TLB_1/TLB_1.sv:55` | `I/1` | Generated | `io_sfence_bits_hg` | G 级失效 | `E-RTL-01` |
| `IO-009` | `config.csr` | `csr.satp_mode` | `inputs/TLB_1/TLB_1.sv:56` | `I/4` | Generated | `io_csr_satp_mode` | Sv39/Sv48 模式 | `E-RTL-01` |
| `IO-010` | `config.csr` | `csr.satp_asid` | `inputs/TLB_1/TLB_1.sv:57` | `I/16` | Generated | `io_csr_satp_asid` | ASID | `E-RTL-01` |
| `IO-011` | `config.csr` | `csr.satp_changed` | `inputs/TLB_1/TLB_1.sv:58` | `I/1` | Generated | `io_csr_satp_changed` | 配置变更脉冲 | `E-RTL-01` |
| `IO-012` | `config.csr` | `csr.vsatp_mode` | `inputs/TLB_1/TLB_1.sv:59` | `I/4` | Generated | `io_csr_vsatp_mode` | VS 模式 | `E-RTL-01` |
| `IO-013` | `config.csr` | `csr.vsatp_asid` | `inputs/TLB_1/TLB_1.sv:60` | `I/16` | Generated | `io_csr_vsatp_asid` | VS ASID | `E-RTL-01` |
| `IO-014` | `config.csr` | `csr.vsatp_changed` | `inputs/TLB_1/TLB_1.sv:61` | `I/1` | Generated | `io_csr_vsatp_changed` | 配置变更脉冲 | `E-RTL-01` |
| `IO-015` | `config.csr` | `csr.hgatp_mode` | `inputs/TLB_1/TLB_1.sv:62` | `I/4` | Generated | `io_csr_hgatp_mode` | G 模式 | `E-RTL-01` |
| `IO-016` | `config.csr` | `csr.hgatp_vmid` | `inputs/TLB_1/TLB_1.sv:63` | `I/16` | Generated | `io_csr_hgatp_vmid` | VMID | `E-RTL-01` |
| `IO-017` | `config.csr` | `csr.hgatp_changed` | `inputs/TLB_1/TLB_1.sv:64` | `I/1` | Generated | `io_csr_hgatp_changed` | 配置变更脉冲 | `E-RTL-01` |
| `IO-018` | `config.csr` | `csr.mbmc_BME` | `inputs/TLB_1/TLB_1.sv:65` | `I/1` | Generated | `io_csr_mbmc_BME` | BME 失效参与 | `E-RTL-01` |
| `IO-019` | `config.csr` | `csr.mbmc_CMODE` | `inputs/TLB_1/TLB_1.sv:66` | `I/1` | Generated | `io_csr_mbmc_CMODE` | CMODE 失效参与 | `E-RTL-01` |
| `IO-020` | `config.csr` | `csr.priv_mxr` | `inputs/TLB_1/TLB_1.sv:67` | `I/1` | Generated | `io_csr_priv_mxr` | MXR 权限 | `E-RTL-01` |
| `IO-021` | `config.csr` | `csr.priv_sum` | `inputs/TLB_1/TLB_1.sv:68` | `I/1` | Generated | `io_csr_priv_sum` | SUM 权限 | `E-RTL-01` |
| `IO-022` | `config.csr` | `csr.priv_vmxr` | `inputs/TLB_1/TLB_1.sv:69` | `I/1` | Generated | `io_csr_priv_vmxr` | VS MXR | `E-RTL-01` |
| `IO-023` | `config.csr` | `csr.priv_vsum` | `inputs/TLB_1/TLB_1.sv:70` | `I/1` | Generated | `io_csr_priv_vsum` | VS SUM | `E-RTL-01` |
| `IO-024` | `config.csr` | `csr.priv_virt` | `inputs/TLB_1/TLB_1.sv:71` | `I/1` | Generated | `io_csr_priv_virt` | 虚拟化模式 | `E-RTL-01` |
| `IO-025` | `config.csr` | `csr.priv_virt_changed` | `inputs/TLB_1/TLB_1.sv:72` | `I/1` | Generated | `io_csr_priv_virt_changed` | 配置变更脉冲 | `E-RTL-01` |
| `IO-026` | `config.csr` | `csr.priv_fenceVirt` | `inputs/TLB_1/TLB_1.sv:73` | `I/1` | Generated | `io_csr_priv_fenceVirt` | 虚拟化失效选择 | `E-RTL-01` |
| `IO-027` | `config.csr` | `csr.priv_spvp` | `inputs/TLB_1/TLB_1.sv:74` | `I/1` | Generated | `io_csr_priv_spvp` | hyperinst 特权位 | `E-RTL-01` |
| `IO-028` | `config.csr` | `csr.priv_imode` | `inputs/TLB_1/TLB_1.sv:75` | `I/2` | Generated | `io_csr_priv_imode` | 中断特权模式 | `E-RTL-01` |
| `IO-029` | `config.csr` | `csr.priv_dmode` | `inputs/TLB_1/TLB_1.sv:76` | `I/2` | Generated | `io_csr_priv_dmode` | 数据特权模式 | `E-RTL-01` |
| `IO-030` | `config.csr` | `csr.pmm_mseccfg` | `inputs/TLB_1/TLB_1.sv:77` | `I/2` | Generated | `io_csr_pmm_mseccfg` | PMM 配置 | `E-RTL-01` |
| `IO-031` | `config.csr` | `csr.pmm_menvcfg` | `inputs/TLB_1/TLB_1.sv:78` | `I/2` | Generated | `io_csr_pmm_menvcfg` | PMM 配置 | `E-RTL-01` |
| `IO-032` | `config.csr` | `csr.pmm_henvcfg` | `inputs/TLB_1/TLB_1.sv:79` | `I/2` | Generated | `io_csr_pmm_henvcfg` | PMM 配置 | `E-RTL-01` |
| `IO-033` | `config.csr` | `csr.pmm_hstatus` | `inputs/TLB_1/TLB_1.sv:80` | `I/2` | Generated | `io_csr_pmm_hstatus` | PMM 配置 | `E-RTL-01` |
| `IO-034` | `config.csr` | `csr.pmm_senvcfg` | `inputs/TLB_1/TLB_1.sv:81` | `I/2` | Generated | `io_csr_pmm_senvcfg` | PMM 配置 | `E-RTL-01` |
| `IO-035` | `req0.request` | `requestor_0.request.valid` | `inputs/TLB_1/TLB_1.sv:82` | `I/1` | Generated | `io_requestor_0_req_valid` | 无 ready；valid 同拍捕获 | `E-RTL-01` |
| `IO-036` | `req0.request` | `requestor_0.request.vaddr` | `inputs/TLB_1/TLB_1.sv:83` | `I/50` | Generated | `io_requestor_0_req_bits_vaddr` | 虚拟地址 | `E-RTL-01` |
| `IO-037` | `req0.request` | `requestor_0.request.fullva` | `inputs/TLB_1/TLB_1.sv:84` | `I/64` | Generated | `io_requestor_0_req_bits_fullva` | 完整 VA | `E-RTL-01` |
| `IO-038` | `req0.request` | `requestor_0.request.checkfullva` | `inputs/TLB_1/TLB_1.sv:85` | `I/1` | Generated | `io_requestor_0_req_bits_checkfullva` | 规范地址检查使能 | `E-RTL-01` |
| `IO-039` | `req0.request` | `requestor_0.request.cmd` | `inputs/TLB_1/TLB_1.sv:86` | `I/3` | Generated | `io_requestor_0_req_bits_cmd` | 访存命令 | `E-RTL-01` |
| `IO-040` | `req0.request` | `requestor_0.request.hyperinst` | `inputs/TLB_1/TLB_1.sv:87` | `I/1` | Generated | `io_requestor_0_req_bits_hyperinst` | hypervisor 访问 | `E-RTL-01` |
| `IO-041` | `req0.request` | `requestor_0.request.hlvx` | `inputs/TLB_1/TLB_1.sv:88` | `I/1` | Generated | `io_requestor_0_req_bits_hlvx` | HLV/HLVX 属性 | `E-RTL-01` |
| `IO-042` | `req0.request` | `requestor_0.request.kill` | `inputs/TLB_1/TLB_1.sv:89` | `I/1` | Generated | `io_requestor_0_req_bits_kill` | 同拍取消 | `E-RTL-01` |
| `IO-043` | `req0.request` | `requestor_0.request.isPrefetch` | `inputs/TLB_1/TLB_1.sv:90` | `I/1` | Generated | `io_requestor_0_req_bits_isPrefetch` | 预取标记 | `E-RTL-01` |
| `IO-044` | `req0.request` | `requestor_0.request.no_translate` | `inputs/TLB_1/TLB_1.sv:91` | `I/1` | Generated | `io_requestor_0_req_bits_no_translate` | 不翻译 | `E-RTL-01` |
| `IO-045` | `req0.request` | `requestor_0.request.pmp_addr` | `inputs/TLB_1/TLB_1.sv:92` | `I/48` | Generated | `io_requestor_0_req_bits_pmp_addr` | 不翻译物理地址 | `E-RTL-01` |
| `IO-046` | `req0.request` | `requestor_0.request.debug_robIdx_flag` | `inputs/TLB_1/TLB_1.sv:93` | `I/1` | Generated | `io_requestor_0_req_bits_debug_robIdx_flag` | ROB 索引 | `E-RTL-01` |
| `IO-047` | `req0.request` | `requestor_0.request.debug_robIdx_value` | `inputs/TLB_1/TLB_1.sv:94` | `I/8` | Generated | `io_requestor_0_req_bits_debug_robIdx_value` | ROB 索引 | `E-RTL-01` |
| `IO-048` | `req0.request` | `requestor_0.request.debug_robIdx_isFormer` | `inputs/TLB_1/TLB_1.sv:95` | `I/1` | Generated | `io_requestor_0_req_bits_debug_robIdx_isFormer` | ROB 索引 | `E-RTL-01` |
| `IO-049` | `req0.request` | `requestor_0.req_kill` | `inputs/TLB_1/TLB_1.sv:96` | `I/1` | Generated | `io_requestor_0_req_kill` | 取消当前在途请求 | `E-RTL-01` |
| `IO-050` | `resp0.response` | `requestor_0.response.valid` | `inputs/TLB_1/TLB_1.sv:97` | `O/1` | Generated | `io_requestor_0_resp_valid` | 单拍响应有效 | `E-RTL-01` |
| `IO-051` | `resp0.response` | `requestor_0.response.paddr_0` | `inputs/TLB_1/TLB_1.sv:98` | `O/48` | Generated | `io_requestor_0_resp_bits_paddr_0` | 物理地址 0 | `E-RTL-01` |
| `IO-052` | `resp0.response` | `requestor_0.response.paddr_1` | `inputs/TLB_1/TLB_1.sv:99` | `O/48` | Generated | `io_requestor_0_resp_bits_paddr_1` | 物理地址 1 | `E-RTL-01` |
| `IO-053` | `resp0.response` | `requestor_0.response.gpaddr_0` | `inputs/TLB_1/TLB_1.sv:100` | `O/64` | Generated | `io_requestor_0_resp_bits_gpaddr_0` | guest 物理地址 | `E-RTL-01` |
| `IO-054` | `resp0.response` | `requestor_0.response.fullva` | `inputs/TLB_1/TLB_1.sv:101` | `O/64` | Generated | `io_requestor_0_resp_bits_fullva` | 锁存有效 VA | `E-RTL-01` |
| `IO-055` | `resp0.response` | `requestor_0.response.pbmt_0` | `inputs/TLB_1/TLB_1.sv:102` | `O/2` | Generated | `io_requestor_0_resp_bits_pbmt_0` | PBMT | `E-RTL-01` |
| `IO-056` | `resp0.response` | `requestor_0.response.miss` | `inputs/TLB_1/TLB_1.sv:103` | `O/1` | Generated | `io_requestor_0_resp_bits_miss` | 未命中 | `E-RTL-01` |
| `IO-057` | `resp0.response` | `requestor_0.response.isForVSnonLeafPTE` | `inputs/TLB_1/TLB_1.sv:104` | `O/1` | Generated | `io_requestor_0_resp_bits_isForVSnonLeafPTE` | 非叶/伪 PTE 指示 | `E-RTL-01` |
| `IO-058` | `resp0.response` | `requestor_0.response.excp_0_vaNeedExt` | `inputs/TLB_1/TLB_1.sv:105` | `O/1` | Generated | `io_requestor_0_resp_bits_excp_0_vaNeedExt` | VA 扩展指示 | `E-RTL-01` |
| `IO-059` | `resp0.response` | `requestor_0.response.excp_0_isHyper` | `inputs/TLB_1/TLB_1.sv:106` | `O/1` | Generated | `io_requestor_0_resp_bits_excp_0_isHyper` | hyper 指示 | `E-RTL-01` |
| `IO-060` | `resp0.response` | `requestor_0.response.excp_0_gpf_ld` | `inputs/TLB_1/TLB_1.sv:107` | `O/1` | Generated | `io_requestor_0_resp_bits_excp_0_gpf_ld` | guest 缺页（load） | `E-RTL-01` |
| `IO-061` | `resp0.response` | `requestor_0.response.excp_0_gpf_st` | `inputs/TLB_1/TLB_1.sv:108` | `O/1` | Generated | `io_requestor_0_resp_bits_excp_0_gpf_st` | guest 缺页（store） | `E-RTL-01` |
| `IO-062` | `resp0.response` | `requestor_0.response.excp_0_pf_ld` | `inputs/TLB_1/TLB_1.sv:109` | `O/1` | Generated | `io_requestor_0_resp_bits_excp_0_pf_ld` | 缺页（load） | `E-RTL-01` |
| `IO-063` | `resp0.response` | `requestor_0.response.excp_0_pf_st` | `inputs/TLB_1/TLB_1.sv:110` | `O/1` | Generated | `io_requestor_0_resp_bits_excp_0_pf_st` | 缺页（store） | `E-RTL-01` |
| `IO-064` | `resp0.response` | `requestor_0.response.excp_0_af_ld` | `inputs/TLB_1/TLB_1.sv:111` | `O/1` | Generated | `io_requestor_0_resp_bits_excp_0_af_ld` | 对齐异常（load） | `E-RTL-01` |
| `IO-065` | `resp0.response` | `requestor_0.response.excp_0_af_st` | `inputs/TLB_1/TLB_1.sv:112` | `O/1` | Generated | `io_requestor_0_resp_bits_excp_0_af_st` | 对齐异常（store） | `E-RTL-01` |
| `IO-066` | `req1.request` | `requestor_1.request.valid` | `inputs/TLB_1/TLB_1.sv:113` | `I/1` | Generated | `io_requestor_1_req_valid` | 无 ready；valid 同拍捕获 | `E-RTL-01` |
| `IO-067` | `req1.request` | `requestor_1.request.vaddr` | `inputs/TLB_1/TLB_1.sv:114` | `I/50` | Generated | `io_requestor_1_req_bits_vaddr` | 虚拟地址 | `E-RTL-01` |
| `IO-068` | `req1.request` | `requestor_1.request.fullva` | `inputs/TLB_1/TLB_1.sv:115` | `I/64` | Generated | `io_requestor_1_req_bits_fullva` | 完整 VA | `E-RTL-01` |
| `IO-069` | `req1.request` | `requestor_1.request.checkfullva` | `inputs/TLB_1/TLB_1.sv:116` | `I/1` | Generated | `io_requestor_1_req_bits_checkfullva` | 规范地址检查使能 | `E-RTL-01` |
| `IO-070` | `req1.request` | `requestor_1.request.hyperinst` | `inputs/TLB_1/TLB_1.sv:117` | `I/1` | Generated | `io_requestor_1_req_bits_hyperinst` | hypervisor 访问 | `E-RTL-01` |
| `IO-071` | `req1.request` | `requestor_1.request.hlvx` | `inputs/TLB_1/TLB_1.sv:118` | `I/1` | Generated | `io_requestor_1_req_bits_hlvx` | HLV/HLVX 属性 | `E-RTL-01` |
| `IO-072` | `req1.request` | `requestor_1.request.bits_kill` | `inputs/TLB_1/TLB_1.sv:119` | `I/1` | Generated | `io_requestor_1_req_bits_kill` | 同拍取消 | `E-RTL-01` |
| `IO-073` | `req1.request` | `requestor_1.request.isPrefetch` | `inputs/TLB_1/TLB_1.sv:120` | `I/1` | Generated | `io_requestor_1_req_bits_isPrefetch` | 预取标记 | `E-RTL-01` |
| `IO-074` | `req1.request` | `requestor_1.request.no_translate` | `inputs/TLB_1/TLB_1.sv:121` | `I/1` | Generated | `io_requestor_1_req_bits_no_translate` | 不翻译 | `E-RTL-01` |
| `IO-075` | `req1.request` | `requestor_1.request.pmp_addr` | `inputs/TLB_1/TLB_1.sv:122` | `I/48` | Generated | `io_requestor_1_req_bits_pmp_addr` | 不翻译物理地址 | `E-RTL-01` |
| `IO-076` | `req1.request` | `requestor_1.request.debug_robIdx_flag` | `inputs/TLB_1/TLB_1.sv:123` | `I/1` | Generated | `io_requestor_1_req_bits_debug_robIdx_flag` | ROB 索引 | `E-RTL-01` |
| `IO-077` | `req1.request` | `requestor_1.request.debug_robIdx_value` | `inputs/TLB_1/TLB_1.sv:124` | `I/8` | Generated | `io_requestor_1_req_bits_debug_robIdx_value` | ROB 索引 | `E-RTL-01` |
| `IO-078` | `req1.request` | `requestor_1.request.debug_robIdx_isFormer` | `inputs/TLB_1/TLB_1.sv:125` | `I/1` | Generated | `io_requestor_1_req_bits_debug_robIdx_isFormer` | ROB 索引 | `E-RTL-01` |
| `IO-079` | `req1.request` | `requestor_1.req_kill` | `inputs/TLB_1/TLB_1.sv:126` | `I/1` | Generated | `io_requestor_1_req_kill` | 取消当前在途请求 | `E-RTL-01` |
| `IO-080` | `resp1.response` | `requestor_1.response.valid` | `inputs/TLB_1/TLB_1.sv:127` | `O/1` | Generated | `io_requestor_1_resp_valid` | 单拍响应有效 | `E-RTL-01` |
| `IO-081` | `resp1.response` | `requestor_1.response.paddr_0` | `inputs/TLB_1/TLB_1.sv:128` | `O/48` | Generated | `io_requestor_1_resp_bits_paddr_0` | 物理地址 0 | `E-RTL-01` |
| `IO-082` | `resp1.response` | `requestor_1.response.paddr_1` | `inputs/TLB_1/TLB_1.sv:129` | `O/48` | Generated | `io_requestor_1_resp_bits_paddr_1` | 物理地址 1 | `E-RTL-01` |
| `IO-083` | `resp1.response` | `requestor_1.response.gpaddr_0` | `inputs/TLB_1/TLB_1.sv:130` | `O/64` | Generated | `io_requestor_1_resp_bits_gpaddr_0` | guest 物理地址 | `E-RTL-01` |
| `IO-084` | `resp1.response` | `requestor_1.response.fullva` | `inputs/TLB_1/TLB_1.sv:131` | `O/64` | Generated | `io_requestor_1_resp_bits_fullva` | 锁存有效 VA | `E-RTL-01` |
| `IO-085` | `resp1.response` | `requestor_1.response.pbmt_0` | `inputs/TLB_1/TLB_1.sv:132` | `O/2` | Generated | `io_requestor_1_resp_bits_pbmt_0` | PBMT | `E-RTL-01` |
| `IO-086` | `resp1.response` | `requestor_1.response.miss` | `inputs/TLB_1/TLB_1.sv:133` | `O/1` | Generated | `io_requestor_1_resp_bits_miss` | 未命中 | `E-RTL-01` |
| `IO-087` | `resp1.response` | `requestor_1.response.isForVSnonLeafPTE` | `inputs/TLB_1/TLB_1.sv:134` | `O/1` | Generated | `io_requestor_1_resp_bits_isForVSnonLeafPTE` | 非叶/伪 PTE 指示 | `E-RTL-01` |
| `IO-088` | `resp1.response` | `requestor_1.response.excp_0_vaNeedExt` | `inputs/TLB_1/TLB_1.sv:135` | `O/1` | Generated | `io_requestor_1_resp_bits_excp_0_vaNeedExt` | VA 扩展指示 | `E-RTL-01` |
| `IO-089` | `resp1.response` | `requestor_1.response.excp_0_isHyper` | `inputs/TLB_1/TLB_1.sv:136` | `O/1` | Generated | `io_requestor_1_resp_bits_excp_0_isHyper` | hyper 指示 | `E-RTL-01` |
| `IO-090` | `resp1.response` | `requestor_1.response.excp_0_gpf_ld` | `inputs/TLB_1/TLB_1.sv:137` | `O/1` | Generated | `io_requestor_1_resp_bits_excp_0_gpf_ld` | guest 缺页（load） | `E-RTL-01` |
| `IO-091` | `resp1.response` | `requestor_1.response.excp_0_pf_ld` | `inputs/TLB_1/TLB_1.sv:138` | `O/1` | Generated | `io_requestor_1_resp_bits_excp_0_pf_ld` | 缺页（load） | `E-RTL-01` |
| `IO-092` | `resp1.response` | `requestor_1.response.excp_0_af_ld` | `inputs/TLB_1/TLB_1.sv:139` | `O/1` | Generated | `io_requestor_1_resp_bits_excp_0_af_ld` | 对齐异常（load） | `E-RTL-01` |
| `IO-093` | `req2.request` | `requestor_2.request.valid` | `inputs/TLB_1/TLB_1.sv:140` | `I/1` | Generated | `io_requestor_2_req_valid` | 无 ready；valid 同拍捕获 | `E-RTL-01` |
| `IO-094` | `req2.request` | `requestor_2.request.vaddr` | `inputs/TLB_1/TLB_1.sv:141` | `I/50` | Generated | `io_requestor_2_req_bits_vaddr` | 虚拟地址 | `E-RTL-01` |
| `IO-095` | `req2.request` | `requestor_2.request.fullva` | `inputs/TLB_1/TLB_1.sv:142` | `I/64` | Generated | `io_requestor_2_req_bits_fullva` | 完整 VA | `E-RTL-01` |
| `IO-096` | `req2.request` | `requestor_2.request.checkfullva` | `inputs/TLB_1/TLB_1.sv:143` | `I/1` | Generated | `io_requestor_2_req_bits_checkfullva` | 规范地址检查使能 | `E-RTL-01` |
| `IO-097` | `req2.request` | `requestor_2.request.hyperinst` | `inputs/TLB_1/TLB_1.sv:144` | `I/1` | Generated | `io_requestor_2_req_bits_hyperinst` | hypervisor 访问 | `E-RTL-01` |
| `IO-098` | `req2.request` | `requestor_2.request.hlvx` | `inputs/TLB_1/TLB_1.sv:145` | `I/1` | Generated | `io_requestor_2_req_bits_hlvx` | HLV/HLVX 属性 | `E-RTL-01` |
| `IO-099` | `req2.request` | `requestor_2.request.bits_kill` | `inputs/TLB_1/TLB_1.sv:146` | `I/1` | Generated | `io_requestor_2_req_bits_kill` | 同拍取消 | `E-RTL-01` |
| `IO-100` | `req2.request` | `requestor_2.request.isPrefetch` | `inputs/TLB_1/TLB_1.sv:147` | `I/1` | Generated | `io_requestor_2_req_bits_isPrefetch` | 预取标记 | `E-RTL-01` |
| `IO-101` | `req2.request` | `requestor_2.request.no_translate` | `inputs/TLB_1/TLB_1.sv:148` | `I/1` | Generated | `io_requestor_2_req_bits_no_translate` | 不翻译 | `E-RTL-01` |
| `IO-102` | `req2.request` | `requestor_2.request.pmp_addr` | `inputs/TLB_1/TLB_1.sv:149` | `I/48` | Generated | `io_requestor_2_req_bits_pmp_addr` | 不翻译物理地址 | `E-RTL-01` |
| `IO-103` | `req2.request` | `requestor_2.request.debug_robIdx_flag` | `inputs/TLB_1/TLB_1.sv:150` | `I/1` | Generated | `io_requestor_2_req_bits_debug_robIdx_flag` | ROB 索引 | `E-RTL-01` |
| `IO-104` | `req2.request` | `requestor_2.request.debug_robIdx_value` | `inputs/TLB_1/TLB_1.sv:151` | `I/8` | Generated | `io_requestor_2_req_bits_debug_robIdx_value` | ROB 索引 | `E-RTL-01` |
| `IO-105` | `req2.request` | `requestor_2.request.debug_robIdx_isFormer` | `inputs/TLB_1/TLB_1.sv:152` | `I/1` | Generated | `io_requestor_2_req_bits_debug_robIdx_isFormer` | ROB 索引 | `E-RTL-01` |
| `IO-106` | `req2.request` | `requestor_2.req_kill` | `inputs/TLB_1/TLB_1.sv:153` | `I/1` | Generated | `io_requestor_2_req_kill` | 取消当前在途请求 | `E-RTL-01` |
| `IO-107` | `resp2.response` | `requestor_2.response.valid` | `inputs/TLB_1/TLB_1.sv:154` | `O/1` | Generated | `io_requestor_2_resp_valid` | 单拍响应有效 | `E-RTL-01` |
| `IO-108` | `resp2.response` | `requestor_2.response.paddr_0` | `inputs/TLB_1/TLB_1.sv:155` | `O/48` | Generated | `io_requestor_2_resp_bits_paddr_0` | 物理地址 0 | `E-RTL-01` |
| `IO-109` | `resp2.response` | `requestor_2.response.paddr_1` | `inputs/TLB_1/TLB_1.sv:156` | `O/48` | Generated | `io_requestor_2_resp_bits_paddr_1` | 物理地址 1 | `E-RTL-01` |
| `IO-110` | `resp2.response` | `requestor_2.response.gpaddr_0` | `inputs/TLB_1/TLB_1.sv:157` | `O/64` | Generated | `io_requestor_2_resp_bits_gpaddr_0` | guest 物理地址 | `E-RTL-01` |
| `IO-111` | `resp2.response` | `requestor_2.response.fullva` | `inputs/TLB_1/TLB_1.sv:158` | `O/64` | Generated | `io_requestor_2_resp_bits_fullva` | 锁存有效 VA | `E-RTL-01` |
| `IO-112` | `resp2.response` | `requestor_2.response.pbmt_0` | `inputs/TLB_1/TLB_1.sv:159` | `O/2` | Generated | `io_requestor_2_resp_bits_pbmt_0` | PBMT | `E-RTL-01` |
| `IO-113` | `resp2.response` | `requestor_2.response.miss` | `inputs/TLB_1/TLB_1.sv:160` | `O/1` | Generated | `io_requestor_2_resp_bits_miss` | 未命中 | `E-RTL-01` |
| `IO-114` | `resp2.response` | `requestor_2.response.isForVSnonLeafPTE` | `inputs/TLB_1/TLB_1.sv:161` | `O/1` | Generated | `io_requestor_2_resp_bits_isForVSnonLeafPTE` | 非叶/伪 PTE 指示 | `E-RTL-01` |
| `IO-115` | `resp2.response` | `requestor_2.response.excp_0_vaNeedExt` | `inputs/TLB_1/TLB_1.sv:162` | `O/1` | Generated | `io_requestor_2_resp_bits_excp_0_vaNeedExt` | VA 扩展指示 | `E-RTL-01` |
| `IO-116` | `resp2.response` | `requestor_2.response.excp_0_isHyper` | `inputs/TLB_1/TLB_1.sv:163` | `O/1` | Generated | `io_requestor_2_resp_bits_excp_0_isHyper` | hyper 指示 | `E-RTL-01` |
| `IO-117` | `resp2.response` | `requestor_2.response.excp_0_gpf_ld` | `inputs/TLB_1/TLB_1.sv:164` | `O/1` | Generated | `io_requestor_2_resp_bits_excp_0_gpf_ld` | guest 缺页（load） | `E-RTL-01` |
| `IO-118` | `resp2.response` | `requestor_2.response.excp_0_pf_ld` | `inputs/TLB_1/TLB_1.sv:165` | `O/1` | Generated | `io_requestor_2_resp_bits_excp_0_pf_ld` | 缺页（load） | `E-RTL-01` |
| `IO-119` | `resp2.response` | `requestor_2.response.excp_0_af_ld` | `inputs/TLB_1/TLB_1.sv:166` | `O/1` | Generated | `io_requestor_2_resp_bits_excp_0_af_ld` | 对齐异常（load） | `E-RTL-01` |
| `IO-120` | `req3.request` | `requestor_3.request.valid` | `inputs/TLB_1/TLB_1.sv:167` | `I/1` | Generated | `io_requestor_3_req_valid` | 无 ready；valid 同拍捕获 | `E-RTL-01` |
| `IO-121` | `req3.request` | `requestor_3.request.vaddr` | `inputs/TLB_1/TLB_1.sv:168` | `I/50` | Generated | `io_requestor_3_req_bits_vaddr` | 虚拟地址 | `E-RTL-01` |
| `IO-122` | `req3.request` | `requestor_3.request.fullva` | `inputs/TLB_1/TLB_1.sv:169` | `I/64` | Generated | `io_requestor_3_req_bits_fullva` | 完整 VA | `E-RTL-01` |
| `IO-123` | `req3.request` | `requestor_3.request.checkfullva` | `inputs/TLB_1/TLB_1.sv:170` | `I/1` | Generated | `io_requestor_3_req_bits_checkfullva` | 规范地址检查使能 | `E-RTL-01` |
| `IO-124` | `req3.request` | `requestor_3.request.cmd` | `inputs/TLB_1/TLB_1.sv:171` | `I/3` | Generated | `io_requestor_3_req_bits_cmd` | 访存命令 | `E-RTL-01` |
| `IO-125` | `req3.request` | `requestor_3.request.hyperinst` | `inputs/TLB_1/TLB_1.sv:172` | `I/1` | Generated | `io_requestor_3_req_bits_hyperinst` | hypervisor 访问 | `E-RTL-01` |
| `IO-126` | `req3.request` | `requestor_3.request.hlvx` | `inputs/TLB_1/TLB_1.sv:173` | `I/1` | Generated | `io_requestor_3_req_bits_hlvx` | HLV/HLVX 属性 | `E-RTL-01` |
| `IO-127` | `req3.request` | `requestor_3.request.bits_kill` | `inputs/TLB_1/TLB_1.sv:174` | `I/1` | Generated | `io_requestor_3_req_bits_kill` | 同拍取消 | `E-RTL-01` |
| `IO-128` | `req3.request` | `requestor_3.request.isPrefetch` | `inputs/TLB_1/TLB_1.sv:175` | `I/1` | Generated | `io_requestor_3_req_bits_isPrefetch` | 预取标记 | `E-RTL-01` |
| `IO-129` | `req3.request` | `requestor_3.request.no_translate` | `inputs/TLB_1/TLB_1.sv:176` | `I/1` | Generated | `io_requestor_3_req_bits_no_translate` | 不翻译 | `E-RTL-01` |
| `IO-130` | `req3.request` | `requestor_3.request.pmp_addr` | `inputs/TLB_1/TLB_1.sv:177` | `I/48` | Generated | `io_requestor_3_req_bits_pmp_addr` | 不翻译物理地址 | `E-RTL-01` |
| `IO-131` | `req3.request` | `requestor_3.request.frm_mabuf` | `inputs/TLB_1/TLB_1.sv:178` | `I/1` | Generated | `io_requestor_3_req_bits_frm_mabuf` | 来自 MABUF 标记 | `E-RTL-01` |
| `IO-132` | `req3.request` | `requestor_3.request.debug_robIdx_flag` | `inputs/TLB_1/TLB_1.sv:179` | `I/1` | Generated | `io_requestor_3_req_bits_debug_robIdx_flag` | ROB 索引 | `E-RTL-01` |
| `IO-133` | `req3.request` | `requestor_3.request.debug_robIdx_value` | `inputs/TLB_1/TLB_1.sv:180` | `I/8` | Generated | `io_requestor_3_req_bits_debug_robIdx_value` | ROB 索引 | `E-RTL-01` |
| `IO-134` | `req3.request` | `requestor_3.request.debug_robIdx_isFormer` | `inputs/TLB_1/TLB_1.sv:181` | `I/1` | Generated | `io_requestor_3_req_bits_debug_robIdx_isFormer` | ROB 索引 | `E-RTL-01` |
| `IO-135` | `resp3.response` | `requestor_3.response.valid` | `inputs/TLB_1/TLB_1.sv:182` | `O/1` | Generated | `io_requestor_3_resp_valid` | 单拍响应有效 | `E-RTL-01` |
| `IO-136` | `resp3.response` | `requestor_3.response.paddr_0` | `inputs/TLB_1/TLB_1.sv:183` | `O/48` | Generated | `io_requestor_3_resp_bits_paddr_0` | 物理地址 0 | `E-RTL-01` |
| `IO-137` | `resp3.response` | `requestor_3.response.pbmt_0` | `inputs/TLB_1/TLB_1.sv:184` | `O/2` | Generated | `io_requestor_3_resp_bits_pbmt_0` | PBMT | `E-RTL-01` |
| `IO-138` | `resp3.response` | `requestor_3.response.miss` | `inputs/TLB_1/TLB_1.sv:185` | `O/1` | Generated | `io_requestor_3_resp_bits_miss` | 未命中 | `E-RTL-01` |
| `IO-139` | `resp3.response` | `requestor_3.response.excp_0_gpf_ld` | `inputs/TLB_1/TLB_1.sv:186` | `O/1` | Generated | `io_requestor_3_resp_bits_excp_0_gpf_ld` | guest 缺页（load） | `E-RTL-01` |
| `IO-140` | `resp3.response` | `requestor_3.response.excp_0_pf_ld` | `inputs/TLB_1/TLB_1.sv:187` | `O/1` | Generated | `io_requestor_3_resp_bits_excp_0_pf_ld` | 缺页（load） | `E-RTL-01` |
| `IO-141` | `resp3.response` | `requestor_3.response.excp_0_af_ld` | `inputs/TLB_1/TLB_1.sv:188` | `O/1` | Generated | `io_requestor_3_resp_bits_excp_0_af_ld` | 对齐异常（load） | `E-RTL-01` |
| `IO-142` | `recovery.redirect` | `redirect.valid` | `inputs/TLB_1/TLB_1.sv:189` | `I/1` | Generated | `io_redirect_valid` | 单拍重定向 | `E-RTL-01` |
| `IO-143` | `recovery.redirect` | `redirect.bits_level` | `inputs/TLB_1/TLB_1.sv:190` | `I/1` | Generated | `io_redirect_bits_level` | 重定向层级 | `E-RTL-01` |
| `IO-144` | `recovery.redirect` | `redirect.bits_robIdx_flag` | `inputs/TLB_1/TLB_1.sv:191` | `I/1` | Generated | `io_redirect_bits_robIdx_flag` | ROB 索引 | `E-RTL-01` |
| `IO-145` | `recovery.redirect` | `redirect.bits_robIdx_value` | `inputs/TLB_1/TLB_1.sv:192` | `I/8` | Generated | `io_redirect_bits_robIdx_value` | ROB 索引 | `E-RTL-01` |
| `IO-146` | `recovery.redirect` | `redirect.bits_robIdx_isFormer` | `inputs/TLB_1/TLB_1.sv:193` | `I/1` | Generated | `io_redirect_bits_robIdx_isFormer` | ROB 索引 | `E-RTL-01` |
| `IO-147` | `ptw.req0` | `ptw_req_0.valid` | `inputs/TLB_1/TLB_1.sv:194` | `O/1` | Generated | `io_ptw_req_0_valid` | 单拍；PTW 无 ready | `E-RTL-01` |
| `IO-148` | `ptw.req0` | `ptw_req_0.bits_vpn` | `inputs/TLB_1/TLB_1.sv:195` | `O/38` | Generated | `io_ptw_req_0_bits_vpn` | 待遍历 VPN | `E-RTL-01` |
| `IO-149` | `ptw.req0` | `ptw_req_0.bits_s2xlate` | `inputs/TLB_1/TLB_1.sv:196` | `O/2` | Generated | `io_ptw_req_0_bits_s2xlate` | 二级翻译要求 | `E-RTL-01` |
| `IO-150` | `ptw.req0` | `ptw_req_0.bits_getGpa` | `inputs/TLB_1/TLB_1.sv:197` | `O/1` | Generated | `io_ptw_req_0_bits_getGpa` | 仅取 GPA 标记 | `E-RTL-01` |
| `IO-151` | `ptw.req1` | `ptw_req_1.valid` | `inputs/TLB_1/TLB_1.sv:198` | `O/1` | Generated | `io_ptw_req_1_valid` | 单拍；PTW 无 ready | `E-RTL-01` |
| `IO-152` | `ptw.req1` | `ptw_req_1.bits_vpn` | `inputs/TLB_1/TLB_1.sv:199` | `O/38` | Generated | `io_ptw_req_1_bits_vpn` | 待遍历 VPN | `E-RTL-01` |
| `IO-153` | `ptw.req1` | `ptw_req_1.bits_s2xlate` | `inputs/TLB_1/TLB_1.sv:200` | `O/2` | Generated | `io_ptw_req_1_bits_s2xlate` | 二级翻译要求 | `E-RTL-01` |
| `IO-154` | `ptw.req1` | `ptw_req_1.bits_getGpa` | `inputs/TLB_1/TLB_1.sv:201` | `O/1` | Generated | `io_ptw_req_1_bits_getGpa` | 仅取 GPA 标记 | `E-RTL-01` |
| `IO-155` | `ptw.req2` | `ptw_req_2.valid` | `inputs/TLB_1/TLB_1.sv:202` | `O/1` | Generated | `io_ptw_req_2_valid` | 单拍；PTW 无 ready | `E-RTL-01` |
| `IO-156` | `ptw.req2` | `ptw_req_2.bits_vpn` | `inputs/TLB_1/TLB_1.sv:203` | `O/38` | Generated | `io_ptw_req_2_bits_vpn` | 待遍历 VPN | `E-RTL-01` |
| `IO-157` | `ptw.req2` | `ptw_req_2.bits_s2xlate` | `inputs/TLB_1/TLB_1.sv:204` | `O/2` | Generated | `io_ptw_req_2_bits_s2xlate` | 二级翻译要求 | `E-RTL-01` |
| `IO-158` | `ptw.req2` | `ptw_req_2.bits_getGpa` | `inputs/TLB_1/TLB_1.sv:205` | `O/1` | Generated | `io_ptw_req_2_bits_getGpa` | 仅取 GPA 标记 | `E-RTL-01` |
| `IO-159` | `ptw.req3` | `ptw_req_3.valid` | `inputs/TLB_1/TLB_1.sv:206` | `O/1` | Generated | `io_ptw_req_3_valid` | 单拍；PTW 无 ready | `E-RTL-01` |
| `IO-160` | `ptw.req3` | `ptw_req_3.bits_vpn` | `inputs/TLB_1/TLB_1.sv:207` | `O/38` | Generated | `io_ptw_req_3_bits_vpn` | 待遍历 VPN | `E-RTL-01` |
| `IO-161` | `ptw.req3` | `ptw_req_3.bits_s2xlate` | `inputs/TLB_1/TLB_1.sv:208` | `O/2` | Generated | `io_ptw_req_3_bits_s2xlate` | 二级翻译要求 | `E-RTL-01` |
| `IO-162` | `ptw.req3` | `ptw_req_3.bits_getGpa` | `inputs/TLB_1/TLB_1.sv:209` | `O/1` | Generated | `io_ptw_req_3_bits_getGpa` | 仅取 GPA 标记 | `E-RTL-01` |
| `IO-163` | `ptw.resp` | `ptw_resp.valid` | `inputs/TLB_1/TLB_1.sv:210` | `I/1` | Generated | `io_ptw_resp_valid` | 单拍；DUT 同拍采样 | `E-RTL-01` |
| `IO-164` | `ptw.resp` | `ptw_resp.bits_s2xlate` | `inputs/TLB_1/TLB_1.sv:211` | `I/2` | Generated | `io_ptw_resp_bits_s2xlate` | 响应二级类型 | `E-RTL-01` |
| `IO-165` | `ptw.resp` | `ptw_resp.bits_s1_entry_tag` | `inputs/TLB_1/TLB_1.sv:212` | `I/35` | Generated | `io_ptw_resp_bits_s1_entry_tag` | 一级 tag | `E-RTL-01` |
| `IO-166` | `ptw.resp` | `ptw_resp.bits_s1_entry_asid` | `inputs/TLB_1/TLB_1.sv:213` | `I/16` | Generated | `io_ptw_resp_bits_s1_entry_asid` | 一级 ASID | `E-RTL-01` |
| `IO-167` | `ptw.resp` | `ptw_resp.bits_s1_entry_vmid` | `inputs/TLB_1/TLB_1.sv:214` | `I/14` | Generated | `io_ptw_resp_bits_s1_entry_vmid` | 一级 VMID | `E-RTL-01` |
| `IO-168` | `ptw.resp` | `ptw_resp.bits_s1_entry_n` | `inputs/TLB_1/TLB_1.sv:215` | `I/1` | Generated | `io_ptw_resp_bits_s1_entry_n` | 一级 n 位 | `E-RTL-01` |
| `IO-169` | `ptw.resp` | `ptw_resp.bits_s1_entry_pbmt` | `inputs/TLB_1/TLB_1.sv:216` | `I/2` | Generated | `io_ptw_resp_bits_s1_entry_pbmt` | 一级 PBMT | `E-RTL-01` |
| `IO-170` | `ptw.resp` | `ptw_resp.bits_s1_entry_perm_d` | `inputs/TLB_1/TLB_1.sv:217` | `I/1` | Generated | `io_ptw_resp_bits_s1_entry_perm_d` | 一级 D 位 | `E-RTL-01` |
| `IO-171` | `ptw.resp` | `ptw_resp.bits_s1_entry_perm_a` | `inputs/TLB_1/TLB_1.sv:218` | `I/1` | Generated | `io_ptw_resp_bits_s1_entry_perm_a` | 一级 A 位 | `E-RTL-01` |
| `IO-172` | `ptw.resp` | `ptw_resp.bits_s1_entry_perm_g` | `inputs/TLB_1/TLB_1.sv:219` | `I/1` | Generated | `io_ptw_resp_bits_s1_entry_perm_g` | 一级 G 位 | `E-RTL-01` |
| `IO-173` | `ptw.resp` | `ptw_resp.bits_s1_entry_perm_u` | `inputs/TLB_1/TLB_1.sv:220` | `I/1` | Generated | `io_ptw_resp_bits_s1_entry_perm_u` | 一级 U 位 | `E-RTL-01` |
| `IO-174` | `ptw.resp` | `ptw_resp.bits_s1_entry_perm_x` | `inputs/TLB_1/TLB_1.sv:221` | `I/1` | Generated | `io_ptw_resp_bits_s1_entry_perm_x` | 一级 X 位 | `E-RTL-01` |
| `IO-175` | `ptw.resp` | `ptw_resp.bits_s1_entry_perm_w` | `inputs/TLB_1/TLB_1.sv:222` | `I/1` | Generated | `io_ptw_resp_bits_s1_entry_perm_w` | 一级 W 位 | `E-RTL-01` |
| `IO-176` | `ptw.resp` | `ptw_resp.bits_s1_entry_perm_r` | `inputs/TLB_1/TLB_1.sv:223` | `I/1` | Generated | `io_ptw_resp_bits_s1_entry_perm_r` | 一级 R 位 | `E-RTL-01` |
| `IO-177` | `ptw.resp` | `ptw_resp.bits_s1_entry_level` | `inputs/TLB_1/TLB_1.sv:224` | `I/2` | Generated | `io_ptw_resp_bits_s1_entry_level` | 一级页表级别 | `E-RTL-01` |
| `IO-178` | `ptw.resp` | `ptw_resp.bits_s1_entry_v` | `inputs/TLB_1/TLB_1.sv:225` | `I/1` | Generated | `io_ptw_resp_bits_s1_entry_v` | 一级 V 位 | `E-RTL-01` |
| `IO-179` | `ptw.resp` | `ptw_resp.bits_s1_entry_ppn` | `inputs/TLB_1/TLB_1.sv:226` | `I/41` | Generated | `io_ptw_resp_bits_s1_entry_ppn` | 一级 PPN | `E-RTL-01` |
| `IO-180` | `ptw.resp` | `ptw_resp.bits_s1_addr_low` | `inputs/TLB_1/TLB_1.sv:227` | `I/3` | Generated | `io_ptw_resp_bits_s1_addr_low` | 一级页内低位 | `E-RTL-01` |
| `IO-181` | `ptw.resp` | `ptw_resp.bits_s1_ppn_low_0` | `inputs/TLB_1/TLB_1.sv:228` | `I/3` | Generated | `io_ptw_resp_bits_s1_ppn_low_0` | 子页 PPN 低位 0 | `E-RTL-01` |
| `IO-182` | `ptw.resp` | `ptw_resp.bits_s1_ppn_low_1` | `inputs/TLB_1/TLB_1.sv:229` | `I/3` | Generated | `io_ptw_resp_bits_s1_ppn_low_1` | 子页 PPN 低位 1 | `E-RTL-01` |
| `IO-183` | `ptw.resp` | `ptw_resp.bits_s1_ppn_low_2` | `inputs/TLB_1/TLB_1.sv:230` | `I/3` | Generated | `io_ptw_resp_bits_s1_ppn_low_2` | 子页 PPN 低位 2 | `E-RTL-01` |
| `IO-184` | `ptw.resp` | `ptw_resp.bits_s1_ppn_low_3` | `inputs/TLB_1/TLB_1.sv:231` | `I/3` | Generated | `io_ptw_resp_bits_s1_ppn_low_3` | 子页 PPN 低位 3 | `E-RTL-01` |
| `IO-185` | `ptw.resp` | `ptw_resp.bits_s1_ppn_low_4` | `inputs/TLB_1/TLB_1.sv:232` | `I/3` | Generated | `io_ptw_resp_bits_s1_ppn_low_4` | 子页 PPN 低位 4 | `E-RTL-01` |
| `IO-186` | `ptw.resp` | `ptw_resp.bits_s1_ppn_low_5` | `inputs/TLB_1/TLB_1.sv:233` | `I/3` | Generated | `io_ptw_resp_bits_s1_ppn_low_5` | 子页 PPN 低位 5 | `E-RTL-01` |
| `IO-187` | `ptw.resp` | `ptw_resp.bits_s1_ppn_low_6` | `inputs/TLB_1/TLB_1.sv:234` | `I/3` | Generated | `io_ptw_resp_bits_s1_ppn_low_6` | 子页 PPN 低位 6 | `E-RTL-01` |
| `IO-188` | `ptw.resp` | `ptw_resp.bits_s1_ppn_low_7` | `inputs/TLB_1/TLB_1.sv:235` | `I/3` | Generated | `io_ptw_resp_bits_s1_ppn_low_7` | 子页 PPN 低位 7 | `E-RTL-01` |
| `IO-189` | `ptw.resp` | `ptw_resp.bits_s1_valididx_0` | `inputs/TLB_1/TLB_1.sv:236` | `I/1` | Generated | `io_ptw_resp_bits_s1_valididx_0` | 子页有效索引 0 | `E-RTL-01` |
| `IO-190` | `ptw.resp` | `ptw_resp.bits_s1_valididx_1` | `inputs/TLB_1/TLB_1.sv:237` | `I/1` | Generated | `io_ptw_resp_bits_s1_valididx_1` | 子页有效索引 1 | `E-RTL-01` |
| `IO-191` | `ptw.resp` | `ptw_resp.bits_s1_valididx_2` | `inputs/TLB_1/TLB_1.sv:238` | `I/1` | Generated | `io_ptw_resp_bits_s1_valididx_2` | 子页有效索引 2 | `E-RTL-01` |
| `IO-192` | `ptw.resp` | `ptw_resp.bits_s1_valididx_3` | `inputs/TLB_1/TLB_1.sv:239` | `I/1` | Generated | `io_ptw_resp_bits_s1_valididx_3` | 子页有效索引 3 | `E-RTL-01` |
| `IO-193` | `ptw.resp` | `ptw_resp.bits_s1_valididx_4` | `inputs/TLB_1/TLB_1.sv:240` | `I/1` | Generated | `io_ptw_resp_bits_s1_valididx_4` | 子页有效索引 4 | `E-RTL-01` |
| `IO-194` | `ptw.resp` | `ptw_resp.bits_s1_valididx_5` | `inputs/TLB_1/TLB_1.sv:241` | `I/1` | Generated | `io_ptw_resp_bits_s1_valididx_5` | 子页有效索引 5 | `E-RTL-01` |
| `IO-195` | `ptw.resp` | `ptw_resp.bits_s1_valididx_6` | `inputs/TLB_1/TLB_1.sv:242` | `I/1` | Generated | `io_ptw_resp_bits_s1_valididx_6` | 子页有效索引 6 | `E-RTL-01` |
| `IO-196` | `ptw.resp` | `ptw_resp.bits_s1_valididx_7` | `inputs/TLB_1/TLB_1.sv:243` | `I/1` | Generated | `io_ptw_resp_bits_s1_valididx_7` | 子页有效索引 7 | `E-RTL-01` |
| `IO-197` | `ptw.resp` | `ptw_resp.bits_s1_pteidx_0` | `inputs/TLB_1/TLB_1.sv:244` | `I/1` | Generated | `io_ptw_resp_bits_s1_pteidx_0` | 子页 PTE 索引 0 | `E-RTL-01` |
| `IO-198` | `ptw.resp` | `ptw_resp.bits_s1_pteidx_1` | `inputs/TLB_1/TLB_1.sv:245` | `I/1` | Generated | `io_ptw_resp_bits_s1_pteidx_1` | 子页 PTE 索引 1 | `E-RTL-01` |
| `IO-199` | `ptw.resp` | `ptw_resp.bits_s1_pteidx_2` | `inputs/TLB_1/TLB_1.sv:246` | `I/1` | Generated | `io_ptw_resp_bits_s1_pteidx_2` | 子页 PTE 索引 2 | `E-RTL-01` |
| `IO-200` | `ptw.resp` | `ptw_resp.bits_s1_pteidx_3` | `inputs/TLB_1/TLB_1.sv:247` | `I/1` | Generated | `io_ptw_resp_bits_s1_pteidx_3` | 子页 PTE 索引 3 | `E-RTL-01` |
| `IO-201` | `ptw.resp` | `ptw_resp.bits_s1_pteidx_4` | `inputs/TLB_1/TLB_1.sv:248` | `I/1` | Generated | `io_ptw_resp_bits_s1_pteidx_4` | 子页 PTE 索引 4 | `E-RTL-01` |
| `IO-202` | `ptw.resp` | `ptw_resp.bits_s1_pteidx_5` | `inputs/TLB_1/TLB_1.sv:249` | `I/1` | Generated | `io_ptw_resp_bits_s1_pteidx_5` | 子页 PTE 索引 5 | `E-RTL-01` |
| `IO-203` | `ptw.resp` | `ptw_resp.bits_s1_pteidx_6` | `inputs/TLB_1/TLB_1.sv:250` | `I/1` | Generated | `io_ptw_resp_bits_s1_pteidx_6` | 子页 PTE 索引 6 | `E-RTL-01` |
| `IO-204` | `ptw.resp` | `ptw_resp.bits_s1_pteidx_7` | `inputs/TLB_1/TLB_1.sv:251` | `I/1` | Generated | `io_ptw_resp_bits_s1_pteidx_7` | 子页 PTE 索引 7 | `E-RTL-01` |
| `IO-205` | `ptw.resp` | `ptw_resp.bits_s1_pf` | `inputs/TLB_1/TLB_1.sv:252` | `I/1` | Generated | `io_ptw_resp_bits_s1_pf` | 一级缺页标记 | `E-RTL-01` |
| `IO-206` | `ptw.resp` | `ptw_resp.bits_s1_af` | `inputs/TLB_1/TLB_1.sv:253` | `I/1` | Generated | `io_ptw_resp_bits_s1_af` | 一级对齐故障标记 | `E-RTL-01` |
| `IO-207` | `ptw.resp` | `ptw_resp.bits_s2_entry_tag` | `inputs/TLB_1/TLB_1.sv:254` | `I/38` | Generated | `io_ptw_resp_bits_s2_entry_tag` | 二级 tag | `E-RTL-01` |
| `IO-208` | `ptw.resp` | `ptw_resp.bits_s2_entry_vmid` | `inputs/TLB_1/TLB_1.sv:255` | `I/14` | Generated | `io_ptw_resp_bits_s2_entry_vmid` | 二级 VMID | `E-RTL-01` |
| `IO-209` | `ptw.resp` | `ptw_resp.bits_s2_entry_n` | `inputs/TLB_1/TLB_1.sv:256` | `I/1` | Generated | `io_ptw_resp_bits_s2_entry_n` | 二级 n 位 | `E-RTL-01` |
| `IO-210` | `ptw.resp` | `ptw_resp.bits_s2_entry_pbmt` | `inputs/TLB_1/TLB_1.sv:257` | `I/2` | Generated | `io_ptw_resp_bits_s2_entry_pbmt` | 二级 PBMT | `E-RTL-01` |
| `IO-211` | `ptw.resp` | `ptw_resp.bits_s2_entry_ppn` | `inputs/TLB_1/TLB_1.sv:258` | `I/38` | Generated | `io_ptw_resp_bits_s2_entry_ppn` | 二级 PPN | `E-RTL-01` |
| `IO-212` | `ptw.resp` | `ptw_resp.bits_s2_entry_perm_d` | `inputs/TLB_1/TLB_1.sv:259` | `I/1` | Generated | `io_ptw_resp_bits_s2_entry_perm_d` | 二级 D 位 | `E-RTL-01` |
| `IO-213` | `ptw.resp` | `ptw_resp.bits_s2_entry_perm_a` | `inputs/TLB_1/TLB_1.sv:260` | `I/1` | Generated | `io_ptw_resp_bits_s2_entry_perm_a` | 二级 A 位 | `E-RTL-01` |
| `IO-214` | `ptw.resp` | `ptw_resp.bits_s2_entry_perm_x` | `inputs/TLB_1/TLB_1.sv:261` | `I/1` | Generated | `io_ptw_resp_bits_s2_entry_perm_x` | 二级 X 位 | `E-RTL-01` |
| `IO-215` | `ptw.resp` | `ptw_resp.bits_s2_entry_perm_w` | `inputs/TLB_1/TLB_1.sv:262` | `I/1` | Generated | `io_ptw_resp_bits_s2_entry_perm_w` | 二级 W 位 | `E-RTL-01` |
| `IO-216` | `ptw.resp` | `ptw_resp.bits_s2_entry_perm_r` | `inputs/TLB_1/TLB_1.sv:263` | `I/1` | Generated | `io_ptw_resp_bits_s2_entry_perm_r` | 二级 R 位 | `E-RTL-01` |
| `IO-217` | `ptw.resp` | `ptw_resp.bits_s2_entry_level` | `inputs/TLB_1/TLB_1.sv:264` | `I/2` | Generated | `io_ptw_resp_bits_s2_entry_level` | 二级页表级别 | `E-RTL-01` |
| `IO-218` | `ptw.resp` | `ptw_resp.bits_s2_gpf` | `inputs/TLB_1/TLB_1.sv:265` | `I/1` | Generated | `io_ptw_resp_bits_s2_gpf` | 二级 guest 缺页 | `E-RTL-01` |
| `IO-219` | `ptw.resp` | `ptw_resp.bits_s2_gaf` | `inputs/TLB_1/TLB_1.sv:266` | `I/1` | Generated | `io_ptw_resp_bits_s2_gaf` | 二级 guest 对齐故障 | `E-RTL-01` |
| `IO-220` | `ptw.resp` | `ptw_resp.bits_getGpa` | `inputs/TLB_1/TLB_1.sv:267` | `I/1` | Generated | `io_ptw_resp_bits_getGpa` | getGpa 响应标记 | `E-RTL-01` |
| `IO-221` | `pmp.req0` | `pmp_0.valid` | `inputs/TLB_1/TLB_1.sv:268` | `O/1` | Generated | `io_pmp_0_valid` | 与响应同拍；无握手 | `E-RTL-01` |
| `IO-222` | `pmp.req0` | `pmp_0.bits_addr` | `inputs/TLB_1/TLB_1.sv:269` | `O/48` | Generated | `io_pmp_0_bits_addr` | PMP 物理地址 | `E-RTL-01` |
| `IO-223` | `pmp.req0` | `pmp_0.bits_cmd` | `inputs/TLB_1/TLB_1.sv:270` | `O/3` | Generated | `io_pmp_0_bits_cmd` | PMP 命令 | `E-RTL-01` |
| `IO-224` | `pmp.req1` | `pmp_1.valid` | `inputs/TLB_1/TLB_1.sv:271` | `O/1` | Generated | `io_pmp_1_valid` | 与响应同拍；无握手 | `E-RTL-01` |
| `IO-225` | `pmp.req1` | `pmp_1.bits_addr` | `inputs/TLB_1/TLB_1.sv:272` | `O/48` | Generated | `io_pmp_1_bits_addr` | PMP 物理地址 | `E-RTL-01` |
| `IO-226` | `pmp.req1` | `pmp_1.bits_cmd` | `inputs/TLB_1/TLB_1.sv:273` | `O/3` | Generated | `io_pmp_1_bits_cmd` | PMP 命令 | `E-RTL-01` |
| `IO-227` | `pmp.req2` | `pmp_2.valid` | `inputs/TLB_1/TLB_1.sv:274` | `O/1` | Generated | `io_pmp_2_valid` | 与响应同拍；无握手 | `E-RTL-01` |
| `IO-228` | `pmp.req2` | `pmp_2.bits_addr` | `inputs/TLB_1/TLB_1.sv:275` | `O/48` | Generated | `io_pmp_2_bits_addr` | PMP 物理地址 | `E-RTL-01` |
| `IO-229` | `pmp.req2` | `pmp_2.bits_cmd` | `inputs/TLB_1/TLB_1.sv:276` | `O/3` | Generated | `io_pmp_2_bits_cmd` | PMP 命令 | `E-RTL-01` |
| `IO-230` | `pmp.req3` | `pmp_3.valid` | `inputs/TLB_1/TLB_1.sv:277` | `O/1` | Generated | `io_pmp_3_valid` | 与响应同拍；无握手 | `E-RTL-01` |
| `IO-231` | `pmp.req3` | `pmp_3.bits_addr` | `inputs/TLB_1/TLB_1.sv:278` | `O/48` | Generated | `io_pmp_3_bits_addr` | PMP 物理地址 | `E-RTL-01` |
| `IO-232` | `pmp.req3` | `pmp_3.bits_cmd` | `inputs/TLB_1/TLB_1.sv:279` | `O/3` | Generated | `io_pmp_3_bits_cmd` | PMP 命令 | `E-RTL-01` |
| `IO-233` | `pmp.mode0` | `pmp_mode_0` | `inputs/TLB_1/TLB_1.sv:280` | `O/2` | Generated | `io_pmpMode_0` | PMP 特权模式 | `E-RTL-01` |
| `IO-234` | `pmp.mode1` | `pmp_mode_1` | `inputs/TLB_1/TLB_1.sv:281` | `O/2` | Generated | `io_pmpMode_1` | PMP 特权模式 | `E-RTL-01` |
| `IO-235` | `pmp.mode2` | `pmp_mode_2` | `inputs/TLB_1/TLB_1.sv:282` | `O/2` | Generated | `io_pmpMode_2` | PMP 特权模式 | `E-RTL-01` |
| `IO-236` | `pmp.mode3` | `pmp_mode_3` | `inputs/TLB_1/TLB_1.sv:283` | `O/2` | Generated | `io_pmpMode_3` | PMP 特权模式 | `E-RTL-01` |
| `IO-237` | `replay.req0` | `replay_0` | `inputs/TLB_1/TLB_1.sv:284` | `O/1` | Generated | `io_tlbreplay_0` | 单拍重放请求 | `E-RTL-01` |
| `IO-238` | `replay.req1` | `replay_1` | `inputs/TLB_1/TLB_1.sv:285` | `O/1` | Generated | `io_tlbreplay_1` | 单拍重放请求 | `E-RTL-01` |
| `IO-239` | `replay.req2` | `replay_2` | `inputs/TLB_1/TLB_1.sv:286` | `O/1` | Generated | `io_tlbreplay_2` | 单拍重放请求 | `E-RTL-01` |
| `IO-240` | `replay.req3` | `replay_3` | `inputs/TLB_1/TLB_1.sv:287` | `O/1` | Generated | `io_tlbreplay_3` | 单拍重放请求 | `E-RTL-01` |
| `IO-241` | `recovery.robPending` | `robPendingPtr.flag` | `inputs/TLB_1/TLB_1.sv:288` | `I/1` | Generated | `io_robPendingPtr_flag` | ROB 指针 | `E-RTL-01` |
| `IO-242` | `recovery.robPending` | `robPendingPtr.value` | `inputs/TLB_1/TLB_1.sv:289` | `I/8` | Generated | `io_robPendingPtr_value` | ROB 指针 | `E-RTL-01` |
| `IO-243` | `recovery.robPending` | `robPendingPtr.isFormer` | `inputs/TLB_1/TLB_1.sv:290` | `I/1` | Generated | `io_robPendingPtr_isFormer` | ROB 指针 | `E-RTL-01` |
| `IO-244` | `observe.perf0` | `perf.value0` | `inputs/TLB_1/TLB_1.sv:291` | `O/6` | Generated | `io_perf_0_value` | 2 拍延迟计数；仅低 3 位有效 | `E-RTL-01` |
| `IO-245` | `observe.perf1` | `perf.value1` | `inputs/TLB_1/TLB_1.sv:292` | `O/6` | Generated | `io_perf_1_value` | 2 拍延迟计数；仅低 3 位有效 | `E-RTL-01` |

端口表覆盖 `ports.csv` 的全部 246 个端口（159 输入、87 输出、0 inout），每个端口恰好一行，无通配符或端口组替代；精确字段类型（signedness、canonical_type、packed/unpacked 维度）以 `outputs/evidence/ports.csv` 为准，本表未发现 unpacked 数组端口。

## 附录 B：参数、编码、状态与复位

### 参数与配置

| 参数 ID | 参数 / 派生常量 | 配置值 | 约束或裁剪 | 证据 |
| --- | --- | --- | --- | --- |
| `PARAM-01` | 存储项数 / way 索引位宽 | `48 / 6 bit` | 固定容量；victim 索引 0..47 | `E-REL-2FB74F83778C`、`E-REL-23A0F6502983` |
| `PARAM-02` | 请求口数量 | `4` | requestor_0..3；字段集合不同 | `E-RTL-01` |
| `PARAM-03` | VPN 宽度 | `38 bit` | 输出 `ptw.reqN.bits_vpn` 取 vaddr[49:12] | `E-RTL-11` |
| `PARAM-04` | 物理地址 / PPN 宽度 | `48 / 36 bit` | paddr 为 PPN 拼 12 位页内偏移 | `E-RTL-11` |
| `PARAM-05` | 页大小 | `4 KiB` | 子页索引/页内偏移固定 12 位 | `E-REL-2FB74F83778C` |
| `PARAM-06` | CSR / sfence 延迟 | `2 拍` | DelayN_5 / DelayN_3 各两级寄存 | `E-REL-113D35DB71F3`、`E-REL-1B87BFA6E26B` |
| `PARAM-07` | GPA 在途计数 | `9 bit` 饱和 | 条件满足清零，全 1 强制清零 | `E-RTL-04` |
| `PARAM-08` | 性能计数 | `3 bit` 事件值，输出 `6 bit` | 上三位恒 0 | `E-RTL-11` |

本配置没有可覆盖的 Verilog parameter、宏或 include；上表为源码派生常量。E-RTL-01、`outputs/evidence/manifest.json`。

### 编码、状态与复位

| 状态/编码 ID | 名称或编码 | 进入条件 | 退出条件 | reset 值 / 复位行为 | 证据 |
| --- | --- | --- | --- | --- | --- |
| `STATE-01` | `cmd[2:0]` 访问命令 | 请求方给出；`[1:0]==0 且 !=5` 判为 load，`[1:0]==1 或 ==5` 判为 store，`[1:0]==2` 判为 instr | 随响应拍结束；不锁存为公开状态 | 不复位（仅请求锁存） | `E-REL-67A196900A22` |
| `STATE-02` | `s2xlate[1:0]` 二级翻译要求 | 由 virt/hyperinst 与 vsatp/hgatp 模式派生：0=无，1=仅 S1，2=仅 S2，3=两级 | 随请求/响应结束 | 无 | `E-RTL-03` |
| `STATE-03` | `pmpMode[1:0]` 特权模式 | 预取或非 hyper 用延迟 dmode；否则用 SPVP | 随响应拍结束 | 无 | `E-RTL-11` |
| `STATE-04` | `respN.response.valid` / `miss` | valid=接受拍 `valid&~kill`；miss=无预故障的查找 miss | valid 单拍；miss 随 valid | reset 清 valid=0 | `E-RTL-07` |
| `STATE-05` | `pbmt[1:0]` 页属性 | 翻译使能时按 s2xlate 选择 S1/S2 PBMT，否则 0 | 随响应拍结束 | 无 | `E-REL-67A196900A22` |
| `STATE-06` | `excp_0_*` 异常位 | 权限检查或预故障给出；同请求内互斥 | 随响应拍结束 | reset 清锁存预故障 | `E-RTL-10`、`E-RTL-07` |

没有对外公开的控制状态机；上表只列外部协议/命令编码与响应语义。存储有效位与 PLRU 复位为 0（`E-REL-2FB74F83778C`、`E-REL-23A0F6502983`），不对外呈现为状态编码。

## 附录 C：范围、文档控制、证据与版本变更

### 范围与文档控制

| 项目 | 内容 |
| --- | --- |
| 使用模板版本 | v6.0.0 |
| DUT / 顶层模块 | `TLB_1` |
| Elaborated RTL 顶层 | `TLB_1`（`inputs/TLB_1/TLB_1.sv:46`） |
| 文档状态 | Draft |
| RTL/source 基线 | `source_baseline ab8ed0a54b0d6a17930cb91947844a5a83d1ad22368ff08ac3dda283764a8da9`；`rtl_sha256 cd7b406fccb22919f465f17abee87cef6aa118cf59facb6507aa3152879b58e9` |
| 适用配置 | `Generic`（`inputs/TLB_1/rtl2spec.json`，无 defines/include/parameters） |
| RTL 生成状态 | `provided` |
| RTL 证据 | `outputs/evidence/manifest.json`；`outputs/evidence/ports.csv`；246 ports；pyslang 9.1.0 |
| Mermaid 图形源码 | `1` |
| 生成日期 | `2026-12-09` |

| 范围或条件 | 裁定 | 理由 / 证据 |
| --- | --- | --- |
| DUT 边界 | `included: TLB_1 顶层四请求口翻译与存储` | `E-RTL-01` |
| 相关模块源码（支撑正文的） | `DelayN_3, DelayN_5, TLBFA_1, TlbAccessCheck, TlbRequestPrepare_1, TlbStorageWrapper_1` | `E-REL-113D35DB71F3`、`E-REL-1B87BFA6E26B`、`E-REL-2FB74F83778C`、`E-REL-67A196900A22`、`E-REL-C4946BB640FD`、`E-REL-23A0F6502983` |
| 未覆盖验证 | `仿真、综合、回归、SVA 编译、formal、coverage` | `OPEN-VERIFY-01` |
| 特性门控 | `not applicable` | 无 defines/parameters；lane 字段差异已在正文说明 |

### 证据与版本变更

| Evidence ID | 类型 | 来源位置 | Commit / 配置 | 支持内容 |
| --- | --- | --- | --- | --- |
| `E-RTL-01` | RTL/ports | `outputs/evidence/TLB_1.preprocessed.sv:26237-26484` | `cd7b406f/Generic` | 顶层模块与 246 端口声明 |
| `E-RTL-02` | RTL | `outputs/evidence/TLB_1.preprocessed.sv:28863-28912` | `cd7b406f/Generic` | 四口请求捕获与 payload 锁存 |
| `E-RTL-03` | RTL | `outputs/evidence/TLB_1.preprocessed.sv:26768-26876` | `cd7b406f/Generic` | accessInfo、模式派生、翻译使能与 canGetGpa |
| `E-RTL-04` | RTL | `outputs/evidence/TLB_1.preprocessed.sv:27736-27824` | `cd7b406f/Generic` | miss、need_gpa、重放与地址拼接 |
| `E-RTL-05` | RTL | `outputs/evidence/TLB_1.preprocessed.sv:27975-28079` | `cd7b406f/Generic` | PTW 请求 valid 与抑制条件 |
| `E-RTL-06` | RTL | `outputs/evidence/TLB_1.preprocessed.sv:26881-26991` | `cd7b406f/Generic` | PTW 同拍旁路命中比较 |
| `E-RTL-07` | RTL | `outputs/evidence/TLB_1.preprocessed.sv:29306-29466` | `cd7b406f/Generic` | 复位块与有效位/旁路寄存器更新 |
| `E-RTL-08` | RTL | `outputs/evidence/TLB_1.preprocessed.sv:29826-29897` | `cd7b406f/Generic` | DelayN_3/DelayN_5 实例连接 |
| `E-RTL-09` | RTL | `outputs/evidence/TLB_1.preprocessed.sv:30010-30238` | `cd7b406f/Generic` | 存储实例与 io_w_valid 生成 |
| `E-RTL-10` | RTL | `outputs/evidence/TLB_1.preprocessed.sv:30239-30912` | `cd7b406f/Generic` | 七个 TlbAccessCheck 实例与权限输入 |
| `E-RTL-11` | RTL | `outputs/evidence/TLB_1.preprocessed.sv:30913-31110` | `cd7b406f/Generic` | 响应、PMP、replay、perf 输出赋值 |
| `E-RTL-12` | RTL | `outputs/evidence/TLB_1.preprocessed.sv:27830-27888` | `cd7b406f/Generic` | hasGpf 与 req_s2xlate 生成 |
| `E-REL-113D35DB71F3` | Related source | `inputs/TLB_1/DelayN_3.sv:46-127` | `8bb75aa83aa3186f514cbefec0b11aef757ae1770789d01661d6b80085e5395d/Generic` | sfence 两级延迟 |
| `E-REL-1B87BFA6E26B` | Related source | `inputs/TLB_1/DelayN_5.sv:46-306` | `6cc4a2285e03cb125e7ea0a50b9cdea707da4a74d20429225311edaf0d393590/Generic` | CSR 两级延迟 |
| `E-REL-2FB74F83778C` | Related source | `inputs/TLB_1/TLBFA_1.sv:281-22305` | `b8009f6b29e20badd4c9b7c4c937e2c3113420c2a264e593e07b171e03525fd6/Generic` | 48 项存储声明、命中匹配、失效、refill_mask 与命中输出 |
| `E-REL-67A196900A22` | Related source | `inputs/TLB_1/TlbAccessCheck.sv:37-103` | `5e6ab93e45b58508d49be1df43235012f1b9e2dbb352fc1797c6589fcf741dc8/Generic` | 权限与 pf/gpf/af/pbmt |
| `E-REL-C4946BB640FD` | Related source | `inputs/TLB_1/TlbRequestPrepare_1.sv:31-102` | `e97da2c345c7f7461eb46b9809dbb035b926cea5db68abcf69494de9b80e210a/Generic` | PMM、effectiveVa、preFault |
| `E-REL-23A0F6502983` | Related source | `inputs/TLB_1/TlbStorageWrapper_1.sv:280-1069` | `2dc5a3dc7e9e160ef5ed7166ae15c4b0e1fedb8fc96ebfe073c9d1ab1ed4dcba/Generic` | 6 级树形 PLRU 与存储实例/wayIdx 拼接 |

| 版本变更 ID | 变更类型 | 本次变更 | 影响范围 | 依据 |
| --- | --- | --- | --- | --- |
| `CHANGE-01` | Initial | 初始设计与功能检测点文档 | 全部章节 | `E-RTL-01`~`E-RTL-12`、`E-REL-113D35DB71F3`、`E-REL-1B87BFA6E26B`、`E-REL-2FB74F83778C`、`E-REL-67A196900A22`、`E-REL-C4946BB640FD`、`E-REL-23A0F6502983`、`OPEN-*` |

## 附录 D：CK 追溯矩阵

### 功能组与 FC

| FC | 所属 FG | 验证目标 | 关联行为 | Testplan 行 |
| --- | --- | --- | --- | --- |
| `FC-INPUT-CONTRACT` | `FG-API` | 无 ready 协议与两拍配置对齐 | `P-REQ-ACCEPT`,`P-RESPONSE-EGRESS`,`P-CONFIG-RESET` | 1 |
| `FC-LOOKUP` | `FG-CORE` | 查找、地址拼接与 miss | `P-LOOKUP`,`P-RESPONSE-EGRESS`,`P-REFILL-REPLACE` | 2,10 |
| `FC-PERM` | `FG-CORE` | 权限与异常优先级 | `P-PERM-CHECK`,`P-ADDR-PREPARE` | 5 |
| `FC-PTW` | `FG-CORE` | PTW 请求、GPA 单事务、旁路 | `P-LOOKUP`,`P-PTW-REQUEST`,`P-PTW-BYPASS` | 3,4,6,11 |
| `FC-STORAGE` | `FG-RECOVERY` | 回填、PLRU 与同拍屏蔽 | `P-REFILL-REPLACE` | 7 |
| `FC-RECOVERY` | `FG-RECOVERY` | 失效、取消与复位 | `P-FLUSH-INVALIDATE`,`P-CONFIG-RESET` | 8,9 |

### CK 追溯

| CK | FC | 检查目标 | Style | 属性状态 | Test Case | Coverage | 签核状态 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `CK-API-INPUT` | `FC-INPUT-CONTRACT` | 协议与配置对齐 | Assume | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-EVENT-HIT` | `FC-LOOKUP` | 命中地址正确 | Assert/Seq | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-EVENT-MISS` | `FC-PTW` | miss→PTW 闭环 | Assert/Seq | Planned | `CASE-NORMAL` | `COV-MISS` | OPEN |
| `CK-GPA-WAIT` | `FC-PTW` | GPA 单事务与 replay | Assert/Seq | Planned | `CASE-BOUNDARY` | `COV-WAIT` | OPEN |
| `CK-EXCP` | `FC-PERM` | 异常集合与优先级 | Assert/Seq | Planned | `CASE-EXCP` | `COV-EXCP` | OPEN |
| `CK-BYPASS` | `FC-PTW` | 旁路与回填一致 | Assert/Seq | Planned | `CASE-BYPASS` | `COV-BYPASS` | OPEN |
| `CK-REFILL` | `FC-STORAGE` | victim 与同拍屏蔽 | Assert/Seq | Planned | `CASE-BOUNDARY` | `COV-REFILL` | OPEN |
| `CK-FLUSH` | `FC-RECOVERY` | 失效集合与写抑制 | Assert/Seq | Planned | `CASE-RECOVERY` | `COV-FLUSH` | OPEN |
| `CK-RESET` | `FC-RECOVERY` | 复位清除与恢复 | Assert/Seq | Planned | `CASE-RECOVERY` | `COV-RESET` | OPEN |
| `CK-COVER-BOUNDARY` | `FC-LOOKUP` | 满项/4 口/victim 边界可达 | Cover | Planned | `CASE-BOUNDARY` | `COV-BOUNDARY` | OPEN |
| `CK-COVER-GPA` | `FC-PTW` | GPA 去重与 replay 可达 | Cover | Planned | `CASE-BOUNDARY` | `COV-WAIT` | OPEN |

## 附录 E：场景视角 Test Case

### CASE-NORMAL：命中与 miss 闭环

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| 请求方、PTW 模型、DUT、检查器 | 复位释放 ≥2 拍，CSR/sfence 稳定；存储已含或不含目标 VPN 项 | `reqN.request` 命中/未命中请求；未命中时回送 `ptw.resp` | 下一拍 `respN.response.valid`；命中给出 paddr/pbmt/miss=0，未命中当拍 `ptw.reqN` 后最终命中 | `FC-INPUT-CONTRACT`, `FC-LOOKUP`, `FC-PTW`, `CK-API-INPUT`, `CK-EVENT-HIT`, `CK-EVENT-MISS` |

**参与者与前置条件**：请求方驱动合法请求；检查器持有参考页表；配置在请求前 2 拍已稳定；PTW 模型按 valid 单次响应。

1. 预置或清空目标 VPN 项并提交请求。
2. 命中时检查 valid、paddr、pbmt、miss；未命中时检查 `ptw.reqN.valid/vpn/s2xlate/getGpa` 并回送匹配响应。
3. 检查旁路响应与随后查找命中。

**验收标准**：`P-REQ-ACCEPT`、`P-LOOKUP`、`P-PTW-REQUEST`、`P-PTW-BYPASS` 的结果与参考一致；`CK-API-INPUT`、`CK-EVENT-HIT`、`CK-EVENT-MISS`、`COV-NORMAL`、`COV-MISS` 通过。

### CASE-BOUNDARY：容量与 GPA 等待边界

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| 请求方、PTW 模型、DUT、检查器 | 48 项填满；或 GPA 事务在途 | 新回填 + 4 口同拍请求；同/异 VPN GPA 请求 | victim 覆盖、refill_mask 不命中、异 VPN replay | `FC-STORAGE`, `FC-PTW`, `FC-LOOKUP`, `CK-REFILL`, `CK-GPA-WAIT`, `CK-COVER-BOUNDARY`, `CK-COVER-GPA` |

**参与者与前置条件**：先建立满容量存储；再制造单 GPA 事务在途并提交同/异 VPN 请求。

1. 填满 48 项并记录 PLRU 状态。
2. 回填第 49 项，检查 victim 与同拍屏蔽。
3. 在 GPA 在途时分别提交同 VPN 与异 VPN 请求，观察去重与 `replay.reqN`。

**验收标准**：victim 与 PLRU 参考一致、无旧 way 命中；GPA 去重/重放满足 `P-PTW-REQUEST`；`COV-BOUNDARY`、`COV-WAIT`、`COV-REFILL` 命中；`CK-REFILL`、`CK-GPA-WAIT`、`CK-COVER-BOUNDARY`、`CK-COVER-GPA` 通过。

### CASE-EXCP：异常与预故障

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| 请求方、DUT、检查器 | 存储含各类权限组合；CSR mxr/sum/vmxr 可配 | 触发 pf/gpf/af、伪 PTE、非叶 PTE 的请求 | `excp_0_*`、miss、isForVSnonLeafPTE 与参考一致 | `FC-PERM`, `CK-EXCP` |

**参与者与前置条件**：构造权限矩阵与非法规范地址输入。

1. 逐类提交请求。
2. 在响应拍比较异常集合与优先级。
3. 对预故障请求检查覆盖关系。

**验收标准**：`P-PERM-CHECK`、P-ADDR-PREPARE 的异常与优先级与参考一致；`CK-EXCP`、`COV-EXCP` 通过。

### CASE-BYPASS：同拍旁路与回填一致

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| 请求方、PTW 模型、DUT、检查器 | 待查请求与 PTW 响应同拍 | 匹配/不匹配的 `ptw.resp` | 匹配时下一拍使用旁路值；不匹配时 miss | `FC-PTW`, `CK-BYPASS` |

**参与者与前置条件**：请求方在 PTW 响应同拍保持待查 key。

1. 驱动请求与匹配响应同拍。
2. 下一拍检查 paddr/perm/pbmt。
3. 再以回填后查找验证一致性。

**验收标准**：`P-PTW-BYPASS` 结果与回填后查找一致；`CK-BYPASS`、`COV-BYPASS` 通过。

### CASE-RECOVERY：失效与复位恢复

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| 前端、DUT、检查器 | 存储含多种 ASID/VMID/权限项 | sfence 各类型；随后复位 | 仅目标项失效；复位清空并恢复 | `FC-RECOVERY`, `CK-FLUSH`, `CK-RESET` |

**参与者与前置条件**：先建立多类存储项与在途请求。

1. 施加 rs1/rs2/hv/hg/fenceVirt/BME 类型的 sfence。
2. 检查延迟 2 拍后的失效集合与同拍写抑制。
3. 复位并检查 valid=0、存储不命中；释放后给 2 拍稳定配置再提交请求。

**验收标准**：失效集合与参考一致、复位后无残留有效项；`CK-FLUSH`、`CK-RESET`、`COV-FLUSH`、`COV-RESET` 通过。

<!-- rtl2spec: {"config": "Generic", "date": "2026-12-09", "generation_status": "provided", "module": "TLB_1", "rtl_sha256": "cd7b406fccb22919f465f17abee87cef6aa118cf59facb6507aa3152879b58e9", "source_baseline": "ab8ed0a54b0d6a17930cb91947844a5a83d1ad22368ff08ac3dda283764a8da9", "template_version": "v6.0.0"} -->
