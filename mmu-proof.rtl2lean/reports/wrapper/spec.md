
# TlbStorageWrapper 设计与功能检测点文档

> 模板结构版本：v6.0.0

## 文档摘要

**模块职责**

TlbStorageWrapper 是一个 48 项全相联页级 TLB 存储体：它在同一时钟域内接收前端查询（VPN + 两阶段类别），以寄存器化方式返回命中标志、物理页号与权限信息；同时接收填充写请求，按内部树形伪 LRU 选择的受害路写入合并后的 S1/S2 表项，并在 sfence/hfence 冲刷请求下失效相关表项。模块本身不含 MMU 遍历逻辑，不产生 page fault，也不负责指令/数据侧的仲裁。

**输入与生产者**

- `lookup.req`：由前端 TLB 查询通路提供，用于按 VPN 与两阶段类别检索表项。
- `refill.req`：由 PTW/填充通路提供，用于写入一条合并后的 S1/S2 表项。
- `flush.req`：由 CSR 与流水线冲刷控制提供，用于按 ASID/VMID/地址失效表项。
- `csr.cfg`：由 CSR 提供实时配置（satp/vsatp ASID、hgatp VMID、MBMC 与虚拟化特权位）。
- `ctrl`：由时钟复位控制提供，包含时钟与异步复位。

**输出与消费者**

- `lookup.resp`：由前端查询通路消费，提供命中、PPN、PBMT、S1/G 权限与两阶段类别。
- 无独立完成握手输出；消费者依据固定的“接受后一拍”时序采样 `lookup.resp`。

**关键概念**

- **48 路全相联存储**：48 个表项各自带有效位与完整 S1/S2 字段，查询与所有表项并行比较。
- **树形伪 LRU**：47 位状态寄存器编码 48 叶二叉树的替换方向位，按“触摸”事件沿路径翻转。
- **触摸事件**：一次填充写或一次查询命中共用一个内部触摸报告，用于更新替换状态。
- **合并表项**：填充请求同时携带 S1 与 S2 字段，写入时按两阶段类别、页级别与 n 位合并成单条表项。

**关键延迟与容量**

- 典型时延：查询为 1 拍寄存器化时延（接受沿之后一拍输出结果）；填充写入在下一拍起对后续查询可见。
- 吞吐与容量：每拍可接受 1 个查询与 1 个填充写；容量 48 条表项；无 ready/valid 背压。

**验证范围**

覆盖查询命中/未命中判定、分级 PPN 组装、填充字段合并与受害路选择、普通 sfence 与 hfence.vvma/hfence.gvma 失效、复位后有效位清零、以及同拍读写同路的旁路边界。未执行仿真、综合、形式化与覆盖率统计。

**开放项**

OPEN-SPEC-01（s2xlate 编码语义）、OPEN-SPEC-02（mbmc_BME/CMODE 体系结构含义）、OPEN-SPEC-03（flush rs1/rs2 位与架构约定的对应关系）、OPEN-RESET-01（数据寄存器与流水寄存器无复位）、OPEN-VERIF-01（未运行验证）、OPEN-WAYIDX-01（wayIdx 超界行为）。

## 设计概览

### 职责与边界

DUT 的职责是保存并检索页表项缓存：对 `lookup.req` 做全相联比较并输出 `lookup.resp`，对 `refill.req` 执行单条表项写入，对 `flush.req` 执行选择性失效。边界内包含 48 项表项阵列、命中比较与响应组装、写合并逻辑和 47 位替换状态。不包含：页表遍历、缺页异常生成、多端口仲裁、跨时钟域处理、以及对外 ready/valid 背压。正文逻辑接口与精确端口映射见附录 A；行为证据见 P-LOOKUP、P-RESPONSE、P-REFILL、P-REPLACE、P-SFENCE、P-HFENCE、P-RESET 与附录 C。

### 事务模型

1. **产生**：生产者在前端查询通路上给出 `lookup.req` 的 valid、VPN 与两阶段类别；填充通路给出 `refill.req` 的 valid 与完整 S1/S2 载荷；冲刷控制给出 `flush.req`。
2. **接受**：DUT 没有 ready 输出，`lookup.req.valid` 与 `refill.req.valid` 为高的每一拍都被接受；载荷只需在接受的时钟沿稳定。查询与填充可同拍并存，互不阻塞。
3. **处理**：查询在时钟沿把命中向量与请求 VPN 锁存到响应寄存器；填充在同一沿把合并后的字段写入由内部替换状态选出的表项。
4. **完成**：无完成握手；`lookup.resp` 在接受沿之后的一拍由响应寄存器驱动并保持，直到下一次接受查询将其覆盖。
5. **取消与恢复**：`flush.req` 通过时钟沿清除命中表项的有效位；已接受的查询不回滚，其响应仍按已锁存的命中向量给出；`ctrl.rst` 清除有效位与替换状态，但不复位表项数据与响应流水寄存器。

### 数据与控制通路

| 逻辑接口 | 生产者 / 消费者 | 方向 | 事务阶段 | 有效与背压约束 |
| --- | --- | --- | --- | --- |
| `lookup.req` | 前端查询通路 / DUT | 输入 | 产生、接受 | valid 为高的每一拍均被接受；无 ready；载荷在时钟沿稳定 |
| `lookup.resp` | DUT / 前端查询通路 | 输出 | 完成 | 无 valid/ready；接受后一拍有效并保持 |
| `refill.req` | PTW/填充通路 / DUT | 输入 | 产生、接受 | valid 为高的每一拍均被接受；无 ready；载荷在时钟沿稳定 |
| `flush.req` | CSR/冲刷控制 / DUT | 控制 | 取消 | 无握手；与查询/填充同沿生效，优先清除有效位 |
| `csr.cfg` | CSR / DUT | 控制 | 实时配置 | 无握手；在查询与冲刷判定时实时参与比较 |
| `ctrl` | 时钟复位控制 / DUT | 控制 | 复位 | 异步高有效复位、同步释放假设 |

正常路径：`lookup.req` 与 48 条表项比较，命中向量经一拍寄存器化后驱动 `lookup.resp`；`refill.req` 按内部受害路写入表项。控制路径：`flush.req` 在时钟沿清除有效位。错误路径：DUT 不生成错误响应；未命中仅表现为 `lookup.resp.hit=0` 且数据字段被驱动的组合结果（各命中项按位或合并，未命中时为 0）。被取消事务：无排队事务，冲刷不影响已锁存的响应。

### 关键资源与冲突

| 资源 | 类型 / 容量 | 写入 / 产生 | 读取 / 消费 | 冲突 / 优先级 | 观测点 |
| --- | --- | --- | --- | --- | --- |
| 表项阵列 | `entry` / 48 项 | `refill.req` 有效时写入选定路 | 每次 `lookup.req` 全相联比较 | 同拍同路读写：写路被排除在命中之外，无写→读旁路 | `lookup.resp.hit`、条目有效位 |
| 替换状态 | `reg` / 47 位树形伪 LRU | 触摸事件（写或命中）沿路径翻转 | 生成下一受害路 | 触摸与受害路选择同拍：受害路来自触摸前的状态 | 内部受害路索引、复位后首个受害路为 0 |
| 命中响应寄存器 | `reg` / 命中向量 + VPN | 每个接受查询的时钟沿 | 组合生成 `lookup.resp` | 后续查询覆盖前一拍结果 | `lookup.resp` |
| 有效位 | `reg` / 48 位 | 复位清零、填充置位、冲刷清除 | 命中判定门控 | 同沿写入与冲刷对同一路：复位优先，其次冲刷/写按代码顺序 | 条目有效位 |

### 时序与状态

查询在时钟沿 N 被接受：命中向量与请求 VPN 于该沿写入寄存器，`lookup.resp` 在 N+1 拍有效并保持；因此从 valid 到结果的固定时延为 1 拍，且没有输出 valid 可用于背压，消费者必须按该固定关系采样。填充写在同一沿更新选定表项，从下一拍起对后续查询可见；与写同拍的查询即使指向同一路也不会命中该路。冲刷在时钟沿清除有效位，对随后接受的查询立即体现为未命中。替换状态在触摸事件发生后的下一时钟沿更新，故受害路在写/命中后 2 拍才反映新状态。复位清除全部有效位与替换状态；表项数据字段与响应流水寄存器无复位，复位释放后需至少一次查询或写使能才能得到确定的命中与触摸结果。公开状态/协议编码不适用；`s2xlate` 按 2 位不透明类别参与比较（OPEN-SPEC-01）。

```mermaid
flowchart LR
    Q[前端查询通路]
    F[PTW/填充通路]
    S[CSR/冲刷控制]
    C[前端查询通路]
    subgraph DUT[TlbStorageWrapper]
        LK[查询接受与全相联比较]
        ARR[48 项表项阵列]
        RS[响应组装与保持]
        WR[填充合并与受害路写入]
        PL[树形伪 LRU 状态]
        FL[冲刷失效]
        LK --> ARR
        ARR --> RS
        WR --> ARR
        WR --> PL
        LK --> PL
        FL --> ARR
    end
    Q -->|lookup.req| LK
    F -->|refill.req| WR
    S -->|flush.req / csr.cfg| FL
    RS -->|lookup.resp| C
```

## 功能行为

### P-LOOKUP：查询命中判定

对一次查询请求在全相联阵列上并行比较，命中向量寄存器化后输出；这是 DUT 的核心检索行为。

**激励条件**：`lookup.req.valid=1` 且 VPN、`s2xlate` 稳定；表项有效位、ASID/VMID、tag、level、n 与 valididx 处于任意已写状态；`csr.cfg` 的 ASID/VMID 实时有效。

**处理过程**：在每个时钟沿对 48 条有效表项分别判定：表项两阶段类别等于请求类别；表项 ASID 等于对应 ASID 源（两阶段时取 vsatp，否则取 satp），或表项为全局（perm_g），或满足两阶段特定 ASID 例外；按 level 分级比较 tag 的 VPN 位（超级页忽略低位）；比较 4KB 子项 valididx 位，并在特定两阶段/非 n 条件下比较 pteidx；全部成立且该路不是同拍写入路时置位该路命中。

**输出与状态结果**：命中向量锁存为响应寄存器；`lookup.resp.hit` 为命中向量的或；未命中时为 0。命中向量保持到下一次接受查询。

**时延与顺序**：固定 1 拍；每个接受查询独立产生一个响应，后一查询覆盖前一结果；无背压，不保证同一请求重复采样一致（取决于期间是否有新请求）。

**边界与恢复**：`s2xlate` 取不同类别、level=0..3、n=0/1、全局项、同拍写同路（被排除）均为边界；冲刷发生在接受与响应之间时，已锁存响应不回滚；复位后命中向量为未知，直到首次接受查询。

**配置裁剪**：无参数或条件编译改变该路径；仅存在随机初始化与综合宏，不改变功能比较关系。

**证据**：E-RTL-04、E-RTL-05、E-RTL-06、E-RTL-08、E-RTL-09。完整位置见附录 C。

### P-RESPONSE：响应字段组装

把命中表项的字段组装为响应：按页级别从请求 VPN 与表项 PPN 拼接物理页号，并多路合并权限、PBMT 与两阶段类别。

**激励条件**：响应寄存器中存在唯一（或按代码按位或合并）命中项；请求 VPN 已锁存。

**处理过程**：对每个命中路，按 level 决定从表项 PPN 与请求 VPN 中取哪些低位：level=0 时低位取请求 VPN 的 9 位并按 n 选择 4KB 内偏移来源；level≥1 时相应层级以下用请求 VPN 覆盖；level=3 时全部由 VPN 组成。所有命中路的 36 位结果按位或合并；权限、PBMT、g_pbmt 与 s2xlate 同样按命中向量选择后或合并。

**输出与状态结果**：`lookup.resp` 输出 36 位 PPN、S1/G PBMT、S1 权限（pf/af/v/d/a/u/x/w/r）、G 权限（pf/af/d/a/x/w/r）与匹配表项的 `s2xlate`。未命中时各字段为 0。

**时延与顺序**：与 P-LOOKUP 同拍输出，固定 1 拍；无输出 valid。

**边界与恢复**：多命中（违反唯一性假设）会按位或产生不可解释组合，属于环境假设；超级页与 n 位组合为边界；冲刷不影响已锁存响应。

**配置裁剪**：PPN 宽度固定 36 位、表项 PPN 存储 33 位；无参数化裁剪。

**证据**：E-RTL-06、E-RTL-08、E-RTL-09。完整位置见附录 C。

### P-REFILL：填充写与字段合并

按内部受害路把一条 S1/S2 合并表项写入阵列，并在下一拍起参与查询。

**激励条件**：`refill.req.valid=1`，S1 与 S2 载荷以及 `s2xlate` 稳定；内部受害路索引有效。

**处理过程**：写使能译码出 0..47 中唯一一路；按 `s2xlate` 与页级别合并：level 取 S1/S2 级别及例外组合；tag 在两阶段取 S2 tag 高位否则取 S1 tag；PPN 在两阶段且非单一阶段时由 S2 PPN 与 S2 tag 拼接，否则取 S1 PPN；n 按 S1/S2 的 n 与级别组合；超级页时 valididx 全置位，否则取 S1 的 8 位 valididx；pteidx 与 ppn_low 按两阶段类别取 S2 tag 位或 S1 载荷；S1 权限、G 权限、PBMT、vmid 与 s2xlate 一并写入。

**输出与状态结果**：选定表项字段更新、有效位置位；该路在下一拍起可被查询命中。同拍查询指向该路时被排除，不产生写→读旁路。

**时延与顺序**：写入在时钟沿提交；每拍最多 1 条；无 ready/背压，载荷只需在沿上稳定。

**边界与恢复**：受害路 0..47；超级页、n=1、两阶段合并为边界；与冲刷同沿时按代码顺序（先写后冲刷判定）决定最终有效位；复位不初始化数据字段。

**配置裁剪**：无参数化；受害路宽度固定 6 位（内部）。

**证据**：E-RTL-02、E-RTL-03、E-RTL-04、E-RTL-09。完整位置见附录 C。

### P-REPLACE：树形伪 LRU 受害路选择

依据触摸事件维护 47 位替换状态，并据此产生下一填充受害路。

**激励条件**：发生一次填充写或一次查询命中，从而在响应拍产生触摸报告（写优先于命中）；或复位。

**处理过程**：触摸报告给出 6 位被触摸路索引；替换状态按该索引沿 48 叶二叉树路径翻转方向位（标准树形伪 LRU 更新）；受害路选择则从根按当前方向位遍历到叶，输出 6 位索引。复位后状态为 0，首个受害路为 0。

**输出与状态结果**：受害路索引作为内部写地址驱动填充；状态在触摸后的下一时钟沿更新，因此受害路在触摸后 2 拍才反映新状态。每次写都视为一次触摸，因此顺序填充会轮转全部 48 路。

**时延与顺序**：状态更新为 1 拍寄存；受害路组合生成；无背压。

**边界与恢复**：触摸与受害路选择同拍时使用旧状态；连续写依次轮转；复位状态清零；若触摸索引超出 0..47，更新路径不可定义（OPEN-WAYIDX-01）。

**配置裁剪**：路数固定 48、状态固定 47 位，无参数化。

**证据**：E-RTL-01、E-RTL-06。完整位置见附录 C。

### P-SFENCE：普通 sfence 失效

对非 hv/hg 的 sfence 请求按 ASID/地址类别失效表项。

**激励条件**：`flush.req.valid=1` 且 hv=0、hg=0；rs1、rs2、id(ASID)、addr、`csr.cfg` 的 fenceVirt 与 MBMC 位稳定。

**处理过程**：当 `(rs1 | fenceVirt | (mbmc_BME & ~mbmc_CMODE))` 为真时执行不看地址的失效：rs2=1 时清除当前权限/两阶段类别匹配的有效项，rs2=0 时附加 ASID 等于 id 且非全局的条件。否则执行地址类失效：按 addr 的 VPN 位与 level 比较 tag、按 addr 选 pteidx/valididx 子项、结合 fenceVirt 与 ASID/全局条件；rs2=1 时只做地址匹配，rs2=0 时附加 ASID 与全局限制。

**输出与状态结果**：匹配表项有效位清除，随后查询表现为未命中；不修改表项数据字段。

**时延与顺序**：在时钟沿生效；与填充写同沿时写先置位、随后冲刷判定可再次清除；无握手。

**边界与恢复**：全局项、虚拟化两阶段、超级页/子页索引为边界；冲刷不回滚已接受查询的响应；id 位宽 16，ASID 比较取低 16 位。

**配置裁剪**：fenceVirt 与 MBMC 位实时参与，不锁存；无参数化裁剪。

**证据**：E-RTL-07、E-RTL-09。完整位置见附录 C。

### P-HFENCE：hfence.vvma/hfence.gvma 失效

对虚拟化冲刷请求执行两阶段或 G 阶段失效。

**激励条件**：`flush.req.valid=1`，且 hv=1 或 hg=1；id、`csr.cfg` 的 hgatp VMID 稳定。

**处理过程**：hg=1 时：rs2=1 清除所有两阶段表项，rs2=0 清除 vmid 等于 id 的两阶段表项。hv=1 时：rs2=1 清除 vmid 等于当前 hgatp VMID 的两阶段表项，rs2=0 时附加 ASID 等于 id 且非全局条件。

**输出与状态结果**：匹配表项有效位清除；S1-only 表项不受影响。

**时延与顺序**：时钟沿生效；无握手；与写同沿按写后冲刷的顺序。

**边界与恢复**：vmid 比较使用 16 位 id 与零扩展的 14 位 vmid；全局项在 hv rs2=0 时保留；复位优先于冲刷。

**配置裁剪**：hg/hv 为互斥使用假设，两者同时为 1 时按代码优先级 hg 分支优先。

**证据**：E-RTL-07、E-RTL-09。完整位置见附录 C。

### P-RESET：复位与未初始化状态

描述复位对有效位、替换状态与其余寄存器的作用。

**激励条件**：`ctrl.rst` 为高（异步复位）。

**处理过程**：48 个有效位异步清零；47 位替换状态异步清零；表项数据字段（tag/ASID/PPN/权限/PBMT/valididx/pteidx/vmid 等）以及命中向量、请求 VPN、写有效寄存、受害路寄存和响应有效寄存器均无复位。

**输出与状态结果**：复位期间与释放后，所有查询应未命中（有效位为 0）；`lookup.resp` 的数据字段由命中向量驱动，在首次接受查询前为未知；触摸报告可能在首拍为未知。

**时延与顺序**：有效位与替换状态随复位异步生效；其余状态在首个时钟沿开始更新。建议复位释放后至少一拍保持 `refill.req.valid=0` 与 `lookup.req.valid=0`，使未复位寄存器收敛为已知值。

**边界与恢复**：复位与写/冲刷同沿时复位优先；复位不清除表项数据，依赖有效位隔离陈旧数据；复位后首个受害路为 0。

**配置裁剪**：随机初始化宏仅在仿真初始化块中生效，不改变上述功能复位行为。

**证据**：E-RTL-01、E-RTL-04、E-RTL-05、E-RTL-07。完整位置见附录 C。

## 验证策略与 Testplan

### 验证策略

以 scoreboard/参考模型为主：用软件模型维护 48 条表项与伪 LRU 状态，对每次填充、查询与冲刷预测 `lookup.resp` 与内部受害路；用断言约束无 ready 的接受时序与复位隔离；用形式化检查关键不变量（未命中时 hit=0、有效位清除后不再命中、填充后同参数查询命中）。覆盖率用于确认命中/未命中、页级别、两阶段类别、超级页子项与冲刷类别的组合均被激励。本次未运行任何工具，属性与覆盖状态均为 Planned/Unrun。

**优先级原则**

- `P0`：命中判定与响应数据正确性、填充可见性、冲刷后失效，错误会导致地址翻译错误或安全失效。
- `P1`：替换策略轮转、边界页级别/子项、复位后行为。
- `P2`：可观测性与额外组合覆盖。

### 验证架构与采样点

| 组件 | 责任 | 输入 / 输出 | 采样点或工件 |
| --- | --- | --- | --- |
| `stimulus` | 产生合法查询、填充与冲刷序列 | `lookup.req`、`refill.req`、`flush.req`、`csr.cfg` | 时钟沿前稳定载荷 |
| `monitor` | 采集接受查询、响应、写与冲刷事件 | 逻辑接口 + 内部受害路探针 | 接受沿、响应拍、写沿、冲刷沿 |
| `checker` | 与参考模型比较命中/PPN/权限与受害路 | monitor / reference | scoreboard 差异报告 |
| `formal harness` | 约束无 X 输入、复位与单命中假设，观察不变量 | DUT / assumptions | 属性源码与编译工件（未运行） |

### 功能分组

`<FG-API>`

- FC-INPUT-CONTRACT：无 ready 接口的接受时序、载荷稳定与单命中假设。

`<FG-CORE>`

- FC-LOOKUP：命中判定与响应字段组装正确。
- FC-CORE：填充写入、字段合并与替换策略轮转。

`<FG-RECOVERY>`

- FC-RECOVERY：sfence/hfence 失效与已接受查询的隔离。
- FC-RESET：复位后有效位清零、数据与流水寄存器的未初始化影响。

### Testplan

| 优先级 | FC | CK | Style | 关联行为 | 检查机制 | 激励 / 前置条件 | 可观察结果 | Coverage / 场景 | 关闭标准 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| P0 | `FC-INPUT-CONTRACT` | `CK-API-INPUT` | Assume | `P-LOOKUP`, `P-REFILL` | Assertion | 无 ready；valid 与载荷在沿上稳定；同一请求单命中 | `lookup.req`、`refill.req`、`lookup.resp` | `COV-NORMAL` / `CASE-NORMAL` | 连续随机激励无协议违例 |
| P0 | `FC-LOOKUP` | `CK-LOOKUP-HIT` | Seq | `P-LOOKUP` | Scoreboard | 先填充再查询同一 VPN/ASID/s2xlate | `lookup.resp.hit` 与参考模型一致 | `COV-NORMAL` / `CASE-NORMAL` | 命中/未命中全部一致 |
| P0 | `FC-LOOKUP` | `CK-RESP-PAYLOAD` | Seq | `P-RESPONSE` | Scoreboard | 命中 level 0..3 与 n=0/1 的表项 | `lookup.resp` 的 PPN/权限/PBMT/s2xlate | `COV-NORMAL` / `CASE-NORMAL` | 字段逐位一致 |
| P0 | `FC-CORE` | `CK-REFILL-WRITE` | Seq | `P-REFILL` | Scoreboard | 写入后下一拍查询同键 | 命中且字段等于写入 | `COV-NORMAL` / `CASE-NORMAL` | 写后可见性与字段一致 |
| P1 | `FC-CORE` | `CK-REPLACE-PLRU` | Seq | `P-REPLACE` | Scoreboard + 内部探针 | 连续填充 48 次以上 | 受害路序列与树形伪 LRU 模型一致 | `COV-BOUNDARY` / `CASE-BOUNDARY` | 序列一致且轮转覆盖 0..47 |
| P0 | `FC-RECOVERY` | `CK-SFENCE` | Seq | `P-SFENCE` | Scoreboard | 填充后按 ASID/地址执行普通 sfence | 匹配项变未命中，不匹配项仍命中 | `COV-RECOVERY` / `CASE-RECOVERY` | 失效集合与模型一致 |
| P1 | `FC-RECOVERY` | `CK-HFENCE` | Seq | `P-HFENCE` | Scoreboard | 两阶段表项下执行 hv/hg 冲刷 | 两阶段项失效，S1-only 保留 | `COV-RECOVERY` / `CASE-RECOVERY` | 失效集合与模型一致 |
| P1 | `FC-RESET` | `CK-RESET` | Seq | `P-RESET` | Assertion + scoreboard | 复位释放后立即查询并保持 valid=0 一拍 | 复位后查询未命中，随后新请求行为确定 | `COV-RECOVERY` / `CASE-RECOVERY` | 无陈旧命中且无 X 传播 |
| P1 | `FC-CORE` | `CK-COVER-BOUNDARY` | Cover | `P-REFILL`, `P-REPLACE` | Coverage | 超级页、子项索引、同拍读写同路、way 0/47 | 填充字段与受害路边界组合可达 | `COV-BOUNDARY` / `CASE-BOUNDARY` | 各分箱在检查通过后命中 |

### Coverage Summary

| Coverage ID | 目标行为 | 观察事件 | 重要取值 / 分箱 | 依赖 / 交叉 | 非法 / 忽略条件 | 有效性保护 | 关闭标准 | 状态 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `COV-NORMAL` | 正常命中、响应与填充 | 接受查询后的响应拍、写沿 | 命中/未命中；level 0..3；n=0/1 | 查询类型 × 页级别 | 载荷含 X 不采样 | scoreboard 一致 | 各分箱命中且检查通过 | Planned |
| `COV-BOUNDARY` | 边界与资源竞争 | 同拍读写同路、受害路 0/47、超级页子项 | way 0/47；valididx 子项 0..7；写读同路 | 边界类型 × 替换状态 | 非法 wayIdx 不采样 | 填充与替换模型一致 | 全部分箱命中 | Planned |
| `COV-RECOVERY` | 冲刷与复位恢复 | 冲刷沿后首个查询、复位释放后首个查询 | sfence 地址/ASID；hv；hg；复位 | 冲刷类别 × 表项类型 | 非法激励不采样 | 失效集合与模型一致 | 全部分箱命中 | Planned |

## 形式化属性契约

### 契约边界与执行条件

| 项目 | 约束或定义 | 依据 / 状态 |
| --- | --- | --- |
| 时钟与复位 | 单时钟 `ctrl.clk`；`ctrl.rst` 异步高有效，假设同步释放 | `E-RTL-01` / `OPEN-RESET-01` |
| X 态与未知值 | 假设所有输入在采样沿无 X；复位后首个查询前不检查输出 | `OPEN-RESET-01` |
| 公平性与等待界限 | 不适用：无仲裁与无 ready | `E-RTL-01` |
| Harness 边界 | 绑定顶层端口，白盒探针仅观察内部受害路 | `E-RTL-01`、`E-RTL-06` |

### 属性实现状态

| CK | 类型 | 契约 | 当前实现 | 属性状态 | 签核状态 |
| --- | --- | --- | --- | --- | --- |
| `CK-API-INPUT` | Assume | valid 与载荷在沿上稳定，无 X | 未实现 | Planned | OPEN |
| `CK-LOOKUP-HIT` | Assert | 填充后同键查询命中，未填充键不命中 | 未实现 | Planned | OPEN |
| `CK-RESP-PAYLOAD` | Assert | 响应 PPN/权限等于参考模型的命中项 | 未实现 | Planned | OPEN |
| `CK-REFILL-WRITE` | Assert | 写后下一拍起同键查询可见 | 未实现 | Planned | OPEN |
| `CK-REPLACE-PLRU` | Assert | 受害路等于树形伪 LRU 模型输出 | 未实现 | Planned | OPEN |
| `CK-SFENCE` | Assert | 冲刷后匹配项必未命中、非匹配项保持 | 未实现 | Planned | OPEN |
| `CK-HFENCE` | Assert | 冲刷后两阶段项按类别失效 | 未实现 | Planned | OPEN |
| `CK-RESET` | Assert | 复位期间有效位为 0，查询不命中 | 未实现 | Planned | OPEN |
| `CK-COVER-BOUNDARY` | Cover | 边界组合可达 | 未实现 | Planned | OPEN |

### Assume

CK-API-INPUT：`lookup.req`、`refill.req` 的 valid 与载荷在接受的时钟沿稳定且无 X；同一查询最多命中一条表项；内部受害路始终处于 0..47；`csr.cfg` 在一次查询从接受到响应的一拍内保持不变。`flush.req` 的 hv/hg 不同时为 1。

### Assert

CK-LOOKUP-HIT、CK-RESP-PAYLOAD、CK-REFILL-WRITE：在合法写后，对应查询的命中与字段等于参考模型。CK-REPLACE-PLRU：受害路等于按触摸序列演化的树形伪 LRU 状态遍历结果。CK-SFENCE、CK-HFENCE：冲刷后失效集合精确等于代码描述的匹配集合，未匹配项命中保持。CK-RESET：复位有效期间所有表项命中为 0，且复位优先于同沿写/冲刷。以上属性均未实现、未编译、未证明。

### Cover

CK-COVER-BOUNDARY：在检查通过时分别到达 level=0/1/2/3、n=0/1、valididx 子项 0..7、受害路 0 与 47、同拍读写同路，以及 sfence/hv/hg/复位后的首个查询。当前仅有目标分箱，无覆盖数据。

## Sign-off 与开放项

### 开放项

| ID | 缺口或问题 | 影响 | 关闭动作与所需证据 | 状态 |
| --- | --- | --- | --- | --- |
| `OPEN-SPEC-01` | `s2xlate` 2 位编码（0/1/2/3）的体系结构含义未在输入源码中定义，仅见使用 | 行为解释 | 参考 SoC 规范或上层生成源确认编码，补充正文与 Testplan | Open |
| `OPEN-SPEC-02` | `mbmc_BME`/`mbmc_CMODE` 的体系结构语义未知，仅出现在普通 sfence 分类条件中 | 冲刷行为 | 参考 MBMC 规范确认其与地址/ASID 冲刷的关系 | Open |
| `OPEN-SPEC-03` | `flush.req` 的 rs1/rs2 位与“是否携带地址/是否携带 ASID”的架构约定无法仅凭本文件确认（代码中 rs1=1 走不看地址分支） | 冲刷行为 | 对照上层 SFenceBundle 生成源或 ISA 约定 | Open |
| `OPEN-RESET-01` | 表项数据字段、命中向量、请求 VPN、写有效寄存、受害路寄存、响应有效寄存器均无复位 | 复位后可观测性 | 明确环境要求或在验证中约束复位后首拍不采样 | Open |
| `OPEN-VERIF-01` | 未运行仿真、综合、回归、断言编译、formal 与 coverage | 验证签核 | 搭建环境并保存工件 | Open |
| `OPEN-WAYIDX-01` | 内部受害路仅译码 0..47；若出现 48..63 的触摸索引，替换状态更新路径与 refill_mask 行为未定义 | 替换与写入 | 证明树形状态只产生 0..47，或增加防护 | Open |

### 签核状态

| 项目 | 状态 | 依据 |
| --- | --- | --- |
| I/O mapping | Pass | 附录 A / `E-RTL-09` |
| Testplan | Review | `FC-*` / `CK-*` 追溯 |
| Formal / assertion | Unrun | `OPEN-VERIF-01` |
| Regression / coverage | Unrun | `OPEN-VERIF-01` |
| 当前文档状态 | Draft | `OPEN-VERIF-01`、`OPEN-SPEC-01` |

## 附录 A：I/O 定义与接口约束

| IO-ID | 正文逻辑接口 | 源字段 / 端口分组 | 定义位置 | 方向 / 位宽 | 配置状态 | 精确 RTL I/O | 协议 / 对端 | 证据 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `IO-000` | `ctrl` | 控制 / 时钟 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:47` | `I/1` | Generated | `clock` | 时钟 | `E-RTL-09` |
| `IO-001` | `ctrl` | 控制 / 复位 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:48` | `I/1` | Generated | `reset` | 异步高有效复位 | `E-RTL-09` |
| `IO-002` | `flush.req` | 冲刷 / sfence | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:49` | `I/1` | Generated | `io_sfence_valid` | CSR/冲刷控制，单拍无 ready | `E-RTL-09` |
| `IO-003` | `flush.req` | 冲刷 / sfence | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:50` | `I/1` | Generated | `io_sfence_bits_rs1` | CSR/冲刷控制，实时 | `E-RTL-09` |
| `IO-004` | `flush.req` | 冲刷 / sfence | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:51` | `I/1` | Generated | `io_sfence_bits_rs2` | CSR/冲刷控制，实时 | `E-RTL-09` |
| `IO-005` | `flush.req` | 冲刷 / sfence | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:52` | `I/50` | Generated | `io_sfence_bits_addr` | CSR/冲刷控制，50 位虚地址 | `E-RTL-09` |
| `IO-006` | `flush.req` | 冲刷 / sfence | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:53` | `I/16` | Generated | `io_sfence_bits_id` | ASID/VMID 操作数 | `E-RTL-09` |
| `IO-007` | `flush.req` | 冲刷 / sfence | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:54` | `I/1` | Generated | `io_sfence_bits_hv` | hfence.vvma 标识 | `E-RTL-09` |
| `IO-008` | `flush.req` | 冲刷 / sfence | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:55` | `I/1` | Generated | `io_sfence_bits_hg` | hfence.gvma 标识 | `E-RTL-09` |
| `IO-009` | `csr.cfg` | 配置 / ASID | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:56` | `I/16` | Generated | `io_csr_satp_asid` | CSR 实时值 | `E-RTL-09` |
| `IO-010` | `csr.cfg` | 配置 / ASID | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:57` | `I/16` | Generated | `io_csr_vsatp_asid` | CSR 实时值 | `E-RTL-09` |
| `IO-011` | `csr.cfg` | 配置 / VMID | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:58` | `I/16` | Generated | `io_csr_hgatp_vmid` | CSR 实时值（低 14 位用于比较） | `E-RTL-09` |
| `IO-012` | `csr.cfg` | 配置 / MBMC | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:59` | `I/1` | Generated | `io_csr_mbmc_BME` | CSR 实时值（OPEN-SPEC-02） | `E-RTL-09` |
| `IO-013` | `csr.cfg` | 配置 / MBMC | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:60` | `I/1` | Generated | `io_csr_mbmc_CMODE` | CSR 实时值（OPEN-SPEC-02） | `E-RTL-09` |
| `IO-014` | `csr.cfg` | 配置 / 虚拟化 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:61` | `I/1` | Generated | `io_csr_priv_fenceVirt` | CSR 实时值 | `E-RTL-09` |
| `IO-015` | `lookup.req` | 查询 / 请求 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:62` | `I/1` | Generated | `io_r_req_0_valid` | 前端查询，单拍无 ready | `E-RTL-09` |
| `IO-016` | `lookup.req` | 查询 / 请求 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:63` | `I/38` | Generated | `io_r_req_0_bits_vpn` | 虚页号 | `E-RTL-09` |
| `IO-017` | `lookup.req` | 查询 / 请求 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:64` | `I/2` | Generated | `io_r_req_0_bits_s2xlate` | 两阶段类别（OPEN-SPEC-01） | `E-RTL-09` |
| `IO-018` | `lookup.resp` | 查询 / 响应 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:65` | `O/1` | Generated | `io_r_resp_0_bits_hit` | 接受后 1 拍，无 valid/ready | `E-RTL-09` |
| `IO-019` | `lookup.resp` | 查询 / 响应 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:66` | `O/36` | Generated | `io_r_resp_0_bits_ppn_0` | 36 位物理页号 | `E-RTL-09` |
| `IO-020` | `lookup.resp` | 查询 / 响应 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:67` | `O/2` | Generated | `io_r_resp_0_bits_pbmt_0` | S1 PBMT | `E-RTL-09` |
| `IO-021` | `lookup.resp` | 查询 / 响应 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:68` | `O/2` | Generated | `io_r_resp_0_bits_g_pbmt_0` | G 阶段 PBMT | `E-RTL-09` |
| `IO-022` | `lookup.resp` | 查询 / 响应 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:69` | `O/1` | Generated | `io_r_resp_0_bits_perm_0_pf` | S1 page fault 标记 | `E-RTL-09` |
| `IO-023` | `lookup.resp` | 查询 / 响应 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:70` | `O/1` | Generated | `io_r_resp_0_bits_perm_0_af` | S1 access fault 标记 | `E-RTL-09` |
| `IO-024` | `lookup.resp` | 查询 / 响应 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:71` | `O/1` | Generated | `io_r_resp_0_bits_perm_0_v` | S1 V 位 | `E-RTL-09` |
| `IO-025` | `lookup.resp` | 查询 / 响应 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:72` | `O/1` | Generated | `io_r_resp_0_bits_perm_0_d` | S1 D 位 | `E-RTL-09` |
| `IO-026` | `lookup.resp` | 查询 / 响应 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:73` | `O/1` | Generated | `io_r_resp_0_bits_perm_0_a` | S1 A 位 | `E-RTL-09` |
| `IO-027` | `lookup.resp` | 查询 / 响应 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:74` | `O/1` | Generated | `io_r_resp_0_bits_perm_0_u` | S1 U 位 | `E-RTL-09` |
| `IO-028` | `lookup.resp` | 查询 / 响应 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:75` | `O/1` | Generated | `io_r_resp_0_bits_perm_0_x` | S1 X 位 | `E-RTL-09` |
| `IO-029` | `lookup.resp` | 查询 / 响应 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:76` | `O/1` | Generated | `io_r_resp_0_bits_perm_0_w` | S1 W 位 | `E-RTL-09` |
| `IO-030` | `lookup.resp` | 查询 / 响应 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:77` | `O/1` | Generated | `io_r_resp_0_bits_perm_0_r` | S1 R 位 | `E-RTL-09` |
| `IO-031` | `lookup.resp` | 查询 / 响应 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:78` | `O/1` | Generated | `io_r_resp_0_bits_g_perm_0_pf` | G 阶段 page fault 标记 | `E-RTL-09` |
| `IO-032` | `lookup.resp` | 查询 / 响应 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:79` | `O/1` | Generated | `io_r_resp_0_bits_g_perm_0_af` | G 阶段 access fault 标记 | `E-RTL-09` |
| `IO-033` | `lookup.resp` | 查询 / 响应 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:80` | `O/1` | Generated | `io_r_resp_0_bits_g_perm_0_d` | G 阶段 D 位 | `E-RTL-09` |
| `IO-034` | `lookup.resp` | 查询 / 响应 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:81` | `O/1` | Generated | `io_r_resp_0_bits_g_perm_0_a` | G 阶段 A 位 | `E-RTL-09` |
| `IO-035` | `lookup.resp` | 查询 / 响应 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:82` | `O/1` | Generated | `io_r_resp_0_bits_g_perm_0_x` | G 阶段 X 位 | `E-RTL-09` |
| `IO-036` | `lookup.resp` | 查询 / 响应 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:83` | `O/1` | Generated | `io_r_resp_0_bits_g_perm_0_w` | G 阶段 W 位 | `E-RTL-09` |
| `IO-037` | `lookup.resp` | 查询 / 响应 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:84` | `O/1` | Generated | `io_r_resp_0_bits_g_perm_0_r` | G 阶段 R 位 | `E-RTL-09` |
| `IO-038` | `lookup.resp` | 查询 / 响应 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:85` | `O/2` | Generated | `io_r_resp_0_bits_s2xlate_0` | 命中表项两阶段类别 | `E-RTL-09` |
| `IO-039` | `refill.req` | 填充 / 请求 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:86` | `I/1` | Generated | `io_w_valid` | PTW/填充通路，单拍无 ready | `E-RTL-09` |
| `IO-040` | `refill.req` | 填充 / 请求 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:87` | `I/2` | Generated | `io_w_bits_data_s2xlate` | 写入表项类别 | `E-RTL-09` |
| `IO-041` | `refill.req` | 填充 / S1 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:88` | `I/35` | Generated | `io_w_bits_data_s1_entry_tag` | S1 tag | `E-RTL-09` |
| `IO-042` | `refill.req` | 填充 / S1 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:89` | `I/16` | Generated | `io_w_bits_data_s1_entry_asid` | S1 ASID | `E-RTL-09` |
| `IO-043` | `refill.req` | 填充 / S1 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:90` | `I/14` | Generated | `io_w_bits_data_s1_entry_vmid` | 保留的 S1 VMID 字段 | `E-RTL-09` |
| `IO-044` | `refill.req` | 填充 / S1 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:91` | `I/1` | Generated | `io_w_bits_data_s1_entry_n` | S1 n 位 | `E-RTL-09` |
| `IO-045` | `refill.req` | 填充 / S1 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:92` | `I/2` | Generated | `io_w_bits_data_s1_entry_pbmt` | S1 PBMT | `E-RTL-09` |
| `IO-046` | `refill.req` | 填充 / S1 权限 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:93` | `I/1` | Generated | `io_w_bits_data_s1_entry_perm_d` | S1 D 位 | `E-RTL-09` |
| `IO-047` | `refill.req` | 填充 / S1 权限 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:94` | `I/1` | Generated | `io_w_bits_data_s1_entry_perm_a` | S1 A 位 | `E-RTL-09` |
| `IO-048` | `refill.req` | 填充 / S1 权限 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:95` | `I/1` | Generated | `io_w_bits_data_s1_entry_perm_g` | S1 G（全局）位 | `E-RTL-09` |
| `IO-049` | `refill.req` | 填充 / S1 权限 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:96` | `I/1` | Generated | `io_w_bits_data_s1_entry_perm_u` | S1 U 位 | `E-RTL-09` |
| `IO-050` | `refill.req` | 填充 / S1 权限 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:97` | `I/1` | Generated | `io_w_bits_data_s1_entry_perm_x` | S1 X 位 | `E-RTL-09` |
| `IO-051` | `refill.req` | 填充 / S1 权限 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:98` | `I/1` | Generated | `io_w_bits_data_s1_entry_perm_w` | S1 W 位 | `E-RTL-09` |
| `IO-052` | `refill.req` | 填充 / S1 权限 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:99` | `I/1` | Generated | `io_w_bits_data_s1_entry_perm_r` | S1 R 位 | `E-RTL-09` |
| `IO-053` | `refill.req` | 填充 / S1 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:100` | `I/2` | Generated | `io_w_bits_data_s1_entry_level` | S1 页级别 | `E-RTL-09` |
| `IO-054` | `refill.req` | 填充 / S1 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:101` | `I/1` | Generated | `io_w_bits_data_s1_entry_v` | S1 V 位 | `E-RTL-09` |
| `IO-055` | `refill.req` | 填充 / S1 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:102` | `I/41` | Generated | `io_w_bits_data_s1_entry_ppn` | S1 PPN 载荷 | `E-RTL-09` |
| `IO-056` | `refill.req` | 填充 / S1 子项 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:103` | `I/3` | Generated | `io_w_bits_data_s1_ppn_low_0` | 子项 PPN 低 3 位 | `E-RTL-09` |
| `IO-057` | `refill.req` | 填充 / S1 子项 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:104` | `I/3` | Generated | `io_w_bits_data_s1_ppn_low_1` | 子项 PPN 低 3 位 | `E-RTL-09` |
| `IO-058` | `refill.req` | 填充 / S1 子项 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:105` | `I/3` | Generated | `io_w_bits_data_s1_ppn_low_2` | 子项 PPN 低 3 位 | `E-RTL-09` |
| `IO-059` | `refill.req` | 填充 / S1 子项 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:106` | `I/3` | Generated | `io_w_bits_data_s1_ppn_low_3` | 子项 PPN 低 3 位 | `E-RTL-09` |
| `IO-060` | `refill.req` | 填充 / S1 子项 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:107` | `I/3` | Generated | `io_w_bits_data_s1_ppn_low_4` | 子项 PPN 低 3 位 | `E-RTL-09` |
| `IO-061` | `refill.req` | 填充 / S1 子项 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:108` | `I/3` | Generated | `io_w_bits_data_s1_ppn_low_5` | 子项 PPN 低 3 位 | `E-RTL-09` |
| `IO-062` | `refill.req` | 填充 / S1 子项 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:109` | `I/3` | Generated | `io_w_bits_data_s1_ppn_low_6` | 子项 PPN 低 3 位 | `E-RTL-09` |
| `IO-063` | `refill.req` | 填充 / S1 子项 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:110` | `I/3` | Generated | `io_w_bits_data_s1_ppn_low_7` | 子项 PPN 低 3 位 | `E-RTL-09` |
| `IO-064` | `refill.req` | 填充 / 有效子项 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:111` | `I/1` | Generated | `io_w_bits_data_s1_valididx_0` | 4KB 子项有效位 | `E-RTL-09` |
| `IO-065` | `refill.req` | 填充 / 有效子项 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:112` | `I/1` | Generated | `io_w_bits_data_s1_valididx_1` | 4KB 子项有效位 | `E-RTL-09` |
| `IO-066` | `refill.req` | 填充 / 有效子项 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:113` | `I/1` | Generated | `io_w_bits_data_s1_valididx_2` | 4KB 子项有效位 | `E-RTL-09` |
| `IO-067` | `refill.req` | 填充 / 有效子项 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:114` | `I/1` | Generated | `io_w_bits_data_s1_valididx_3` | 4KB 子项有效位 | `E-RTL-09` |
| `IO-068` | `refill.req` | 填充 / 有效子项 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:115` | `I/1` | Generated | `io_w_bits_data_s1_valididx_4` | 4KB 子项有效位 | `E-RTL-09` |
| `IO-069` | `refill.req` | 填充 / 有效子项 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:116` | `I/1` | Generated | `io_w_bits_data_s1_valididx_5` | 4KB 子项有效位 | `E-RTL-09` |
| `IO-070` | `refill.req` | 填充 / 有效子项 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:117` | `I/1` | Generated | `io_w_bits_data_s1_valididx_6` | 4KB 子项有效位 | `E-RTL-09` |
| `IO-071` | `refill.req` | 填充 / 有效子项 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:118` | `I/1` | Generated | `io_w_bits_data_s1_valididx_7` | 4KB 子项有效位 | `E-RTL-09` |
| `IO-072` | `refill.req` | 填充 / PTE 子项 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:119` | `I/1` | Generated | `io_w_bits_data_s1_pteidx_0` | PTE 子项索引位 | `E-RTL-09` |
| `IO-073` | `refill.req` | 填充 / PTE 子项 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:120` | `I/1` | Generated | `io_w_bits_data_s1_pteidx_1` | PTE 子项索引位 | `E-RTL-09` |
| `IO-074` | `refill.req` | 填充 / PTE 子项 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:121` | `I/1` | Generated | `io_w_bits_data_s1_pteidx_2` | PTE 子项索引位 | `E-RTL-09` |
| `IO-075` | `refill.req` | 填充 / PTE 子项 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:122` | `I/1` | Generated | `io_w_bits_data_s1_pteidx_3` | PTE 子项索引位 | `E-RTL-09` |
| `IO-076` | `refill.req` | 填充 / PTE 子项 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:123` | `I/1` | Generated | `io_w_bits_data_s1_pteidx_4` | PTE 子项索引位 | `E-RTL-09` |
| `IO-077` | `refill.req` | 填充 / PTE 子项 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:124` | `I/1` | Generated | `io_w_bits_data_s1_pteidx_5` | PTE 子项索引位 | `E-RTL-09` |
| `IO-078` | `refill.req` | 填充 / PTE 子项 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:125` | `I/1` | Generated | `io_w_bits_data_s1_pteidx_6` | PTE 子项索引位 | `E-RTL-09` |
| `IO-079` | `refill.req` | 填充 / PTE 子项 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:126` | `I/1` | Generated | `io_w_bits_data_s1_pteidx_7` | PTE 子项索引位 | `E-RTL-09` |
| `IO-080` | `refill.req` | 填充 / S1 异常 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:127` | `I/1` | Generated | `io_w_bits_data_s1_pf` | S1 page fault 结果 | `E-RTL-09` |
| `IO-081` | `refill.req` | 填充 / S1 异常 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:128` | `I/1` | Generated | `io_w_bits_data_s1_af` | S1 access fault 结果 | `E-RTL-09` |
| `IO-082` | `refill.req` | 填充 / S2 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:129` | `I/38` | Generated | `io_w_bits_data_s2_entry_tag` | S2 tag | `E-RTL-09` |
| `IO-083` | `refill.req` | 填充 / S2 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:130` | `I/14` | Generated | `io_w_bits_data_s2_entry_vmid` | S2 VMID | `E-RTL-09` |
| `IO-084` | `refill.req` | 填充 / S2 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:131` | `I/1` | Generated | `io_w_bits_data_s2_entry_n` | S2 n 位 | `E-RTL-09` |
| `IO-085` | `refill.req` | 填充 / S2 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:132` | `I/2` | Generated | `io_w_bits_data_s2_entry_pbmt` | S2 PBMT（存为 g_pbmt） | `E-RTL-09` |
| `IO-086` | `refill.req` | 填充 / S2 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:133` | `I/38` | Generated | `io_w_bits_data_s2_entry_ppn` | S2 PPN 载荷 | `E-RTL-09` |
| `IO-087` | `refill.req` | 填充 / S2 权限 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:134` | `I/1` | Generated | `io_w_bits_data_s2_entry_perm_d` | G 阶段 D 位 | `E-RTL-09` |
| `IO-088` | `refill.req` | 填充 / S2 权限 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:135` | `I/1` | Generated | `io_w_bits_data_s2_entry_perm_a` | G 阶段 A 位 | `E-RTL-09` |
| `IO-089` | `refill.req` | 填充 / S2 权限 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:136` | `I/1` | Generated | `io_w_bits_data_s2_entry_perm_x` | G 阶段 X 位 | `E-RTL-09` |
| `IO-090` | `refill.req` | 填充 / S2 权限 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:137` | `I/1` | Generated | `io_w_bits_data_s2_entry_perm_w` | G 阶段 W 位 | `E-RTL-09` |
| `IO-091` | `refill.req` | 填充 / S2 权限 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:138` | `I/1` | Generated | `io_w_bits_data_s2_entry_perm_r` | G 阶段 R 位 | `E-RTL-09` |
| `IO-092` | `refill.req` | 填充 / S2 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:139` | `I/2` | Generated | `io_w_bits_data_s2_entry_level` | S2 页级别 | `E-RTL-09` |
| `IO-093` | `refill.req` | 填充 / S2 异常 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:140` | `I/1` | Generated | `io_w_bits_data_s2_gpf` | G 阶段 page fault 结果 | `E-RTL-09` |
| `IO-094` | `refill.req` | 填充 / S2 异常 | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:141` | `I/1` | Generated | `io_w_bits_data_s2_gaf` | G 阶段 access fault 结果 | `E-RTL-09` |

端口表覆盖当前 RTL 全部 95 个扁平端口（74 输入、21 输出，无 inout、无 unpacked 数组），与 `ports.csv` 一一对应。全部接口无 ready/valid 背压：`lookup.req`、`refill.req`、`flush.req` 在 valid 为高的每一拍被接受，`lookup.resp` 在接受后一拍有效且无输出 valid。载荷只需在接受的时钟沿稳定；响应侧消费者须按固定 1 拍关系采样并自行保持。

## 附录 B：参数、编码、状态与复位

### 参数与配置

| 参数 ID | 参数 / 派生常量 | 配置值 | 约束或裁剪 | 证据 |
| --- | --- | --- | --- | --- |
| `PARAM-01` | 表项数 | `48` | 固定，无参数覆盖 | `E-RTL-04`、`E-RTL-08` |
| `PARAM-02` | 受害路索引宽度 | `6` | 内部信号，仅译码 0..47 | `E-RTL-02` |
| `PARAM-03` | 替换状态宽度 | `47` | 48 叶二叉树内部节点数 | `E-RTL-01` |
| `PARAM-04` | 查询 VPN 宽度 | `38` | 端口固定 | `E-RTL-09` |
| `PARAM-05` | 冲刷地址宽度 | `50` | 端口固定 | `E-RTL-09` |
| `PARAM-06` | 表项 PPN 存储宽度 / 响应 PPN 宽度 | `33` / `36` | 写合并截取与响应拼接 | `E-RTL-03`、`E-RTL-06` |

### 编码、状态与复位

| 状态/编码 ID | 名称或编码 | 进入条件 | 退出条件 | reset 值 / 复位行为 | 证据 |
| --- | --- | --- | --- | --- | --- |
| `STATE-01` | 表项有效位（48 位） | 填充写命中该路 | 冲刷匹配或复位 | 异步复位为 0 | `E-RTL-07`、`E-RTL-04` |
| `STATE-02` | 树形伪 LRU 替换状态（47 位） | 触摸事件后的时钟沿 | 持续更新 | 异步复位为 0，首个受害路为 0 | `E-RTL-01` |
| `STATE-03` | 命中响应寄存器 | 接受查询的时钟沿 | 下次接受查询覆盖 | 无复位，首拍前未知 | `E-RTL-05` |

外部协议公开状态/编码：本 DUT 不暴露内部控制阶段或状态机；`s2xlate` 仅作为不透明 2 位类别输入/输出（OPEN-SPEC-01）。表中三行均为外部可观察的存储/流水状态，不表示内部 FSM。

## 附录 C：范围、文档控制、证据与版本变更

### 范围与文档控制

| 项目 | 内容 |
| --- | --- |
| 使用模板版本 | v6.0.0 |
| DUT / 顶层模块 | `TlbStorageWrapper` |
| Elaborated RTL 顶层 | `TlbStorageWrapper`（例化 `TLBFA`） |
| 文档状态 | Draft |
| RTL/source 基线 | `4b8745e4d069b583e293756229ab0f08051abd7bdb184fa0f0337511709747b7`（source.json: `e716c765824900ff78816b92ac827fd4aa2cab35`） |
| 适用配置 | `Generic` |
| RTL 生成状态 | `provided` |
| RTL 证据 | `outputs/evidence/manifest.json`；`rtl_sha256=02451f81...`；`preprocessed_sha256=d94cd9ec...`；95 ports |
| Mermaid 图形源码 | `1` |
| 生成日期 | `2026-12-10` |

| 范围或条件 | 裁定 | 理由 / 证据 |
| --- | --- | --- |
| DUT 边界 | `included` | 顶层封装、PLRU 与 TLBFA 存储体全部纳入 |
| 相关模块源码（支撑正文的） | `TLBFA.sv` | `E-REL-952817FBFEFF` |
| 未覆盖验证 | `仿真、综合、回归、断言编译、formal、coverage` | `OPEN-VERIF-01` |
| 特性门控 | `not applicable` | 无参数与功能条件编译，仅随机初始化宏 |

### 证据与版本变更

| Evidence ID | 类型 | 来源位置 | Commit / 配置 | 支持内容 |
| --- | --- | --- | --- | --- |
| `E-RTL-01` | RTL | `inputs/TlbStorageWrapper/TlbStorageWrapper.sv:46-484` | `e716c765/Generic` | 端口、PLRU 状态更新与受害路生成、TLBFA 例化 |
| `E-RTL-02` | RTL | `inputs/TlbStorageWrapper/TLBFA.sv:4622-4669` | `e716c765/Generic` | 6 位 wayIdx 逐路译码 |
| `E-RTL-03` | RTL | `inputs/TlbStorageWrapper/TLBFA.sv:7372-7471` | `e716c765/Generic` | refill_mask、level/tag/PPN/n/valididx/pteidx 合并 |
| `E-RTL-04` | RTL | `inputs/TlbStorageWrapper/TLBFA.sv:7473-9945` | `e716c765/Generic` | 48 项表项字段写入 |
| `E-RTL-05` | RTL | `inputs/TlbStorageWrapper/TLBFA.sv:9970-10649` | `e716c765/Generic` | 命中向量计算与响应流水锁存 |
| `E-RTL-06` | RTL | `inputs/TlbStorageWrapper/TLBFA.sv:13219-13752` | `e716c765/Generic` | 响应字段多路合并、触摸报告与命中输出 |
| `E-RTL-07` | RTL | `inputs/TlbStorageWrapper/TLBFA.sv:4672-4925` | `e716c765/Generic` | sfence/hfence 信号与有效位失效模式 |
| `E-RTL-08` | RTL | `inputs/TlbStorageWrapper/TLBFA.sv:147-2594` | `e716c765/Generic` | 48 项表项寄存器声明与字段宽度 |
| `E-RTL-09` | RTL/ports | `outputs/evidence/ports.csv:1-96` | `e716c765/Generic` | 95 个端口的名称、方向、位宽 |
| `E-REL-952817FBFEFF` | Related source | `inputs/TlbStorageWrapper/TLBFA.sv:1-13753` | `sha256:7dc97554c848fd1e3653eabb3f7215985d99d6e4137e34b02877a5f83c47a311 / Generic` | 子模块 `TLBFA` 的完整存储、查询、填充与冲刷实现 |

| 版本变更 ID | 变更类型 | 本次变更 | 影响范围 | 依据 |
| --- | --- | --- | --- | --- |
| `CHANGE-01` | Initial | 初版设计文档与功能检测点 | 全部章节 | `E-RTL-01`..`E-RTL-09`、`E-REL-952817FBFEFF`、`OPEN-*` |

## 附录 D：CK 追溯矩阵

### 功能组与 FC

| FC | 所属 FG | 验证目标 | 关联行为 | Testplan 行 |
| --- | --- | --- | --- | --- |
| `FC-INPUT-CONTRACT` | `FG-API` | 无 ready 接受时序与载荷稳定 | `P-LOOKUP`, `P-REFILL` | 1 |
| `FC-LOOKUP` | `FG-CORE` | 命中判定与响应字段正确 | `P-LOOKUP`, `P-RESPONSE` | 2,3 |
| `FC-CORE` | `FG-CORE` | 填充写入、字段合并与替换轮转 | `P-REFILL`, `P-REPLACE` | 4,5,9 |
| `FC-RECOVERY` | `FG-RECOVERY` | 冲刷失效与已接受查询隔离 | `P-SFENCE`, `P-HFENCE` | 6,7 |
| `FC-RESET` | `FG-RECOVERY` | 复位后有效位与未知态约束 | `P-RESET` | 8 |

### CK 追溯

| CK | FC | 检查目标 | Style | 属性状态 | Test Case | Coverage | 签核状态 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `CK-API-INPUT` | `FC-INPUT-CONTRACT` | 接受沿无协议违例 | Assume | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-LOOKUP-HIT` | `FC-LOOKUP` | 命中判定等于模型 | Assert/Seq | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-RESP-PAYLOAD` | `FC-LOOKUP` | 响应字段等于模型 | Assert/Seq | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-REFILL-WRITE` | `FC-CORE` | 写后可见性与字段一致 | Assert/Seq | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-REPLACE-PLRU` | `FC-CORE` | 受害路等于伪 LRU 模型 | Assert/Seq | Planned | `CASE-BOUNDARY` | `COV-BOUNDARY` | OPEN |
| `CK-SFENCE` | `FC-RECOVERY` | 普通冲刷失效集合 | Assert/Seq | Planned | `CASE-RECOVERY` | `COV-RECOVERY` | OPEN |
| `CK-HFENCE` | `FC-RECOVERY` | 虚拟化冲刷失效集合 | Assert/Seq | Planned | `CASE-RECOVERY` | `COV-RECOVERY` | OPEN |
| `CK-RESET` | `FC-RESET` | 复位隔离与无陈旧命中 | Assert/Seq | Planned | `CASE-RECOVERY` | `COV-RECOVERY` | OPEN |
| `CK-COVER-BOUNDARY` | `FC-CORE` | 边界组合可达 | Cover | Planned | `CASE-BOUNDARY` | `COV-BOUNDARY` | OPEN |

## 附录 E：场景视角 Test Case

### CASE-NORMAL：填充后查询命中

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| PTW/填充通路、DUT、前端查询通路 | 复位已释放且状态已知 | `refill.req` 写入 VPN=X 的表项，随后 `lookup.req` 查询 X | `lookup.resp.hit=1` 且字段等于写入 | `FC-LOOKUP`, `FC-CORE`, `CK-LOOKUP-HIT`, `CK-RESP-PAYLOAD`, `CK-REFILL-WRITE` |

**参与者与前置条件**：参考模型初始为空；DUT 复位释放并完成一拍空驱动。

1. 驱动 `refill.req.valid=1`，载荷为 level=0、n=0、ASID=A 的合法表项。
2. 下一拍驱动 `lookup.req.valid=1`，VPN 与 s2xlate 匹配该表项。
3. 再下一拍采样 `lookup.resp`。

**验收标准**：`lookup.resp.hit=1`，PPN/权限/PBMT/s2xlate 与参考模型一致；引用 P-LOOKUP、P-RESPONSE、P-REFILL、CK-LOOKUP-HIT、COV-NORMAL。

### CASE-BOUNDARY：超级页填充与同拍读写同路

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| 填充通路、前端查询通路、DUT | 已填充 level=2 的超级页与不同子项 | 同拍写当前受害路并查询该路；连续 48 次以上填充 | 同拍查询不命中被写路；受害路轮转覆盖 0 与 47 | `FC-CORE`, `CK-REPLACE-PLRU`, `CK-COVER-BOUNDARY` |

**参与者与前置条件**：内部受害路已知；超级页表项 valididx 全置位。

1. 驱动同拍 `refill.req` 与指向同一路的 `lookup.req`。
2. 采样同拍响应，确认被排除。
3. 连续多次填充，检查受害路轮转覆盖 0 与 47。

**验收标准**：同拍读写同路不命中；受害路序列等于树形伪 LRU 模型；引用 P-REFILL、P-REPLACE、CK-REPLACE-PLRU、COV-BOUNDARY。

### CASE-RECOVERY：冲刷与复位恢复

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| CSR/冲刷控制、DUT、前端查询通路 | 已填充 ASID=A 的 S1 项与两阶段项 | 先普通 sfence ASID=A，再 hfence.vvma/hfence.gvma，最后复位 | 匹配项变未命中，不匹配项保留；复位后全部未命中 | `FC-RECOVERY`, `FC-RESET`, `CK-SFENCE`, `CK-HFENCE`, `CK-RESET` |

**参与者与前置条件**：表项类别覆盖 S1-only 与两阶段。

1. 驱动普通 sfence，观察 S1 匹配项失效。
2. 驱动 hv/hg 冲刷，观察两阶段项失效而 S1-only 保留。
3. 断言复位并释放，随后查询原表项。

**验收标准**：失效集合与代码匹配集合一致；复位后无陈旧命中；引用 P-SFENCE、P-HFENCE、P-RESET、COV-RECOVERY。

<!-- rtl2spec: {"config": "Generic", "date": "2026-12-10", "generation_status": "provided", "module": "TlbStorageWrapper", "rtl_sha256": "02451f8115376df2419bc8031825461bf9227fde7e100e279cacc50a034177b0", "source_baseline": "4b8745e4d069b583e293756229ab0f08051abd7bdb184fa0f0337511709747b7", "template_version": "v6.0.0"} -->
