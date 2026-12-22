
# PtwCache 设计与功能检测点文档

> 模板结构版本：v6.0.0

## 文档摘要

**模块职责**

PtwCache 是 RISC-V 虚拟地址翻译页表遍历路径上的多级页表项结果缓存。它按请求携带的虚拟页号（VPN）与两阶段翻译模式（s2xlate），在 L0/L1/L2/L3 四级缓存与超级页（SP）阵列中并发查找已经遍历得到的页表项结果，向页表遍历控制状态机返回命中层级、命中页框号、PTE 有效/权限/一致性信息与位图核查请求；同时接收回填通道写入的 8 个 PTE，按层级选择牺牲项写回缓存，并在 sfence/CSR 切换时按 VMID/ASID/地址范围失效相应项。PtwCache 不负责发起页表内存访问，也不负责最终权限合并与缺页异常处理。

**输入与生产者**

- `req`：由页表遍历控制逻辑驱动，携带 VPN、两阶段翻译模式、来源、是否首请求、是否 HPTW 请求及 HPTW 标识。用于发起一次缓存查找。
- `refill`：由页表遍历回填逻辑驱动，携带 8 个 PTE（512 位）、层级单热选择、三级重复请求信息与选中 PTE。用于写入某一层缓存。
- `bitmap.wakeup`：由低位大页遍历（LLPTW）路径驱动，携带集合索引、标签、路信息、PTE 下标与核查结果。用于恢复被唤醒的 L0 位图项。
- `flush.sfence`：由 CSR/特权控制驱动，携带 rs1/rs2 语义、地址、ASID、hv/hg 与各 CSR 变更脉冲。用于失效缓存项。
- `cfg.csr`：由 CSR 提供 satp/vsatp/hgatp、mBMC 与特权虚拟化切换信息；`cfg.pbmt` 提供机器/虚拟化 PBMT 使能。两者均为实时输入。
- `control.clock`、`control.reset`：时钟与异步高有效复位。

**输出与消费者**

- `resp`：由页表遍历控制逻辑消费，给出命中、层级命中、页框号、PTE 槽信息、位图核查请求与 HPTW 专用结果。
- `l0.victim`：由回填/替换旁路观测，给出 L0 本次选择的牺牲路单热编码。
- `perf`：由性能监控消费，输出 8 个 6 位性能事件计数；计数相对事件有两拍寄存延迟。
- `dft.mbist`：由 MBIST/DFT 控制器驱动并观测，用于对 L0/L1 SRAM 做存储测试，`cg_bore_cgen` 为时钟门控测试使能。

**关键概念**

- **四层缓存**：L0/L1 为 SRAM 结构（L0 64 组 × 4 路 × 8 槽，L1 4 组 × 2 路 × 8 槽），L2/L3 为各 16 项的寄存器阵列，均以 VPN 高位作标签。
- **超级页阵列（SP）**：16 项、38 位完整 VPN 标签的阵列，保存可覆盖多级 VPN 的超级页翻译，`n` 位标识非末级映射。
- **回填旁路**：回填同拍或稍后落地的项若与在途响应处于同一 VPN 粒度，则该响应置 `bypassed`，提示消费者本次结果已被更新数据取代。
- **位图核查**：L0 每个（组, 路, PTE 槽）保留 1 位核查成功标记；使能时可把 L0 命中转换为位图核查请求（返回 8 个 PTE 供上层判断），必要时转交 LLPTW。
- **层级优先级**：响应按 L0 → SP → L1 → L2 → L3 的顺序选择页框号与属性；两级翻译模式下命中还受 `v` 有效位约束。

**关键延迟与容量**

- 典型时延：入口接受后经过固定的三级流水给出响应；L0/L1 的 SRAM 读在入口拍发出，下一拍参与命中比较；`resp` 的有效与数据在响应级寄存后输出。
- 吞吐与容量：稳态每周期最多接受 1 个请求、给出 1 个响应；回填或位图唤醒冲突的周期入口 `req.ready` 被拉低。缓存容量为 L0 4 路 × 64 组 × 8 槽、L1 2 路 × 4 组 × 8 槽、L2 16 项、L3 16 项、SP 16 项。

**验证范围**

覆盖请求接受与背压、分层并发查找与命中优先级、响应组装（含 HPTW）、回填写入与牺牲选择、同拍回填旁路、位图核查与唤醒、sfence/CSR 冲刷、性能计数、DFT 旁路不干扰功能路径以及异步复位。未覆盖真实页表内存访问、真实 SRAM 宏时序、跨模块一致性、综合时序与形式化证明。

**开放项**

`OPEN-TOOL-01`（未运行仿真/综合/形式化/覆盖率）、`OPEN-ASSUME-01`（回填三级重复信息与 levelOH 一致性由生产者保证）、`OPEN-ASSUME-02`（sfence/csr 三份复制输入一致性由生产者保证）、`OPEN-ASSUME-03`（SRAM 宏行为依赖外部模型）、`OPEN-IMPL-01`（MBIST 时序待 DFT 规格确认）、`OPEN-CONFIG-01`（仅覆盖 Generic 单一展开配置）。

## 设计概览

### 职责与边界

PtwCache 位于页表遍历路径的“结果复用”位置：输入侧接收对某一虚拟页的翻译查询与页表遍历回填结果，输出侧返回可被上层直接使用的命中结果或下一步遍历所需的页框号与位图核查信息。它只缓存页表项结果并按 CSR/冲刷事件失效，不产生页表内存请求、不做最终权限合并与异常判定、不实现 CSR 寄存器本身；这些属于边界外逻辑。正文使用逻辑接口名，精确端口与位置见附录 A，行为证据见 P-* 与 `E-RTL-*`。

### 事务模型

1. **产生**：页表遍历控制逻辑在 `req.valid=1` 时给出稳定的 VPN、s2xlate、来源与 HPTW 信息；回填逻辑在 `refill.valid=1` 时给出 512 位 PTE 组与层级单热。
2. **接受**：请求在 `req.valid=1` 且 `req.ready=1` 的同一拍被接受；`req.ready` 由下游可用性与“本拍无回填、无位图唤醒冲突”共同决定。未被接受时，生产者必须保持 `req` 载荷不变（RTL 不寄存未接受的输入）。`refill` 无 ready，`refill.valid=1` 即在该拍生效；`bitmap.wakeup` 在 `bitmap.wakeup.ready=1` 时被接受。
3. **处理**：接受的请求经三级流水完成 L0/L1 SRAM 读、L2/L3/SP 比较、命中优先级选择与结果组装；回填在该拍直接写入按层级选中的缓存项，并在同拍参与旁路比较。
4. **完成**：`resp.valid=1` 且 `resp.ready=1` 的一拍表示本次响应被消费；`resp` 载荷在 `valid` 保持期间稳定，不因消费者未就绪而改变。
5. **取消与恢复**：`flush.sfence` 或任一所监视 CSR 变更脉冲有效时，三份冲刷信号分别清零对应流水级的有效位，在途请求被丢弃且不产生 `resp`；回填在该拍被阻塞。`reset=1` 异步清空所有有效状态与查表元数据，恢复后仅当重新回填并置有效后才可能命中。

### 数据与控制通路

| 逻辑接口 | 生产者 / 消费者 | 方向 | 事务阶段 | 有效与背压约束 |
| --- | --- | --- | --- | --- |
| `control.clock` | 时钟源 / DUT | 控制 | 全程 | 上升沿采样；L0/L1 SRAM 使用门控后的时钟 |
| `control.reset` | 复位控制 / DUT | 控制 | 取消/恢复 | 异步高有效；置位期间清零有效状态 |
| `req` | 页表遍历控制 / DUT | 输入 | 产生/接受 | `valid/ready`；未接受时载荷须保持 |
| `resp` | DUT / 页表遍历控制 | 输出 | 完成 | `valid/ready`；`valid` 保持期间载荷稳定 |
| `refill` | 页表遍历回填 / DUT | 输入 | 处理 | 无 ready；`valid=1` 即生效，仅写一层 |
| `bitmap.wakeup` | LLPTW / DUT | 输入 | 处理 | `valid/ready`；与 `refill` 同拍时不接受 |
| `flush.sfence` | CSR/特权控制 / DUT | 控制 | 取消/恢复 | 单拍脉冲；优先级高于接受与完成 |
| `cfg.csr` | CSR / DUT | 控制 | 全过程实时 | 无握手；被复制为三份供各级使用 |
| `cfg.pbmt` | CSR / DUT | 控制 | 全过程实时 | 无握手；实时选择机器/虚拟化 PBMT 使能 |
| `l0.victim` | DUT / 回填观测 | 输出 | 处理 | 组合输出；反映本拍 L0 牺牲路 |
| `perf` | DUT / 性能监控 | 输出 | 完成 | 无握手；事件后两拍稳定可采 |
| `dft.mbist` | MBIST/DFT 控制器 / DUT | 双向 | 测试 | 测试模式专用；功能模式下须保持无效 |

正常路径：`req` 接受后同时发出 L0/L1 读并比较 L2/L3/SP，命中结果在响应级选择后经 `resp` 返回。控制路径：`refill` 按层级写入并产生同拍旁路比较；`bitmap.wakeup` 在无回填冲突时恢复 L0 位图并触发一次 L0 读。恢复路径：`flush.sfence`/CSR 变更丢弃在途请求、阻塞回填并按 VMID/ASID/范围失效存储项；`control.reset` 异步清空全部有效状态。

### 关键资源与冲突

| 资源 | 类型 / 容量 | 写入 / 产生 | 读取 / 消费 | 冲突 / 优先级 | 观测点 |
| --- | --- | --- | --- | --- | --- |
| L0 数据阵列 | `SRAM` 4 路 × 64 组 × 8 槽 | `refill` 且 `levelOH_l0` | 入口接受后发读 | 与 `bitmap.wakeup` 争用读口：唤醒优先 | `resp`、`l0.victim` |
| L1 数据阵列 | `SRAM` 2 路 × 4 组 × 8 槽 | `refill` 且 `levelOH_l1` | 入口接受后发读 | 与 L0 共享读发起 | `resp` |
| L2 项阵列 | `entry` 16 项 | `refill` 且 `levelOH_l2` | 入口拍比较 | 回填写入与查找同拍并存 | `resp` |
| L3 项阵列 | `entry` 16 项 | `refill` 且 `levelOH_l3` | 入口拍比较 | 回填写入与查找同拍并存 | `resp` |
| SP 项阵列 | `entry` 16 项 | `refill` 且 `levelOH_sp` | 入口拍比较 | 回填写入与查找同拍并存 | `resp` |
| L0 位图 | `reg` 64 × 4 × 8 位 | `bitmap.wakeup` 成功核查 | 命中时参与核查判定 | 回填清该（组,路）位图 | `resp` 的 `bitmapCheck_*` |
| 流水级有效位 | `reg` 3 级 | 接受/前进置位 | 各级就绪判定 | `flush.sfence`/CSR 变更同拍清零 | `req.ready`、`resp.valid` |

### 时序与状态

入口接受与响应完成之间为固定三级流水：接受拍发出 L0/L1 读，下一拍完成比较与选择并寄存响应，再下一拍输出 `resp`。`req.ready` 是下游就绪与本拍回填/唤醒冲突的组合函数：当响应级被未消费的响应占用、或本拍存在回填、或存在位图唤醒冲突时，即使流水为空 `req.ready` 也可能为 0，这是合法的“空但不可接受”，不要求存在完成握手。回填无 ready，其写入与请求查找可同拍发生，旁路比较保证响应标记正确。`flush.sfence`/CSR 变更同拍使 `resp.valid` 归零并阻塞回填；`control.reset` 异步清零后，`req.ready` 在流水清空后恢复，`resp.valid` 保持 0 直到新请求完成。公开状态/协议编码见附录 B。

```mermaid
flowchart LR
    P[页表遍历控制]
    C[页表遍历控制]
    R[CSR / 冲刷控制]
    D[MBIST / DFT 控制器]
    subgraph DUT["DUT: PtwCache"]
        IN[req 入口]
        LOOK[L0/L1 SRAM 与 L2/L3/SP 比较]
        OUT[resp 响应]
        ST[(L0/L1/L2/L3/SP 存储与位图)]
        IN --> LOOK --> OUT
        LOOK <--> ST
    end
    P -->|req| IN
    OUT -->|resp| C
    R -.->|flush / csr| LOOK
    D -.->|mbist / cgen| ST
```

## 功能行为

### P-REQ-ACCEPT：请求接受与背压

入口在本拍对下游可用性与回填/位图冲突一起求值，决定是否接受新的翻译查询。

**激励条件**：`req.valid=1`，`req` 载荷（VPN、s2xlate、来源、isFirst、isHptwReq、hptwId）稳定；无冲刷；下游可能未就绪；本拍可能同时存在 `refill.valid=1` 或位图唤醒冲突。

**处理过程**：`req.ready` 由“本流水级空闲或下游可前进”与“本拍无回填、无位图唤醒冲突”相与得到；`req.valid & req.ready` 成立的同一拍，载荷被寄存进入查找流水，并同时发出 L0/L1 读请求。请求被接受时不清除已有存储内容。

**输出与状态结果**：接受后 `req.ready` 可在下一拍因下游占用而降低；`resp` 不会因本次接受立即有效。未接受时 `resp` 状态不变，`l0.victim` 等组合观测也不代表该未接受请求。

**时延与顺序**：入口接受与响应完成之间为固定三级流水；同一拍最多接受一个请求。请求按接受顺序完成，不存在乱序返回路径。

**边界与恢复**：空流水但 `refill.valid=1`、或空流水但位图唤醒冲突时 `req.ready` 为 0（空但不可接受）；`flush.sfence`/CSR 变更同拍清零有效位并阻塞入口；`control.reset=1` 异步清空流水。

**配置裁剪**：本行为不依赖 PBMT/mBMC 配置；位图唤醒冲突仅在位图通路存在时参与，`OPEN-CONFIG-01` 说明只有 Generic 展开被复核。

**证据**：E-RTL-03、E-RTL-13。完整位置见附录 C。

### P-LAYER-LOOKUP：分层并发查找

一次查询在同一拍对 L0/L1 SRAM 发起读，并用 VPN 高位与存储的标签、ASID、VMID 和 h 位比较 L2/L3/SP，形成各层命中向量。

**激励条件**：`req` 已被接受；L0/L1 的读结果在下一拍可用；L2/L3/SP 项与 CSR 的 satp/vsatp/hgatp 值稳定。

**处理过程**：L0 以 VPN[8:3] 为组索引、VPN[37:9] 为标签、VPN[2:0] 选择 8 个 PTE 槽，4 路各自比较标签并由全局位、ASID、VMID 与 h 位共同约束；L1 以 VPN[13:12] 为组索引、VPN[37:14] 为标签、VPN[11:9] 选择 8 个 PTE 槽，2 路比较；L2 用 VPN[37:18]、L3 用 VPN[37:27] 与 16 项标签比较；SP 用完整 VPN 并按项的 `n` 位决定比较哪些 VPN 位段。两阶段请求时 ASID 取 vsatp、并比较 hgatp VMID；非两阶段请求取 satp、h 位由项与请求共同约束。

**输出与状态结果**：各层命中向量在查找级寄存；`l0.victim` 输出本拍 L0 回填/替换所选的牺牲路，与查询命中向量无关。

**时延与顺序**：SRAM 读在入口拍发出，比较在下一拍完成；L2/L3/SP 比较也在同一查找拍完成并寄存，故各层结果对齐到同一响应级。

**边界与恢复**：搜索标签全不匹配时所有命中为 0，响应仍会给出 `hit=0` 与未命中信息；`flush.sfence`/CSR 变更清除在途有效位，存储项失效由 P-FLUSH 负责。

**配置裁剪**：PBMT 使能（`cfg.pbmt`）不改变标签比较，只影响 PTE 属性合法性与回填存储内容；mBMC 位图使能不改变查找本身，只改变命中后的核查分支（见 P-BITMAP）。

**证据**：E-RTL-04、E-RTL-06、E-REL-AEDE1984263B、E-REL-24ED2F767631。完整位置见附录 C。

### P-HIT-RESP：命中判定与响应组装

按层级优先级把各层命中与存储字段组合为一次可消费的响应，并区分普通页表遍历与 HPTW 请求。

**激励条件**：查找级结果与响应级请求信息已寄存；`resp.ready` 可能为 0；`isHptwReq`、s2xlate 与来源信息随请求一同到达。

**处理过程**：`resp.hit` 取 L0 或 SP 命中，并在 s2xlate 为两阶段全使能时要求对应 PTE 槽的 `v` 有效（否则视为缺页而非命中）。页框号与属性按 L0 → SP → L1 → L2 → L3 顺序选择；`stage1_entry_0..7` 输出 8 个 PTE 槽的标签、ASID、VMID、n、pbmt、权限、层级、v、ppn、ppn_low、pf、cf。`toFsm_l1/l2/l3Hit` 与 `toFsm_ppn` 给出用于继续遍历的层级与页框号，并在 stage1 命中或 HPTW 请求时抑制；`toFsm_bitmapCheck_*` 给出核查请求、命中路、8 个 PTE 与 SP 层级；`toHptw_*` 给出 HPTW 专用命中、页框号、响应项、gpf、旁路与核查信息。`prefetch` 表示命中项来源为预取；`bypassed` 见 P-BYPASS。

**输出与状态结果**：`resp.valid` 有效时上述字段稳定；`resp.ready` 为 0 时字段保持，不被新的查找结果覆盖；消费者在 `valid & ready` 的同拍采样。

**时延与顺序**：从入口接受到 `resp` 可见为固定三级流水；`valid` 拉高后至少保持到 `ready` 为 1；响应按接受顺序给出。

**边界与恢复**：所有层都不命中时 `hit=0` 且 `toFsm_*` 提供继续遍历信息；`toFsm_l1Hit` 等不会与 stage1 命中同真；冲刷同拍清零 `resp.valid`，不产生半有效响应。

**配置裁剪**：`cfg.pbmt` 的机器/虚拟化选择参与 PTE 属性合法性判定与回填内容，不改动响应多路选择结构；mBMC 位图使能只影响 `bitmapCheck_*` 是否可能置起。

**证据**：E-RTL-05、E-RTL-08、E-RTL-09。完整位置见附录 C。

### P-REFILL：回填写入与牺牲选择

把一个 512 位 PTE 组的 8 个结果按 `levelOH_*` 选择的一层写入缓存，并在该层选择牺牲项。

**激励条件**：`refill.valid=1`，`levelOH_sp/l0/l1/l2/l3` 单热选择一层，`ptes`、`sel_pte_dup_0/2`、`req_info_dup_0/1/2` 与 `level_dup_0/2` 稳定；无对应冲刷信号。

**处理过程**：L0 以 `req_info_dup_0` 的 VPN[8:3] 为组、VPN[37:9] 为标签、ASID 取 satp/vsatp（由 s2xlate 选择）、VMID 取 hgatp，按位写入 8 个 PTE 槽的 ppn、pbmt、v、onlypf、权限，并按牺牲路写掩码写入；L1 以 `req_info_dup_1` 的 VPN[13:12] 为组、VPN[37:14] 为标签；L2/L3/SP 以 `req_info_dup_2` 的标签、ASID、VMID 与选中 PTE 写入寄存器阵列。牺牲项优先选择无效项，全有效时使用按组的伪 LRU 状态选择；L0 的 `l0.victim` 单热输出反映本拍选择。若 PTE 在对应层级不可缓存（例如末级 NAPOT 落在扇区内、PTE 无效或 PBMT 编码非法），该层写入被抑制。mBMC 位图对应位在回填该（组,路）时清除。

**输出与状态结果**：写入在 `refill.valid` 同拍生效，下一拍查找即可命中；`l0.victim` 组合给出 L0 牺牲路；`perf` 不统计回填本身。

**时延与顺序**：回填无 ready，单拍完成；同一拍至多写一层。回填与请求查找、响应输出可同拍并存，旁路比较保证响应标记正确。

**边界与恢复**：`flush.sfence`/CSR 变更同拍抑制对应层写入（L0/L1 用其前缀信号，L2/L3/SP 用第三份冲刷）；`control.reset` 清空有效状态与替换状态，恢复后必须重新回填才能命中。回填三级重复信息与 `levelOH` 的一致性由生产者保证，RTL 不做交叉校验。

**配置裁剪**：PBMT 使能在回填时按请求类型选择 hPBMTE 或 mPBMTE，影响存储的 pbmt 合法性；mBMC 关闭时位图清除仍随回填执行，但不产生核查分支。

**证据**：E-RTL-06、E-RTL-07、E-REL-AEDE1984263B、E-REL-24ED2F767631、E-REL-24D138228C30。完整位置见附录 C。

### P-BYPASS：同拍回填旁路

当回填数据与某个在途响应覆盖同一 VPN 粒度时，把该响应标记为已被回填旁路。

**激励条件**：存在已接受但尚未被消费的请求；`refill.valid=1` 且回填请求信息与该响应请求信息在对应层级粒度上匹配（L0 比较 VPN[37:3]、L1 比较 VPN[37:12]、L2 比较 VPN[37:21]、L3 比较 VPN[37:30]），并满足 s2xlate/h 一致性条件。

**处理过程**：匹配结果在响应级形成 `bypassed`；一旦匹配，标志保持到回填真正到达或响应被消费；`hit` 不因旁路被置起，响应仍按查找结果给出。HPTW 请求使用独立的旁路标志。

**输出与状态结果**：`resp.bypassed=1` 提示消费者本次翻译结果已被同拍/稍后落地的回填取代；普通与 HPTW 旁路分别输出。旁路不修改已存储内容，也不改变命中层级信息。

**时延与顺序**：旁路比较与响应同拍；标志随响应寄存，不引入额外流水级。

**边界与恢复**：回填与响应精确同拍时置位；两阶段全使能时旁路输出被屏蔽（RTL 以 `~(&s2xlate)` 门控）；冲刷丢弃在途响应后旁路标志随之失效。

**配置裁剪**：旁路结构不依赖 PBMT/mBMC 配置；`OPEN-ASSUME-01` 说明回填重复信息一致性由生产者保证。

**证据**：E-RTL-08。完整位置见附录 C。

### P-BITMAP：位图核查与 LLPTW 唤醒

在 mBMC 位图使能时，把 L0 命中转换为位图核查请求；并接收 LLPTW 的唤醒结果恢复位图与 L0 项。

**激励条件**：`cfg.csr` 的 `mbmc_BME=1` 且 `mbmc_CMODE=0`；L0 命中或 HPTW 特殊路径满足核查条件；或 `bitmap.wakeup.valid=1` 且当拍无 `refill.valid`。

**处理过程**：使能时，命中项的（组, 路, PTE 槽）若存在待核查位，则响应置 `bitmapCheck_jmp_bitmap_check` 并返回命中路、8 个 PTE 与 SP 层级；`toLLPTW` 指示该核查应转交低位大页遍历。`bitmap.wakeup` 被接受时按集合索引、标签、路信息与 PTE 下标写入核查成功位，并因一次 L0 读占用读口；若同拍存在回填，则唤醒不被接受并使入口阻塞。

**输出与状态结果**：核查位在唤醒成功时更新；回填清对应（组,路）全部 8 位；`bitmapCheck_pte` 在 SP 核查时取 SP 的 PTE，否则取 8 个 PTE 中 VPN[2:0] 选中的一项。

**时延与顺序**：核查判定与响应同拍；唤醒占用一次 L0 读口并使下拍入口 `ready` 降低。

**边界与恢复**：`bitmap.wakeup.valid=1` 且 `refill.valid=1` 时 `bitmap.wakeup.ready=0` 且 `req.ready=0`；`flush.sfence`/CSR 变更不清位图本身（位图随回填/唤醒更新），但在途核查响应被丢弃；`control.reset` 清空位图。

**配置裁剪**：`mbmc_BME=0` 或 `mbmc_CMODE=1` 时核查分支不激活，仅保留普通命中路径；`OPEN-CONFIG-01` 说明未验证其它展开配置。

**证据**：E-RTL-09、E-RTL-03。完整位置见附录 C。

### P-FLUSH：sfence 与 CSR 切换冲刷

按 sfence 语义或 CSR 变更脉冲失效缓存项并丢弃在途请求。

**激励条件**：`flush.sfence` 的 `valid=1`；或 `cfg.csr` 的 satp/vsatp/hgatp/priv_virt 变更脉冲为 1；三份复制输入分别驱动对应层级。

**处理过程**：无 hv/hg 的 sfence 按 rs1/rs2 选择失效范围：rs2 有效时按 ASID 匹配，rs1 有效时按 VMID 匹配；hv 有效时进行虚拟机地址失效，hg 有效时进行客户机地址失效；`priv_fenceVirt` 决定失效时是否比较 VMID。层级有效位与对应项按匹配结果清零。同时，冲刷信号清零三级流水有效位并阻塞该拍的 L0/L1/L2/L3/SP 回填。

**输出与状态结果**：被失效项在后续查找中不再命中；在途请求不产生 `resp`（`valid` 归零）；`req.ready` 在该拍因回填阻塞而可能降低。

**时延与顺序**：冲刷为单拍生效；同拍的回填被抑制，两者不产生部分写入。

**边界与恢复**：三份 sfence/CSR 输入分别作用于 L0、L1、L2/L3/SP 相关逻辑，RTL 假设它们描述同一事件；不满足时可能出现层级间失效不一致，属环境假设。`control.reset` 优先于冲刷，异步清空全部状态。

**配置裁剪**：`priv_fenceVirt` 为实时输入，改变失效时是否比较 VMID，无需复位即生效。

**证据**：E-RTL-10、E-RTL-13。完整位置见附录 C。

### P-PERF：性能事件计数

对访问、各层命中、入口阻塞与响应阻塞计数，供性能监控采样。

**激励条件**：请求在响应级被消费、或入口有请求未接受、或响应有效但未被接受；来源为预取（`source==2`）的访问不计入基础访问事件。

**处理过程**：8 个 6 位计数器分别统计：基础有效访问、L2 命中（非 L1）、L1 命中（非整体命中）、L0 命中、SP 命中、整体命中、入口阻塞、响应阻塞。事件先寄存一拍，再寄存一拍输出，故 `perf` 相对事件有两拍延迟。

**输出与状态结果**：`perf` 输出为 6 位无符号计数，按周期递增并在 6 位处回绕；计数不区分具体请求来源，除预取过滤外不做其它过滤。

**时延与顺序**：事件到输出固定两拍；计数之间相互独立，可同拍多路递增。

**边界与恢复**：`control.reset` 清零计数；冲刷不单独清零计数，被丢弃的在途请求不会产生响应事件。`perf` 仅观测，不参与功能判定。

**配置裁剪**：预取过滤由 `req.source` 编码决定，与 PBMT/mBMC 配置无关。

**证据**：E-RTL-11、E-RTL-03。完整位置见附录 C。

### P-DFT：MBIST/DFT 旁路与时钟门控

提供对 L0/L1 SRAM 的存储测试通道和时钟门控测试使能。

**激励条件**：`dft.mbist` 的 `boreChildrenBd_bore_*`（L0）或 `bore_1_*`（L1）测试请求有效；`sigFromSrams_*` 为对应 SRAM 的旁路/保持/辅助时钟控制；`cg_bore_cgen` 为时钟门控测试使能。

**处理过程**：测试请求经 L0/L1 的 SRAM 包装器选择测试地址、读使能、写使能与写数据，覆盖正常访问；`sigFromSrams_*` 直接送入各 SRAM 实例的 DFT 控制端口；`cg_bore_cgen` 与功能使能相或后驱动两个时钟门控单元的测试使能，使 SRAM 时钟可在测试下强制打开。功能模式下测试端口须保持无效，否则会干扰正常读写。

**输出与状态结果**：测试读数据经 `bore_outdata`/`bore_1_outdata` 返回；测试写会改变对应 SRAM 内容，功能模式下不得发起。

**时延与顺序**：测试访问与 SRAM 正常读写在包装器内互斥选择；测试使能优先于功能读发起。

**边界与恢复**：`control.reset` 只清控制寄存器，不复位 SRAM 内容；测试后可读内容不确定，必须重新回填。MBIST 具体时序待 DFT 规格确认。

**配置裁剪**：DFT 端口在功能配置下存在但不使用；`OPEN-IMPL-01` 记录 MBIST 时序未由本次证据确认。

**证据**：E-RTL-12、E-REL-24D138228C30、E-REL-869B2BA1E004、E-REL-425703037C33。完整位置见附录 C。

### P-RESET：异步复位与初值

异步高有效复位清空所有有效状态与查表元数据，使复位释放后不会产生伪命中。

**激励条件**：`control.reset=1`，与 `control.clock` 异步。

**处理过程**：复位异步清零流水级有效位、L0/L1 有效向量与全局/ASID/VMID/h 元数据、L2/L3/SP 有效位与项、L0 位图、替换状态与性能计数。SRAM 数据内容不被复位写入。

**输出与状态结果**：复位期间 `resp.valid=0`；`req.ready` 在流水清空后为 1（除非同时存在回填/唤醒冲突）；`l0.victim` 回到确定初值；`perf` 为 0。

**时延与顺序**：复位释放后第一个上升沿即可接受新请求；复位不等待任何握手。

**边界与恢复**：由于有效向量被清零，SRAM 中未知内容不会造成命中；必须经 `refill` 重新写入并置有效后才能命中。复位与 `flush.sfence` 同拍时复位优先。

**配置裁剪**：复位对所有配置一致；`OPEN-ASSUME-03` 说明 SRAM 宏复位后内容未知属外部假设。

**证据**：E-RTL-13、E-RTL-03。完整位置见附录 C。

## 验证策略与 Testplan

### 验证策略

以参考模型（按 VPN/s2xlate/CSR 计算期望命中层级、页框号与 PTE 槽）与 scoreboard 为主，覆盖普通命中、未命中、多级并发、回填后命中、同拍旁路、位图核查与冲刷恢复；用断言约束 ready/valid 协议、空但不可接受、载荷保持、单层回填、取消优先级与复位不产生伪命中。形式化仅规划不运行；覆盖率按“有效观察事件”分箱，空选择/等待分箱在 `req.ready=0` 或 `bitmap.wakeup.ready=0` 时采样，不要求完成握手。

**优先级原则**

- `P0`：请求接受/响应消费协议、命中结果与页框号错误、冲刷后仍命中或死锁、复位后伪命中。
- `P1`：回填写入丢层/覆盖错误、同拍旁路标志、位图核查转交、性能计数错位、CSR 实时切换。
- `P2`：边界取值覆盖、DFT 端口不影响功能路径的可观测性。

### 验证架构与采样点

| 组件 | 责任 | 输入 / 输出 | 采样点或工件 |
| --- | --- | --- | --- |
| `stimulus` | 产生合法与边界请求、回填、唤醒、冲刷 | `req`、`refill`、`bitmap.wakeup`、`flush.sfence`、`cfg.csr` | 驱动前一拍准备载荷，保持到接受 |
| `reference model` | 维护各层期望内容与失效 | 事件流 | 期望命中/页框号/PTE 槽 |
| `monitor` | 采集接受、响应、回填、旁路、核查、冲刷 | `req`、`resp`、`refill`、`flush.sfence` | 事务记录 |
| `checker` | 比较 `resp` 与模型，检查顺序与保持 | monitor / model | scoreboard 差异报告 |
| `formal harness` | 约束时钟复位与单层回填，观察 `resp` | DUT / assumptions | 未编译；规划中 |

### 功能分组

`<FG-API>`

- FC-INPUT-CONTRACT：`req` 的 ready/valid 接受与载荷保持、`refill` 单层单拍、`bitmap.wakeup` 的接受与冲突。

`<FG-CORE>`

- FC-BEHAVIOR：分层查找、命中优先级、响应组装、回填后命中、旁路标志与位图核查。

`<FG-RECOVERY>`

- FC-RECOVERY：sfence/CSR 变更的在途取消与存储失效、异步复位后的无伪命中。

`<FG-CONFIG>`

- FC-CONFIG：DFT 端口在功能模式下的隔离，以及 `cfg.pbmt`/mBMC 配置不影响查找结构。

`<FG-OBSERVE>`

- FC-OBSERVE：性能事件计数的正确性与延迟。

### Testplan

| 优先级 | FC | CK | Style | 关联行为 | 检查机制 | 激励 / 前置条件 | 可观察结果 | Coverage / 场景 | 关闭标准 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| P0 | `FC-INPUT-CONTRACT` | `CK-API-REQ` | Assume | `P-REQ-ACCEPT` | Assertion | `req.valid` 稳定，`req.ready` 任意 | `req.valid & req.ready` 时载荷被接受，`resp` 不半有效 | `COV-NORMAL` / `CASE-NORMAL` | 协议断言在受约束激励下无失败 |
| P0 | `FC-INPUT-CONTRACT` | `CK-API-REFILL` | Assume | `P-REFILL` | Assertion | `refill.valid=1` 且 `levelOH_*` 单热 | 无 ready、单拍单层写入，同拍可查 | `COV-BOUNDARY` / `CASE-BOUNDARY` | levelOH 单热与单层写入断言通过 |
| P1 | `FC-INPUT-CONTRACT` | `CK-API-BITMAP` | Assume | `P-BITMAP` | Assertion | `bitmap.wakeup.valid` 与 `refill.valid` 同拍组合 | `bitmap.wakeup.ready` 与 `req.ready` 同拍拉低 | `COV-CONFIG` / `CASE-CONFIG` | 冲突拍 ready 断言通过 |
| P0 | `FC-BEHAVIOR` | `CK-HIT-PRIO` | Seq | `P-LAYER-LOOKUP`、`P-HIT-RESP` | Scoreboard | 预置 L0/L1/L2/L3/SP 命中组合与未命中 | `resp.hit`、层级命中、ppn、PTE 槽与模型一致 | `COV-NORMAL` / `CASE-NORMAL` | 全部组合结果与模型一致 |
| P0 | `FC-BEHAVIOR` | `CK-REFILL-EFFECT` | Seq | `P-REFILL`、`P-LAYER-LOOKUP` | Scoreboard | 回填一层后立即查询同 VPN | 下一拍查询命中并返回回填 PTE 字段 | `COV-NORMAL` / `CASE-NORMAL` | 回填后命中与字段检查通过 |
| P1 | `FC-BEHAVIOR` | `CK-BYPASS-FLAG` | Seq | `P-BYPASS` | Scoreboard | 在途响应与同 VPN 回填同拍或相邻拍 | `resp.bypassed` 置起，`hit` 不变 | `COV-BOUNDARY` / `CASE-BOUNDARY` | 旁路标志与模型一致 |
| P1 | `FC-BEHAVIOR` | `CK-BITMAP-CHECK` | Seq | `P-BITMAP`、`P-HIT-RESP` | Scoreboard | mBMC 使能且 L0 命中待核查 | `bitmapCheck_jmp_bitmap_check`、8 PTE、hitway、SPlevel 正确 | `COV-CONFIG` / `CASE-CONFIG` | 核查字段与模型一致 |
| P1 | `FC-OBSERVE` | `CK-PERF-COUNT` | Seq | `P-PERF` | Scoreboard | 构造命中/未命中/阻塞序列 | `perf` 两拍后与事件计数一致 | `COV-OBSERVE` / `CASE-NORMAL` | 计数与延迟检查通过 |
| P1 | `FC-BEHAVIOR` | `CK-COVER-BOUNDARY` | Cover | `P-REQ-ACCEPT`、`P-REFILL` | Coverage | 满流水、回填阻塞入口、唤醒冲突、全未命中 | 等待/空选择分箱按 `ready=0` 采样 | `COV-BOUNDARY` / `CASE-BOUNDARY` | 各边界分箱命中且保护条件有效 |
| P1 | `FC-RECOVERY` | `CK-FLUSH-EFFECT` | Seq | `P-FLUSH` | Assertion + scoreboard | 在途若干请求后施加 sfence/CSR 变更 | 在途请求无 `resp`，被失效项不再命中 | `COV-RECOVERY` / `CASE-RECOVERY` | 取消与失效检查通过 |
| P0 | `FC-RECOVERY` | `CK-RESET-RECOVERY` | Seq | `P-RESET` | Assertion | 任意状态下拉高再释放 `control.reset` | `resp.valid=0`，释放后无伪命中 | `COV-RECOVERY` / `CASE-RECOVERY` | 复位后无伪命中且可重新接受 |
| P1 | `FC-CONFIG` | `CK-DFT-BYPASS` | Assume | `P-DFT` | Assertion | 功能模式下 DFT 端口保持无效 | 查找/响应与无 DFT 时一致 | `COV-CONFIG` / `CASE-CONFIG` | DFT 无效时功能断言通过 |

### Coverage Summary

| Coverage ID | 目标行为 | 观察事件 | 重要取值 / 分箱 | 依赖 / 交叉 | 非法 / 忽略条件 | 有效性保护 | 关闭标准 | 状态 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `COV-NORMAL` | 正常命中与回填后命中 | `resp.valid & resp.ready` | L0/SP/L1/L2/L3 命中、全未命中、回填后命中 | 层级 × s2xlate | 冲刷拍不采样 | scoreboard 通过 | 每种命中层级与未命中均命中 | Planned |
| `COV-BOUNDARY` | 背压、空但不可接受、单层回填、旁路 | `req.ready=0`、`refill.valid=1`、`resp.bypassed=1` | 满流水/回填阻塞/唤醒冲突/同拍旁路 | 事件 × 流水占用 | 未接受请求不采样 `resp` | 协议断言通过 | 各边界分箱命中 | Planned |
| `COV-RECOVERY` | 冲刷与复位恢复 | `flush.sfence.valid`、`control.reset` 上升沿 | sfence/vsatp/hgatp/priv 变更、复位 | 事件 × 在途请求数 | 复位期间不采样响应 | 取消与无伪命中检查通过 | 冲刷与复位分箱均命中 | Planned |
| `COV-CONFIG` | PBMT/mBMC/DFT 配置 | 配置组合下的命中与核查 | BME/CMODE 组合、m/hPBMTE、DFT 无效 | 配置 × 命中层级 | 配置切换拍不采样 | 模型与断言通过 | 各配置分箱命中 | Planned |
| `COV-OBSERVE` | 性能计数 | 事件后两拍的 `perf` 采样 | 访问/各层命中/阻塞 | 事件 × 计数通道 | 计数回绕拍标记 | 计数检查通过 | 8 个计数通道均命中 | Planned |

## 形式化属性契约

### 契约边界与执行条件

| 项目 | 约束或定义 | 依据 / 状态 |
| --- | --- | --- |
| 时钟与复位 | 上升沿采样，`control.reset` 异步高有效；复位释放后流水为空 | `E-RTL-13` |
| X 态与未知值 | 采样要求 `req`/`refill`/CSR 输入无 X；SRAM 未知内容被有效向量屏蔽 | `E-RTL-13` / `OPEN-ASSUME-03` |
| 公平性与等待界限 | `resp.ready` 最终为 1 时响应必须前进；无内部公平仲裁；最大等待受下游握手约束 | `E-RTL-03` |
| Harness 边界 | 绑定 `PtwCache` 顶层，约束单层回填与复制输入一致，观察 `req`/`resp` | `E-RTL-02` / `OPEN-ASSUME-01`、`OPEN-ASSUME-02` |

### 属性实现状态

| CK | 类型 | 契约 | 当前实现 | 属性状态 | 签核状态 |
| --- | --- | --- | --- | --- | --- |
| `CK-API-REQ` | Assume | 未接受请求载荷保持；`resp` 不与接受同拍有效 | 未实现 | Planned | OPEN |
| `CK-API-REFILL` | Assume | `levelOH_*` 单热；回填单拍一层 | 未实现 | Planned | OPEN |
| `CK-API-BITMAP` | Assume | 唤醒与回填同拍时 `ready=0` | 未实现 | Planned | OPEN |
| `CK-HIT-PRIO` | Assert | 命中层级与 ppn 按 L0→SP→L1→L2→L3 选择 | 未实现 | Planned | OPEN |
| `CK-REFILL-EFFECT` | Assert | 回填后同 VPN 查询命中并返回写入字段 | 未实现 | Planned | OPEN |
| `CK-BYPASS-FLAG` | Assert | 同 VPN 回填时 `bypassed` 置起且 `hit` 不变 | 未实现 | Planned | OPEN |
| `CK-BITMAP-CHECK` | Assert | 核查命中时返回 8 PTE 与正确 hitway/SPlevel | 未实现 | Planned | OPEN |
| `CK-PERF-COUNT` | Assert | `perf` 等于两拍前事件计数 | 未实现 | Planned | OPEN |
| `CK-COVER-BOUNDARY` | Cover | 背压、回填和唤醒冲突可达 | 未实现 | Planned | OPEN |
| `CK-FLUSH-EFFECT` | Assert | 冲刷后在途无 `resp` 且失效项不再命中 | 未实现 | Planned | OPEN |
| `CK-RESET-RECOVERY` | Assert | 复位期间 `resp.valid=0`，释放后无伪命中 | 未实现 | Planned | OPEN |
| `CK-DFT-BYPASS` | Assume | DFT 端口无效时不影响功能路径 | 未实现 | Planned | OPEN |

### Assume

`CK-API-REQ`：`req.valid` 拉高后载荷保持到 `req.valid & req.ready` 或撤销；不接受时生产者不改变载荷。`CK-API-REFILL`：`levelOH_sp/l0/l1/l2/l3` 至多一位为 1，且 `req_info_dup_0/1/2`、`level_dup_0/2` 与 `sel_pte_dup_0/2` 描述同一回填事件；`refill.valid` 为单拍。`CK-API-BITMAP`：`bitmap.wakeup.valid` 保持到 `ready`，且唤醒标签与待恢复项一致。`CK-DFT-BYPASS`：功能模式下所有 `boreChildrenBd_*` 请求与 `sigFromSrams_*` 控制无效，`cg_bore_cgen=0`。

### Assert

`CK-HIT-PRIO`：响应级各层命中向量互斥优先级与 L0→SP→L1→L2→L3 一致，ppn 与权限取自同一命中项；`s2xlate=2'b11` 时 `hit` 还要求所选 PTE 槽 `v=1`。`CK-REFILL-EFFECT`：回填后下一次同 VPN 且同 h/s2xlate 的查询必须命中且字段等于写入值（除非期间冲刷）。`CK-BYPASS-FLAG`：`bypassed` 只在 VPN 粒度匹配的回填事件存在时置起，且 `hit` 不因旁路改变。`CK-BITMAP-CHECK`：核查置起时 8 个 PTE 与 `bitmapCheck_pte` 来自同一命中项，`hitway` 单热，`SPlevel` 在 SP 核查时等于项层级。`CK-PERF-COUNT`：输出等于两拍前对应事件计数（6 位回绕）。`CK-FLUSH-EFFECT`：冲刷同拍及之后不得为被丢弃请求产生 `resp`；被失效项在后续查询不命中。`CK-RESET-RECOVERY`：复位期间及释放后首拍 `resp.valid=0`；重新回填前同 VPN 查询不命中。

### Cover

`CK-COVER-BOUNDARY`：在协议与结果检查通过时分别覆盖“满流水导致 `req.ready=0`”“`refill.valid=1` 导致空流水 `req.ready=0`”“唤醒与回填同拍冲突”“同拍旁路”四个分箱；等待类分箱在 `ready=0` 的有效等待事件采样，不要求完成握手。

## Sign-off 与开放项

### 开放项

| ID | 缺口或问题 | 影响 | 关闭动作与所需证据 | 状态 |
| --- | --- | --- | --- | --- |
| `OPEN-TOOL-01` | 未运行仿真、综合、回归、断言编译、formal 与 coverage | 验证结论 | 建立环境并运行，保存日志与覆盖工件 | Open |
| `OPEN-ASSUME-01` | 回填 `req_info_dup_0/1/2`、`level_dup_0/2`、`sel_pte_dup_0/2` 的一致性与 `levelOH` 单热仅由生产者保证 | 回填写入与旁路 | 在接口协议中固定并加入断言/驱动生成约束 | Open |
| `OPEN-ASSUME-02` | `sfence_dup_0/1/2` 与 `csr_dup_0/1/2` 需描述同一事件，RTL 不交叉校验 | 冲刷一致性 | 明确复制输入的等价约束并加入断言 | Open |
| `OPEN-ASSUME-03` | L0/L1 SRAM 宏复位后内容未知，行为级模型不覆盖实际宏时序 | 复位后行为 | 使用目标 SRAM 模型或门级时序复核 | Open |
| `OPEN-IMPL-01` | MBIST 具体时序（地址/读写使能/响应）未由 DFT 规格确认 | DFT 行为 | 提供 DFT 规格并对照 `MbistPipePtwL0/1` 与 SRAM 端口复核 | Open |
| `OPEN-CONFIG-01` | 仅复核 Generic 单一 firtool 展开；其它容量/参数展开未提供 | 配置覆盖 | 提供其它配置的证据与端口映射 | Open |

### 签核状态

| 项目 | 状态 | 依据 |
| --- | --- | --- |
| I/O mapping | Pass | 附录 A / `E-RTL-01`、`E-RTL-02` |
| Testplan | Review | `FC-INPUT-CONTRACT`、`FC-BEHAVIOR`、`FC-RECOVERY`、`FC-CONFIG`、`FC-OBSERVE` |
| Formal / assertion | Unrun | `OPEN-TOOL-01` |
| Regression / coverage | Unrun | `OPEN-TOOL-01` |
| 当前文档状态 | Draft | 质量报告与 `OPEN-TOOL-01` |


## 附录 A：I/O 定义与接口约束

| IO-ID | 正文逻辑接口 | 源字段 / 端口分组 | 定义位置 | 方向 / 位宽 | 配置状态 | 精确 RTL I/O | 协议 / 对端 | 证据 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `IO-000` | `control.clock` | 控制 | `outputs/evidence/PtwCache.preprocessed.sv:777` | `I/1` | Generated | `clock` | 时钟 | `E-RTL-PORTS` |
| `IO-001` | `control.reset` | 控制 | `outputs/evidence/PtwCache.preprocessed.sv:778` | `I/1` | Generated | `reset` | 复位 | `E-RTL-PORTS` |
| `IO-002` | `cfg.pbmt` | 配置 | `outputs/evidence/PtwCache.preprocessed.sv:779` | `I/1` | Generated | `io_csr_mPBMTE` | CSR | `E-RTL-PORTS` |
| `IO-003` | `cfg.pbmt` | 配置 | `outputs/evidence/PtwCache.preprocessed.sv:780` | `I/1` | Generated | `io_csr_hPBMTE` | CSR | `E-RTL-PORTS` |
| `IO-004` | `req` | 请求 | `outputs/evidence/PtwCache.preprocessed.sv:781` | `O/1` | Generated | `io_req_ready` | 遍历 | `E-RTL-PORTS` |
| `IO-005` | `req` | 请求 | `outputs/evidence/PtwCache.preprocessed.sv:782` | `I/1` | Generated | `io_req_valid` | 遍历 | `E-RTL-PORTS` |
| `IO-006` | `req` | 请求 | `outputs/evidence/PtwCache.preprocessed.sv:783` | `I/38` | Generated | `io_req_bits_req_info_vpn` | 遍历 | `E-RTL-PORTS` |
| `IO-007` | `req` | 请求 | `outputs/evidence/PtwCache.preprocessed.sv:784` | `I/2` | Generated | `io_req_bits_req_info_s2xlate` | 遍历 | `E-RTL-PORTS` |
| `IO-008` | `req` | 请求 | `outputs/evidence/PtwCache.preprocessed.sv:785` | `I/2` | Generated | `io_req_bits_req_info_source` | 遍历 | `E-RTL-PORTS` |
| `IO-009` | `req` | 请求 | `outputs/evidence/PtwCache.preprocessed.sv:786` | `I/1` | Generated | `io_req_bits_isFirst` | 遍历 | `E-RTL-PORTS` |
| `IO-010` | `req` | 请求 | `outputs/evidence/PtwCache.preprocessed.sv:787` | `I/1` | Generated | `io_req_bits_isHptwReq` | 遍历 | `E-RTL-PORTS` |
| `IO-011` | `req` | 请求 | `outputs/evidence/PtwCache.preprocessed.sv:788` | `I/3` | Generated | `io_req_bits_hptwId` | 遍历 | `E-RTL-PORTS` |
| `IO-012` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:789` | `I/1` | Generated | `io_resp_ready` | 遍历 | `E-RTL-PORTS` |
| `IO-013` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:790` | `O/1` | Generated | `io_resp_valid` | 遍历 | `E-RTL-PORTS` |
| `IO-014` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:791` | `O/38` | Generated | `io_resp_bits_req_info_vpn` | 遍历 | `E-RTL-PORTS` |
| `IO-015` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:792` | `O/2` | Generated | `io_resp_bits_req_info_s2xlate` | 遍历 | `E-RTL-PORTS` |
| `IO-016` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:793` | `O/2` | Generated | `io_resp_bits_req_info_source` | 遍历 | `E-RTL-PORTS` |
| `IO-017` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:794` | `O/1` | Generated | `io_resp_bits_isFirst` | 遍历 | `E-RTL-PORTS` |
| `IO-018` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:795` | `O/1` | Generated | `io_resp_bits_hit` | 遍历 | `E-RTL-PORTS` |
| `IO-019` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:796` | `O/1` | Generated | `io_resp_bits_prefetch` | 遍历 | `E-RTL-PORTS` |
| `IO-020` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:797` | `O/1` | Generated | `io_resp_bits_bypassed` | 遍历 | `E-RTL-PORTS` |
| `IO-021` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:798` | `O/1` | Generated | `io_resp_bits_toFsm_l3Hit` | 遍历 | `E-RTL-PORTS` |
| `IO-022` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:799` | `O/1` | Generated | `io_resp_bits_toFsm_l2Hit` | 遍历 | `E-RTL-PORTS` |
| `IO-023` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:800` | `O/1` | Generated | `io_resp_bits_toFsm_l1Hit` | 遍历 | `E-RTL-PORTS` |
| `IO-024` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:801` | `O/38` | Generated | `io_resp_bits_toFsm_ppn` | 遍历 | `E-RTL-PORTS` |
| `IO-025` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:802` | `O/1` | Generated | `io_resp_bits_toFsm_stage1Hit` | 遍历 | `E-RTL-PORTS` |
| `IO-026` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:803` | `O/1` | Generated | `io_resp_bits_toFsm_bitmapCheck_jmp_bitmap_check` | 遍历 | `E-RTL-PORTS` |
| `IO-027` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:804` | `O/1` | Generated | `io_resp_bits_toFsm_bitmapCheck_toLLPTW` | 遍历 | `E-RTL-PORTS` |
| `IO-028` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:805` | `O/4` | Generated | `io_resp_bits_toFsm_bitmapCheck_hitway` | 遍历 | `E-RTL-PORTS` |
| `IO-029` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:806` | `O/64` | Generated | `io_resp_bits_toFsm_bitmapCheck_pte` | 遍历 | `E-RTL-PORTS` |
| `IO-030` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:807` | `O/64` | Generated | `io_resp_bits_toFsm_bitmapCheck_ptes_0` | 遍历 | `E-RTL-PORTS` |
| `IO-031` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:808` | `O/64` | Generated | `io_resp_bits_toFsm_bitmapCheck_ptes_1` | 遍历 | `E-RTL-PORTS` |
| `IO-032` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:809` | `O/64` | Generated | `io_resp_bits_toFsm_bitmapCheck_ptes_2` | 遍历 | `E-RTL-PORTS` |
| `IO-033` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:810` | `O/64` | Generated | `io_resp_bits_toFsm_bitmapCheck_ptes_3` | 遍历 | `E-RTL-PORTS` |
| `IO-034` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:811` | `O/64` | Generated | `io_resp_bits_toFsm_bitmapCheck_ptes_4` | 遍历 | `E-RTL-PORTS` |
| `IO-035` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:812` | `O/64` | Generated | `io_resp_bits_toFsm_bitmapCheck_ptes_5` | 遍历 | `E-RTL-PORTS` |
| `IO-036` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:813` | `O/64` | Generated | `io_resp_bits_toFsm_bitmapCheck_ptes_6` | 遍历 | `E-RTL-PORTS` |
| `IO-037` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:814` | `O/64` | Generated | `io_resp_bits_toFsm_bitmapCheck_ptes_7` | 遍历 | `E-RTL-PORTS` |
| `IO-038` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:815` | `O/1` | Generated | `io_resp_bits_toFsm_bitmapCheck_cfs_0` | 遍历 | `E-RTL-PORTS` |
| `IO-039` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:816` | `O/1` | Generated | `io_resp_bits_toFsm_bitmapCheck_cfs_1` | 遍历 | `E-RTL-PORTS` |
| `IO-040` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:817` | `O/1` | Generated | `io_resp_bits_toFsm_bitmapCheck_cfs_2` | 遍历 | `E-RTL-PORTS` |
| `IO-041` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:818` | `O/1` | Generated | `io_resp_bits_toFsm_bitmapCheck_cfs_3` | 遍历 | `E-RTL-PORTS` |
| `IO-042` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:819` | `O/1` | Generated | `io_resp_bits_toFsm_bitmapCheck_cfs_4` | 遍历 | `E-RTL-PORTS` |
| `IO-043` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:820` | `O/1` | Generated | `io_resp_bits_toFsm_bitmapCheck_cfs_5` | 遍历 | `E-RTL-PORTS` |
| `IO-044` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:821` | `O/1` | Generated | `io_resp_bits_toFsm_bitmapCheck_cfs_6` | 遍历 | `E-RTL-PORTS` |
| `IO-045` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:822` | `O/1` | Generated | `io_resp_bits_toFsm_bitmapCheck_cfs_7` | 遍历 | `E-RTL-PORTS` |
| `IO-046` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:823` | `O/2` | Generated | `io_resp_bits_toFsm_bitmapCheck_SPlevel` | 遍历 | `E-RTL-PORTS` |
| `IO-047` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:824` | `O/35` | Generated | `io_resp_bits_stage1_entry_0_tag` | 遍历 | `E-RTL-PORTS` |
| `IO-048` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:825` | `O/16` | Generated | `io_resp_bits_stage1_entry_0_asid` | 遍历 | `E-RTL-PORTS` |
| `IO-049` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:826` | `O/14` | Generated | `io_resp_bits_stage1_entry_0_vmid` | 遍历 | `E-RTL-PORTS` |
| `IO-050` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:827` | `O/1` | Generated | `io_resp_bits_stage1_entry_0_n` | 遍历 | `E-RTL-PORTS` |
| `IO-051` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:828` | `O/2` | Generated | `io_resp_bits_stage1_entry_0_pbmt` | 遍历 | `E-RTL-PORTS` |
| `IO-052` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:829` | `O/1` | Generated | `io_resp_bits_stage1_entry_0_perm_d` | 遍历 | `E-RTL-PORTS` |
| `IO-053` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:830` | `O/1` | Generated | `io_resp_bits_stage1_entry_0_perm_a` | 遍历 | `E-RTL-PORTS` |
| `IO-054` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:831` | `O/1` | Generated | `io_resp_bits_stage1_entry_0_perm_g` | 遍历 | `E-RTL-PORTS` |
| `IO-055` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:832` | `O/1` | Generated | `io_resp_bits_stage1_entry_0_perm_u` | 遍历 | `E-RTL-PORTS` |
| `IO-056` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:833` | `O/1` | Generated | `io_resp_bits_stage1_entry_0_perm_x` | 遍历 | `E-RTL-PORTS` |
| `IO-057` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:834` | `O/1` | Generated | `io_resp_bits_stage1_entry_0_perm_w` | 遍历 | `E-RTL-PORTS` |
| `IO-058` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:835` | `O/1` | Generated | `io_resp_bits_stage1_entry_0_perm_r` | 遍历 | `E-RTL-PORTS` |
| `IO-059` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:836` | `O/2` | Generated | `io_resp_bits_stage1_entry_0_level` | 遍历 | `E-RTL-PORTS` |
| `IO-060` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:837` | `O/1` | Generated | `io_resp_bits_stage1_entry_0_v` | 遍历 | `E-RTL-PORTS` |
| `IO-061` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:838` | `O/41` | Generated | `io_resp_bits_stage1_entry_0_ppn` | 遍历 | `E-RTL-PORTS` |
| `IO-062` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:839` | `O/3` | Generated | `io_resp_bits_stage1_entry_0_ppn_low` | 遍历 | `E-RTL-PORTS` |
| `IO-063` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:840` | `O/1` | Generated | `io_resp_bits_stage1_entry_0_pf` | 遍历 | `E-RTL-PORTS` |
| `IO-064` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:841` | `O/1` | Generated | `io_resp_bits_stage1_entry_0_cf` | 遍历 | `E-RTL-PORTS` |
| `IO-065` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:842` | `O/35` | Generated | `io_resp_bits_stage1_entry_1_tag` | 遍历 | `E-RTL-PORTS` |
| `IO-066` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:843` | `O/16` | Generated | `io_resp_bits_stage1_entry_1_asid` | 遍历 | `E-RTL-PORTS` |
| `IO-067` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:844` | `O/14` | Generated | `io_resp_bits_stage1_entry_1_vmid` | 遍历 | `E-RTL-PORTS` |
| `IO-068` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:845` | `O/1` | Generated | `io_resp_bits_stage1_entry_1_n` | 遍历 | `E-RTL-PORTS` |
| `IO-069` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:846` | `O/2` | Generated | `io_resp_bits_stage1_entry_1_pbmt` | 遍历 | `E-RTL-PORTS` |
| `IO-070` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:847` | `O/1` | Generated | `io_resp_bits_stage1_entry_1_perm_d` | 遍历 | `E-RTL-PORTS` |
| `IO-071` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:848` | `O/1` | Generated | `io_resp_bits_stage1_entry_1_perm_a` | 遍历 | `E-RTL-PORTS` |
| `IO-072` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:849` | `O/1` | Generated | `io_resp_bits_stage1_entry_1_perm_g` | 遍历 | `E-RTL-PORTS` |
| `IO-073` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:850` | `O/1` | Generated | `io_resp_bits_stage1_entry_1_perm_u` | 遍历 | `E-RTL-PORTS` |
| `IO-074` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:851` | `O/1` | Generated | `io_resp_bits_stage1_entry_1_perm_x` | 遍历 | `E-RTL-PORTS` |
| `IO-075` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:852` | `O/1` | Generated | `io_resp_bits_stage1_entry_1_perm_w` | 遍历 | `E-RTL-PORTS` |
| `IO-076` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:853` | `O/1` | Generated | `io_resp_bits_stage1_entry_1_perm_r` | 遍历 | `E-RTL-PORTS` |
| `IO-077` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:854` | `O/2` | Generated | `io_resp_bits_stage1_entry_1_level` | 遍历 | `E-RTL-PORTS` |
| `IO-078` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:855` | `O/1` | Generated | `io_resp_bits_stage1_entry_1_v` | 遍历 | `E-RTL-PORTS` |
| `IO-079` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:856` | `O/41` | Generated | `io_resp_bits_stage1_entry_1_ppn` | 遍历 | `E-RTL-PORTS` |
| `IO-080` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:857` | `O/3` | Generated | `io_resp_bits_stage1_entry_1_ppn_low` | 遍历 | `E-RTL-PORTS` |
| `IO-081` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:858` | `O/1` | Generated | `io_resp_bits_stage1_entry_1_pf` | 遍历 | `E-RTL-PORTS` |
| `IO-082` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:859` | `O/1` | Generated | `io_resp_bits_stage1_entry_1_cf` | 遍历 | `E-RTL-PORTS` |
| `IO-083` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:860` | `O/35` | Generated | `io_resp_bits_stage1_entry_2_tag` | 遍历 | `E-RTL-PORTS` |
| `IO-084` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:861` | `O/16` | Generated | `io_resp_bits_stage1_entry_2_asid` | 遍历 | `E-RTL-PORTS` |
| `IO-085` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:862` | `O/14` | Generated | `io_resp_bits_stage1_entry_2_vmid` | 遍历 | `E-RTL-PORTS` |
| `IO-086` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:863` | `O/1` | Generated | `io_resp_bits_stage1_entry_2_n` | 遍历 | `E-RTL-PORTS` |
| `IO-087` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:864` | `O/2` | Generated | `io_resp_bits_stage1_entry_2_pbmt` | 遍历 | `E-RTL-PORTS` |
| `IO-088` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:865` | `O/1` | Generated | `io_resp_bits_stage1_entry_2_perm_d` | 遍历 | `E-RTL-PORTS` |
| `IO-089` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:866` | `O/1` | Generated | `io_resp_bits_stage1_entry_2_perm_a` | 遍历 | `E-RTL-PORTS` |
| `IO-090` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:867` | `O/1` | Generated | `io_resp_bits_stage1_entry_2_perm_g` | 遍历 | `E-RTL-PORTS` |
| `IO-091` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:868` | `O/1` | Generated | `io_resp_bits_stage1_entry_2_perm_u` | 遍历 | `E-RTL-PORTS` |
| `IO-092` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:869` | `O/1` | Generated | `io_resp_bits_stage1_entry_2_perm_x` | 遍历 | `E-RTL-PORTS` |
| `IO-093` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:870` | `O/1` | Generated | `io_resp_bits_stage1_entry_2_perm_w` | 遍历 | `E-RTL-PORTS` |
| `IO-094` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:871` | `O/1` | Generated | `io_resp_bits_stage1_entry_2_perm_r` | 遍历 | `E-RTL-PORTS` |
| `IO-095` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:872` | `O/2` | Generated | `io_resp_bits_stage1_entry_2_level` | 遍历 | `E-RTL-PORTS` |
| `IO-096` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:873` | `O/1` | Generated | `io_resp_bits_stage1_entry_2_v` | 遍历 | `E-RTL-PORTS` |
| `IO-097` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:874` | `O/41` | Generated | `io_resp_bits_stage1_entry_2_ppn` | 遍历 | `E-RTL-PORTS` |
| `IO-098` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:875` | `O/3` | Generated | `io_resp_bits_stage1_entry_2_ppn_low` | 遍历 | `E-RTL-PORTS` |
| `IO-099` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:876` | `O/1` | Generated | `io_resp_bits_stage1_entry_2_pf` | 遍历 | `E-RTL-PORTS` |
| `IO-100` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:877` | `O/1` | Generated | `io_resp_bits_stage1_entry_2_cf` | 遍历 | `E-RTL-PORTS` |
| `IO-101` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:878` | `O/35` | Generated | `io_resp_bits_stage1_entry_3_tag` | 遍历 | `E-RTL-PORTS` |
| `IO-102` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:879` | `O/16` | Generated | `io_resp_bits_stage1_entry_3_asid` | 遍历 | `E-RTL-PORTS` |
| `IO-103` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:880` | `O/14` | Generated | `io_resp_bits_stage1_entry_3_vmid` | 遍历 | `E-RTL-PORTS` |
| `IO-104` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:881` | `O/1` | Generated | `io_resp_bits_stage1_entry_3_n` | 遍历 | `E-RTL-PORTS` |
| `IO-105` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:882` | `O/2` | Generated | `io_resp_bits_stage1_entry_3_pbmt` | 遍历 | `E-RTL-PORTS` |
| `IO-106` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:883` | `O/1` | Generated | `io_resp_bits_stage1_entry_3_perm_d` | 遍历 | `E-RTL-PORTS` |
| `IO-107` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:884` | `O/1` | Generated | `io_resp_bits_stage1_entry_3_perm_a` | 遍历 | `E-RTL-PORTS` |
| `IO-108` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:885` | `O/1` | Generated | `io_resp_bits_stage1_entry_3_perm_g` | 遍历 | `E-RTL-PORTS` |
| `IO-109` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:886` | `O/1` | Generated | `io_resp_bits_stage1_entry_3_perm_u` | 遍历 | `E-RTL-PORTS` |
| `IO-110` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:887` | `O/1` | Generated | `io_resp_bits_stage1_entry_3_perm_x` | 遍历 | `E-RTL-PORTS` |
| `IO-111` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:888` | `O/1` | Generated | `io_resp_bits_stage1_entry_3_perm_w` | 遍历 | `E-RTL-PORTS` |
| `IO-112` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:889` | `O/1` | Generated | `io_resp_bits_stage1_entry_3_perm_r` | 遍历 | `E-RTL-PORTS` |
| `IO-113` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:890` | `O/2` | Generated | `io_resp_bits_stage1_entry_3_level` | 遍历 | `E-RTL-PORTS` |
| `IO-114` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:891` | `O/1` | Generated | `io_resp_bits_stage1_entry_3_v` | 遍历 | `E-RTL-PORTS` |
| `IO-115` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:892` | `O/41` | Generated | `io_resp_bits_stage1_entry_3_ppn` | 遍历 | `E-RTL-PORTS` |
| `IO-116` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:893` | `O/3` | Generated | `io_resp_bits_stage1_entry_3_ppn_low` | 遍历 | `E-RTL-PORTS` |
| `IO-117` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:894` | `O/1` | Generated | `io_resp_bits_stage1_entry_3_pf` | 遍历 | `E-RTL-PORTS` |
| `IO-118` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:895` | `O/1` | Generated | `io_resp_bits_stage1_entry_3_cf` | 遍历 | `E-RTL-PORTS` |
| `IO-119` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:896` | `O/35` | Generated | `io_resp_bits_stage1_entry_4_tag` | 遍历 | `E-RTL-PORTS` |
| `IO-120` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:897` | `O/16` | Generated | `io_resp_bits_stage1_entry_4_asid` | 遍历 | `E-RTL-PORTS` |
| `IO-121` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:898` | `O/14` | Generated | `io_resp_bits_stage1_entry_4_vmid` | 遍历 | `E-RTL-PORTS` |
| `IO-122` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:899` | `O/1` | Generated | `io_resp_bits_stage1_entry_4_n` | 遍历 | `E-RTL-PORTS` |
| `IO-123` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:900` | `O/2` | Generated | `io_resp_bits_stage1_entry_4_pbmt` | 遍历 | `E-RTL-PORTS` |
| `IO-124` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:901` | `O/1` | Generated | `io_resp_bits_stage1_entry_4_perm_d` | 遍历 | `E-RTL-PORTS` |
| `IO-125` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:902` | `O/1` | Generated | `io_resp_bits_stage1_entry_4_perm_a` | 遍历 | `E-RTL-PORTS` |
| `IO-126` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:903` | `O/1` | Generated | `io_resp_bits_stage1_entry_4_perm_g` | 遍历 | `E-RTL-PORTS` |
| `IO-127` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:904` | `O/1` | Generated | `io_resp_bits_stage1_entry_4_perm_u` | 遍历 | `E-RTL-PORTS` |
| `IO-128` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:905` | `O/1` | Generated | `io_resp_bits_stage1_entry_4_perm_x` | 遍历 | `E-RTL-PORTS` |
| `IO-129` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:906` | `O/1` | Generated | `io_resp_bits_stage1_entry_4_perm_w` | 遍历 | `E-RTL-PORTS` |
| `IO-130` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:907` | `O/1` | Generated | `io_resp_bits_stage1_entry_4_perm_r` | 遍历 | `E-RTL-PORTS` |
| `IO-131` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:908` | `O/2` | Generated | `io_resp_bits_stage1_entry_4_level` | 遍历 | `E-RTL-PORTS` |
| `IO-132` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:909` | `O/1` | Generated | `io_resp_bits_stage1_entry_4_v` | 遍历 | `E-RTL-PORTS` |
| `IO-133` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:910` | `O/41` | Generated | `io_resp_bits_stage1_entry_4_ppn` | 遍历 | `E-RTL-PORTS` |
| `IO-134` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:911` | `O/3` | Generated | `io_resp_bits_stage1_entry_4_ppn_low` | 遍历 | `E-RTL-PORTS` |
| `IO-135` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:912` | `O/1` | Generated | `io_resp_bits_stage1_entry_4_pf` | 遍历 | `E-RTL-PORTS` |
| `IO-136` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:913` | `O/1` | Generated | `io_resp_bits_stage1_entry_4_cf` | 遍历 | `E-RTL-PORTS` |
| `IO-137` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:914` | `O/35` | Generated | `io_resp_bits_stage1_entry_5_tag` | 遍历 | `E-RTL-PORTS` |
| `IO-138` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:915` | `O/16` | Generated | `io_resp_bits_stage1_entry_5_asid` | 遍历 | `E-RTL-PORTS` |
| `IO-139` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:916` | `O/14` | Generated | `io_resp_bits_stage1_entry_5_vmid` | 遍历 | `E-RTL-PORTS` |
| `IO-140` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:917` | `O/1` | Generated | `io_resp_bits_stage1_entry_5_n` | 遍历 | `E-RTL-PORTS` |
| `IO-141` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:918` | `O/2` | Generated | `io_resp_bits_stage1_entry_5_pbmt` | 遍历 | `E-RTL-PORTS` |
| `IO-142` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:919` | `O/1` | Generated | `io_resp_bits_stage1_entry_5_perm_d` | 遍历 | `E-RTL-PORTS` |
| `IO-143` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:920` | `O/1` | Generated | `io_resp_bits_stage1_entry_5_perm_a` | 遍历 | `E-RTL-PORTS` |
| `IO-144` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:921` | `O/1` | Generated | `io_resp_bits_stage1_entry_5_perm_g` | 遍历 | `E-RTL-PORTS` |
| `IO-145` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:922` | `O/1` | Generated | `io_resp_bits_stage1_entry_5_perm_u` | 遍历 | `E-RTL-PORTS` |
| `IO-146` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:923` | `O/1` | Generated | `io_resp_bits_stage1_entry_5_perm_x` | 遍历 | `E-RTL-PORTS` |
| `IO-147` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:924` | `O/1` | Generated | `io_resp_bits_stage1_entry_5_perm_w` | 遍历 | `E-RTL-PORTS` |
| `IO-148` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:925` | `O/1` | Generated | `io_resp_bits_stage1_entry_5_perm_r` | 遍历 | `E-RTL-PORTS` |
| `IO-149` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:926` | `O/2` | Generated | `io_resp_bits_stage1_entry_5_level` | 遍历 | `E-RTL-PORTS` |
| `IO-150` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:927` | `O/1` | Generated | `io_resp_bits_stage1_entry_5_v` | 遍历 | `E-RTL-PORTS` |
| `IO-151` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:928` | `O/41` | Generated | `io_resp_bits_stage1_entry_5_ppn` | 遍历 | `E-RTL-PORTS` |
| `IO-152` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:929` | `O/3` | Generated | `io_resp_bits_stage1_entry_5_ppn_low` | 遍历 | `E-RTL-PORTS` |
| `IO-153` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:930` | `O/1` | Generated | `io_resp_bits_stage1_entry_5_pf` | 遍历 | `E-RTL-PORTS` |
| `IO-154` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:931` | `O/1` | Generated | `io_resp_bits_stage1_entry_5_cf` | 遍历 | `E-RTL-PORTS` |
| `IO-155` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:932` | `O/35` | Generated | `io_resp_bits_stage1_entry_6_tag` | 遍历 | `E-RTL-PORTS` |
| `IO-156` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:933` | `O/16` | Generated | `io_resp_bits_stage1_entry_6_asid` | 遍历 | `E-RTL-PORTS` |
| `IO-157` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:934` | `O/14` | Generated | `io_resp_bits_stage1_entry_6_vmid` | 遍历 | `E-RTL-PORTS` |
| `IO-158` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:935` | `O/1` | Generated | `io_resp_bits_stage1_entry_6_n` | 遍历 | `E-RTL-PORTS` |
| `IO-159` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:936` | `O/2` | Generated | `io_resp_bits_stage1_entry_6_pbmt` | 遍历 | `E-RTL-PORTS` |
| `IO-160` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:937` | `O/1` | Generated | `io_resp_bits_stage1_entry_6_perm_d` | 遍历 | `E-RTL-PORTS` |
| `IO-161` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:938` | `O/1` | Generated | `io_resp_bits_stage1_entry_6_perm_a` | 遍历 | `E-RTL-PORTS` |
| `IO-162` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:939` | `O/1` | Generated | `io_resp_bits_stage1_entry_6_perm_g` | 遍历 | `E-RTL-PORTS` |
| `IO-163` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:940` | `O/1` | Generated | `io_resp_bits_stage1_entry_6_perm_u` | 遍历 | `E-RTL-PORTS` |
| `IO-164` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:941` | `O/1` | Generated | `io_resp_bits_stage1_entry_6_perm_x` | 遍历 | `E-RTL-PORTS` |
| `IO-165` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:942` | `O/1` | Generated | `io_resp_bits_stage1_entry_6_perm_w` | 遍历 | `E-RTL-PORTS` |
| `IO-166` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:943` | `O/1` | Generated | `io_resp_bits_stage1_entry_6_perm_r` | 遍历 | `E-RTL-PORTS` |
| `IO-167` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:944` | `O/2` | Generated | `io_resp_bits_stage1_entry_6_level` | 遍历 | `E-RTL-PORTS` |
| `IO-168` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:945` | `O/1` | Generated | `io_resp_bits_stage1_entry_6_v` | 遍历 | `E-RTL-PORTS` |
| `IO-169` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:946` | `O/41` | Generated | `io_resp_bits_stage1_entry_6_ppn` | 遍历 | `E-RTL-PORTS` |
| `IO-170` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:947` | `O/3` | Generated | `io_resp_bits_stage1_entry_6_ppn_low` | 遍历 | `E-RTL-PORTS` |
| `IO-171` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:948` | `O/1` | Generated | `io_resp_bits_stage1_entry_6_pf` | 遍历 | `E-RTL-PORTS` |
| `IO-172` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:949` | `O/1` | Generated | `io_resp_bits_stage1_entry_6_cf` | 遍历 | `E-RTL-PORTS` |
| `IO-173` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:950` | `O/35` | Generated | `io_resp_bits_stage1_entry_7_tag` | 遍历 | `E-RTL-PORTS` |
| `IO-174` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:951` | `O/16` | Generated | `io_resp_bits_stage1_entry_7_asid` | 遍历 | `E-RTL-PORTS` |
| `IO-175` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:952` | `O/14` | Generated | `io_resp_bits_stage1_entry_7_vmid` | 遍历 | `E-RTL-PORTS` |
| `IO-176` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:953` | `O/1` | Generated | `io_resp_bits_stage1_entry_7_n` | 遍历 | `E-RTL-PORTS` |
| `IO-177` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:954` | `O/2` | Generated | `io_resp_bits_stage1_entry_7_pbmt` | 遍历 | `E-RTL-PORTS` |
| `IO-178` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:955` | `O/1` | Generated | `io_resp_bits_stage1_entry_7_perm_d` | 遍历 | `E-RTL-PORTS` |
| `IO-179` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:956` | `O/1` | Generated | `io_resp_bits_stage1_entry_7_perm_a` | 遍历 | `E-RTL-PORTS` |
| `IO-180` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:957` | `O/1` | Generated | `io_resp_bits_stage1_entry_7_perm_g` | 遍历 | `E-RTL-PORTS` |
| `IO-181` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:958` | `O/1` | Generated | `io_resp_bits_stage1_entry_7_perm_u` | 遍历 | `E-RTL-PORTS` |
| `IO-182` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:959` | `O/1` | Generated | `io_resp_bits_stage1_entry_7_perm_x` | 遍历 | `E-RTL-PORTS` |
| `IO-183` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:960` | `O/1` | Generated | `io_resp_bits_stage1_entry_7_perm_w` | 遍历 | `E-RTL-PORTS` |
| `IO-184` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:961` | `O/1` | Generated | `io_resp_bits_stage1_entry_7_perm_r` | 遍历 | `E-RTL-PORTS` |
| `IO-185` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:962` | `O/2` | Generated | `io_resp_bits_stage1_entry_7_level` | 遍历 | `E-RTL-PORTS` |
| `IO-186` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:963` | `O/1` | Generated | `io_resp_bits_stage1_entry_7_v` | 遍历 | `E-RTL-PORTS` |
| `IO-187` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:964` | `O/41` | Generated | `io_resp_bits_stage1_entry_7_ppn` | 遍历 | `E-RTL-PORTS` |
| `IO-188` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:965` | `O/3` | Generated | `io_resp_bits_stage1_entry_7_ppn_low` | 遍历 | `E-RTL-PORTS` |
| `IO-189` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:966` | `O/1` | Generated | `io_resp_bits_stage1_entry_7_pf` | 遍历 | `E-RTL-PORTS` |
| `IO-190` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:967` | `O/1` | Generated | `io_resp_bits_stage1_entry_7_cf` | 遍历 | `E-RTL-PORTS` |
| `IO-191` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:968` | `O/1` | Generated | `io_resp_bits_stage1_pteidx_0` | 遍历 | `E-RTL-PORTS` |
| `IO-192` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:969` | `O/1` | Generated | `io_resp_bits_stage1_pteidx_1` | 遍历 | `E-RTL-PORTS` |
| `IO-193` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:970` | `O/1` | Generated | `io_resp_bits_stage1_pteidx_2` | 遍历 | `E-RTL-PORTS` |
| `IO-194` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:971` | `O/1` | Generated | `io_resp_bits_stage1_pteidx_3` | 遍历 | `E-RTL-PORTS` |
| `IO-195` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:972` | `O/1` | Generated | `io_resp_bits_stage1_pteidx_4` | 遍历 | `E-RTL-PORTS` |
| `IO-196` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:973` | `O/1` | Generated | `io_resp_bits_stage1_pteidx_5` | 遍历 | `E-RTL-PORTS` |
| `IO-197` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:974` | `O/1` | Generated | `io_resp_bits_stage1_pteidx_6` | 遍历 | `E-RTL-PORTS` |
| `IO-198` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:975` | `O/1` | Generated | `io_resp_bits_stage1_pteidx_7` | 遍历 | `E-RTL-PORTS` |
| `IO-199` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:976` | `O/1` | Generated | `io_resp_bits_stage1_not_super` | 遍历 | `E-RTL-PORTS` |
| `IO-200` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:977` | `O/1` | Generated | `io_resp_bits_isHptwReq` | 遍历 | `E-RTL-PORTS` |
| `IO-201` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:978` | `O/1` | Generated | `io_resp_bits_toHptw_l3Hit` | 遍历 | `E-RTL-PORTS` |
| `IO-202` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:979` | `O/1` | Generated | `io_resp_bits_toHptw_l2Hit` | 遍历 | `E-RTL-PORTS` |
| `IO-203` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:980` | `O/1` | Generated | `io_resp_bits_toHptw_l1Hit` | 遍历 | `E-RTL-PORTS` |
| `IO-204` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:981` | `O/36` | Generated | `io_resp_bits_toHptw_ppn` | 遍历 | `E-RTL-PORTS` |
| `IO-205` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:982` | `O/3` | Generated | `io_resp_bits_toHptw_id` | 遍历 | `E-RTL-PORTS` |
| `IO-206` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:983` | `O/38` | Generated | `io_resp_bits_toHptw_resp_entry_tag` | 遍历 | `E-RTL-PORTS` |
| `IO-207` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:984` | `O/14` | Generated | `io_resp_bits_toHptw_resp_entry_vmid` | 遍历 | `E-RTL-PORTS` |
| `IO-208` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:985` | `O/1` | Generated | `io_resp_bits_toHptw_resp_entry_n` | 遍历 | `E-RTL-PORTS` |
| `IO-209` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:986` | `O/2` | Generated | `io_resp_bits_toHptw_resp_entry_pbmt` | 遍历 | `E-RTL-PORTS` |
| `IO-210` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:987` | `O/38` | Generated | `io_resp_bits_toHptw_resp_entry_ppn` | 遍历 | `E-RTL-PORTS` |
| `IO-211` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:988` | `O/1` | Generated | `io_resp_bits_toHptw_resp_entry_perm_d` | 遍历 | `E-RTL-PORTS` |
| `IO-212` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:989` | `O/1` | Generated | `io_resp_bits_toHptw_resp_entry_perm_a` | 遍历 | `E-RTL-PORTS` |
| `IO-213` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:990` | `O/1` | Generated | `io_resp_bits_toHptw_resp_entry_perm_x` | 遍历 | `E-RTL-PORTS` |
| `IO-214` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:991` | `O/1` | Generated | `io_resp_bits_toHptw_resp_entry_perm_w` | 遍历 | `E-RTL-PORTS` |
| `IO-215` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:992` | `O/1` | Generated | `io_resp_bits_toHptw_resp_entry_perm_r` | 遍历 | `E-RTL-PORTS` |
| `IO-216` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:993` | `O/2` | Generated | `io_resp_bits_toHptw_resp_entry_level` | 遍历 | `E-RTL-PORTS` |
| `IO-217` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:994` | `O/1` | Generated | `io_resp_bits_toHptw_resp_gpf` | 遍历 | `E-RTL-PORTS` |
| `IO-218` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:995` | `O/1` | Generated | `io_resp_bits_toHptw_bypassed` | 遍历 | `E-RTL-PORTS` |
| `IO-219` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:996` | `O/1` | Generated | `io_resp_bits_toHptw_bitmapCheck_jmp_bitmap_check` | 遍历 | `E-RTL-PORTS` |
| `IO-220` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:997` | `O/4` | Generated | `io_resp_bits_toHptw_bitmapCheck_hitway` | 遍历 | `E-RTL-PORTS` |
| `IO-221` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:998` | `O/64` | Generated | `io_resp_bits_toHptw_bitmapCheck_pte` | 遍历 | `E-RTL-PORTS` |
| `IO-222` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:999` | `O/64` | Generated | `io_resp_bits_toHptw_bitmapCheck_ptes_0` | 遍历 | `E-RTL-PORTS` |
| `IO-223` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:1000` | `O/64` | Generated | `io_resp_bits_toHptw_bitmapCheck_ptes_1` | 遍历 | `E-RTL-PORTS` |
| `IO-224` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:1001` | `O/64` | Generated | `io_resp_bits_toHptw_bitmapCheck_ptes_2` | 遍历 | `E-RTL-PORTS` |
| `IO-225` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:1002` | `O/64` | Generated | `io_resp_bits_toHptw_bitmapCheck_ptes_3` | 遍历 | `E-RTL-PORTS` |
| `IO-226` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:1003` | `O/64` | Generated | `io_resp_bits_toHptw_bitmapCheck_ptes_4` | 遍历 | `E-RTL-PORTS` |
| `IO-227` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:1004` | `O/64` | Generated | `io_resp_bits_toHptw_bitmapCheck_ptes_5` | 遍历 | `E-RTL-PORTS` |
| `IO-228` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:1005` | `O/64` | Generated | `io_resp_bits_toHptw_bitmapCheck_ptes_6` | 遍历 | `E-RTL-PORTS` |
| `IO-229` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:1006` | `O/64` | Generated | `io_resp_bits_toHptw_bitmapCheck_ptes_7` | 遍历 | `E-RTL-PORTS` |
| `IO-230` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:1007` | `O/1` | Generated | `io_resp_bits_toHptw_bitmapCheck_fromSP` | 遍历 | `E-RTL-PORTS` |
| `IO-231` | `resp` | 响应 | `outputs/evidence/PtwCache.preprocessed.sv:1008` | `O/2` | Generated | `io_resp_bits_toHptw_bitmapCheck_SPlevel` | 遍历 | `E-RTL-PORTS` |
| `IO-232` | `refill` | 回填 | `outputs/evidence/PtwCache.preprocessed.sv:1009` | `I/1` | Generated | `io_refill_valid` | 回填 | `E-RTL-PORTS` |
| `IO-233` | `refill` | 回填 | `outputs/evidence/PtwCache.preprocessed.sv:1010` | `I/512` | Generated | `io_refill_bits_ptes` | 回填 | `E-RTL-PORTS` |
| `IO-234` | `refill` | 回填 | `outputs/evidence/PtwCache.preprocessed.sv:1011` | `I/1` | Generated | `io_refill_bits_levelOH_sp` | 回填 | `E-RTL-PORTS` |
| `IO-235` | `refill` | 回填 | `outputs/evidence/PtwCache.preprocessed.sv:1012` | `I/1` | Generated | `io_refill_bits_levelOH_l0` | 回填 | `E-RTL-PORTS` |
| `IO-236` | `refill` | 回填 | `outputs/evidence/PtwCache.preprocessed.sv:1013` | `I/1` | Generated | `io_refill_bits_levelOH_l1` | 回填 | `E-RTL-PORTS` |
| `IO-237` | `refill` | 回填 | `outputs/evidence/PtwCache.preprocessed.sv:1014` | `I/1` | Generated | `io_refill_bits_levelOH_l2` | 回填 | `E-RTL-PORTS` |
| `IO-238` | `refill` | 回填 | `outputs/evidence/PtwCache.preprocessed.sv:1015` | `I/1` | Generated | `io_refill_bits_levelOH_l3` | 回填 | `E-RTL-PORTS` |
| `IO-239` | `refill` | 回填 | `outputs/evidence/PtwCache.preprocessed.sv:1016` | `I/38` | Generated | `io_refill_bits_req_info_dup_0_vpn` | 回填 | `E-RTL-PORTS` |
| `IO-240` | `refill` | 回填 | `outputs/evidence/PtwCache.preprocessed.sv:1017` | `I/2` | Generated | `io_refill_bits_req_info_dup_0_s2xlate` | 回填 | `E-RTL-PORTS` |
| `IO-241` | `refill` | 回填 | `outputs/evidence/PtwCache.preprocessed.sv:1018` | `I/2` | Generated | `io_refill_bits_req_info_dup_0_source` | 回填 | `E-RTL-PORTS` |
| `IO-242` | `refill` | 回填 | `outputs/evidence/PtwCache.preprocessed.sv:1019` | `I/38` | Generated | `io_refill_bits_req_info_dup_1_vpn` | 回填 | `E-RTL-PORTS` |
| `IO-243` | `refill` | 回填 | `outputs/evidence/PtwCache.preprocessed.sv:1020` | `I/2` | Generated | `io_refill_bits_req_info_dup_1_s2xlate` | 回填 | `E-RTL-PORTS` |
| `IO-244` | `refill` | 回填 | `outputs/evidence/PtwCache.preprocessed.sv:1021` | `I/2` | Generated | `io_refill_bits_req_info_dup_1_source` | 回填 | `E-RTL-PORTS` |
| `IO-245` | `refill` | 回填 | `outputs/evidence/PtwCache.preprocessed.sv:1022` | `I/38` | Generated | `io_refill_bits_req_info_dup_2_vpn` | 回填 | `E-RTL-PORTS` |
| `IO-246` | `refill` | 回填 | `outputs/evidence/PtwCache.preprocessed.sv:1023` | `I/2` | Generated | `io_refill_bits_req_info_dup_2_s2xlate` | 回填 | `E-RTL-PORTS` |
| `IO-247` | `refill` | 回填 | `outputs/evidence/PtwCache.preprocessed.sv:1024` | `I/2` | Generated | `io_refill_bits_level_dup_0` | 回填 | `E-RTL-PORTS` |
| `IO-248` | `refill` | 回填 | `outputs/evidence/PtwCache.preprocessed.sv:1025` | `I/2` | Generated | `io_refill_bits_level_dup_2` | 回填 | `E-RTL-PORTS` |
| `IO-249` | `refill` | 回填 | `outputs/evidence/PtwCache.preprocessed.sv:1026` | `I/64` | Generated | `io_refill_bits_sel_pte_dup_0` | 回填 | `E-RTL-PORTS` |
| `IO-250` | `refill` | 回填 | `outputs/evidence/PtwCache.preprocessed.sv:1027` | `I/64` | Generated | `io_refill_bits_sel_pte_dup_2` | 回填 | `E-RTL-PORTS` |
| `IO-251` | `l0.victim` | 观测 | `outputs/evidence/PtwCache.preprocessed.sv:1028` | `O/4` | Generated | `io_l0_way_info` | 观测 | `E-RTL-PORTS` |
| `IO-252` | `flush.sfence` | 冲刷 | `outputs/evidence/PtwCache.preprocessed.sv:1029` | `I/1` | Generated | `io_sfence_dup_0_valid` | 冲刷 | `E-RTL-PORTS` |
| `IO-253` | `flush.sfence` | 冲刷 | `outputs/evidence/PtwCache.preprocessed.sv:1030` | `I/1` | Generated | `io_sfence_dup_0_bits_rs1` | 冲刷 | `E-RTL-PORTS` |
| `IO-254` | `flush.sfence` | 冲刷 | `outputs/evidence/PtwCache.preprocessed.sv:1031` | `I/1` | Generated | `io_sfence_dup_0_bits_rs2` | 冲刷 | `E-RTL-PORTS` |
| `IO-255` | `flush.sfence` | 冲刷 | `outputs/evidence/PtwCache.preprocessed.sv:1032` | `I/50` | Generated | `io_sfence_dup_0_bits_addr` | 冲刷 | `E-RTL-PORTS` |
| `IO-256` | `flush.sfence` | 冲刷 | `outputs/evidence/PtwCache.preprocessed.sv:1033` | `I/16` | Generated | `io_sfence_dup_0_bits_id` | 冲刷 | `E-RTL-PORTS` |
| `IO-257` | `flush.sfence` | 冲刷 | `outputs/evidence/PtwCache.preprocessed.sv:1034` | `I/1` | Generated | `io_sfence_dup_0_bits_hv` | 冲刷 | `E-RTL-PORTS` |
| `IO-258` | `flush.sfence` | 冲刷 | `outputs/evidence/PtwCache.preprocessed.sv:1035` | `I/1` | Generated | `io_sfence_dup_0_bits_hg` | 冲刷 | `E-RTL-PORTS` |
| `IO-259` | `flush.sfence` | 冲刷 | `outputs/evidence/PtwCache.preprocessed.sv:1036` | `I/1` | Generated | `io_sfence_dup_1_valid` | 冲刷 | `E-RTL-PORTS` |
| `IO-260` | `flush.sfence` | 冲刷 | `outputs/evidence/PtwCache.preprocessed.sv:1037` | `I/16` | Generated | `io_sfence_dup_1_bits_id` | 冲刷 | `E-RTL-PORTS` |
| `IO-261` | `flush.sfence` | 冲刷 | `outputs/evidence/PtwCache.preprocessed.sv:1038` | `I/1` | Generated | `io_sfence_dup_2_valid` | 冲刷 | `E-RTL-PORTS` |
| `IO-262` | `flush.sfence` | 冲刷 | `outputs/evidence/PtwCache.preprocessed.sv:1039` | `I/1` | Generated | `io_sfence_dup_2_bits_rs1` | 冲刷 | `E-RTL-PORTS` |
| `IO-263` | `flush.sfence` | 冲刷 | `outputs/evidence/PtwCache.preprocessed.sv:1040` | `I/1` | Generated | `io_sfence_dup_2_bits_rs2` | 冲刷 | `E-RTL-PORTS` |
| `IO-264` | `flush.sfence` | 冲刷 | `outputs/evidence/PtwCache.preprocessed.sv:1041` | `I/16` | Generated | `io_sfence_dup_2_bits_id` | 冲刷 | `E-RTL-PORTS` |
| `IO-265` | `cfg.csr` | 配置 | `outputs/evidence/PtwCache.preprocessed.sv:1042` | `I/16` | Generated | `io_csr_dup_0_satp_asid` | CSR | `E-RTL-PORTS` |
| `IO-266` | `cfg.csr` | 配置 | `outputs/evidence/PtwCache.preprocessed.sv:1043` | `I/1` | Generated | `io_csr_dup_0_satp_changed` | CSR | `E-RTL-PORTS` |
| `IO-267` | `cfg.csr` | 配置 | `outputs/evidence/PtwCache.preprocessed.sv:1044` | `I/16` | Generated | `io_csr_dup_0_vsatp_asid` | CSR | `E-RTL-PORTS` |
| `IO-268` | `cfg.csr` | 配置 | `outputs/evidence/PtwCache.preprocessed.sv:1045` | `I/1` | Generated | `io_csr_dup_0_vsatp_changed` | CSR | `E-RTL-PORTS` |
| `IO-269` | `cfg.csr` | 配置 | `outputs/evidence/PtwCache.preprocessed.sv:1046` | `I/4` | Generated | `io_csr_dup_0_hgatp_mode` | CSR | `E-RTL-PORTS` |
| `IO-270` | `cfg.csr` | 配置 | `outputs/evidence/PtwCache.preprocessed.sv:1047` | `I/16` | Generated | `io_csr_dup_0_hgatp_vmid` | CSR | `E-RTL-PORTS` |
| `IO-271` | `cfg.csr` | 配置 | `outputs/evidence/PtwCache.preprocessed.sv:1048` | `I/1` | Generated | `io_csr_dup_0_hgatp_changed` | CSR | `E-RTL-PORTS` |
| `IO-272` | `cfg.csr` | 配置 | `outputs/evidence/PtwCache.preprocessed.sv:1049` | `I/1` | Generated | `io_csr_dup_0_mbmc_BME` | CSR | `E-RTL-PORTS` |
| `IO-273` | `cfg.csr` | 配置 | `outputs/evidence/PtwCache.preprocessed.sv:1050` | `I/1` | Generated | `io_csr_dup_0_mbmc_CMODE` | CSR | `E-RTL-PORTS` |
| `IO-274` | `cfg.csr` | 配置 | `outputs/evidence/PtwCache.preprocessed.sv:1051` | `I/1` | Generated | `io_csr_dup_0_priv_virt_changed` | CSR | `E-RTL-PORTS` |
| `IO-275` | `cfg.csr` | 配置 | `outputs/evidence/PtwCache.preprocessed.sv:1052` | `I/1` | Generated | `io_csr_dup_0_priv_fenceVirt` | CSR | `E-RTL-PORTS` |
| `IO-276` | `cfg.csr` | 配置 | `outputs/evidence/PtwCache.preprocessed.sv:1053` | `I/16` | Generated | `io_csr_dup_1_satp_asid` | CSR | `E-RTL-PORTS` |
| `IO-277` | `cfg.csr` | 配置 | `outputs/evidence/PtwCache.preprocessed.sv:1054` | `I/1` | Generated | `io_csr_dup_1_satp_changed` | CSR | `E-RTL-PORTS` |
| `IO-278` | `cfg.csr` | 配置 | `outputs/evidence/PtwCache.preprocessed.sv:1055` | `I/16` | Generated | `io_csr_dup_1_vsatp_asid` | CSR | `E-RTL-PORTS` |
| `IO-279` | `cfg.csr` | 配置 | `outputs/evidence/PtwCache.preprocessed.sv:1056` | `I/1` | Generated | `io_csr_dup_1_vsatp_changed` | CSR | `E-RTL-PORTS` |
| `IO-280` | `cfg.csr` | 配置 | `outputs/evidence/PtwCache.preprocessed.sv:1057` | `I/4` | Generated | `io_csr_dup_1_hgatp_mode` | CSR | `E-RTL-PORTS` |
| `IO-281` | `cfg.csr` | 配置 | `outputs/evidence/PtwCache.preprocessed.sv:1058` | `I/16` | Generated | `io_csr_dup_1_hgatp_vmid` | CSR | `E-RTL-PORTS` |
| `IO-282` | `cfg.csr` | 配置 | `outputs/evidence/PtwCache.preprocessed.sv:1059` | `I/1` | Generated | `io_csr_dup_1_hgatp_changed` | CSR | `E-RTL-PORTS` |
| `IO-283` | `cfg.csr` | 配置 | `outputs/evidence/PtwCache.preprocessed.sv:1060` | `I/1` | Generated | `io_csr_dup_1_priv_virt_changed` | CSR | `E-RTL-PORTS` |
| `IO-284` | `cfg.csr` | 配置 | `outputs/evidence/PtwCache.preprocessed.sv:1061` | `I/1` | Generated | `io_csr_dup_1_priv_fenceVirt` | CSR | `E-RTL-PORTS` |
| `IO-285` | `cfg.csr` | 配置 | `outputs/evidence/PtwCache.preprocessed.sv:1062` | `I/16` | Generated | `io_csr_dup_2_satp_asid` | CSR | `E-RTL-PORTS` |
| `IO-286` | `cfg.csr` | 配置 | `outputs/evidence/PtwCache.preprocessed.sv:1063` | `I/1` | Generated | `io_csr_dup_2_satp_changed` | CSR | `E-RTL-PORTS` |
| `IO-287` | `cfg.csr` | 配置 | `outputs/evidence/PtwCache.preprocessed.sv:1064` | `I/16` | Generated | `io_csr_dup_2_vsatp_asid` | CSR | `E-RTL-PORTS` |
| `IO-288` | `cfg.csr` | 配置 | `outputs/evidence/PtwCache.preprocessed.sv:1065` | `I/1` | Generated | `io_csr_dup_2_vsatp_changed` | CSR | `E-RTL-PORTS` |
| `IO-289` | `cfg.csr` | 配置 | `outputs/evidence/PtwCache.preprocessed.sv:1066` | `I/4` | Generated | `io_csr_dup_2_hgatp_mode` | CSR | `E-RTL-PORTS` |
| `IO-290` | `cfg.csr` | 配置 | `outputs/evidence/PtwCache.preprocessed.sv:1067` | `I/16` | Generated | `io_csr_dup_2_hgatp_vmid` | CSR | `E-RTL-PORTS` |
| `IO-291` | `cfg.csr` | 配置 | `outputs/evidence/PtwCache.preprocessed.sv:1068` | `I/1` | Generated | `io_csr_dup_2_hgatp_changed` | CSR | `E-RTL-PORTS` |
| `IO-292` | `cfg.csr` | 配置 | `outputs/evidence/PtwCache.preprocessed.sv:1069` | `I/1` | Generated | `io_csr_dup_2_priv_virt_changed` | CSR | `E-RTL-PORTS` |
| `IO-293` | `cfg.csr` | 配置 | `outputs/evidence/PtwCache.preprocessed.sv:1070` | `I/1` | Generated | `io_csr_dup_2_priv_fenceVirt` | CSR | `E-RTL-PORTS` |
| `IO-294` | `bitmap.wakeup` | 位图 | `outputs/evidence/PtwCache.preprocessed.sv:1071` | `O/1` | Generated | `io_bitmap_wakeup_ready` | LLPTW | `E-RTL-PORTS` |
| `IO-295` | `bitmap.wakeup` | 位图 | `outputs/evidence/PtwCache.preprocessed.sv:1072` | `I/1` | Generated | `io_bitmap_wakeup_valid` | LLPTW | `E-RTL-PORTS` |
| `IO-296` | `bitmap.wakeup` | 位图 | `outputs/evidence/PtwCache.preprocessed.sv:1073` | `I/6` | Generated | `io_bitmap_wakeup_bits_setIndex` | LLPTW | `E-RTL-PORTS` |
| `IO-297` | `bitmap.wakeup` | 位图 | `outputs/evidence/PtwCache.preprocessed.sv:1074` | `I/38` | Generated | `io_bitmap_wakeup_bits_tag` | LLPTW | `E-RTL-PORTS` |
| `IO-298` | `bitmap.wakeup` | 位图 | `outputs/evidence/PtwCache.preprocessed.sv:1075` | `I/4` | Generated | `io_bitmap_wakeup_bits_way_info` | LLPTW | `E-RTL-PORTS` |
| `IO-299` | `bitmap.wakeup` | 位图 | `outputs/evidence/PtwCache.preprocessed.sv:1076` | `I/3` | Generated | `io_bitmap_wakeup_bits_pte_index` | LLPTW | `E-RTL-PORTS` |
| `IO-300` | `bitmap.wakeup` | 位图 | `outputs/evidence/PtwCache.preprocessed.sv:1077` | `I/1` | Generated | `io_bitmap_wakeup_bits_check_success` | LLPTW | `E-RTL-PORTS` |
| `IO-301` | `bitmap.wakeup` | 位图 | `outputs/evidence/PtwCache.preprocessed.sv:1078` | `I/2` | Generated | `io_bitmap_wakeup_bits_s2xlate` | LLPTW | `E-RTL-PORTS` |
| `IO-302` | `perf` | 性能 | `outputs/evidence/PtwCache.preprocessed.sv:1079` | `O/6` | Generated | `io_perf_0_value` | 性能 | `E-RTL-PORTS` |
| `IO-303` | `perf` | 性能 | `outputs/evidence/PtwCache.preprocessed.sv:1080` | `O/6` | Generated | `io_perf_1_value` | 性能 | `E-RTL-PORTS` |
| `IO-304` | `perf` | 性能 | `outputs/evidence/PtwCache.preprocessed.sv:1081` | `O/6` | Generated | `io_perf_2_value` | 性能 | `E-RTL-PORTS` |
| `IO-305` | `perf` | 性能 | `outputs/evidence/PtwCache.preprocessed.sv:1082` | `O/6` | Generated | `io_perf_3_value` | 性能 | `E-RTL-PORTS` |
| `IO-306` | `perf` | 性能 | `outputs/evidence/PtwCache.preprocessed.sv:1083` | `O/6` | Generated | `io_perf_4_value` | 性能 | `E-RTL-PORTS` |
| `IO-307` | `perf` | 性能 | `outputs/evidence/PtwCache.preprocessed.sv:1084` | `O/6` | Generated | `io_perf_5_value` | 性能 | `E-RTL-PORTS` |
| `IO-308` | `perf` | 性能 | `outputs/evidence/PtwCache.preprocessed.sv:1085` | `O/6` | Generated | `io_perf_6_value` | 性能 | `E-RTL-PORTS` |
| `IO-309` | `perf` | 性能 | `outputs/evidence/PtwCache.preprocessed.sv:1086` | `O/6` | Generated | `io_perf_7_value` | 性能 | `E-RTL-PORTS` |
| `IO-310` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1087` | `I/6` | Generated | `boreChildrenBd_bore_array` | MBIST | `E-RTL-PORTS` |
| `IO-311` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1088` | `I/1` | Generated | `boreChildrenBd_bore_all` | MBIST | `E-RTL-PORTS` |
| `IO-312` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1089` | `I/1` | Generated | `boreChildrenBd_bore_req` | MBIST | `E-RTL-PORTS` |
| `IO-313` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1090` | `O/1` | Generated | `boreChildrenBd_bore_ack` | MBIST | `E-RTL-PORTS` |
| `IO-314` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1091` | `I/1` | Generated | `boreChildrenBd_bore_writeen` | MBIST | `E-RTL-PORTS` |
| `IO-315` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1092` | `I/1` | Generated | `boreChildrenBd_bore_be` | MBIST | `E-RTL-PORTS` |
| `IO-316` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1093` | `I/3` | Generated | `boreChildrenBd_bore_addr` | MBIST | `E-RTL-PORTS` |
| `IO-317` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1094` | `I/131` | Generated | `boreChildrenBd_bore_indata` | MBIST | `E-RTL-PORTS` |
| `IO-318` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1095` | `I/1` | Generated | `boreChildrenBd_bore_readen` | MBIST | `E-RTL-PORTS` |
| `IO-319` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1096` | `I/3` | Generated | `boreChildrenBd_bore_addr_rd` | MBIST | `E-RTL-PORTS` |
| `IO-320` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1097` | `O/131` | Generated | `boreChildrenBd_bore_outdata` | MBIST | `E-RTL-PORTS` |
| `IO-321` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1098` | `I/7` | Generated | `boreChildrenBd_bore_1_array` | MBIST | `E-RTL-PORTS` |
| `IO-322` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1099` | `I/1` | Generated | `boreChildrenBd_bore_1_all` | MBIST | `E-RTL-PORTS` |
| `IO-323` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1100` | `I/1` | Generated | `boreChildrenBd_bore_1_req` | MBIST | `E-RTL-PORTS` |
| `IO-324` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1101` | `O/1` | Generated | `boreChildrenBd_bore_1_ack` | MBIST | `E-RTL-PORTS` |
| `IO-325` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1102` | `I/1` | Generated | `boreChildrenBd_bore_1_writeen` | MBIST | `E-RTL-PORTS` |
| `IO-326` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1103` | `I/2` | Generated | `boreChildrenBd_bore_1_be` | MBIST | `E-RTL-PORTS` |
| `IO-327` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1104` | `I/7` | Generated | `boreChildrenBd_bore_1_addr` | MBIST | `E-RTL-PORTS` |
| `IO-328` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1105` | `I/114` | Generated | `boreChildrenBd_bore_1_indata` | MBIST | `E-RTL-PORTS` |
| `IO-329` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1106` | `I/1` | Generated | `boreChildrenBd_bore_1_readen` | MBIST | `E-RTL-PORTS` |
| `IO-330` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1107` | `I/7` | Generated | `boreChildrenBd_bore_1_addr_rd` | MBIST | `E-RTL-PORTS` |
| `IO-331` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1108` | `O/114` | Generated | `boreChildrenBd_bore_1_outdata` | MBIST | `E-RTL-PORTS` |
| `IO-332` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1109` | `I/1` | Generated | `sigFromSrams_bore_ram_hold` | MBIST | `E-RTL-PORTS` |
| `IO-333` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1110` | `I/1` | Generated | `sigFromSrams_bore_ram_bypass` | MBIST | `E-RTL-PORTS` |
| `IO-334` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1111` | `I/1` | Generated | `sigFromSrams_bore_ram_bp_clken` | MBIST | `E-RTL-PORTS` |
| `IO-335` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1112` | `I/1` | Generated | `sigFromSrams_bore_ram_aux_clk` | MBIST | `E-RTL-PORTS` |
| `IO-336` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1113` | `I/1` | Generated | `sigFromSrams_bore_ram_aux_ckbp` | MBIST | `E-RTL-PORTS` |
| `IO-337` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1114` | `I/1` | Generated | `sigFromSrams_bore_ram_mcp_hold` | MBIST | `E-RTL-PORTS` |
| `IO-338` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1115` | `I/1` | Generated | `sigFromSrams_bore_cgen` | MBIST | `E-RTL-PORTS` |
| `IO-339` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1116` | `I/1` | Generated | `sigFromSrams_bore_1_ram_hold` | MBIST | `E-RTL-PORTS` |
| `IO-340` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1117` | `I/1` | Generated | `sigFromSrams_bore_1_ram_bypass` | MBIST | `E-RTL-PORTS` |
| `IO-341` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1118` | `I/1` | Generated | `sigFromSrams_bore_1_ram_bp_clken` | MBIST | `E-RTL-PORTS` |
| `IO-342` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1119` | `I/1` | Generated | `sigFromSrams_bore_1_ram_aux_clk` | MBIST | `E-RTL-PORTS` |
| `IO-343` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1120` | `I/1` | Generated | `sigFromSrams_bore_1_ram_aux_ckbp` | MBIST | `E-RTL-PORTS` |
| `IO-344` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1121` | `I/1` | Generated | `sigFromSrams_bore_1_ram_mcp_hold` | MBIST | `E-RTL-PORTS` |
| `IO-345` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1122` | `I/1` | Generated | `sigFromSrams_bore_1_cgen` | MBIST | `E-RTL-PORTS` |
| `IO-346` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1123` | `I/1` | Generated | `sigFromSrams_bore_2_ram_hold` | MBIST | `E-RTL-PORTS` |
| `IO-347` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1124` | `I/1` | Generated | `sigFromSrams_bore_2_ram_bypass` | MBIST | `E-RTL-PORTS` |
| `IO-348` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1125` | `I/1` | Generated | `sigFromSrams_bore_2_ram_bp_clken` | MBIST | `E-RTL-PORTS` |
| `IO-349` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1126` | `I/1` | Generated | `sigFromSrams_bore_2_ram_aux_clk` | MBIST | `E-RTL-PORTS` |
| `IO-350` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1127` | `I/1` | Generated | `sigFromSrams_bore_2_ram_aux_ckbp` | MBIST | `E-RTL-PORTS` |
| `IO-351` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1128` | `I/1` | Generated | `sigFromSrams_bore_2_ram_mcp_hold` | MBIST | `E-RTL-PORTS` |
| `IO-352` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1129` | `I/1` | Generated | `sigFromSrams_bore_2_cgen` | MBIST | `E-RTL-PORTS` |
| `IO-353` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1130` | `I/1` | Generated | `sigFromSrams_bore_3_ram_hold` | MBIST | `E-RTL-PORTS` |
| `IO-354` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1131` | `I/1` | Generated | `sigFromSrams_bore_3_ram_bypass` | MBIST | `E-RTL-PORTS` |
| `IO-355` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1132` | `I/1` | Generated | `sigFromSrams_bore_3_ram_bp_clken` | MBIST | `E-RTL-PORTS` |
| `IO-356` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1133` | `I/1` | Generated | `sigFromSrams_bore_3_ram_aux_clk` | MBIST | `E-RTL-PORTS` |
| `IO-357` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1134` | `I/1` | Generated | `sigFromSrams_bore_3_ram_aux_ckbp` | MBIST | `E-RTL-PORTS` |
| `IO-358` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1135` | `I/1` | Generated | `sigFromSrams_bore_3_ram_mcp_hold` | MBIST | `E-RTL-PORTS` |
| `IO-359` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1136` | `I/1` | Generated | `sigFromSrams_bore_3_cgen` | MBIST | `E-RTL-PORTS` |
| `IO-360` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1137` | `I/1` | Generated | `sigFromSrams_bore_4_ram_hold` | MBIST | `E-RTL-PORTS` |
| `IO-361` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1138` | `I/1` | Generated | `sigFromSrams_bore_4_ram_bypass` | MBIST | `E-RTL-PORTS` |
| `IO-362` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1139` | `I/1` | Generated | `sigFromSrams_bore_4_ram_bp_clken` | MBIST | `E-RTL-PORTS` |
| `IO-363` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1140` | `I/1` | Generated | `sigFromSrams_bore_4_ram_aux_clk` | MBIST | `E-RTL-PORTS` |
| `IO-364` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1141` | `I/1` | Generated | `sigFromSrams_bore_4_ram_aux_ckbp` | MBIST | `E-RTL-PORTS` |
| `IO-365` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1142` | `I/1` | Generated | `sigFromSrams_bore_4_ram_mcp_hold` | MBIST | `E-RTL-PORTS` |
| `IO-366` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1143` | `I/1` | Generated | `sigFromSrams_bore_4_cgen` | MBIST | `E-RTL-PORTS` |
| `IO-367` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1144` | `I/1` | Generated | `sigFromSrams_bore_5_ram_hold` | MBIST | `E-RTL-PORTS` |
| `IO-368` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1145` | `I/1` | Generated | `sigFromSrams_bore_5_ram_bypass` | MBIST | `E-RTL-PORTS` |
| `IO-369` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1146` | `I/1` | Generated | `sigFromSrams_bore_5_ram_bp_clken` | MBIST | `E-RTL-PORTS` |
| `IO-370` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1147` | `I/1` | Generated | `sigFromSrams_bore_5_ram_aux_clk` | MBIST | `E-RTL-PORTS` |
| `IO-371` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1148` | `I/1` | Generated | `sigFromSrams_bore_5_ram_aux_ckbp` | MBIST | `E-RTL-PORTS` |
| `IO-372` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1149` | `I/1` | Generated | `sigFromSrams_bore_5_ram_mcp_hold` | MBIST | `E-RTL-PORTS` |
| `IO-373` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1150` | `I/1` | Generated | `sigFromSrams_bore_5_cgen` | MBIST | `E-RTL-PORTS` |
| `IO-374` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1151` | `I/1` | Generated | `sigFromSrams_bore_6_ram_hold` | MBIST | `E-RTL-PORTS` |
| `IO-375` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1152` | `I/1` | Generated | `sigFromSrams_bore_6_ram_bypass` | MBIST | `E-RTL-PORTS` |
| `IO-376` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1153` | `I/1` | Generated | `sigFromSrams_bore_6_ram_bp_clken` | MBIST | `E-RTL-PORTS` |
| `IO-377` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1154` | `I/1` | Generated | `sigFromSrams_bore_6_ram_aux_clk` | MBIST | `E-RTL-PORTS` |
| `IO-378` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1155` | `I/1` | Generated | `sigFromSrams_bore_6_ram_aux_ckbp` | MBIST | `E-RTL-PORTS` |
| `IO-379` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1156` | `I/1` | Generated | `sigFromSrams_bore_6_ram_mcp_hold` | MBIST | `E-RTL-PORTS` |
| `IO-380` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1157` | `I/1` | Generated | `sigFromSrams_bore_6_cgen` | MBIST | `E-RTL-PORTS` |
| `IO-381` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1158` | `I/1` | Generated | `sigFromSrams_bore_7_ram_hold` | MBIST | `E-RTL-PORTS` |
| `IO-382` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1159` | `I/1` | Generated | `sigFromSrams_bore_7_ram_bypass` | MBIST | `E-RTL-PORTS` |
| `IO-383` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1160` | `I/1` | Generated | `sigFromSrams_bore_7_ram_bp_clken` | MBIST | `E-RTL-PORTS` |
| `IO-384` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1161` | `I/1` | Generated | `sigFromSrams_bore_7_ram_aux_clk` | MBIST | `E-RTL-PORTS` |
| `IO-385` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1162` | `I/1` | Generated | `sigFromSrams_bore_7_ram_aux_ckbp` | MBIST | `E-RTL-PORTS` |
| `IO-386` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1163` | `I/1` | Generated | `sigFromSrams_bore_7_ram_mcp_hold` | MBIST | `E-RTL-PORTS` |
| `IO-387` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1164` | `I/1` | Generated | `sigFromSrams_bore_7_cgen` | MBIST | `E-RTL-PORTS` |
| `IO-388` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1165` | `I/1` | Generated | `sigFromSrams_bore_8_ram_hold` | MBIST | `E-RTL-PORTS` |
| `IO-389` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1166` | `I/1` | Generated | `sigFromSrams_bore_8_ram_bypass` | MBIST | `E-RTL-PORTS` |
| `IO-390` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1167` | `I/1` | Generated | `sigFromSrams_bore_8_ram_bp_clken` | MBIST | `E-RTL-PORTS` |
| `IO-391` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1168` | `I/1` | Generated | `sigFromSrams_bore_8_ram_aux_clk` | MBIST | `E-RTL-PORTS` |
| `IO-392` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1169` | `I/1` | Generated | `sigFromSrams_bore_8_ram_aux_ckbp` | MBIST | `E-RTL-PORTS` |
| `IO-393` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1170` | `I/1` | Generated | `sigFromSrams_bore_8_ram_mcp_hold` | MBIST | `E-RTL-PORTS` |
| `IO-394` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1171` | `I/1` | Generated | `sigFromSrams_bore_8_cgen` | MBIST | `E-RTL-PORTS` |
| `IO-395` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1172` | `I/1` | Generated | `sigFromSrams_bore_9_ram_hold` | MBIST | `E-RTL-PORTS` |
| `IO-396` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1173` | `I/1` | Generated | `sigFromSrams_bore_9_ram_bypass` | MBIST | `E-RTL-PORTS` |
| `IO-397` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1174` | `I/1` | Generated | `sigFromSrams_bore_9_ram_bp_clken` | MBIST | `E-RTL-PORTS` |
| `IO-398` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1175` | `I/1` | Generated | `sigFromSrams_bore_9_ram_aux_clk` | MBIST | `E-RTL-PORTS` |
| `IO-399` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1176` | `I/1` | Generated | `sigFromSrams_bore_9_ram_aux_ckbp` | MBIST | `E-RTL-PORTS` |
| `IO-400` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1177` | `I/1` | Generated | `sigFromSrams_bore_9_ram_mcp_hold` | MBIST | `E-RTL-PORTS` |
| `IO-401` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1178` | `I/1` | Generated | `sigFromSrams_bore_9_cgen` | MBIST | `E-RTL-PORTS` |
| `IO-402` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1179` | `I/1` | Generated | `sigFromSrams_bore_10_ram_hold` | MBIST | `E-RTL-PORTS` |
| `IO-403` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1180` | `I/1` | Generated | `sigFromSrams_bore_10_ram_bypass` | MBIST | `E-RTL-PORTS` |
| `IO-404` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1181` | `I/1` | Generated | `sigFromSrams_bore_10_ram_bp_clken` | MBIST | `E-RTL-PORTS` |
| `IO-405` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1182` | `I/1` | Generated | `sigFromSrams_bore_10_ram_aux_clk` | MBIST | `E-RTL-PORTS` |
| `IO-406` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1183` | `I/1` | Generated | `sigFromSrams_bore_10_ram_aux_ckbp` | MBIST | `E-RTL-PORTS` |
| `IO-407` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1184` | `I/1` | Generated | `sigFromSrams_bore_10_ram_mcp_hold` | MBIST | `E-RTL-PORTS` |
| `IO-408` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1185` | `I/1` | Generated | `sigFromSrams_bore_10_cgen` | MBIST | `E-RTL-PORTS` |
| `IO-409` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1186` | `I/1` | Generated | `sigFromSrams_bore_11_ram_hold` | MBIST | `E-RTL-PORTS` |
| `IO-410` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1187` | `I/1` | Generated | `sigFromSrams_bore_11_ram_bypass` | MBIST | `E-RTL-PORTS` |
| `IO-411` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1188` | `I/1` | Generated | `sigFromSrams_bore_11_ram_bp_clken` | MBIST | `E-RTL-PORTS` |
| `IO-412` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1189` | `I/1` | Generated | `sigFromSrams_bore_11_ram_aux_clk` | MBIST | `E-RTL-PORTS` |
| `IO-413` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1190` | `I/1` | Generated | `sigFromSrams_bore_11_ram_aux_ckbp` | MBIST | `E-RTL-PORTS` |
| `IO-414` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1191` | `I/1` | Generated | `sigFromSrams_bore_11_ram_mcp_hold` | MBIST | `E-RTL-PORTS` |
| `IO-415` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1192` | `I/1` | Generated | `sigFromSrams_bore_11_cgen` | MBIST | `E-RTL-PORTS` |
| `IO-416` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1193` | `I/1` | Generated | `sigFromSrams_bore_12_ram_hold` | MBIST | `E-RTL-PORTS` |
| `IO-417` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1194` | `I/1` | Generated | `sigFromSrams_bore_12_ram_bypass` | MBIST | `E-RTL-PORTS` |
| `IO-418` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1195` | `I/1` | Generated | `sigFromSrams_bore_12_ram_bp_clken` | MBIST | `E-RTL-PORTS` |
| `IO-419` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1196` | `I/1` | Generated | `sigFromSrams_bore_12_ram_aux_clk` | MBIST | `E-RTL-PORTS` |
| `IO-420` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1197` | `I/1` | Generated | `sigFromSrams_bore_12_ram_aux_ckbp` | MBIST | `E-RTL-PORTS` |
| `IO-421` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1198` | `I/1` | Generated | `sigFromSrams_bore_12_ram_mcp_hold` | MBIST | `E-RTL-PORTS` |
| `IO-422` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1199` | `I/1` | Generated | `sigFromSrams_bore_12_cgen` | MBIST | `E-RTL-PORTS` |
| `IO-423` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1200` | `I/1` | Generated | `sigFromSrams_bore_13_ram_hold` | MBIST | `E-RTL-PORTS` |
| `IO-424` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1201` | `I/1` | Generated | `sigFromSrams_bore_13_ram_bypass` | MBIST | `E-RTL-PORTS` |
| `IO-425` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1202` | `I/1` | Generated | `sigFromSrams_bore_13_ram_bp_clken` | MBIST | `E-RTL-PORTS` |
| `IO-426` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1203` | `I/1` | Generated | `sigFromSrams_bore_13_ram_aux_clk` | MBIST | `E-RTL-PORTS` |
| `IO-427` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1204` | `I/1` | Generated | `sigFromSrams_bore_13_ram_aux_ckbp` | MBIST | `E-RTL-PORTS` |
| `IO-428` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1205` | `I/1` | Generated | `sigFromSrams_bore_13_ram_mcp_hold` | MBIST | `E-RTL-PORTS` |
| `IO-429` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1206` | `I/1` | Generated | `sigFromSrams_bore_13_cgen` | MBIST | `E-RTL-PORTS` |
| `IO-430` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1207` | `I/1` | Generated | `sigFromSrams_bore_14_ram_hold` | MBIST | `E-RTL-PORTS` |
| `IO-431` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1208` | `I/1` | Generated | `sigFromSrams_bore_14_ram_bypass` | MBIST | `E-RTL-PORTS` |
| `IO-432` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1209` | `I/1` | Generated | `sigFromSrams_bore_14_ram_bp_clken` | MBIST | `E-RTL-PORTS` |
| `IO-433` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1210` | `I/1` | Generated | `sigFromSrams_bore_14_ram_aux_clk` | MBIST | `E-RTL-PORTS` |
| `IO-434` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1211` | `I/1` | Generated | `sigFromSrams_bore_14_ram_aux_ckbp` | MBIST | `E-RTL-PORTS` |
| `IO-435` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1212` | `I/1` | Generated | `sigFromSrams_bore_14_ram_mcp_hold` | MBIST | `E-RTL-PORTS` |
| `IO-436` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1213` | `I/1` | Generated | `sigFromSrams_bore_14_cgen` | MBIST | `E-RTL-PORTS` |
| `IO-437` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1214` | `I/1` | Generated | `sigFromSrams_bore_15_ram_hold` | MBIST | `E-RTL-PORTS` |
| `IO-438` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1215` | `I/1` | Generated | `sigFromSrams_bore_15_ram_bypass` | MBIST | `E-RTL-PORTS` |
| `IO-439` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1216` | `I/1` | Generated | `sigFromSrams_bore_15_ram_bp_clken` | MBIST | `E-RTL-PORTS` |
| `IO-440` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1217` | `I/1` | Generated | `sigFromSrams_bore_15_ram_aux_clk` | MBIST | `E-RTL-PORTS` |
| `IO-441` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1218` | `I/1` | Generated | `sigFromSrams_bore_15_ram_aux_ckbp` | MBIST | `E-RTL-PORTS` |
| `IO-442` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1219` | `I/1` | Generated | `sigFromSrams_bore_15_ram_mcp_hold` | MBIST | `E-RTL-PORTS` |
| `IO-443` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1220` | `I/1` | Generated | `sigFromSrams_bore_15_cgen` | MBIST | `E-RTL-PORTS` |
| `IO-444` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1221` | `I/1` | Generated | `sigFromSrams_bore_16_ram_hold` | MBIST | `E-RTL-PORTS` |
| `IO-445` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1222` | `I/1` | Generated | `sigFromSrams_bore_16_ram_bypass` | MBIST | `E-RTL-PORTS` |
| `IO-446` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1223` | `I/1` | Generated | `sigFromSrams_bore_16_ram_bp_clken` | MBIST | `E-RTL-PORTS` |
| `IO-447` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1224` | `I/1` | Generated | `sigFromSrams_bore_16_ram_aux_clk` | MBIST | `E-RTL-PORTS` |
| `IO-448` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1225` | `I/1` | Generated | `sigFromSrams_bore_16_ram_aux_ckbp` | MBIST | `E-RTL-PORTS` |
| `IO-449` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1226` | `I/1` | Generated | `sigFromSrams_bore_16_ram_mcp_hold` | MBIST | `E-RTL-PORTS` |
| `IO-450` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1227` | `I/1` | Generated | `sigFromSrams_bore_16_cgen` | MBIST | `E-RTL-PORTS` |
| `IO-451` | `dft.mbist` | DFT | `outputs/evidence/PtwCache.preprocessed.sv:1228` | `I/1` | Generated | `cg_bore_cgen` | MBIST | `E-RTL-PORTS` |

## 附录 B：参数、编码、状态与复位

### 参数与配置

| 参数 ID | 参数 / 派生常量 | 配置值 | 约束或裁剪 | 证据 |
| --- | --- | --- | --- | --- |
| `PARAM-01` | L0 容量 | 64 组 × 4 路 × 8 PTE 槽 | 由 `vpn[8:3]`、`l0_victimWayOH[3:0]` 与 8 个 PTE 槽导出；无参数覆盖 | `E-RTL-04`、`E-RTL-06` |
| `PARAM-02` | L1 容量 | 4 组 × 2 路 × 8 PTE 槽 | 由 `vpn[13:12]`、2 位路掩码与 8 个 PTE 槽导出 | `E-RTL-04`、`E-REL-24ED2F767631` |
| `PARAM-03` | L2 容量 | 16 项 | 标签 `vpn[37:18]`，替换索引 4 位 | `E-RTL-06` |
| `PARAM-04` | L3 容量 | 16 项 | 标签 `vpn[37:27]`，替换索引 4 位 | `E-RTL-06` |
| `PARAM-05` | SP 容量 | 16 项 | 38 位完整 VPN 标签与 `n` 位 | `E-RTL-04` |
| `PARAM-06` | 回填 PTE 组宽度 | 512 位（8 × 64 位） | PTE 字段按 64 位步长排列 | `E-RTL-07` |
| `PARAM-07` | 性能计数宽度 | 6 位 × 8 通道 | 回绕于 64 | `E-RTL-11` |
| `PARAM-08` | 物理地址与 VPN 宽度 | PPN 38 位、VPN 38 位、sfence addr 50 位 | 固定于端口声明 | `E-RTL-02` |
| `PARAM-09` | 流水深度 | 3 级 | 入口接受至响应输出固定三级 | `E-RTL-03`、`E-RTL-05` |

### 编码、状态与复位

| 状态/编码 ID | 名称或编码 | 进入条件 | 退出条件 | reset 值 / 复位行为 | 证据 |
| --- | --- | --- | --- | --- | --- |
| `STATE-01` | `s2xlate=2'b10`（仅 stage2） | 请求 `s2xlate=2'b10` | 请求被消费 | 无状态寄存器，复位不影响编码含义 | `E-RTL-05`、`E-RTL-08` |
| `STATE-02` | `s2xlate=2'b11`（两阶段全使能） | 请求 `s2xlate=2'b11` | 请求被消费 | 命中判定额外要求 PTE 槽 `v=1` | `E-RTL-05` |
| `STATE-03` | `source=2'b10`（预取来源） | 请求 `source=2'b10` | 请求被消费 | 不计入基础访问计数，命中时 `prefetch=1` | `E-RTL-11`、`E-RTL-05` |
| `STATE-04` | `levelOH_*` 单热回填层级 | `refill.valid=1` 且恰一位为 1 | 该拍结束 | 无状态；复位期间回填被冲刷信号抑制 | `E-RTL-06`、`E-RTL-07` |
| `STATE-05` | `perf` 计数值 | 事件发生 | 复位或 6 位回绕 | 异步复位清零 | `E-RTL-11`、`E-RTL-13` |

## 附录 C：范围、文档控制、证据与版本变更

### 范围与文档控制

| 项目 | 内容 |
| --- | --- |
| 使用模板版本 | v6.0.0 |
| DUT / 顶层模块 | `PtwCache` |
| Elaborated RTL 顶层 | `PtwCache` |
| 文档状态 | Draft |
| RTL/source 基线 | `OpenXiangShan/XiangShan f92423be7544af23ee7fa89a402247f9d1cb38b1c181ea2f4c0ae35a0a5aa818`（source.json 记录） |
| 适用配置 | `Generic`（rtl2spec.json：13 个 files、无 macro/include/parameter 覆盖） |
| RTL 生成状态 | `provided`（CIRCT firtool-1.149.0 生成，pyslang 9.1.0 解析） |
| RTL 证据 | `outputs/evidence/manifest.json`；`rtl_sha256=4e315378...`；452 ports |
| Mermaid 图形源码 | `1` |
| 生成日期 | `2026-12-10` |

| 范围或条件 | 裁定 | 理由 / 证据 |
| --- | --- | --- |
| DUT 边界 | `included: PtwCache 顶层及实例化的 L0/L1 SRAM、L2/L3/SP 阵列、位图、时钟门控` | `E-RTL-02`、`E-RTL-12` |
| 相关模块源码（支撑正文的） | `SplittedSRAM_1/2、SRAMTemplate_291、MbistPipePtwL0、ClockGate` | `E-REL-AEDE1984263B` 等 5 项 |
| 未覆盖验证 | `仿真、综合、回归、断言编译、formal、coverage` | `OPEN-TOOL-01` |
| 特性门控 | `PBMT 与 mBMC 由实时输入控制，无编译期裁剪` | `E-RTL-06`、`E-RTL-09` |

### 证据与版本变更

| Evidence ID | 类型 | 来源位置 | Commit / 配置 | 支持内容 |
| --- | --- | --- | --- | --- |
| `E-RTL-01` | RTL/ports | `outputs/evidence/ports.csv:1-453` | `e716c7658/Generic` | 452 端口骨架与定义行号 |
| `E-RTL-PORTS` | RTL/ports | `outputs/evidence/ports.csv:1-453` | `e716c7658/Generic` | 每个端口的精确方向、位宽与源行 |
| `E-RTL-02` | RTL/ports | `outputs/evidence/PtwCache.preprocessed.sv:776-1958` | `e716c7658/Generic` | 顶层端口声明与宽度 |
| `E-RTL-03` | RTL | `outputs/evidence/PtwCache.preprocessed.sv:3755-3779` | `e716c7658/Generic` | 入口 ready、flush 与回填阻塞条件 |
| `E-RTL-04` | RTL | `outputs/evidence/PtwCache.preprocessed.sv:35812-35870` | `e716c7658/Generic` | L0/L1/L2/L3 标签与索引比较 |
| `E-RTL-05` | RTL | `outputs/evidence/PtwCache.preprocessed.sv:45160-45250` | `e716c7658/Generic` | 命中判定、层级优先级与响应选择 |
| `E-RTL-06` | RTL | `outputs/evidence/PtwCache.preprocessed.sv:7277-7432` | `e716c7658/Generic` | 回填层级门槛、替换索引与牺牲路 |
| `E-RTL-07` | RTL | `outputs/evidence/PtwCache.preprocessed.sv:31324-31350` | `e716c7658/Generic` | 回填写入字段与 L0/L1 写端口 |
| `E-RTL-08` | RTL | `outputs/evidence/PtwCache.preprocessed.sv:6944-7053` | `e716c7658/Generic` | 回填旁路匹配与输出门控 |
| `E-RTL-09` | RTL | `outputs/evidence/PtwCache.preprocessed.sv:17630-17653` | `e716c7658/Generic` | 位图使能、核查请求与唤醒更新 |
| `E-RTL-10` | RTL | `outputs/evidence/PtwCache.preprocessed.sv:27231-27290` | `e716c7658/Generic` | 冲刷信号生成、在途清零与逐项失效 |
| `E-RTL-11` | RTL | `outputs/evidence/PtwCache.preprocessed.sv:36536-36554` | `e716c7658/Generic` | 8 个性能事件的两级寄存 |
| `E-RTL-12` | RTL | `outputs/evidence/PtwCache.preprocessed.sv:45146-45158` | `e716c7658/Generic` | 时钟门控与 SRAM 实例化连接 |
| `E-RTL-13` | RTL | `outputs/evidence/PtwCache.preprocessed.sv:15483-15486` | `e716c7658/Generic` | 异步复位与有效位清零 |
| `E-REL-AEDE1984263B` | Related source | `inputs/PtwCache/SplittedSRAM_2.sv:1944-1952` | `sha256:81f7f029a00614e902e12ae03aa606ea96c9d631eda6470bdcf1cc6cd272a712 / Generic` | L0 组索引、8 路字段与 64 组 SRAM 打包 |
| `E-REL-24ED2F767631` | Related source | `inputs/PtwCache/SplittedSRAM_1.sv:232-258` | `sha256:2bbad83f1b08930ee196275c012bedeab04fbb41b2579343239dbd1fdd5a632f / Generic` | L1 两组路、393 位项与 4 组索引 |
| `E-REL-24D138228C30` | Related source | `inputs/PtwCache/SRAMTemplate_291.sv:95-137` | `sha256:14bfc02acefa593f4a1730892ef022d04bb200eb25f388cb548913edbf8db71d / Generic` | 64×114 SRAM 包装、读写互斥与 MBIST 选择 |
| `E-REL-869B2BA1E004` | Related source | `inputs/PtwCache/MbistPipePtwL0.sv:46-60` | `sha256:b9f3165b7f4519047738cca0a7c2e751f55e20e402efcad1389fc83d48d9ebb3 / Generic` | MBIST 管端口与阵列选择 |
| `E-REL-425703037C33` | Related source | `inputs/PtwCache/ClockGate.sv:3-14` | `sha256:da7f23bc71410e8f05f5a7d53585530c2cb6dfe16dde763b4844333f57d16e95 / Generic` | 锁存型时钟门控与 TE 优先级 |

| 版本变更 ID | 变更类型 | 本次变更 | 影响范围 | 依据 |
| --- | --- | --- | --- | --- |
| `CHANGE-01` | Initial | 初始设计文档与质量复核报告 | 全部章节 | `E-RTL-*`、`OPEN-*` |

## 附录 D：CK 追溯矩阵

### 功能组与 FC

| FC | 所属 FG | 验证目标 | 关联行为 | Testplan 行 |
| --- | --- | --- | --- | --- |
| `FC-INPUT-CONTRACT` | `FG-API` | 请求/回填/唤醒/冲刷接口契约与接受条件 | `P-REQ-ACCEPT`、`P-REFILL`、`P-BITMAP` | 1-3 |
| `FC-BEHAVIOR` | `FG-CORE` | 分层查找、命中优先级、回填后命中、旁路与位图核查 | `P-LAYER-LOOKUP`、`P-HIT-RESP`、`P-REFILL`、`P-BYPASS`、`P-BITMAP`、`P-REQ-ACCEPT` | 4-7,9 |
| `FC-RECOVERY` | `FG-RECOVERY` | 冲刷取消与失效、异步复位无伪命中 | `P-FLUSH`、`P-RESET` | 10-11 |
| `FC-CONFIG` | `FG-CONFIG` | DFT 隔离与配置不改变查找结构 | `P-DFT` | 12 |
| `FC-OBSERVE` | `FG-OBSERVE` | 性能事件计数正确性与延迟 | `P-PERF` | 8 |

### CK 追溯

| CK | FC | 检查目标 | Style | 属性状态 | Test Case | Coverage | 签核状态 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `CK-API-REQ` | `FC-INPUT-CONTRACT` | 请求接受与载荷保持 | Assume | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-API-REFILL` | `FC-INPUT-CONTRACT` | 单层单拍回填 | Assume | Planned | `CASE-BOUNDARY` | `COV-BOUNDARY` | OPEN |
| `CK-API-BITMAP` | `FC-INPUT-CONTRACT` | 唤醒接受与回填冲突 | Assume | Planned | `CASE-CONFIG` | `COV-CONFIG` | OPEN |
| `CK-HIT-PRIO` | `FC-BEHAVIOR` | 层级优先级与字段来源 | Assert/Seq | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-REFILL-EFFECT` | `FC-BEHAVIOR` | 回填后命中与字段一致 | Assert/Seq | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-BYPASS-FLAG` | `FC-BEHAVIOR` | 同 VPN 回填旁路标志 | Assert/Seq | Planned | `CASE-BOUNDARY` | `COV-BOUNDARY` | OPEN |
| `CK-BITMAP-CHECK` | `FC-BEHAVIOR` | 位图核查字段正确 | Assert/Seq | Planned | `CASE-CONFIG` | `COV-CONFIG` | OPEN |
| `CK-PERF-COUNT` | `FC-OBSERVE` | 计数与两拍延迟 | Assert/Seq | Planned | `CASE-NORMAL` | `COV-OBSERVE` | OPEN |
| `CK-COVER-BOUNDARY` | `FC-BEHAVIOR` | 背压/空选择/冲突可达 | Cover | Planned | `CASE-BOUNDARY` | `COV-BOUNDARY` | OPEN |
| `CK-FLUSH-EFFECT` | `FC-RECOVERY` | 冲刷取消与失效 | Assert/Seq | Planned | `CASE-RECOVERY` | `COV-RECOVERY` | OPEN |
| `CK-RESET-RECOVERY` | `FC-RECOVERY` | 复位无伪命中与可恢复接受 | Assert/Seq | Planned | `CASE-RECOVERY` | `COV-RECOVERY` | OPEN |
| `CK-DFT-BYPASS` | `FC-CONFIG` | DFT 无效时功能路径不受影响 | Assume | Planned | `CASE-CONFIG` | `COV-CONFIG` | OPEN |

## 附录 E：场景视角 Test Case

### CASE-NORMAL：L0/L2 命中与回填后命中

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| 页表遍历控制、DUT、检查器 | 缓存已回填且有效位为 1 | `req` 查询同 VPN | `resp.hit=1`、正确层级与 ppn | `FC-BEHAVIOR`, `CK-HIT-PRIO`、`CK-REFILL-EFFECT` |

**参与者与前置条件**：先以 `refill` 写入 L0 与 L2 项，再发起同 VPN 请求；检查器维护期望内容。

1. `refill.valid=1` 写入一层，等待一拍。
2. 驱动 `req.valid=1` 并保持到 `req.ready=1`。
3. 在 `resp.valid & resp.ready` 采样命中层级、ppn、PTE 槽与 `prefetch`。

**验收标准**：结果与参考模型一致；引用 `P-LAYER-LOOKUP`、`P-HIT-RESP`、`CK-HIT-PRIO`、`COV-NORMAL`。

### CASE-BOUNDARY：背压、回填阻塞与同拍旁路

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| 页表遍历控制、DUT、检查器 | 响应级有未消费响应；或空流水但存在回填 | `resp.ready=0`、`refill.valid=1` | `req.ready=0`，响应载荷保持，旁路标志正确 | `FC-INPUT-CONTRACT`, `FC-BEHAVIOR`, `CK-API-REFILL`、`CK-COVER-BOUNDARY`、`CK-BYPASS-FLAG` |

**参与者与前置条件**：构造满流水、空流水加回填、以及与在途响应同 VPN 的回填。

1. 保持 `resp.ready=0`，继续驱动 `req.valid=1`，观察 `req.ready=0` 且响应载荷不变。
2. 在空流水时驱动 `refill.valid=1`，观察 `req.ready=0` 与单层写入。
3. 对同 VPN 在途响应施加回填，观察 `resp.bypassed=1` 而 `hit` 不变。

**验收标准**：等待分箱在 `ready=0` 的有效等待事件采样；引用 `P-REQ-ACCEPT`、`P-BYPASS`、`CK-COVER-BOUNDARY`、`COV-BOUNDARY`。

### CASE-RECOVERY：sfence 冲刷与异步复位

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| CSR/特权控制、DUT、检查器 | 流水中有在途请求；存储中有可失效项 | `flush.sfence.valid=1` 或 `control.reset=1` | 在途请求无 `resp`，失效项不再命中 | `FC-RECOVERY`, `CK-FLUSH-EFFECT`、`CK-RESET-RECOVERY` |

**参与者与前置条件**：先回填并接受请求，然后在响应完成前施加冲刷；另一轮在任意状态拉高复位。

1. 施加带 rs1/rs2/hv/hg 的 sfence 或 CSR 变更脉冲。
2. 观察在途请求的有效位被清零，`resp` 不再给出。
3. 复位释放后重新回填并查询，确认无伪命中且可再次接受。

**验收标准**：冲刷取消与失效检查、复位后无伪命中检查通过；引用 `P-FLUSH`、`P-RESET`、`COV-RECOVERY`。

### CASE-CONFIG：mBMC 位图核查与 DFT 隔离

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| LLPTW、MBIST/DFT 控制器、DUT、检查器 | `mbmc_BME=1`、`mbmc_CMODE=0`；DFT 端口无效 | L0 命中、`bitmap.wakeup`、`boreChildrenBd_*` 保持 0 | 核查字段正确；功能路径与无 DFT 时一致 | `FC-CONFIG`, `FC-BEHAVIOR`, `CK-API-BITMAP`、`CK-BITMAP-CHECK`、`CK-DFT-BYPASS` |

**参与者与前置条件**：位图使能下预置 L0 项与待核查位；DFT 端口保持无效。

1. 发起 L0 命中请求，观察 `bitmapCheck_jmp_bitmap_check`、8 个 PTE、hitway 与 SPlevel。
2. 驱动 `bitmap.wakeup.valid=1` 更新核查位，观察接受与位图变化。
3. 保持 DFT 端口无效，重复命中检查，确认结果与步骤 1 一致。

**验收标准**：核查字段与位图更新正确，DFT 无效时功能一致；引用 `P-BITMAP`、`P-DFT`、`COV-CONFIG`。

<!-- rtl2spec: {"config": "Generic", "date": "2026-12-10", "generation_status": "provided", "module": "PtwCache", "rtl_sha256": "4e315378e1da6bdcc735c76b8ef53a773a771dd1b4fb00d955f83f1b81c8912f", "source_baseline": "f92423be7544af23ee7fa89a402247f9d1cb38b1c181ea2f4c0ae35a0a5aa818", "template_version": "v6.0.0"} -->
