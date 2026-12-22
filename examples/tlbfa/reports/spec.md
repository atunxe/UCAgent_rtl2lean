
# TLBFA 设计与功能检测点文档

> 模板结构版本：v6.0.0

## 文档摘要

**模块职责**

TLBFA 是 48 项的翻译后备缓存（TLB），对给定的虚拟页号（VPN）在已装载的翻译表项中做全相联查找，输出命中标志以及对应的物理页号（PPN）、PBMT、S 级与 G 级权限、异常标记和地址空间类别。它同时接受按 `wayIdx` 指定的表项重填写入，并根据 `sfence`/`hfence` 请求使表项失效。

**输入与生产者**

- `lookup.req`：由上游页表查询方提供，携带 `vpn` 与地址空间类别 `s2xlate`，用于发起一次查找。
- `refill.data`：由页表遍历/填充方提供，携带 `wayIdx` 与 S1/S2 级的表项字段，用于写入或更新某一表项。
- `fence.req`：由 CSR/特权控制方提供，携带地址、ASID/VMID、rs1/rs2 以及 hv/hg 类别，用于使表项失效。
- `csr.ctx`：由 CSR 提供 `satp/vsatp/hgatp` 的 ASID/VMID 以及 `mbmc_BME`、`mbmc_CMODE`、`priv_fenceVirt`，参与命中判定与失效判定。
- `control.clock`、`control.reset`：由时钟/复位控制提供。

**输出与消费者**

- `lookup.resp`：由上游查询方采样，给出命中结果、PPN、权限/异常与地址空间类别，供翻译或异常判定使用。
- `access.touch`：由替换/PLRU 逻辑读取，报告本周期被重填或被查询命中的路号，用于访问跟踪。

**关键概念**

- **全相联查找**：48 项表项共享同一查找空间，命中由地址/ASID/VMID/级别条件逐项比较得到。
- **多子项表项**：每个表项以 `valididx_0..7`/`pteidx_0..7` 记录一个 2MB 页内 8 个 4KB 子项的可用与索引状态。
- **异常缓存**：表项分别保存 S 级 `perm_pf/af` 与 G 级 `g_perm_pf/af`，命中时按命中项直接输出。

**关键延迟与容量**

- 典型时延：查找为寄存器输出，命中向量在采样请求的下一拍有效；结果复用该寄存器化命中向量与表项内容组合输出。
- 吞吐与容量：每周期接受一次查找和一次重填；共 48 项，每项至多覆盖一个 2MB 区内的 8 个 4KB 子项。

**验证范围**

覆盖全相联命中/未命中、跨地址空间匹配、结果选择、重填写入、`sfence`/`hfence` 失效、复位清除有效性以及访问路号报告；未运行仿真、综合、形式化和覆盖率统计。

**开放项**

OPEN-INTERFACE-01（响应无显式 valid）、OPEN-REPLACE-01（多命中时 touch 编码不唯一）、OPEN-ENCODING-01（`s2xlate` 四位编码的规范标签需外部确认）。

## 设计概览

### 职责与边界

TLBFA 负责在已装载的翻译表项中判定一次 VPN 查找是否命中，并在命中时给出翻译与权限结果；负责把 `wayIdx` 指向的表项按输入字段重填；负责在 fence 请求下清除匹配表项的有效性。它不负责页表遍历、不负责选择替换路号（由 `wayIdx` 外部给出）、不负责产生响应有效标志（见 OPEN-INTERFACE-01）。P-LOOKUP、P-RESULT、P-REFILL、P-SFENCE、P-RESET、P-TOUCH，证据见附录 C。

### 事务模型

1. **产生**：上游在需要翻译时驱动 `lookup.req.valid` 并给出 `vpn` 与 `s2xlate`；填充方在拿到翻译结果后驱动 `refill.data.valid` 并给出 `wayIdx` 与字段。
2. **接受**：查找无 `ready`，`lookup.req.valid` 有效即被接受并在当拍采样；重填无 `ready`，`refill.data.valid` 有效且 `wayIdx∈[0,47]` 即被接受；同拍两类请求可并存。未被接受（`valid` 为低或被 fence 覆盖）不会改变目标表项。
3. **处理**：查找对 48 项并行比较地址、地址空间与有效性，并把命中向量写入寄存器；重填把 S1/S2 字段合并后写入目标表项；fence 依据地址/ASID/VMID 类别清除匹配表项的有效位。
4. **完成**：查找结果的完成表现为下一拍寄存器化命中向量驱动的 `lookup.resp` 各字段；重填的完成表现为目标表项在下一拍起反映新内容且有效位置位；fence 的完成表现为匹配表项在下一拍起不再命中。
5. **取消与恢复**：无显式取消/重放接口；同拍 fence 与该路重填竞争时 fence 优先清除有效性；`control.reset` 异步清除全部有效位，未完成的查找结果不再命中。

### 数据与控制通路

| 逻辑接口 | 生产者 / 消费者 | 方向 | 事务阶段 | 有效与背压约束 |
| --- | --- | --- | --- | --- |
| `lookup.req` | 上游查询方 / DUT | 输入 | 产生、接受 | 无 ready；`valid` 有效即每拍采样，`vpn`/`s2xlate` 需在采样沿稳定 |
| `lookup.resp` | DUT / 上游查询方 | 输出 | 完成 | 无输出 valid；随内部寄存器化命中向量变化，消费者按固定延迟对齐（OPEN-INTERFACE-01） |
| `refill.data` | 页表填充方 / DUT | 输入 | 处理（目标写） | 无 ready；`valid` 有效且 `wayIdx<48` 即写入该路，否则丢弃 |
| `fence.req` | CSR/特权控制 / DUT | 控制 | 取消/恢复 | 无 ready；`valid` 有效即在该沿清除匹配表项有效性，优先于同路重填 |
| `csr.ctx` | CSR / DUT | 配置 | 实时 | 组合参与命中和 fence 判定，采样沿需稳定 |
| `access.touch` | DUT / 替换逻辑 | 输出 | 观测 | 无握手；报告本拍写入路或上一拍命中的查询路 |
| `control.clock` | 时钟控制 / DUT | 控制 | 全阶段 | 上升沿采样 |
| `control.reset` | 复位控制 / DUT | 控制 | 取消/恢复 | 异步高有效，清除全部有效位 |

正常路径为 `lookup.req` 进入后并行比较得到寄存器化命中向量，再由 `lookup.resp` 输出；并行存在 `refill.data` 的表项写入与 `fence.req` 的有效位清除，二者与查找共享表项存储，写入路在当拍查找中被屏蔽，fence 在当拍优先清除有效性。

### 关键资源与冲突

| 资源 | 类型 / 容量 | 写入 / 产生 | 读取 / 消费 | 冲突 / 优先级 | 观测点 |
| --- | --- | --- | --- | --- | --- |
| 表项存储 | `entry` / 48 项 | `refill.data.valid` 命中某路时写入该路字段并置有效 | 每次 `lookup.req` 对全部 48 项并行比较 | 同拍 `fence.req` 优先清除有效性；同拍重填路在查找中被屏蔽 | `lookup.resp` / `access.touch` |
| 命中向量寄存器 | `entry` / 48 位 | `lookup.req.valid` 采样时锁存命中结果 | 结果选择、`hit` 与 `access.touch` 读取 | 每拍被新采样覆盖 | `lookup.resp.hit` / `access.touch` |
| 请求 VPN 锁存 | `entry` / 38 位 | `lookup.req.valid` 采样时锁存 `vpn` | 超页结果合成读取 | 每拍被覆盖 | `lookup.resp.ppn` |
| 重填路号锁存 | `entry` / 6 位 | `refill.data.valid` 时锁存 `wayIdx` | `access.touch` 读取 | 每拍被覆盖 | `access.touch` |

### 时序与状态

`lookup.req.valid` 与表项内容在时钟上升沿被采样，命中向量于下一拍生效；`lookup.resp` 的 `hit`、`ppn`、权限、PBMT 与 `s2xlate` 由寄存器化命中向量与表项当前内容组合产生，因此其反映的是最近一次被采样请求。重填在采样沿写入目标表项并置位其有效位，写入的路在当拍查找中通过屏蔽被排除，下一拍起参与查找。fence 在采样沿清除匹配表项有效位，且优先于同路重填。无公开状态编码，`s2xlate` 属输入协议编码见附录 B 与 OPEN-ENCODING-01。

```mermaid
flowchart LR
    P[上游查询方]
    F[页表填充方]
    S[CSR/特权控制]
    C[上游查询方 / 替换逻辑]
    subgraph DUT["DUT: TLBFA"]
        LK[全相联查找]
        ST[48 项表项存储]
        RS[结果选择]
        FENCE[失效处理]
        TOUCH[访问路号报告]
    end
    P -->|lookup.req| LK
    F -->|refill.data| ST
    S -->|fence.req / csr.ctx| FENCE
    LK <--> ST
    LK --> RS -->|lookup.resp| C
    FENCE -.->|清除有效位| ST
    ST --> TOUCH -->|access.touch| C
```

## 功能行为

### P-LOOKUP：全相联查找与命中判定

对一次查找请求在 48 项中并行比较，得到寄存器化命中向量并据此给出命中标志；是翻译结果的来源。

**激励条件**：`lookup.req.valid` 为高，`vpn[37:0]` 与 `s2xlate[1:0]` 有效，且 `csr.ctx` 的 ASID/VMID 与表项状态在采样沿稳定。

**处理过程**：对每个表项比较 `s2xlate` 类别一致、地址空间匹配（按 `s2xlate` 选择 `satp`/`vsatp` 的 ASID，G 级要求 `vmid` 与 `hgatp` 相等，全局位置位可放宽 ASID 匹配）、标签按级别与超页条件比较、并按 `vpn[2:0]` 选取 `valididx`/`pteidx` 子项，同时要求表项有效且该路本拍未被重填；满足全部条件的路进入命中向量。

**输出与状态结果**：命中向量在采样沿锁存为内部寄存器；`lookup.resp.hit` 为其按位或；未命中时 `hit=0`。命中不修改表项内容。

**时延与顺序**：寄存器输出，请求采样后下一拍命中生效；每拍可接受一次查找且无背压；连续请求各自独立比较。

**边界与恢复**：无匹配时 `hit=0`；多路同时满足时 `hit=1` 且结果按命中路综合；复位期间全部表项无效，`hit=0`。

**配置裁剪**：无参数与条件编译分支；`s2xlate` 选择地址空间与 G 级参与，其精确标签见 OPEN-ENCODING-01。

**证据**：E-RTL-LOOKUP、E-RTL-LOOKUP-ASID、E-RTL-RESET。完整位置见附录 C。

### P-RESULT：翻译结果选择与输出

在寄存器化命中向量的基础上，从命中表项合成 PPN、PBMT、S 级/G 级权限、异常标记与地址空间类别。

**激励条件**：内部命中向量非零（上一拍接受过命中查找）且表项内容稳定；`vpn` 锁存值用于超页低位合成。

**处理过程**：对命中路合成 PPN：以表项 PPN 高位与按级别取自 `vpn` 的低位组成 36 位结果，非叶级按 `n` 位选择子项偏移；PBMT、`g_pbmt`、各权限位、异常标记与 `s2xlate` 以命中路选择并按位或合并输出。

**输出与状态结果**：`lookup.resp` 的 `ppn_0`、`pbmt_0`、`g_pbmt_0`、`perm_0_*`、`g_perm_0_*`、`s2xlate_0` 反映最近采样请求的命中表项；未命中时相应字段为 0。

**时延与顺序**：由寄存器化命中向量与表项组合产生，随命中向量在下一拍更新；同一命中向量持续期间结果稳定，除非表项被重填/fence 改变。

**边界与恢复**：未命中或多命中时按位或合并；复位后命中向量清零使输出为 0；无输出有效标志，消费者须按固定延迟对齐（OPEN-INTERFACE-01）。

**配置裁剪**：无参数；S 级与 G 级权限均输出，G 级字段来自 S2 表项字段。

**证据**：E-RTL-RESULT、E-RTL-RESULT-OUT、E-RTL-PERM。完整位置见附录 C。

### P-REFILL：表项重填写入

按 `wayIdx` 把输入字段合并后写入目标表项，并置位其有效性。

**激励条件**：`refill.data.valid` 为高且 `wayIdx∈[0,47]`；同拍可同时存在查找与 fence。

**处理过程**：对目标路生成写使能，合并 S1/S2 字段：按 `s2xlate` 与级别选择标签与 PPN 重组方式，合并级别得到内部级别，按超页/子项选择构造 `valididx`/`pteidx`/`ppn_low`，保存 PBMT、S 级权限与异常、G 级权限与异常、`vmid` 与 `s2xlate`；写入在采样沿生效并使该路有效位置位。

**输出与状态结果**：目标表项在下一拍起反映新内容且 `v`=1，参与后续查找；当拍查找通过屏蔽排除该路，避免同拍读到半更新状态。

**时延与顺序**：单拍写入，下一拍可见；每拍至多一路；写使能仅在 `wayIdx` 命中 0..47 常量比较时为真。

**边界与恢复**：`wayIdx` 为 48..63 时无写使能且屏蔽为 0，写入被丢弃且不影响查找；同拍 fence 与该路竞争时 fence 优先清除有效性；复位不清除表项字段，仅靠有效位屏蔽。

**配置裁剪**：无参数；字段来源由 `s2xlate` 分支决定，G 级字段来自 S2 端口。

**证据**：E-RTL-REFILL-MASK、E-RTL-REFILL-WE、E-RTL-ENTRY-COMPOSE、E-RTL-ENTRY-WRITE。完整位置见附录 C。

### P-SFENCE：地址空间失效

依据 fence 请求的地址、ASID/VMID、rs1/rs2 与 hv/hg 类别，清除匹配表项的有效性。

**激励条件**：`fence.req.valid` 为高，`bits` 中 `hv`/`hg`/`rs1`/`rs2`/`addr`/`id` 以及 `csr.ctx` 的 `priv_fenceVirt`、`mbmc_BME`、`mbmc_CMODE` 有效。

**处理过程**：按 `hv`/`hg` 区分 G 级失效（`hg`）、VS 级失效（`hv`）与一般 `sfence`（两者为低）；在各类别内由 `rs2` 决定是否按“整空间”清除，由 `rs1`/`priv_fenceVirt`/`mbmc` 决定是否按“地址空间”清除还是附加地址匹配，地址按各级页表偏移与级别、`n` 与超页条件比较，ASID/VMID 与全局位参与匹配。

**输出与状态结果**：匹配表项的有效位在采样沿清除，表项其它字段保持不变；清除后的表项不再参与命中。

**时延与顺序**：寄存器清除，下一拍起不再命中；fence 优先于同路重填，二者不会同时对同一路生效。

**边界与恢复**：不匹配的表项保持不变；三类 fence 由 `hv`/`hg` 互斥选择；撤销清除不可由本模块恢复，需重新重填。

**配置裁剪**：`priv_fenceVirt`、`mbmc_BME`、`mbmc_CMODE` 改变匹配范围；无参数与条件编译。

**证据**：E-RTL-FENCE、E-RTL-FENCE-SEL、E-RTL-RESET。完整位置见附录 C。

### P-RESET：复位行为

异步复位清除全部表项有效性，使复位后无命中，直至重填。

**激励条件**：`control.reset` 出现高有效异步复位。

**处理过程**：把全部 48 项有效位清零；表项字段寄存器在本复位分支中不被赋值，仿真初始化由初始块提供，综合后字段内容不确定但被有效位屏蔽。

**输出与状态结果**：复位期间及释放后，在所有表项被重填前 `lookup.resp.hit=0`、结果字段为 0；`access.touch` 不报告有效命中。

**时延与顺序**：异步清零，释放后下一采样沿起按常规时序；复位优先于其它输入。

**边界与恢复**：仅清除有效位，不重置 ASID/VMID/权限等字段；复位释放未在本模块内做同步，见环境假设。

**配置裁剪**：无参数；复位为高有效异步。

**证据**：E-RTL-RESET、E-RTL-ENTRY。完整位置见附录 C。

### P-TOUCH：访问路号报告

报告本拍写入的路或上一拍查询命中的路，供替换逻辑跟踪访问。

**激励条件**：`refill.data.valid`（经寄存器延迟）或上一拍 `lookup.req.valid` 且命中。

**处理过程**：当写请求延迟寄存器为高时，`access.touch.valid=1` 且 `bits` 为目标写路号；否则当查找有效延迟寄存器为高且命中向量非零时，`valid=1` 且 `bits` 为命中向量的路号编码；都不满足时 `valid=0`。

**输出与状态结果**：`access.touch.valid`/`bits` 反映上述来源之一；用于访问/接触跟踪而不改变表项。

**时延与顺序**：单拍延迟寄存器驱动；写路径优先于命中路径。

**边界与恢复**：无写且无命中时 `valid=0`；多路同时命中时 `bits` 为各路号的按位或合并，不保证为单一路号（OPEN-REPLACE-01）。

**配置裁剪**：无参数；编码为 6 位路号。

**证据**：E-RTL-TOUCH、E-RTL-TOUCH-ENC。完整位置见附录 C。

## 验证策略与 Testplan

### 验证策略

以参考模型计算期望命中/未命中与翻译字段，用 scoreboard 比较 `lookup.resp`；用假设约束 `csr.ctx` 与请求在采样沿稳定。对 fence 与重填竞争、复位清除、`wayIdx` 越界等边界用定向激励，并用覆盖率确认正常、边界、恢复与跨地址空间分箱可达。未运行仿真、断言、formal 与覆盖率工具，全部状态为 Planned/Unrun。

**优先级原则**

- `P0`：命中/未命中及各结果字段、重填可见性、复位后无命中。
- `P1`：fence 类别与地址/ASID/VMID 匹配、同拍竞争、`wayIdx` 越界。
- `P2`：`access.touch` 观测、编码与多命中边界覆盖。

### 验证架构与采样点

| 组件 | 责任 | 输入 / 输出 | 采样点或工件 |
| --- | --- | --- | --- |
| `stimulus` | 产生合法与边界查找、重填与 fence | `lookup.req`、`refill.data`、`fence.req`、`csr.ctx` | 有效请求的采样沿 |
| `monitor` | 采集请求、重填、fence 与响应 | `lookup.resp`、`access.touch` | 命中向量更新后的下一拍 |
| `checker` | 与参考模型比较命中与字段 | monitor / reference | scoreboard 差异报告 |
| `formal harness` | 时钟复位与输入约束 | DUT / 假设 | 属性编译工件（未执行） |

### 功能分组

`<FG-API>`

- FC-INPUT-CONTRACT：请求/重填/fence 的合法性与采样沿稳定。

`<FG-CORE>`

- FC-BEHAVIOR：命中、结果选择与重填写入正确。

`<FG-RECOVERY>`

- FC-RECOVERY：fence 失效、复位清除与同拍竞争。

### Testplan

| 优先级 | FC | CK | Style | 关联行为 | 检查机制 | 激励 / 前置条件 | 可观察结果 | Coverage / 场景 | 关闭标准 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| P0 | `FC-INPUT-CONTRACT` | `CK-API-INPUT` | Assume | `P-LOOKUP` | Assertion | `csr.ctx` 与 `vpn`/`s2xlate` 在采样沿稳定 | `lookup.req` 被接受 | `COV-NORMAL` / `CASE-NORMAL` | 采样沿稳定假设成立 |
| P0 | `FC-BEHAVIOR` | `CK-EVENT-RESULT` | Seq | `P-LOOKUP`、`P-RESULT` | Scoreboard | 先重填再查找相同 VPN | `lookup.resp` 命中且 PPN/权限等于模型 | `COV-NORMAL` / `CASE-NORMAL` | 命中与字段全部匹配 |
| P0 | `FC-BEHAVIOR` | `CK-REFILL-VISIBLE` | Seq | `P-REFILL`、`P-TOUCH` | Scoreboard | 重填某路后同拍与下一拍查找 | 同拍不命中该路、下一拍命中且 `access.touch` 报告该路 | `COV-NORMAL` / `CASE-NORMAL` | 可见性与同拍屏蔽成立 |
| P1 | `FC-RECOVERY` | `CK-RECOVERY` | Seq | `P-SFENCE`、`P-REFILL` | Assertion + scoreboard | 重填有效项后发匹配 fence，另含同拍重填+fence | 匹配项失效、同拍 fence 优先 | `COV-RECOVERY` / `CASE-RECOVERY` | 失效与优先级成立 |
| P1 | `FC-RECOVERY` | `CK-RESET` | Seq | `P-RESET` | Assertion | 预装表项后施加复位 | `hit=0` 且结果字段为 0 | `COV-RECOVERY` / `CASE-RECOVERY` | 复位后无命中 |
| P1 | `FC-BEHAVIOR` | `CK-COVER-BOUNDARY` | Cover | `P-REFILL`、`P-TOUCH` | Coverage | `wayIdx` 边界与越界（47/48）、多命中、跨 `s2xlate` | 边界分箱命中且结果有效 | `COV-BOUNDARY` / `CASE-BOUNDARY` | 分箱在检查通过后命中 |

### Coverage Summary

| Coverage ID | 目标行为 | 观察事件 | 重要取值 / 分箱 | 依赖 / 交叉 | 非法 / 忽略条件 | 有效性保护 | 关闭标准 | 状态 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `COV-NORMAL` | 命中与结果选择 | 命中查找的有效采样 | 命中/未命中、S1/G 级 | `s2xlate` × 命中 | 无有效请求不采样 | scoreboard 通过 | 命中与未命中均命中 | Planned |
| `COV-BOUNDARY` | 重填与路号边界 | 重填有效沿与命中编码 | `wayIdx`=0/47/48、多命中 | `wayIdx` × `s2xlate` | 越界写视为忽略但记录 | 可见性检查通过 | 边界分箱均命中 | Planned |
| `COV-RECOVERY` | fence 与复位恢复 | fence 或复位后的采样 | fence 类别、复位、同拍竞争 | 类别 × 在途请求历史 | 无有效请求不采样 | 恢复检查通过 | 类别与复位分箱均命中 | Planned |

## 形式化属性契约

### 契约边界与执行条件

| 项目 | 约束或定义 | 依据 / 状态 |
| --- | --- | --- |
| 时钟与复位 | 上升沿采样；`reset` 高有效异步 | `E-RTL-RESET` |
| X 态与未知值 | 采样时输入为已知值，未知不比较 | `OPEN-INTERFACE-01` |
| 公平性与等待界限 | 查找每拍接受，无仲裁；重填每拍至多一处 | `E-RTL-LOOKUP` |
| Harness 边界 | 绑定 TLBFA 顶层，约束 `csr.ctx` 稳定 | `E-RTL-PORTS` |

### 属性实现状态

| CK | 类型 | 契约 | 当前实现 | 属性状态 | 签核状态 |
| --- | --- | --- | --- | --- | --- |
| `CK-API-INPUT` | Assume | `csr.ctx`/请求在采样沿稳定 | 未实现 | Planned | OPEN |
| `CK-EVENT-RESULT` | Assert | 命中表项字段等于响应 | 未实现 | Planned | OPEN |
| `CK-REFILL-VISIBLE` | Assert | 重填下一拍可见且同拍屏蔽该路 | 未实现 | Planned | OPEN |
| `CK-RECOVERY` | Assert | fence 清除匹配项且优先于同路重填 | 未实现 | Planned | OPEN |
| `CK-RESET` | Assert | 复位后无命中 | 未实现 | Planned | OPEN |
| `CK-COVER-BOUNDARY` | Cover | 路号与多命中边界可达 | 未实现 | Planned | OPEN |

### Assume

CK-API-INPUT：比较时 `vpn`、`s2xlate`、`csr.ctx` 无 X/Z 且在采样沿稳定；`wayIdx` 可为任意 6 位值但越界写按丢弃处理。

### Assert

CK-EVENT-RESULT：若某表项有效且匹配请求，则下一拍 `lookup.resp.hit=1` 且字段等于该表项对应值。CK-REFILL-VISIBLE：重填某路后该路当拍不命中、下一拍按新内容命中。CK-RECOVERY：匹配 fence 生效后该表项不再命中，且同拍 fence 优先于重填。CK-RESET：复位高电平时所有表项不命中。以上均未实现或运行。

### Cover

CK-COVER-BOUNDARY：在检查通过时分别到达 `wayIdx`=0、47、越界，多命中，以及 S1/G 级交叉。仅定义目标，尚无覆盖结果。

## Sign-off 与开放项

### 开放项

| ID | 缺口或问题 | 影响 | 关闭动作与所需证据 | 状态 |
| --- | --- | --- | --- | --- |
| `OPEN-INTERFACE-01` | `lookup.resp` 无显式 valid，响应有效性依赖固定延迟/外部跟踪 | I/O、行为 | 结合上层接口或波形确认响应采样契约 | Open |
| `OPEN-REPLACE-01` | 多路同时命中时 `access.touch.bits` 为按位或合并，替换策略在本模块外 | 行为、验证 | 确认替换逻辑单命中假设或多命中处理 | Open |
| `OPEN-ENCODING-01` | `s2xlate[1:0]` 四位语义标签未在 RTL 注释给出，按逻辑推断 | 配置、验证 | 结合上层生成源或规范确认编码 | Open |

### 签核状态

| 项目 | 状态 | 依据 |
| --- | --- | --- |
| I/O mapping | Pass | 附录 A / `E-RTL-PORTS` |
| Testplan | Review | `FC-*` / `CK-*` 追溯 |
| Formal / assertion | Unrun | `OPEN-INTERFACE-01` |
| Regression / coverage | Unrun | 未执行仿真/覆盖 |
| 当前文档状态 | Draft | 质量报告与 `OPEN-*` |

## 附录 A：I/O 定义与接口约束

| IO-ID | 正文逻辑接口 | 源字段 / 端口分组 | 定义位置 | 方向 / 位宽 | 配置状态 | 精确 RTL I/O | 协议 / 对端 | 证据 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `IO-000` | `control.clock` | 控制 | `inputs/TLBFA/TLBFA.sv:47` | `I/1` | Generated | `clock` | 时钟 | `E-RTL-PORTS` |
| `IO-001` | `control.reset` | 控制 | `inputs/TLBFA/TLBFA.sv:48` | `I/1` | Generated | `reset` | 高有效异步复位 | `E-RTL-PORTS` |
| `IO-002` | `fence.req` | fence.valid | `inputs/TLBFA/TLBFA.sv:49` | `I/1` | Generated | `io_sfence_valid` | CSR/特权控制 | `E-RTL-PORTS` |
| `IO-003` | `fence.req` | fence.rs1 | `inputs/TLBFA/TLBFA.sv:50` | `I/1` | Generated | `io_sfence_bits_rs1` | CSR/特权控制 | `E-RTL-PORTS` |
| `IO-004` | `fence.req` | fence.rs2 | `inputs/TLBFA/TLBFA.sv:51` | `I/1` | Generated | `io_sfence_bits_rs2` | CSR/特权控制 | `E-RTL-PORTS` |
| `IO-005` | `fence.req` | fence.addr | `inputs/TLBFA/TLBFA.sv:52` | `I/50` | Generated | `io_sfence_bits_addr` | CSR/特权控制 | `E-RTL-PORTS` |
| `IO-006` | `fence.req` | fence.id | `inputs/TLBFA/TLBFA.sv:53` | `I/16` | Generated | `io_sfence_bits_id` | ASID/VMID | `E-RTL-PORTS` |
| `IO-007` | `fence.req` | fence.hv | `inputs/TLBFA/TLBFA.sv:54` | `I/1` | Generated | `io_sfence_bits_hv` | VS 级失效类别 | `E-RTL-PORTS` |
| `IO-008` | `fence.req` | fence.hg | `inputs/TLBFA/TLBFA.sv:55` | `I/1` | Generated | `io_sfence_bits_hg` | G 级失效类别 | `E-RTL-PORTS` |
| `IO-009` | `csr.ctx` | csr.satp_asid | `inputs/TLBFA/TLBFA.sv:56` | `I/16` | Generated | `io_csr_satp_asid` | CSR | `E-RTL-PORTS` |
| `IO-010` | `csr.ctx` | csr.vsatp_asid | `inputs/TLBFA/TLBFA.sv:57` | `I/16` | Generated | `io_csr_vsatp_asid` | CSR | `E-RTL-PORTS` |
| `IO-011` | `csr.ctx` | csr.hgatp_vmid | `inputs/TLBFA/TLBFA.sv:58` | `I/16` | Generated | `io_csr_hgatp_vmid` | CSR | `E-RTL-PORTS` |
| `IO-012` | `csr.ctx` | csr.mbmc_BME | `inputs/TLBFA/TLBFA.sv:59` | `I/1` | Generated | `io_csr_mbmc_BME` | CSR | `E-RTL-PORTS` |
| `IO-013` | `csr.ctx` | csr.mbmc_CMODE | `inputs/TLBFA/TLBFA.sv:60` | `I/1` | Generated | `io_csr_mbmc_CMODE` | CSR | `E-RTL-PORTS` |
| `IO-014` | `csr.ctx` | csr.priv_fenceVirt | `inputs/TLBFA/TLBFA.sv:61` | `I/1` | Generated | `io_csr_priv_fenceVirt` | CSR | `E-RTL-PORTS` |
| `IO-015` | `lookup.req` | lookup.valid | `inputs/TLBFA/TLBFA.sv:62` | `I/1` | Generated | `io_r_req_0_valid` | 上游查询方 | `E-RTL-PORTS` |
| `IO-016` | `lookup.req` | lookup.vpn | `inputs/TLBFA/TLBFA.sv:63` | `I/38` | Generated | `io_r_req_0_bits_vpn` | 上游查询方 | `E-RTL-PORTS` |
| `IO-017` | `lookup.req` | lookup.s2xlate | `inputs/TLBFA/TLBFA.sv:64` | `I/2` | Generated | `io_r_req_0_bits_s2xlate` | 地址空间类别 | `E-RTL-PORTS` |
| `IO-018` | `lookup.resp` | result.hit | `inputs/TLBFA/TLBFA.sv:65` | `O/1` | Generated | `io_r_resp_0_bits_hit` | 上游查询方 | `E-RTL-PORTS` |
| `IO-019` | `lookup.resp` | result.ppn_0 | `inputs/TLBFA/TLBFA.sv:66` | `O/36` | Generated | `io_r_resp_0_bits_ppn_0` | 上游查询方 | `E-RTL-PORTS` |
| `IO-020` | `lookup.resp` | result.pbmt_0 | `inputs/TLBFA/TLBFA.sv:67` | `O/2` | Generated | `io_r_resp_0_bits_pbmt_0` | 上游查询方 | `E-RTL-PORTS` |
| `IO-021` | `lookup.resp` | result.g_pbmt_0 | `inputs/TLBFA/TLBFA.sv:68` | `O/2` | Generated | `io_r_resp_0_bits_g_pbmt_0` | 上游查询方 | `E-RTL-PORTS` |
| `IO-022` | `lookup.resp` | result.perm_0.pf | `inputs/TLBFA/TLBFA.sv:69` | `O/1` | Generated | `io_r_resp_0_bits_perm_0_pf` | 上游查询方 | `E-RTL-PORTS` |
| `IO-023` | `lookup.resp` | result.perm_0.af | `inputs/TLBFA/TLBFA.sv:70` | `O/1` | Generated | `io_r_resp_0_bits_perm_0_af` | 上游查询方 | `E-RTL-PORTS` |
| `IO-024` | `lookup.resp` | result.perm_0.v | `inputs/TLBFA/TLBFA.sv:71` | `O/1` | Generated | `io_r_resp_0_bits_perm_0_v` | 上游查询方 | `E-RTL-PORTS` |
| `IO-025` | `lookup.resp` | result.perm_0.d | `inputs/TLBFA/TLBFA.sv:72` | `O/1` | Generated | `io_r_resp_0_bits_perm_0_d` | 上游查询方 | `E-RTL-PORTS` |
| `IO-026` | `lookup.resp` | result.perm_0.a | `inputs/TLBFA/TLBFA.sv:73` | `O/1` | Generated | `io_r_resp_0_bits_perm_0_a` | 上游查询方 | `E-RTL-PORTS` |
| `IO-027` | `lookup.resp` | result.perm_0.u | `inputs/TLBFA/TLBFA.sv:74` | `O/1` | Generated | `io_r_resp_0_bits_perm_0_u` | 上游查询方 | `E-RTL-PORTS` |
| `IO-028` | `lookup.resp` | result.perm_0.x | `inputs/TLBFA/TLBFA.sv:75` | `O/1` | Generated | `io_r_resp_0_bits_perm_0_x` | 上游查询方 | `E-RTL-PORTS` |
| `IO-029` | `lookup.resp` | result.perm_0.w | `inputs/TLBFA/TLBFA.sv:76` | `O/1` | Generated | `io_r_resp_0_bits_perm_0_w` | 上游查询方 | `E-RTL-PORTS` |
| `IO-030` | `lookup.resp` | result.perm_0.r | `inputs/TLBFA/TLBFA.sv:77` | `O/1` | Generated | `io_r_resp_0_bits_perm_0_r` | 上游查询方 | `E-RTL-PORTS` |
| `IO-031` | `lookup.resp` | result.g_perm_0.pf | `inputs/TLBFA/TLBFA.sv:78` | `O/1` | Generated | `io_r_resp_0_bits_g_perm_0_pf` | 上游查询方 | `E-RTL-PORTS` |
| `IO-032` | `lookup.resp` | result.g_perm_0.af | `inputs/TLBFA/TLBFA.sv:79` | `O/1` | Generated | `io_r_resp_0_bits_g_perm_0_af` | 上游查询方 | `E-RTL-PORTS` |
| `IO-033` | `lookup.resp` | result.g_perm_0.d | `inputs/TLBFA/TLBFA.sv:80` | `O/1` | Generated | `io_r_resp_0_bits_g_perm_0_d` | 上游查询方 | `E-RTL-PORTS` |
| `IO-034` | `lookup.resp` | result.g_perm_0.a | `inputs/TLBFA/TLBFA.sv:81` | `O/1` | Generated | `io_r_resp_0_bits_g_perm_0_a` | 上游查询方 | `E-RTL-PORTS` |
| `IO-035` | `lookup.resp` | result.g_perm_0.x | `inputs/TLBFA/TLBFA.sv:82` | `O/1` | Generated | `io_r_resp_0_bits_g_perm_0_x` | 上游查询方 | `E-RTL-PORTS` |
| `IO-036` | `lookup.resp` | result.g_perm_0.w | `inputs/TLBFA/TLBFA.sv:83` | `O/1` | Generated | `io_r_resp_0_bits_g_perm_0_w` | 上游查询方 | `E-RTL-PORTS` |
| `IO-037` | `lookup.resp` | result.g_perm_0.r | `inputs/TLBFA/TLBFA.sv:84` | `O/1` | Generated | `io_r_resp_0_bits_g_perm_0_r` | 上游查询方 | `E-RTL-PORTS` |
| `IO-038` | `lookup.resp` | result.s2xlate_0 | `inputs/TLBFA/TLBFA.sv:85` | `O/2` | Generated | `io_r_resp_0_bits_s2xlate_0` | 上游查询方 | `E-RTL-PORTS` |
| `IO-039` | `refill.data` | refill.valid | `inputs/TLBFA/TLBFA.sv:86` | `I/1` | Generated | `io_w_valid` | 页表填充方 | `E-RTL-PORTS` |
| `IO-040` | `refill.data` | refill.wayIdx | `inputs/TLBFA/TLBFA.sv:87` | `I/6` | Generated | `io_w_bits_wayIdx` | 页表填充方 | `E-RTL-PORTS` |
| `IO-041` | `refill.data` | refill.s2xlate | `inputs/TLBFA/TLBFA.sv:88` | `I/2` | Generated | `io_w_bits_data_s2xlate` | 页表填充方 | `E-RTL-PORTS` |
| `IO-042` | `refill.data` | refill.s1_entry.tag | `inputs/TLBFA/TLBFA.sv:89` | `I/35` | Generated | `io_w_bits_data_s1_entry_tag` | 页表填充方 | `E-RTL-PORTS` |
| `IO-043` | `refill.data` | refill.s1_entry.asid | `inputs/TLBFA/TLBFA.sv:90` | `I/16` | Generated | `io_w_bits_data_s1_entry_asid` | 页表填充方 | `E-RTL-PORTS` |
| `IO-044` | `refill.data` | refill.s1_entry.vmid | `inputs/TLBFA/TLBFA.sv:91` | `I/14` | Generated | `io_w_bits_data_s1_entry_vmid` | 页表填充方 | `E-RTL-PORTS` |
| `IO-045` | `refill.data` | refill.s1_entry.n | `inputs/TLBFA/TLBFA.sv:92` | `I/1` | Generated | `io_w_bits_data_s1_entry_n` | 页表填充方 | `E-RTL-PORTS` |
| `IO-046` | `refill.data` | refill.s1_entry.pbmt | `inputs/TLBFA/TLBFA.sv:93` | `I/2` | Generated | `io_w_bits_data_s1_entry_pbmt` | 页表填充方 | `E-RTL-PORTS` |
| `IO-047` | `refill.data` | refill.s1_entry.perm_d | `inputs/TLBFA/TLBFA.sv:94` | `I/1` | Generated | `io_w_bits_data_s1_entry_perm_d` | 页表填充方 | `E-RTL-PORTS` |
| `IO-048` | `refill.data` | refill.s1_entry.perm_a | `inputs/TLBFA/TLBFA.sv:95` | `I/1` | Generated | `io_w_bits_data_s1_entry_perm_a` | 页表填充方 | `E-RTL-PORTS` |
| `IO-049` | `refill.data` | refill.s1_entry.perm_g | `inputs/TLBFA/TLBFA.sv:96` | `I/1` | Generated | `io_w_bits_data_s1_entry_perm_g` | 页表填充方 | `E-RTL-PORTS` |
| `IO-050` | `refill.data` | refill.s1_entry.perm_u | `inputs/TLBFA/TLBFA.sv:97` | `I/1` | Generated | `io_w_bits_data_s1_entry_perm_u` | 页表填充方 | `E-RTL-PORTS` |
| `IO-051` | `refill.data` | refill.s1_entry.perm_x | `inputs/TLBFA/TLBFA.sv:98` | `I/1` | Generated | `io_w_bits_data_s1_entry_perm_x` | 页表填充方 | `E-RTL-PORTS` |
| `IO-052` | `refill.data` | refill.s1_entry.perm_w | `inputs/TLBFA/TLBFA.sv:99` | `I/1` | Generated | `io_w_bits_data_s1_entry_perm_w` | 页表填充方 | `E-RTL-PORTS` |
| `IO-053` | `refill.data` | refill.s1_entry.perm_r | `inputs/TLBFA/TLBFA.sv:100` | `I/1` | Generated | `io_w_bits_data_s1_entry_perm_r` | 页表填充方 | `E-RTL-PORTS` |
| `IO-054` | `refill.data` | refill.s1_entry.level | `inputs/TLBFA/TLBFA.sv:101` | `I/2` | Generated | `io_w_bits_data_s1_entry_level` | 页表填充方 | `E-RTL-PORTS` |
| `IO-055` | `refill.data` | refill.s1_entry.v | `inputs/TLBFA/TLBFA.sv:102` | `I/1` | Generated | `io_w_bits_data_s1_entry_v` | 页表填充方 | `E-RTL-PORTS` |
| `IO-056` | `refill.data` | refill.s1_entry.ppn | `inputs/TLBFA/TLBFA.sv:103` | `I/41` | Generated | `io_w_bits_data_s1_entry_ppn` | 页表填充方 | `E-RTL-PORTS` |
| `IO-057` | `refill.data` | refill.s1_entry.ppn_low_0 | `inputs/TLBFA/TLBFA.sv:104` | `I/3` | Generated | `io_w_bits_data_s1_ppn_low_0` | 页表填充方 | `E-RTL-PORTS` |
| `IO-058` | `refill.data` | refill.s1_entry.ppn_low_1 | `inputs/TLBFA/TLBFA.sv:105` | `I/3` | Generated | `io_w_bits_data_s1_ppn_low_1` | 页表填充方 | `E-RTL-PORTS` |
| `IO-059` | `refill.data` | refill.s1_entry.ppn_low_2 | `inputs/TLBFA/TLBFA.sv:106` | `I/3` | Generated | `io_w_bits_data_s1_ppn_low_2` | 页表填充方 | `E-RTL-PORTS` |
| `IO-060` | `refill.data` | refill.s1_entry.ppn_low_3 | `inputs/TLBFA/TLBFA.sv:107` | `I/3` | Generated | `io_w_bits_data_s1_ppn_low_3` | 页表填充方 | `E-RTL-PORTS` |
| `IO-061` | `refill.data` | refill.s1_entry.ppn_low_4 | `inputs/TLBFA/TLBFA.sv:108` | `I/3` | Generated | `io_w_bits_data_s1_ppn_low_4` | 页表填充方 | `E-RTL-PORTS` |
| `IO-062` | `refill.data` | refill.s1_entry.ppn_low_5 | `inputs/TLBFA/TLBFA.sv:109` | `I/3` | Generated | `io_w_bits_data_s1_ppn_low_5` | 页表填充方 | `E-RTL-PORTS` |
| `IO-063` | `refill.data` | refill.s1_entry.ppn_low_6 | `inputs/TLBFA/TLBFA.sv:110` | `I/3` | Generated | `io_w_bits_data_s1_ppn_low_6` | 页表填充方 | `E-RTL-PORTS` |
| `IO-064` | `refill.data` | refill.s1_entry.ppn_low_7 | `inputs/TLBFA/TLBFA.sv:111` | `I/3` | Generated | `io_w_bits_data_s1_ppn_low_7` | 页表填充方 | `E-RTL-PORTS` |
| `IO-065` | `refill.data` | refill.s1_valididx_0 | `inputs/TLBFA/TLBFA.sv:112` | `I/1` | Generated | `io_w_bits_data_s1_valididx_0` | 页表填充方 | `E-RTL-PORTS` |
| `IO-066` | `refill.data` | refill.s1_valididx_1 | `inputs/TLBFA/TLBFA.sv:113` | `I/1` | Generated | `io_w_bits_data_s1_valididx_1` | 页表填充方 | `E-RTL-PORTS` |
| `IO-067` | `refill.data` | refill.s1_valididx_2 | `inputs/TLBFA/TLBFA.sv:114` | `I/1` | Generated | `io_w_bits_data_s1_valididx_2` | 页表填充方 | `E-RTL-PORTS` |
| `IO-068` | `refill.data` | refill.s1_valididx_3 | `inputs/TLBFA/TLBFA.sv:115` | `I/1` | Generated | `io_w_bits_data_s1_valididx_3` | 页表填充方 | `E-RTL-PORTS` |
| `IO-069` | `refill.data` | refill.s1_valididx_4 | `inputs/TLBFA/TLBFA.sv:116` | `I/1` | Generated | `io_w_bits_data_s1_valididx_4` | 页表填充方 | `E-RTL-PORTS` |
| `IO-070` | `refill.data` | refill.s1_valididx_5 | `inputs/TLBFA/TLBFA.sv:117` | `I/1` | Generated | `io_w_bits_data_s1_valididx_5` | 页表填充方 | `E-RTL-PORTS` |
| `IO-071` | `refill.data` | refill.s1_valididx_6 | `inputs/TLBFA/TLBFA.sv:118` | `I/1` | Generated | `io_w_bits_data_s1_valididx_6` | 页表填充方 | `E-RTL-PORTS` |
| `IO-072` | `refill.data` | refill.s1_valididx_7 | `inputs/TLBFA/TLBFA.sv:119` | `I/1` | Generated | `io_w_bits_data_s1_valididx_7` | 页表填充方 | `E-RTL-PORTS` |
| `IO-073` | `refill.data` | refill.s1_pteidx_0 | `inputs/TLBFA/TLBFA.sv:120` | `I/1` | Generated | `io_w_bits_data_s1_pteidx_0` | 页表填充方 | `E-RTL-PORTS` |
| `IO-074` | `refill.data` | refill.s1_pteidx_1 | `inputs/TLBFA/TLBFA.sv:121` | `I/1` | Generated | `io_w_bits_data_s1_pteidx_1` | 页表填充方 | `E-RTL-PORTS` |
| `IO-075` | `refill.data` | refill.s1_pteidx_2 | `inputs/TLBFA/TLBFA.sv:122` | `I/1` | Generated | `io_w_bits_data_s1_pteidx_2` | 页表填充方 | `E-RTL-PORTS` |
| `IO-076` | `refill.data` | refill.s1_pteidx_3 | `inputs/TLBFA/TLBFA.sv:123` | `I/1` | Generated | `io_w_bits_data_s1_pteidx_3` | 页表填充方 | `E-RTL-PORTS` |
| `IO-077` | `refill.data` | refill.s1_pteidx_4 | `inputs/TLBFA/TLBFA.sv:124` | `I/1` | Generated | `io_w_bits_data_s1_pteidx_4` | 页表填充方 | `E-RTL-PORTS` |
| `IO-078` | `refill.data` | refill.s1_pteidx_5 | `inputs/TLBFA/TLBFA.sv:125` | `I/1` | Generated | `io_w_bits_data_s1_pteidx_5` | 页表填充方 | `E-RTL-PORTS` |
| `IO-079` | `refill.data` | refill.s1_pteidx_6 | `inputs/TLBFA/TLBFA.sv:126` | `I/1` | Generated | `io_w_bits_data_s1_pteidx_6` | 页表填充方 | `E-RTL-PORTS` |
| `IO-080` | `refill.data` | refill.s1_pteidx_7 | `inputs/TLBFA/TLBFA.sv:127` | `I/1` | Generated | `io_w_bits_data_s1_pteidx_7` | 页表填充方 | `E-RTL-PORTS` |
| `IO-081` | `refill.data` | refill.s1_pf | `inputs/TLBFA/TLBFA.sv:128` | `I/1` | Generated | `io_w_bits_data_s1_pf` | 页表填充方 | `E-RTL-PORTS` |
| `IO-082` | `refill.data` | refill.s1_af | `inputs/TLBFA/TLBFA.sv:129` | `I/1` | Generated | `io_w_bits_data_s1_af` | 页表填充方 | `E-RTL-PORTS` |
| `IO-083` | `refill.data` | refill.s2_entry.tag | `inputs/TLBFA/TLBFA.sv:130` | `I/38` | Generated | `io_w_bits_data_s2_entry_tag` | 页表填充方 | `E-RTL-PORTS` |
| `IO-084` | `refill.data` | refill.s2_entry.vmid | `inputs/TLBFA/TLBFA.sv:131` | `I/14` | Generated | `io_w_bits_data_s2_entry_vmid` | 页表填充方 | `E-RTL-PORTS` |
| `IO-085` | `refill.data` | refill.s2_entry.n | `inputs/TLBFA/TLBFA.sv:132` | `I/1` | Generated | `io_w_bits_data_s2_entry_n` | 页表填充方 | `E-RTL-PORTS` |
| `IO-086` | `refill.data` | refill.s2_entry.pbmt | `inputs/TLBFA/TLBFA.sv:133` | `I/2` | Generated | `io_w_bits_data_s2_entry_pbmt` | 页表填充方 | `E-RTL-PORTS` |
| `IO-087` | `refill.data` | refill.s2_entry.ppn | `inputs/TLBFA/TLBFA.sv:134` | `I/38` | Generated | `io_w_bits_data_s2_entry_ppn` | 页表填充方 | `E-RTL-PORTS` |
| `IO-088` | `refill.data` | refill.s2_entry.perm_d | `inputs/TLBFA/TLBFA.sv:135` | `I/1` | Generated | `io_w_bits_data_s2_entry_perm_d` | 页表填充方 | `E-RTL-PORTS` |
| `IO-089` | `refill.data` | refill.s2_entry.perm_a | `inputs/TLBFA/TLBFA.sv:136` | `I/1` | Generated | `io_w_bits_data_s2_entry_perm_a` | 页表填充方 | `E-RTL-PORTS` |
| `IO-090` | `refill.data` | refill.s2_entry.perm_x | `inputs/TLBFA/TLBFA.sv:137` | `I/1` | Generated | `io_w_bits_data_s2_entry_perm_x` | 页表填充方 | `E-RTL-PORTS` |
| `IO-091` | `refill.data` | refill.s2_entry.perm_w | `inputs/TLBFA/TLBFA.sv:138` | `I/1` | Generated | `io_w_bits_data_s2_entry_perm_w` | 页表填充方 | `E-RTL-PORTS` |
| `IO-092` | `refill.data` | refill.s2_entry.perm_r | `inputs/TLBFA/TLBFA.sv:139` | `I/1` | Generated | `io_w_bits_data_s2_entry_perm_r` | 页表填充方 | `E-RTL-PORTS` |
| `IO-093` | `refill.data` | refill.s2_entry.level | `inputs/TLBFA/TLBFA.sv:140` | `I/2` | Generated | `io_w_bits_data_s2_entry_level` | 页表填充方 | `E-RTL-PORTS` |
| `IO-094` | `refill.data` | refill.s2_gpf | `inputs/TLBFA/TLBFA.sv:141` | `I/1` | Generated | `io_w_bits_data_s2_gpf` | 页表填充方 | `E-RTL-PORTS` |
| `IO-095` | `refill.data` | refill.s2_gaf | `inputs/TLBFA/TLBFA.sv:142` | `I/1` | Generated | `io_w_bits_data_s2_gaf` | 页表填充方 | `E-RTL-PORTS` |
| `IO-096` | `access.touch` | touch.valid | `inputs/TLBFA/TLBFA.sv:143` | `O/1` | Generated | `io_access_0_touch_ways_valid` | 替换逻辑 | `E-RTL-PORTS` |
| `IO-097` | `access.touch` | touch.bits | `inputs/TLBFA/TLBFA.sv:144` | `O/6` | Generated | `io_access_0_touch_ways_bits` | 替换逻辑 | `E-RTL-PORTS` |

端口表覆盖当前 RTL 的 98 个端口（75 输入 / 23 输出），无 unpacked 数组端口；`lookup.req`/`lookup.resp` 无 ready/valid 完整握手，接受由 `valid` 直接决定，响应有效性依赖固定延迟（OPEN-INTERFACE-01）。重填以 `valid`+`wayIdx` 直接写入，无背压。

## 附录 B：参数、编码、状态与复位

### 参数与配置

| 参数 ID | 参数 / 派生常量 | 配置值 | 约束或裁剪 | 证据 |
| --- | --- | --- | --- | --- |
| `PARAM-01` | 表项数 | `48` | 声明为 48 项全相联，`wayIdx` 有效范围 0..47 | `E-RTL-ENTRY` |
| `PARAM-02` | `wayIdx` 宽度 | `6` | 48..63 无写使能，写入丢弃 | `E-RTL-REFILL-WE` |
| `PARAM-03` | 请求 `vpn` 宽度 | `38` | 端口固定，无覆盖 | `E-RTL-PORTS` |
| `PARAM-04` | 子项数 | `8` | `valididx_0..7`/`pteidx_0..7` 覆盖 2MB 内 4KB 子项 | `E-RTL-ENTRY` |

### 编码、状态与复位

| 状态/编码 ID | 名称或编码 | 进入条件 | 退出条件 | reset 值 / 复位行为 | 证据 |
| --- | --- | --- | --- | --- | --- |
| `STATE-01` | `s2xlate[1:0]` 地址空间类别 | 由 `lookup.req.s2xlate` 驱动 | 随请求变化 | 无复位；参与匹配 | `E-RTL-ENTRY-COMPOSE`；标签见 `OPEN-ENCODING-01` |
| `STATE-02` | `lookup.resp.hit` | 命中向量非零 | 下一拍命中向量清零 | 复位后无命中前为 0 | `E-RTL-RESULT-OUT` |
| `STATE-03` | 表项有效位 `v_0..v_47` | 重填置位 | fence 清除或复位 | 异步复位清 0 | `E-RTL-RESET` |

## 附录 C：范围、文档控制、证据与版本变更

### 范围与文档控制

| 项目 | 内容 |
| --- | --- |
| 使用模板版本 | v6.0.0 |
| DUT / 顶层模块 | `TLBFA` |
| Elaborated RTL 顶层 | `TLBFA` |
| 文档状态 | Draft |
| RTL/source 基线 | XiangShan `df42731799020906bbfdf1234f9ddb6b0a1b78bf02f3093f1b04b8a041868167`（release `xiangshan-e716c7658`） |
| 适用配置 | `Generic`（rtl2spec 标签；单文件 `TLBFA.sv`，无 defines/parameters 覆盖） |
| RTL 生成状态 | `provided` |
| RTL 证据 | `outputs/evidence/manifest.json`；sha256 `7dc97554…`；98 ports；pyslang 9.1.0 |
| Mermaid 图形源码 | `1` |
| 生成日期 | `2026-12-10` |

| 范围或条件 | 裁定 | 理由 / 证据 |
| --- | --- | --- |
| DUT 边界 | `included`：48 项 TLB 查找/重填/失效/复位 | `E-RTL-PORTS` |
| 相关模块源码（支撑正文的） | `none` | 单文件编译单元，无 include/依赖 RTL |
| 未覆盖验证 | 仿真、综合、回归、断言、formal、coverage | `OPEN-INTERFACE-01` |
| 特性门控 | `not applicable` | 无参数/条件编译分支 |

### 证据与版本变更

| Evidence ID | 类型 | 来源位置 | Commit / 配置 | 支持内容 |
| --- | --- | --- | --- | --- |
| `E-RTL-PORTS` | RTL/ports | `outputs/evidence/TLBFA.preprocessed.sv:46-144` | `e716c7658/Generic` | 端口方向与位宽 |
| `E-RTL-ENTRY` | RTL | `outputs/evidence/TLBFA.preprocessed.sv:195-244` | `e716c7658/Generic` | 表项字段存储与宽度 |
| `E-RTL-RESET` | RTL | `outputs/evidence/TLBFA.preprocessed.sv:4822-4872` | `e716c7658/Generic` | 复位清除有效位 |
| `E-RTL-FENCE` | RTL | `outputs/evidence/TLBFA.preprocessed.sv:4874-4973` | `e716c7658/Generic` | fence 失效表达式（路 0 段） |
| `E-RTL-FENCE-SEL` | RTL | `outputs/evidence/TLBFA.preprocessed.sv:4818-4821` | `e716c7658/Generic` | sfence/hfencev/hfenceg 类别选择 |
| `E-RTL-REFILL-MASK` | RTL | `outputs/evidence/TLBFA.preprocessed.sv:7372-7373` | `e716c7658/Generic` | 重填掩码与同拍屏蔽 |
| `E-RTL-REFILL-WE` | RTL | `outputs/evidence/TLBFA.preprocessed.sv:4622-4669` | `e716c7658/Generic` | 各路写使能比较 |
| `E-RTL-ENTRY-COMPOSE` | RTL | `outputs/evidence/TLBFA.preprocessed.sv:7381-7472` | `e716c7658/Generic` | S1/S2 字段合并与子项构造 |
| `E-RTL-ENTRY-WRITE` | RTL | `outputs/evidence/TLBFA.preprocessed.sv:7473-7569` | `e716c7658/Generic` | 表项写入赋值 |
| `E-RTL-LOOKUP` | RTL | `outputs/evidence/TLBFA.preprocessed.sv:9970-10000` | `e716c7658/Generic` | 命中向量计算 |
| `E-RTL-LOOKUP-ASID` | RTL | `outputs/evidence/TLBFA.preprocessed.sv:7374-7378` | `e716c7658/Generic` | 地址空间类别与 ASID/VMID 选择 |
| `E-RTL-RESULT` | RTL | `outputs/evidence/TLBFA.preprocessed.sv:4086-4096` | `e716c7658/Generic` | PPN 级别合成 |
| `E-RTL-RESULT-OUT` | RTL | `outputs/evidence/TLBFA.preprocessed.sv:13219-13269` | `e716c7658/Generic` | hit/ppn/pbmt 输出 |
| `E-RTL-PERM` | RTL | `outputs/evidence/TLBFA.preprocessed.sv:13290-13364` | `e716c7658/Generic` | 权限/异常输出选择 |
| `E-RTL-TOUCH` | RTL | `outputs/evidence/TLBFA.preprocessed.sv:13727-13752` | `e716c7658/Generic` | 访问路号选择 |
| `E-RTL-TOUCH-ENC` | RTL | `outputs/evidence/TLBFA.preprocessed.sv:4568-4621` | `e716c7658/Generic` | 命中向量到路号编码 |

| 版本变更 ID | 变更类型 | 本次变更 | 影响范围 | 依据 |
| --- | --- | --- | --- | --- |
| `CHANGE-01` | Initial | 初始设计文档 | 全部章节 | `E-RTL-*` / `OPEN-INTERFACE-01` / `OPEN-REPLACE-01` / `OPEN-ENCODING-01` |

## 附录 D：CK 追溯矩阵

### 功能组与 FC

| FC | 所属 FG | 验证目标 | 关联行为 | Testplan 行 |
| --- | --- | --- | --- | --- |
| `FC-INPUT-CONTRACT` | `FG-API` | 输入合法且采样沿稳定 | `P-LOOKUP` | 1 |
| `FC-BEHAVIOR` | `FG-CORE` | 命中/结果/重填/观测正确 | `P-LOOKUP`、`P-RESULT`、`P-REFILL`、`P-TOUCH` | 2,3,6 |
| `FC-RECOVERY` | `FG-RECOVERY` | fence 与复位恢复 | `P-SFENCE`、`P-RESET`、`P-REFILL` | 4-5 |

### CK 追溯

| CK | FC | 检查目标 | Style | 属性状态 | Test Case | Coverage | 签核状态 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `CK-API-INPUT` | `FC-INPUT-CONTRACT` | 采样沿稳定 | Assume | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-EVENT-RESULT` | `FC-BEHAVIOR` | 命中字段等于模型 | Assert/Seq | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-REFILL-VISIBLE` | `FC-BEHAVIOR` | 重填可见与同拍屏蔽 | Assert/Seq | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-RECOVERY` | `FC-RECOVERY` | fence 失效与优先级 | Assert/Seq | Planned | `CASE-RECOVERY` | `COV-RECOVERY` | OPEN |
| `CK-RESET` | `FC-RECOVERY` | 复位后无命中 | Assert/Seq | Planned | `CASE-RECOVERY` | `COV-RECOVERY` | OPEN |
| `CK-COVER-BOUNDARY` | `FC-BEHAVIOR` | 路号/多命中边界可达 | Cover | Planned | `CASE-BOUNDARY` | `COV-BOUNDARY` | OPEN |

## 附录 E：场景视角 Test Case

### CASE-NORMAL：重填后命中并读取翻译

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| 页表填充方、上游查询方、DUT、检查器 | 全体表项复位后为空 | 先 `refill.data` 写某路，再 `lookup.req` 查相同 VPN | `lookup.resp.hit=1` 且 PPN/权限等于模型 | `FC-BEHAVIOR`, `CK-EVENT-RESULT` |

**参与者与前置条件**：复位释放后无有效表项；填充方写入一路后，查询方查询匹配 VPN。

1. 驱动 `refill.data.valid` 与字段写入某路。
2. 下一拍驱动 `lookup.req.valid` 与其 `vpn`/`s2xlate`。
3. 观察下一拍 `lookup.resp`。

**验收标准**：`hit=1` 且字段与模型一致；引用 P-LOOKUP、P-RESULT、CK-EVENT-RESULT、COV-NORMAL。

### CASE-BOUNDARY：路号与多命中边界

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| 页表填充方、DUT、检查器 | 可写入各路 | `wayIdx`=0、47、48；构造多路相同标签 | 边界写入合法、越界丢弃、多命中按合并 | `FC-BEHAVIOR`, `CK-COVER-BOUNDARY` |

**参与者与前置条件**：检查写入边界 0/47 与越界 48；构造多路匹配以观察合并行为。

1. 分别写入 `wayIdx`=0、47、48。
2. 查询确认 0/47 可见、48 无效果。
3. 构造多命中并观察 `hit` 与 `lookup.resp` 合并、`access.touch.bits`。

**验收标准**：边界写入与越界行为符合 P-REFILL，多命中符合 P-RESULT/P-TOUCH；引用 CK-COVER-BOUNDARY、COV-BOUNDARY。

### CASE-RECOVERY：fence 与复位恢复

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| CSR/特权控制、DUT、检查器 | 已装载有效表项 | 匹配 fence；含同拍 fence+重填；随后复位 | 匹配项失效、fence 优先、复位后无命中 | `FC-RECOVERY`, `CK-RECOVERY`, `CK-RESET` |

**参与者与前置条件**：先装载有效表项，再施加匹配 fence 与同拍竞争，最后施加复位。

1. 装载有效表项并确认命中。
2. 驱动匹配 `fence.req`，另设同拍 fence+重填。
3. 施加 `control.reset` 并释放后查询。

**验收标准**：fence 后匹配项不再命中且同拍 fence 优先；复位后 `hit=0`；引用 P-SFENCE、P-RESET、CK-RECOVERY、CK-RESET、COV-RECOVERY。

<!-- rtl2spec: {"config": "Generic", "date": "2026-12-10", "generation_status": "provided", "module": "TLBFA", "rtl_sha256": "7dc97554c848fd1e3653eabb3f7215985d99d6e4137e34b02877a5f83c47a311", "source_baseline": "df42731799020906bbfdf1234f9ddb6b0a1b78bf02f3093f1b04b8a041868167", "template_version": "v6.0.0"} -->
