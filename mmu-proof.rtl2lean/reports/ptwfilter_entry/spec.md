
# PTWFilterEntry 设计与功能检测点文档

> 模板结构版本：v6.0.0

## 文档摘要

**模块职责**

PTWFilterEntry 是 MMU 中位于 TLB 缺失请求与 PTW 页表遍历引擎之间的请求过滤器。它维护一张 16 条目的待处理请求表，接受最多 4 路 TLB 查找请求，按 VPN 与 S2 翻译模式去重、按 bank 分配条目，并以单端口、ready/valid 握手向 PTW 发射请求；PTW 响应返回后，模块按翻译模式、ASID/VMID、全局位和页级覆盖关系回收所有被命中的条目，并输出 refill、hint 与 getGpa 完成指示。

**输入与生产者**

- `lookup.req0` 至 `lookup.req3`：由 TLB 侧提供，携带无效请求的 VPN、S2 翻译模式与 getGpa 标志，用于登记待遍历请求。
- `cfg.satp_asid`、`cfg.vsatp_asid`、`cfg.hgatp_vmid`：由 CSR 侧实时提供，用于响应匹配时的地址空间与虚拟机标识比较。
- `ptw.req.ready`：由 PTW 提供，表示可接受一个新的页表遍历请求。
- `ptw.resp`：由 PTW 提供，携带译码后的 S1/S2 页表项字段，用于回收被覆盖的待处理请求。
- `fast.resp`：由 PTW 侧快速路径提供，仅携带可用于快速比对的页表项标签。
- `control.flush`、`control.clock`、`control.reset`：由控制与时钟复位环境提供。

**输出与消费者**

- `ptw.req`：由 PTW 接收，每次发射一个待处理请求。
- `hint.req0` 至 `hint.req2`：由 hint 侧消费者接收，给出每路请求对应的目标条目索引与不可用指示。
- `hint.resp`：由 hint 侧消费者接收，在响应回收时给出命中索引与多命中指示。
- `refill`、`get_gpa`、`fast.hint`：由上层恢复与快速路径逻辑接收，用于触发重填、获取 GPA 需求标志和快速提示。

**关键概念**

- **待处理条目**：16 个条目（4 个 bank × 每 bank 4 条），每条保存有效位、已发送标记、VPN、S2 翻译模式与 getGpa 标志。
- **入口过滤**：同一周期内同 VPN、同 S2 模式的请求只分配一次；已驻留或将被同周期 PTW 响应覆盖的请求不再分配。
- **响应覆盖匹配**：一条 PTW 响应可同时命中多个条目（大页覆盖），命中集合的全部有效位在同一个时钟边沿清除。
- **hint 镜像**：hint 请求通道组合给出目标条目索引，hint 响应通道在回收时给出最高命中索引。

**关键延迟与容量**

- 典型时延：入口请求在时钟边沿写入条目，最早下一周期可被选中发射；发射为组合选择、握手边沿生效；响应匹配为组合判定、边沿清除；快速提示固定寄存一拍。
- 吞吐与容量：每周期最多接受 4 路 lookup（每 bank 一路）、最多发射 1 个 PTW 请求、最多消费 1 条 PTW 响应；最多 16 个在途条目，同一条响应可一次回收多个条目。

**验证范围**

覆盖入口接受与去重、bank 分配与满边界、单端口发射仲裁与不重发、响应覆盖匹配与多命中回收、hint 与快速提示编码、flush/复位恢复以及同周期竞争。未运行仿真、综合、回归、断言编译、形式化与覆盖率统计。

**开放项**

`OPEN-VERIFY-01`、`OPEN-FORMAL-01`（未执行动态与形式化验证）；`OPEN-ENV-01` 至 `OPEN-ENV-03`（PTW 必达响应、无 ready 的入口稳定性和 CSR 实时匹配假设）；`OPEN-SEM-01` 至 `OPEN-SEM-02`（hint 外部契约与多命中语义）。详见“Sign-off 与开放项”。

## 设计概览

### 职责与边界

PTWFilterEntry 只负责过滤与调度 TLB 缺失请求：在内部 16 条目表中登记需要页表遍历的请求，向 PTW 发射，并在响应返回时回收。它不执行页表遍历算法、不产生页表项、不缓存翻译结果，也不负责 ASID/VMID 的分配。逻辑接口为 `lookup.req0` 至 `lookup.req3`、`ptw.req`、`ptw.resp`、`hint.req0` 至 `hint.req2`、`hint.resp`、`refill`、`get_gpa`、`fast.resp`、`fast.hint`、`control.flush` 与 `cfg.*`。P-ACCEPT、P-ISSUE、P-REFILL、E-RTL-PORTS。

### 事务模型

1. **产生**：TLB 侧把需要页表遍历的请求驱动到 `lookup.reqN`，`valid` 为高并保持 VPN、S2 翻译模式与 getGpa 稳定。
2. **接受**：模块不提供 ready。当该路请求有效、无同键低编号请求、无同键驻留条目、所属 bank 有空位且不被同周期 PTW 响应覆盖时，该请求在时钟边沿写入条目；否则按过滤语义丢弃，不排队、不回压。
3. **处理**：条目在后续周期参与单端口发射仲裁，编号最高且未发送的有效条目被选为 `ptw.req`，在 `ptw.req.ready` 为高时完成一次目标接受并置已发送标记。
4. **完成**：`ptw.resp.valid` 为高时，模块按翻译模式与页级覆盖关系匹配所有有效条目，命中的条目在同一时钟边沿失效，同时以 `refill`、`hint.resp`、`get_gpa` 向消费者报告完成；同一条响应命中多个条目时 `replay_all` 置位。
5. **取消与恢复**：`control.flush` 在时钟边沿清空全部有效位，优先级高于同周期的入队与响应清除；`control.reset` 为异步高有效复位，清除有效位、已发送标记与快速提示状态，数据载荷不赋复位值。P-FLUSH。

### 数据与控制通路

| 逻辑接口 | 生产者 / 消费者 | 方向 | 事务阶段 | 有效与背压约束 |
| --- | --- | --- | --- | --- |
| `control.clock` | 时钟复位环境 / DUT | 控制 | 全程 | 单时钟采样边沿 |
| `control.reset` | 时钟复位环境 / DUT | 控制 | 全程 | 异步高有效复位 |
| `cfg.satp_asid` | CSR / DUT | 配置 | 匹配 | 无握手；组合直接参与比较，不锁存 |
| `cfg.vsatp_asid` | CSR / DUT | 配置 | 匹配 | 无握手；组合直接参与比较，不锁存 |
| `cfg.hgatp_vmid` | CSR / DUT | 配置 | 匹配 | 无握手；组合直接参与比较，不锁存 |
| `lookup.req0` | TLB / DUT | 输入 | 产生、接受 | 仅 valid，无 ready；有效期间 payload 须稳定 |
| `lookup.req1` | TLB / DUT | 输入 | 产生、接受 | 仅 valid，无 ready；有效期间 payload 须稳定 |
| `lookup.req2` | TLB / DUT | 输入 | 产生、接受 | 仅 valid，无 ready；有效期间 payload 须稳定 |
| `lookup.req3` | TLB / DUT | 输入 | 产生、接受 | 仅 valid，无 ready；有效期间 payload 须稳定 |
| `ptw.req` | DUT / PTW | 输出 | 目标接受 | valid/ready；未 ready 时 valid 与 payload 保持 |
| `ptw.resp` | PTW / DUT | 输入 | 完成 | 仅 valid，无 ready；每个有效周期被无条件消费 |
| `hint.req0` | DUT / hint 消费者 | 输出 | 接受 | 组合输出 id 与 full，无握手 |
| `hint.req1` | DUT / hint 消费者 | 输出 | 接受 | 组合输出 id 与 full，无握手 |
| `hint.req2` | DUT / hint 消费者 | 输出 | 接受 | 组合输出 id 与 full，无握手 |
| `hint.resp` | DUT / hint 消费者 | 输出 | 完成 | 与回收同周期的 valid/id/replay_all |
| `refill` | DUT / 上层 | 输出 | 完成 | 与 `ptw.resp` 同周期的完成脉冲 |
| `get_gpa` | DUT / 上层 | 输出 | 完成 | 与 `ptw.resp` 同周期的完成指示 |
| `fast.resp` | PTW 快速路径 / DUT | 输入 | 产生 | 仅 valid，无 ready；组合采样 |
| `fast.hint` | DUT / 快速路径 | 输出 | 完成 | 寄存一拍后的 valid/id |
| `control.flush` | 控制环境 / DUT | 控制 | 取消 | 同周期最高优先级清空有效位 |

正常路径为：4 路 lookup 经去重与 bank 分配写入条目，条目经单端口仲裁后发往 `ptw.req`，`ptw.resp` 返回后清除命中条目并产生 `refill`/`hint.resp`。控制路径为 `control.flush` 与 `control.reset` 的全局清理。错误路径不存在显式错误编码；未被接受的 lookup 与未命中的响应均无副作用。`fast.resp` 走独立的寄存提示路径，不参与条目回收。

### 关键资源与冲突

| 资源 | 类型 / 容量 | 写入 / 产生 | 读取 / 消费 | 冲突 / 优先级 | 观测点 |
| --- | --- | --- | --- | --- | --- |
| 条目表 | 16 条目（4 bank × 4） | `lookup.reqN` 接受时写入所属 bank | 发射仲裁与响应匹配读取 | flush 高于入队与响应清除；同 bank 由该路请求独占 | `hint.reqN.id`、`refill` |
| bank 空闲槽 | 每 bank 4 条 | 新请求写入后占用 | 条目失效后释放 | 取 bank 内编号最高的空槽 | `hint.reqN.full` |
| PTW 请求端口 | 每周期 1 个 | 条目状态变化 | `ptw.req.ready` 握手 | 编号最高且未发送者优先 | `ptw.req.valid`、`ptw.req.bits` |
| 快速提示寄存器 | 16 位匹配向量 + 1 位有效 | `fast.resp.valid` 时锁存 | `fast.hint` 输出 | flush 清除有效 | `fast.hint` |

### 时序与状态

入口接受、发射与响应回收均相对 `control.clock` 的上升沿定义。入口写入在边沿生效，因此新接受条目最早在下一周期参与发射；发射选择、`ptw.req` 的 valid 与 payload、响应匹配、`refill`/`hint.resp`/`get_gpa` 与 hint 请求输出均为组合量，在输入稳定后同一周期可见。响应清除、入队与 flush 在同一时钟边沿按“flush 优先、其次响应清除、最后入队”的结果合成：flush 生效时全部有效位清零；否则被响应命中的条目清零；未被清除的条目录入本周期接受的新请求。快速提示是唯一带寄存的完成路径，`fast.resp.valid` 之后一拍给出 `fast.hint`。无公开状态机编码；`ptw.req` 采用常规 valid/ready 协议，`ptw.resp` 与 lookup 均为单向 valid。E-RTL-ISSUE、E-RTL-FLUSH。

```mermaid
flowchart LR
    TLB[TLB 侧]
    PTW[PTW 引擎]
    HINT[hint 消费者]
    FAST[快速路径]
    CTRL[控制与 CSR]
    subgraph DUT["PTWFilterEntry"]
        ACC[4 路接受与去重]
        TBL[16 条目表]
        ARB[单端口发射仲裁]
        MATCH[响应覆盖匹配]
        FH[快速提示寄存]
        ACC --> TBL
        TBL --> ARB
        MATCH --> TBL
        FH --> FH
    end
    TLB -->|lookup.req0..3| ACC
    ARB -->|ptw.req| PTW
    PTW -->|ptw.resp| MATCH
    PTW -->|fast.resp| FH
    TBL -->|hint.req0..2| HINT
    MATCH -->|hint.resp / refill / get_gpa| HINT
    FH -->|fast.hint| FAST
    CTRL -.->|flush / reset / cfg| ACC
    CTRL -.->|flush| TBL
    CTRL -.->|flush| FH
```

## 功能行为

### P-ACCEPT：四路查找请求接受、去重与条目分配

该行为决定哪些 TLB 查找请求进入 16 条目表，以及写入哪个条目。它是整条请求通路的入口过滤与资源分配阶段。

**激励条件**：`lookup.reqN.valid` 为高且其 `vpn`、`s2xlate`、`getGpa` 稳定；条目表当前有若干条目无效；同一周期可同时出现 1 至 4 路有效请求。

**处理过程**：每路请求独立判定四个条件：该路有效；没有编号更小且同 `vpn`、同 `s2xlate` 的请求在本周期有效（同键去重，编号小者负责分配，其余复用其索引且不再写入）；表中没有同 `vpn`、同 `s2xlate` 的驻留条目；所属 bank（请求 0 对应条目 0–3，请求 1 对应 4–7，请求 2 对应 8–11，请求 3 对应 12–15）存在无效条目；并且该请求不被同周期返回的 PTW 响应覆盖。满足时在该 bank 内选择编号最高的无效条目，写入 `vpn`、`s2xlate`、`getGpa` 并置有效位；不满足时不写入。`hint.reqN.id` 组合给出分配或复用的条目索引，`hint.reqN.full` 指示该 bank 已无空条目或该请求将被同周期响应直接满足。

**输出与状态结果**：条目表新增一条有效条目，其内容包括 VPN、S2 翻译模式与 getGpa；`hint.req0` 至 `hint.req2` 的 `id` 与 `full` 随之变化。lookup 侧没有 ready 或接受应答，未接受的请求不进入任何队列。

**时延与顺序**：接受判定与索引选择为组合逻辑，写入在 `control.clock` 上升沿生效；被接受条目最早下一周期可被发射。同周期 4 路请求因分属不同 bank 可并行分配；同键请求只产生一次写入。

**边界与恢复**：bank 内 4 条全部有效时该路请求被丢弃，`hint.reqN.full` 为高；同周期 PTW 响应覆盖某路请求时该路不分配，避免刚写入即被清除；`control.flush` 与接受同周期时有效位以 flush 为准清零，本次写入不保留；`control.reset` 期间有效位为 0，不产生写入效果。

**配置裁剪**：无参数、宏或条件编译分支；条目数固定为 16、每 bank 4 条，所有配置下行为一致。

**证据**：E-RTL-ALLOC、E-RTL-MATCH、E-RTL-CFG。完整位置见附录 C。

### P-ISSUE：单端口 PTW 请求发射与不重发

该行为把条目表内容调度到唯一的 PTW 请求端口，并保证同一驻留期内的条目不会被重复发射。

**激励条件**：至少一个条目有效且其已发送标记为 0；`ptw.req.ready` 可为高或低。

**处理过程**：对所有有效且未发送的条目形成发射候选向量，选择编号最高的候选作为本周期的 `ptw.req`，输出其 `vpn` 与 `s2xlate` 作为 `ptw.req.bits`。当 `ptw.req.valid` 与 `ptw.req.ready` 同时为高时，在时钟边沿把被选中条目的已发送标记置 1，从而在条目失效前不再重复发射。

**输出与状态结果**：`ptw.req.valid` 等于候选向量非空；`ptw.req.bits.vpn`、`ptw.req.bits.s2xlate` 取自被选中条目；被接受的条目已发送标记变为 1。

**时延与顺序**：选择为组合逻辑，握手在时钟边沿生效；每周期最多发射 1 个请求，允许 16 个条目在途。仲裁按条目编号从高到低，不是 FIFO 顺序；同一条目在失效或被新请求重写之前只发射一次。

**边界与恢复**：`ptw.req.ready` 为低时，valid 与 payload 由未变的条目内容组合产生并保持稳定，不丢失请求；`control.flush` 清空有效位后候选向量为空，valid 归零；已发送标记不在 flush 或复位以外被单独清零，仅在对应条目被新接受的请求重写时清除，因此 flush 后无效条目不会发射，后续新请求写入该条目时才会重新获得一次发射机会；响应清除与发射在同一周期可作用于同一条目，发射使用清除前的有效状态，该条目当拍仍可能被发出一次。

**配置裁剪**：无参数、宏或条件编译分支；PTW 请求端口固定为单端口。

**证据**：E-RTL-ISSUE。完整位置见附录 C。

### P-REFILL：PTW 响应覆盖匹配、条目回收与完成指示

该行为判定一条 PTW 响应覆盖哪些待处理请求，并将覆盖到的条目一次性回收。

**激励条件**：`ptw.resp.valid` 为高，携带 `s2xlate`、S1 页表项字段（tag、ASID、VMID、n、perm_g、level、addr_low、8 位 valididx）与 S2 页表项字段（tag、VMID、n、level）；`cfg.satp_asid`、`cfg.vsatp_asid`、`cfg.hgatp_vmid` 实时可用。

**处理过程**：对每个有效条目，先要求其 `s2xlate` 与响应的 `s2xlate` 相同，再按翻译模式选择匹配规则：无 S2（编码 0）时按 S1 页表项比较，要求条目 VPN 落在该页表项覆盖范围内，且响应 ASID 等于 `cfg.satp_asid` 或该页表项为全局；仅 S2（编码 2）时要求响应 VMID 等于 `cfg.hgatp_vmid` 并按 S2 页表项覆盖范围比较；S1+S2（编码 1）时同时使用 S1 与 S2 页表项字段，按两者中较细的页级组合覆盖范围。页级为 0、1、2 时分别比较 9、18、27 位 VPN 字段，并考虑页表项的 n 位与 S1 的 addr_low、valididx（页级 0 时按 VPN 低位选择有效子页）。所有命中条目的有效位在同一个时钟边沿清零。

**输出与状态结果**：`refill` 等于 `ptw.resp.valid` 与“任一有效条目命中”的与；`hint.resp.valid` 等于 `refill`；`hint.resp.bits.id` 为最高命中条目的索引；`hint.resp.bits.replay_all` 在命中条目数大于等于 2 时置位；`get_gpa` 等于 `ptw.resp.valid` 与最高命中条目 `getGpa` 标志的与。命中条目被清零，未命中条目保持。

**时延与顺序**：匹配为组合判定，回收在 `control.clock` 上升沿生效；模块不缓冲响应，`ptw.resp` 没有 ready，每个有效周期都被无条件消费一次；一条响应可在一个周期内回收多个条目。

**边界与恢复**：大页响应命中多个条目时全部清除并置 `replay_all`；命中集合为空时 `refill`、`hint.resp.valid`、`get_gpa` 均为 0 且无条目改变；同周期到达的同键 lookup 请求被该响应抑制而不分配；`control.flush` 与响应同周期时所有有效位仍清零，两者结果一致；响应清除与发射同周期时可能出现同一条目既被清除又被发射一次的竞争，见 OPEN-SEM-02。

**配置裁剪**：无参数或宏分支；ASID/VMID 直接取实时 `cfg.*` 输入，不锁存，匹配结果随 CSR 变化。

**证据**：E-RTL-MATCH、E-RTL-RESP、E-RTL-CFG。完整位置见附录 C。

### P-HINT：hint 请求与响应通道

该行为把条目分配与回收结果通过独立的 hint 通道暴露给外部消费者，使外部可以按相同索引维护辅助信息。

**激励条件**：同 P-ACCEPT 的 4 路 lookup 输入，以及 P-REFILL 的 `ptw.resp` 输入。

**处理过程**：对请求 0、1、2，组合输出该路请求的目标条目索引（可分配的最高空槽或复用的同键条目索引）和不可用指示（所属 bank 已满，或该请求将被同周期响应直接满足）。在回收时，输出最高命中条目索引，并在命中数大于等于 2 时置 `replay_all`。

**输出与状态结果**：`hint.req0` 至 `hint.req2` 的 `id`、`full` 与 `hint.resp` 的 `valid`、`id`、`replay_all`。该通道不改变条目表状态。

**时延与顺序**：`hint.reqN` 为组合输出，随 lookup 与条目状态同周期变化；`hint.resp` 与 `refill` 同周期。`hint.resp.bits.id` 与 `get_gpa` 都取最高命中索引，多命中时二者一致。

**边界与恢复**：第 3 路 lookup 没有对应的 hint 请求通道（仅暴露 0 至 2），因此该路请求的分配索引不通过 hint 请求端口输出；同键复用与“已驻留”情形下 `full` 仍可为低而 `id` 指向复用条目；flush 或复位后 `id` 随空闲条目状态变化，`full` 依据 bank 空位与响应覆盖关系组合产生，不保证为固定值。外部 hint 存储的具体契约不在本模块定义范围内。

**配置裁剪**：无参数或宏分支；hint 通道固定为 3 个请求通道与 1 个响应通道。

**证据**：E-RTL-HINT、E-RTL-ALLOC、E-RTL-RESP。完整位置见附录 C。

### P-FASTHINT：快速响应提示

该行为从快速响应输入生成滞后一拍的匹配提示，供快速路径判定是否需要重放。

**激励条件**：`fast.resp.valid` 为高，携带 `s2xlate`、`s1_entry_tag`、`s1_addr_low`、`s2_entry_tag`。

**处理过程**：当 `fast.resp.s2xlate` 为编码 2 时，用 `s2_entry_tag` 作为比对 VPN；否则用 `{s1_entry_tag, s1_addr_low}` 拼接作为比对 VPN。在 `fast.resp.valid` 的时钟边沿，对 16 个条目逐条比较有效位、`s2xlate` 与 VPN，把结果锁存为 16 位匹配向量；同时锁存“本次快速响应有效且无 flush”的有效标记。

**输出与状态结果**：下一周期 `fast.hint.valid` 等于有效标记、匹配向量非空与“无 flush”的与；`fast.hint.bits.id` 的 4 位分别是匹配向量按索引二进制位分组后的按位或（单一命中时等于该条目索引，多个命中时为索引位的组合，不再表示唯一索引）。

**时延与顺序**：固定寄存一拍；`fast.resp` 当拍不产生 `fast.hint`，下一拍才可见。

**边界与恢复**：`fast.resp.valid` 与 `control.flush` 同周期时有效标记被清为 0，下一拍不产生提示；无条目匹配时 `fast.hint.valid` 为 0；多命中时 `id` 为非唯一编码，需作为边界情形单独解释。

**配置裁剪**：无参数或宏分支；快速提示仅使用标签字段，不使用 `perm_g`、`level`、ASID、VMID 等信息。

**证据**：E-RTL-HINT、E-RTL-FAST。完整位置见附录 C。

### P-FLUSH：flush 与异步复位恢复

该行为定义全局清理事件对条目表、发射与完成输出的影响。

**激励条件**：`control.flush` 为高，或 `control.reset` 出现异步高有效脉冲。

**处理过程**：`control.flush` 在每个时钟边沿清空全部 16 个有效位，结果与同周期的响应清除相同，并优先于同周期的入队写入；它不清除数据载荷（VPN、S2 模式、getGpa），也不单独清除已发送标记。`control.reset` 为异步高有效，清除全部有效位、全部已发送标记、快速提示匹配向量与快速提示有效标记；数据载荷不赋复位值，仅在条目有效时才被使用。

**输出与状态结果**：flush 后 `ptw.req.valid` 为 0、`refill`/`hint.resp.valid` 为 0、`fast.hint.valid` 为 0；条目表为空，后续 lookup 从空表重新分配。复位期间同样不发射、不产生完成脉冲；复位释放时 `fast.hint.valid` 保持 0。

**时延与顺序**：flush 为同步清空，在时钟边沿生效；reset 为异步高有效，可在时钟边沿之外立即影响寄存器。同周期 flush 与入队竞争时 flush 胜出；同周期 flush 与响应清除结果一致。

**边界与恢复**：flush 期间到达的 lookup 与响应不产生持久效果；flush 释放后第一个周期起可接受新请求。复位未清除已发送标记时可能出现“有效位为 0、已发送为 1”的条目，但由于有效位为 0，不会发射；该条目被新请求重写时已发送标记被清除。复位期间 `hint.reqN.id` 与 `full` 仍由组合逻辑产生，不保证为 0。

**配置裁剪**：无参数或宏分支；复位极性与同步/异步属性固定，不可配置。

**证据**：E-RTL-FLUSH、E-RTL-ALLOC。完整位置见附录 C。

## 验证策略与 Testplan

### 验证策略

采用约束随机激励驱动 4 路 lookup，并用参考模型预测去重、分配索引、发射顺序、回收集合与完成指示；用断言检查单端口发射、payload 与条目一致、flush 优先级和复位输出；用覆盖收集 bank 满、同周期 4 路、同键去重、同周期响应覆盖、多命中回收与快速提示编码。由于未运行任何工具，所有属性与覆盖均为计划状态。

**优先级原则**

- `P0`：条目录入、发射与回收的数据一致性，以及 flush/复位导致的死锁或错误在途风险。
- `P1`：bank 满、同周期竞争、多命中与 hint/快速提示编码的边界风险。
- `P2`：hint 输出与内部索引的可观测性、编码覆盖与非关键组合覆盖。

### 验证架构与采样点

| 组件 | 责任 | 输入 / 输出 | 采样点或工件 |
| --- | --- | --- | --- |
| `stimulus` | 产生 4 路合法与边界 lookup、PTW ready、PTW 响应、快速响应、flush | `lookup.req0..3`、`ptw.req.ready`、`ptw.resp`、`fast.resp`、`control.flush` | 驱动前建立稳定 payload |
| `monitor` | 采集接受、发射、回收与完成事件 | `ptw.req`、`refill`、`hint.*`、`fast.hint` | 每个上升沿的握手与脉冲 |
| `checker` | 比较参考模型的条目集合、顺序与完成指示 | monitor / reference | 条目影子表与完成记录 |
| `formal harness` | 定义时钟、异步复位、输入假设与观察范围 | DUT / assumptions | 未编译；见 OPEN-FORMAL-01 |

### 功能分组

`<FG-API>`

- FC-INPUT-CONTRACT：lookup 无 ready 的稳定性、PTW 响应无 ready 的消费条件与 CSR 实时输入约束。

`<FG-CORE>`

- FC-BEHAVIOR：去重、bank 分配、响应覆盖匹配、多命中回收、hint 与快速提示的编码一致性。
- FC-ISSUE：单端口发射仲裁、payload 一致性与同一条目不重复发射。

`<FG-RECOVERY>`

- FC-RECOVERY：flush 与异步复位对有效位、已发送标记与完成输出的清理，及复位释放后的重新开始。

### Testplan

| 优先级 | FC | CK | Style | 关联行为 | 检查机制 | 激励 / 前置条件 | 可观察结果 | Coverage / 场景 | 关闭标准 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| P0 | `FC-INPUT-CONTRACT` | `CK-API-INPUT` | Assume | `P-ACCEPT` | Assertion | lookup 有效期间 payload 稳定；PTW 响应与 CSR 输入合法 | `lookup.reqN`、`ptw.resp`、`cfg.*` | `COV-NORMAL` / `CASE-NORMAL` | 假设在全部激励周期成立 |
| P0 | `FC-BEHAVIOR` | `CK-ACCEPT` | Seq | `P-ACCEPT` | Scoreboard | 4 路 lookup，含同键与不同键组合 | `hint.reqN.id`/`full` 与条目影子表 | `COV-NORMAL` / `CASE-NORMAL` | 每个接受周期分配索引与去重结果一致 |
| P0 | `FC-ISSUE` | `CK-ISSUE` | Seq | `P-ISSUE` | Assertion + scoreboard | 多个有效条目，ready 随机 | `ptw.req.valid`/`bits` 与已发送集合 | `COV-NORMAL` / `CASE-NORMAL` | 每周期至多一个请求、payload 匹配且不重复发射 |
| P0 | `FC-BEHAVIOR` | `CK-REFILL` | Seq | `P-REFILL` | Scoreboard | 单条响应命中单条目 | `refill`、`hint.resp`、`get_gpa` 与回收集合 | `COV-NORMAL` / `CASE-NORMAL` | 完成指示与回收条目符合参考模型 |
| P1 | `FC-BEHAVIOR` | `CK-SUPPRESS` | Seq | `P-ACCEPT` | Assertion + scoreboard | lookup 与覆盖它的 PTW 响应同周期 | 该路不分配、无新条目 | `COV-BOUNDARY` / `CASE-BOUNDARY` | 抑制生效且无重复条目 |
| P1 | `FC-BEHAVIOR` | `CK-COVER-BOUNDARY` | Cover | `P-ACCEPT`、`P-REFILL` | Coverage | bank 满、4 路并发、大页多命中 | `full`、`replay_all`、回收数量 | `COV-BOUNDARY` / `CASE-BOUNDARY` | 各边界分箱在检查通过后命中 |
| P1 | `FC-BEHAVIOR` | `CK-HINT` | Seq | `P-HINT` | Scoreboard | 分配复用、响应回收、多命中 | `hint.reqN.id`/`full`、`hint.resp` | `COV-HINT` / `CASE-NORMAL` | hint 索引与响应指示与参考模型一致 |
| P1 | `FC-BEHAVIOR` | `CK-FAST` | Seq | `P-FASTHINT` | Scoreboard | 快速响应命中 0、1、多个条目 | 下一拍 `fast.hint.valid`/`id` | `COV-HINT` / `CASE-BOUNDARY` | 一拍延迟与编码符合预测 |
| P0 | `FC-RECOVERY` | `CK-FLUSH` | Seq | `P-FLUSH` | Assertion + scoreboard | 任意在途条目下施加 flush 或 reset | `ptw.req.valid`、`refill`、`fast.hint` 与条目集合 | `COV-RECOVERY` / `CASE-RECOVERY` | 清空后无发射与完成脉冲，释放后可重新接受 |

### Coverage Summary

| Coverage ID | 目标行为 | 观察事件 | 重要取值 / 分箱 | 依赖 / 交叉 | 非法 / 忽略条件 | 有效性保护 | 关闭标准 | 状态 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `COV-NORMAL` | 正常接受、发射与回收 | 接受写入、`ptw.req` 握手、`refill` 脉冲 | 1 路/4 路 lookup，单命中响应 | 接受 x 发射 x 回收 | 复位期间事件不采样 | 参考模型与断言通过 | 三类事件均命中且检查通过 | Planned |
| `COV-BOUNDARY` | bank 满、并发与多命中 | `full` 为高、4 路同拍接受、`replay_all` 为高 | bank 满、4 路同键/异键、多命中 ≥2、同周期响应覆盖 | 满 x 并发 x 多命中 | 未知输入不采样 | 回收集合检查通过 | 各边界分箱命中 | Planned |
| `COV-RECOVERY` | flush 与复位恢复 | flush 周期、reset 脉冲后首个周期 | flush 在途、reset 释放 | 恢复类型 x 在途条目数 | 复位期间不采样完成 | 清空检查通过 | 两种恢复均命中 | Planned |
| `COV-HINT` | hint 与快速提示编码 | `hint.reqN`/`hint.resp`、`fast.hint` 采样 | 复用索引、多命中 OR 编码、单命中 | hint 请求 x 响应 x 快速提示 | flush 后一拍不采样 | 编码参考模型通过 | 单命中与多命中分箱命中 | Planned |

## 形式化属性契约

### 契约边界与执行条件

| 项目 | 约束或定义 | 依据 / 状态 |
| --- | --- | --- |
| 时钟与复位 | 单时钟上升沿；`control.reset` 异步高有效 | `E-RTL-FLUSH` |
| X 态与未知值 | 采样时 lookup/PTW/CSR 输入不含 X；复位期间不采样完成 | `OPEN-FORMAL-01` |
| 公平性与等待界限 | PTW 对已发射请求最终返回响应；无超时上界 | `OPEN-ENV-01` |
| Harness 边界 | 绑定 PTWFilterEntry 顶层，观察 `ptw.req`、`refill`、`hint.*`、`fast.hint` | `E-RTL-PORTS` |

### 属性实现状态

| CK | 类型 | 契约 | 当前实现 | 属性状态 | 签核状态 |
| --- | --- | --- | --- | --- | --- |
| `CK-API-INPUT` | Assume | lookup 有效期间 payload 稳定，PTW 响应与 CSR 合法 | 未实现 | Planned | OPEN |
| `CK-ACCEPT` | Assert | 接受集合与去重/分配规则一致 | 未实现 | Planned | OPEN |
| `CK-ISSUE` | Assert | 每周期至多一个发射，payload 属于被选中条目，未重复发射 | 未实现 | Planned | OPEN |
| `CK-REFILL` | Assert | 回收集合等于响应覆盖集合，完成指示与集合一致 | 未实现 | Planned | OPEN |
| `CK-SUPPRESS` | Assert | 同周期响应覆盖的 lookup 不产生新条目 | 未实现 | Planned | OPEN |
| `CK-COVER-BOUNDARY` | Cover | bank 满、4 路并发与多命中可达 | 未实现 | Planned | OPEN |
| `CK-HINT` | Assert | hint 索引与响应指示与条目状态一致 | 未实现 | Planned | OPEN |
| `CK-FAST` | Assert | 快速提示一拍延迟且编码符合匹配向量 | 未实现 | Planned | OPEN |
| `CK-FLUSH` | Assert | flush/reset 后无有效条目、无完成脉冲 | 未实现 | Planned | OPEN |

### Assume

`CK-API-INPUT`：`lookup.reqN` 在 `valid` 为高的整个采样周期内保持 `vpn`、`s2xlate`、`getGpa` 稳定；`ptw.resp` 与 `fast.resp` 仅在携带合法页表项字段时置 `valid`；`cfg.*` 在一次请求驻留期间保持系统约定的稳定语义。不约束 DUT 输出的正确性。

### Assert

`CK-ACCEPT`：接受集合满足“有效、无低编号同键、无同键驻留、bank 有空位、不被同周期响应覆盖”；写入索引为所属 bank 内最高空槽。`CK-ISSUE`：`ptw.req.valid` 至多对应一个候选，`bits` 等于该候选条目的 `vpn`/`s2xlate`，且同一驻留期不重复发射。`CK-REFILL`：被清条目恰为响应覆盖的条目，`refill` 与命中集合非空等价，`replay_all` 与命中数 ≥2 等价。`CK-SUPPRESS`：同周期响应覆盖某路 lookup 时该路条目数不增加。`CK-HINT`：hint 请求与响应的索引/指示与条目状态一致。`CK-FAST`：`fast.hint.valid` 在 `fast.resp.valid` 后一拍且无 flush 时等于匹配向量非空。`CK-FLUSH`：flush 或 reset 后全部有效位为 0，且无发射与完成脉冲。以上属性均未实现、未编译。

### Cover

`CK-COVER-BOUNDARY`：在检查通过的前提下分别到达 bank 全满、4 路并发接受、单响应多条目命中与同周期响应覆盖 lookup。采样事件为对应周期的接受/回收有效条件，不要求不存在的完成握手。

## Sign-off 与开放项

### 开放项

| ID | 缺口或问题 | 影响 | 关闭动作与所需证据 | 状态 |
| --- | --- | --- | --- | --- |
| `OPEN-VERIFY-01` | 未运行仿真、回归与覆盖率统计 | I/O、行为、验证 | 搭建 testbench 并运行定向/随机用例，保存通过报告 | Open |
| `OPEN-FORMAL-01` | 断言与 formal 属性均未编译、未证明 | 行为、验证 | 编译上述属性并给出证明或反例工件 | Open |
| `OPEN-ENV-01` | 已发射条目在失效前不再重发，模块无超时或重试机制 | 行为、验证 | 确认 PTW 对每个发射请求最终返回响应，或补充超时/重试设计 | Open |
| `OPEN-ENV-02` | lookup 无 ready，接受与否不回传生产者 | 行为、验证 | 确认 TLB 侧未接受请求可安全丢弃且 payload 在有效周期稳定 | Open |
| `OPEN-ENV-03` | ASID/VMID 实时参与匹配，跨地址空间切换时旧条目可能不再命中 | 行为、验证 | 明确 CSR 切换与在途请求的互斥/排空约定 | Open |
| `OPEN-SEM-01` | 第 3 路 lookup 无对应 hint 请求通道，外部 hint 存储契约未在本模块定义 | I/O、行为 | 结合上层集成确认 hint 通道用途与第 4 路处理方式 | Open |
| `OPEN-SEM-02` | 响应清除与发射同周期可对同一条目同时生效；多命中时 `fast.hint.id` 非唯一索引 | 行为、验证 | 确认系统层对同周期发射与快速提示多命中的处理语义 | Open |

### 签核状态

| 项目 | 状态 | 依据 |
| --- | --- | --- |
| I/O mapping | Pass | 附录 A / `E-RTL-PORTS` |
| Testplan | Review | 附录 D 的 FC/CK 追溯 |
| Formal / assertion | Unrun | `OPEN-FORMAL-01` |
| Regression / coverage | Unrun | `OPEN-VERIFY-01` |
| 当前文档状态 | Draft | `OPEN-VERIFY-01`、`OPEN-FORMAL-01` |

## 附录 A：I/O 定义与接口约束

| IO-ID | 正文逻辑接口 | 源字段 / 端口分组 | 定义位置 | 方向 / 位宽 | 配置状态 | 精确 RTL I/O | 协议 / 对端 | 证据 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `IO-000` | `control.clock` | 控制 | `inputs/PTWFilterEntry/PTWFilterEntry.sv:47` | `I/1` | Generated | `clock` | 单时钟 | `E-RTL-PORTS` |
| `IO-001` | `control.reset` | 控制 | `inputs/PTWFilterEntry/PTWFilterEntry.sv:48` | `I/1` | Generated | `reset` | 异步高有效复位 | `E-RTL-PORTS` |
| `IO-002` | `cfg.satp_asid` | 配置 | `inputs/PTWFilterEntry/PTWFilterEntry.sv:49` | `I/16` | Generated | `io_csr_satp_asid` | CSR 实时输入 | `E-RTL-PORTS` |
| `IO-003` | `cfg.vsatp_asid` | 配置 | `inputs/PTWFilterEntry/PTWFilterEntry.sv:50` | `I/16` | Generated | `io_csr_vsatp_asid` | CSR 实时输入 | `E-RTL-PORTS` |
| `IO-004` | `cfg.hgatp_vmid` | 配置 | `inputs/PTWFilterEntry/PTWFilterEntry.sv:51` | `I/16` | Generated | `io_csr_hgatp_vmid` | CSR 实时输入 | `E-RTL-PORTS` |
| `IO-005` | `lookup.req0` | lookup 请求 0 | `inputs/PTWFilterEntry/PTWFilterEntry.sv:52` | `I/1` | Generated | `io_tlb_req_0_valid` | 仅 valid，无 ready | `E-RTL-PORTS` |
| `IO-006` | `lookup.req0` | lookup 请求 0 | `inputs/PTWFilterEntry/PTWFilterEntry.sv:53` | `I/38` | Generated | `io_tlb_req_0_bits_vpn` | 仅 valid，无 ready | `E-RTL-PORTS` |
| `IO-007` | `lookup.req0` | lookup 请求 0 | `inputs/PTWFilterEntry/PTWFilterEntry.sv:54` | `I/2` | Generated | `io_tlb_req_0_bits_s2xlate` | 仅 valid，无 ready | `E-RTL-PORTS` |
| `IO-008` | `lookup.req0` | lookup 请求 0 | `inputs/PTWFilterEntry/PTWFilterEntry.sv:55` | `I/1` | Generated | `io_tlb_req_0_bits_getGpa` | 仅 valid，无 ready | `E-RTL-PORTS` |
| `IO-009` | `lookup.req1` | lookup 请求 1 | `inputs/PTWFilterEntry/PTWFilterEntry.sv:56` | `I/1` | Generated | `io_tlb_req_1_valid` | 仅 valid，无 ready | `E-RTL-PORTS` |
| `IO-010` | `lookup.req1` | lookup 请求 1 | `inputs/PTWFilterEntry/PTWFilterEntry.sv:57` | `I/38` | Generated | `io_tlb_req_1_bits_vpn` | 仅 valid，无 ready | `E-RTL-PORTS` |
| `IO-011` | `lookup.req1` | lookup 请求 1 | `inputs/PTWFilterEntry/PTWFilterEntry.sv:58` | `I/2` | Generated | `io_tlb_req_1_bits_s2xlate` | 仅 valid，无 ready | `E-RTL-PORTS` |
| `IO-012` | `lookup.req1` | lookup 请求 1 | `inputs/PTWFilterEntry/PTWFilterEntry.sv:59` | `I/1` | Generated | `io_tlb_req_1_bits_getGpa` | 仅 valid，无 ready | `E-RTL-PORTS` |
| `IO-013` | `lookup.req2` | lookup 请求 2 | `inputs/PTWFilterEntry/PTWFilterEntry.sv:60` | `I/1` | Generated | `io_tlb_req_2_valid` | 仅 valid，无 ready | `E-RTL-PORTS` |
| `IO-014` | `lookup.req2` | lookup 请求 2 | `inputs/PTWFilterEntry/PTWFilterEntry.sv:61` | `I/38` | Generated | `io_tlb_req_2_bits_vpn` | 仅 valid，无 ready | `E-RTL-PORTS` |
| `IO-015` | `lookup.req2` | lookup 请求 2 | `inputs/PTWFilterEntry/PTWFilterEntry.sv:62` | `I/2` | Generated | `io_tlb_req_2_bits_s2xlate` | 仅 valid，无 ready | `E-RTL-PORTS` |
| `IO-016` | `lookup.req2` | lookup 请求 2 | `inputs/PTWFilterEntry/PTWFilterEntry.sv:63` | `I/1` | Generated | `io_tlb_req_2_bits_getGpa` | 仅 valid，无 ready | `E-RTL-PORTS` |
| `IO-017` | `lookup.req3` | lookup 请求 3 | `inputs/PTWFilterEntry/PTWFilterEntry.sv:64` | `I/1` | Generated | `io_tlb_req_3_valid` | 仅 valid，无 ready | `E-RTL-PORTS` |
| `IO-018` | `lookup.req3` | lookup 请求 3 | `inputs/PTWFilterEntry/PTWFilterEntry.sv:65` | `I/38` | Generated | `io_tlb_req_3_bits_vpn` | 仅 valid，无 ready | `E-RTL-PORTS` |
| `IO-019` | `lookup.req3` | lookup 请求 3 | `inputs/PTWFilterEntry/PTWFilterEntry.sv:66` | `I/2` | Generated | `io_tlb_req_3_bits_s2xlate` | 仅 valid，无 ready | `E-RTL-PORTS` |
| `IO-020` | `lookup.req3` | lookup 请求 3 | `inputs/PTWFilterEntry/PTWFilterEntry.sv:67` | `I/1` | Generated | `io_tlb_req_3_bits_getGpa` | 仅 valid，无 ready | `E-RTL-PORTS` |
| `IO-021` | `ptw.req` | PTW 请求 | `inputs/PTWFilterEntry/PTWFilterEntry.sv:68` | `I/1` | Generated | `io_ptw_req_0_ready` | valid/ready 目标接受 | `E-RTL-PORTS` |
| `IO-022` | `ptw.req` | PTW 请求 | `inputs/PTWFilterEntry/PTWFilterEntry.sv:69` | `O/1` | Generated | `io_ptw_req_0_valid` | valid/ready 请求 | `E-RTL-PORTS` |
| `IO-023` | `ptw.req` | PTW 请求 | `inputs/PTWFilterEntry/PTWFilterEntry.sv:70` | `O/38` | Generated | `io_ptw_req_0_bits_vpn` | valid/ready 请求 | `E-RTL-PORTS` |
| `IO-024` | `ptw.req` | PTW 请求 | `inputs/PTWFilterEntry/PTWFilterEntry.sv:71` | `O/2` | Generated | `io_ptw_req_0_bits_s2xlate` | valid/ready 请求 | `E-RTL-PORTS` |
| `IO-025` | `ptw.resp` | PTW 响应 | `inputs/PTWFilterEntry/PTWFilterEntry.sv:72` | `I/1` | Generated | `io_ptw_resp_valid` | 仅 valid，无 ready | `E-RTL-PORTS` |
| `IO-026` | `ptw.resp` | PTW 响应 | `inputs/PTWFilterEntry/PTWFilterEntry.sv:73` | `I/2` | Generated | `io_ptw_resp_bits_s2xlate` | 仅 valid，无 ready | `E-RTL-PORTS` |
| `IO-027` | `ptw.resp` | PTW 响应 | `inputs/PTWFilterEntry/PTWFilterEntry.sv:74` | `I/35` | Generated | `io_ptw_resp_bits_s1_entry_tag` | 仅 valid，无 ready | `E-RTL-PORTS` |
| `IO-028` | `ptw.resp` | PTW 响应 | `inputs/PTWFilterEntry/PTWFilterEntry.sv:75` | `I/16` | Generated | `io_ptw_resp_bits_s1_entry_asid` | 仅 valid，无 ready | `E-RTL-PORTS` |
| `IO-029` | `ptw.resp` | PTW 响应 | `inputs/PTWFilterEntry/PTWFilterEntry.sv:76` | `I/14` | Generated | `io_ptw_resp_bits_s1_entry_vmid` | 仅 valid，无 ready | `E-RTL-PORTS` |
| `IO-030` | `ptw.resp` | PTW 响应 | `inputs/PTWFilterEntry/PTWFilterEntry.sv:77` | `I/1` | Generated | `io_ptw_resp_bits_s1_entry_n` | 仅 valid，无 ready | `E-RTL-PORTS` |
| `IO-031` | `ptw.resp` | PTW 响应 | `inputs/PTWFilterEntry/PTWFilterEntry.sv:78` | `I/1` | Generated | `io_ptw_resp_bits_s1_entry_perm_g` | 仅 valid，无 ready | `E-RTL-PORTS` |
| `IO-032` | `ptw.resp` | PTW 响应 | `inputs/PTWFilterEntry/PTWFilterEntry.sv:79` | `I/2` | Generated | `io_ptw_resp_bits_s1_entry_level` | 仅 valid，无 ready | `E-RTL-PORTS` |
| `IO-033` | `ptw.resp` | PTW 响应 | `inputs/PTWFilterEntry/PTWFilterEntry.sv:80` | `I/3` | Generated | `io_ptw_resp_bits_s1_addr_low` | 仅 valid，无 ready | `E-RTL-PORTS` |
| `IO-034` | `ptw.resp` | PTW 响应 | `inputs/PTWFilterEntry/PTWFilterEntry.sv:81` | `I/1` | Generated | `io_ptw_resp_bits_s1_valididx_0` | 仅 valid，无 ready | `E-RTL-PORTS` |
| `IO-035` | `ptw.resp` | PTW 响应 | `inputs/PTWFilterEntry/PTWFilterEntry.sv:82` | `I/1` | Generated | `io_ptw_resp_bits_s1_valididx_1` | 仅 valid，无 ready | `E-RTL-PORTS` |
| `IO-036` | `ptw.resp` | PTW 响应 | `inputs/PTWFilterEntry/PTWFilterEntry.sv:83` | `I/1` | Generated | `io_ptw_resp_bits_s1_valididx_2` | 仅 valid，无 ready | `E-RTL-PORTS` |
| `IO-037` | `ptw.resp` | PTW 响应 | `inputs/PTWFilterEntry/PTWFilterEntry.sv:84` | `I/1` | Generated | `io_ptw_resp_bits_s1_valididx_3` | 仅 valid，无 ready | `E-RTL-PORTS` |
| `IO-038` | `ptw.resp` | PTW 响应 | `inputs/PTWFilterEntry/PTWFilterEntry.sv:85` | `I/1` | Generated | `io_ptw_resp_bits_s1_valididx_4` | 仅 valid，无 ready | `E-RTL-PORTS` |
| `IO-039` | `ptw.resp` | PTW 响应 | `inputs/PTWFilterEntry/PTWFilterEntry.sv:86` | `I/1` | Generated | `io_ptw_resp_bits_s1_valididx_5` | 仅 valid，无 ready | `E-RTL-PORTS` |
| `IO-040` | `ptw.resp` | PTW 响应 | `inputs/PTWFilterEntry/PTWFilterEntry.sv:87` | `I/1` | Generated | `io_ptw_resp_bits_s1_valididx_6` | 仅 valid，无 ready | `E-RTL-PORTS` |
| `IO-041` | `ptw.resp` | PTW 响应 | `inputs/PTWFilterEntry/PTWFilterEntry.sv:88` | `I/1` | Generated | `io_ptw_resp_bits_s1_valididx_7` | 仅 valid，无 ready | `E-RTL-PORTS` |
| `IO-042` | `ptw.resp` | PTW 响应 | `inputs/PTWFilterEntry/PTWFilterEntry.sv:89` | `I/38` | Generated | `io_ptw_resp_bits_s2_entry_tag` | 仅 valid，无 ready | `E-RTL-PORTS` |
| `IO-043` | `ptw.resp` | PTW 响应 | `inputs/PTWFilterEntry/PTWFilterEntry.sv:90` | `I/14` | Generated | `io_ptw_resp_bits_s2_entry_vmid` | 仅 valid，无 ready | `E-RTL-PORTS` |
| `IO-044` | `ptw.resp` | PTW 响应 | `inputs/PTWFilterEntry/PTWFilterEntry.sv:91` | `I/1` | Generated | `io_ptw_resp_bits_s2_entry_n` | 仅 valid，无 ready | `E-RTL-PORTS` |
| `IO-045` | `ptw.resp` | PTW 响应 | `inputs/PTWFilterEntry/PTWFilterEntry.sv:92` | `I/2` | Generated | `io_ptw_resp_bits_s2_entry_level` | 仅 valid，无 ready | `E-RTL-PORTS` |
| `IO-046` | `hint.req0` | hint 请求 0 | `inputs/PTWFilterEntry/PTWFilterEntry.sv:93` | `O/4` | Generated | `io_hint_req_0_id` | 组合索引，无握手 | `E-RTL-PORTS` |
| `IO-047` | `hint.req0` | hint 请求 0 | `inputs/PTWFilterEntry/PTWFilterEntry.sv:94` | `O/1` | Generated | `io_hint_req_0_full` | 组合不可用指示 | `E-RTL-PORTS` |
| `IO-048` | `hint.req1` | hint 请求 1 | `inputs/PTWFilterEntry/PTWFilterEntry.sv:95` | `O/4` | Generated | `io_hint_req_1_id` | 组合索引，无握手 | `E-RTL-PORTS` |
| `IO-049` | `hint.req1` | hint 请求 1 | `inputs/PTWFilterEntry/PTWFilterEntry.sv:96` | `O/1` | Generated | `io_hint_req_1_full` | 组合不可用指示 | `E-RTL-PORTS` |
| `IO-050` | `hint.req2` | hint 请求 2 | `inputs/PTWFilterEntry/PTWFilterEntry.sv:97` | `O/4` | Generated | `io_hint_req_2_id` | 组合索引，无握手 | `E-RTL-PORTS` |
| `IO-051` | `hint.req2` | hint 请求 2 | `inputs/PTWFilterEntry/PTWFilterEntry.sv:98` | `O/1` | Generated | `io_hint_req_2_full` | 组合不可用指示 | `E-RTL-PORTS` |
| `IO-052` | `hint.resp` | hint 响应 | `inputs/PTWFilterEntry/PTWFilterEntry.sv:99` | `O/1` | Generated | `io_hint_resp_valid` | 与 refill 同周期 | `E-RTL-PORTS` |
| `IO-053` | `hint.resp` | hint 响应 | `inputs/PTWFilterEntry/PTWFilterEntry.sv:100` | `O/4` | Generated | `io_hint_resp_bits_id` | 最高命中索引 | `E-RTL-PORTS` |
| `IO-054` | `hint.resp` | hint 响应 | `inputs/PTWFilterEntry/PTWFilterEntry.sv:101` | `O/1` | Generated | `io_hint_resp_bits_replay_all` | 多命中指示 | `E-RTL-PORTS` |
| `IO-055` | `control.flush` | 控制 | `inputs/PTWFilterEntry/PTWFilterEntry.sv:102` | `I/1` | Generated | `io_flush` | 同步清空请求 | `E-RTL-PORTS` |
| `IO-056` | `refill` | 完成 | `inputs/PTWFilterEntry/PTWFilterEntry.sv:103` | `O/1` | Generated | `io_refill` | 响应回收脉冲 | `E-RTL-PORTS` |
| `IO-057` | `get_gpa` | 完成 | `inputs/PTWFilterEntry/PTWFilterEntry.sv:104` | `O/1` | Generated | `io_getGpa` | 最高命中条目 getGpa | `E-RTL-PORTS` |
| `IO-058` | `fast.resp` | 快速响应 | `inputs/PTWFilterEntry/PTWFilterEntry.sv:105` | `I/1` | Generated | `io_fastResp_valid` | 仅 valid，无 ready | `E-RTL-PORTS` |
| `IO-059` | `fast.resp` | 快速响应 | `inputs/PTWFilterEntry/PTWFilterEntry.sv:106` | `I/2` | Generated | `io_fastResp_bits_s2xlate` | 仅 valid，无 ready | `E-RTL-PORTS` |
| `IO-060` | `fast.resp` | 快速响应 | `inputs/PTWFilterEntry/PTWFilterEntry.sv:107` | `I/35` | Generated | `io_fastResp_bits_s1_entry_tag` | 仅 valid，无 ready | `E-RTL-PORTS` |
| `IO-061` | `fast.resp` | 快速响应 | `inputs/PTWFilterEntry/PTWFilterEntry.sv:108` | `I/3` | Generated | `io_fastResp_bits_s1_addr_low` | 仅 valid，无 ready | `E-RTL-PORTS` |
| `IO-062` | `fast.resp` | 快速响应 | `inputs/PTWFilterEntry/PTWFilterEntry.sv:109` | `I/38` | Generated | `io_fastResp_bits_s2_entry_tag` | 仅 valid，无 ready | `E-RTL-PORTS` |
| `IO-063` | `fast.hint` | 快速提示 | `inputs/PTWFilterEntry/PTWFilterEntry.sv:110` | `O/1` | Generated | `io_fastHint_valid` | 寄存一拍提示 | `E-RTL-PORTS` |
| `IO-064` | `fast.hint` | 快速提示 | `inputs/PTWFilterEntry/PTWFilterEntry.sv:111` | `O/4` | Generated | `io_fastHint_bits_id` | 匹配索引按位或 | `E-RTL-PORTS` |

端口表覆盖当前 RTL 的全部 65 个端口（49 输入、16 输出）。lookup 4 路请求各含 `valid`、`vpn[37:0]`、`s2xlate[1:0]`、`getGpa`，均无 ready；`ptw.req` 为单端口 valid/ready，`ptw.req.valid` 在未 ready 时保持且 payload 取自稳定条目；`ptw.resp` 与 `fast.resp` 无 ready，每个有效周期被无条件消费；`hint.req0` 至 `hint.req2` 为组合指示，`hint.resp` 与 `refill` 同周期；无 inout、无 unpacked 数组端口。

## 附录 B：参数、编码、状态与复位

### 参数与配置

| 参数 ID | 参数 / 派生常量 | 配置值 | 约束或裁剪 | 证据 |
| --- | --- | --- | --- | --- |
| `PARAM-01` | 条目总数 | `16` | RTL 内部常量，不可通过顶层参数覆盖 | `E-RTL-ALLOC` |
| `PARAM-02` | 每 bank 条目数 | `4` | 4 个 lookup 通道各自独占一个 bank | `E-RTL-ALLOC` |
| `PARAM-03` | VPN 宽度 | `38` | `lookup.reqN` 与 `ptw.req` 的 VPN 位宽 | `E-RTL-PORTS` |
| `PARAM-04` | S2 翻译模式宽度 | `2` | 取值为 0/1/2 时具有匹配语义 | `E-RTL-MATCH` |
| `PARAM-05` | 快速提示延迟 | `1` 拍 | 由寄存匹配向量引入，不可配置 | `E-RTL-FAST` |

### 编码、状态与复位

| 状态/编码 ID | 名称或编码 | 进入条件 | 退出条件 | reset 值 / 复位行为 | 证据 |
| --- | --- | --- | --- | --- | --- |
| `STATE-01` | `s2xlate` 编码 0：无 S2 翻译 | lookup/响应输入取 0 | 输入改变 | 输入数据无复位值 | `E-RTL-MATCH` |
| `STATE-02` | `s2xlate` 编码 1：S1+S2 翻译 | lookup/响应输入取 1 | 输入改变 | 输入数据无复位值 | `E-RTL-MATCH` |
| `STATE-03` | `s2xlate` 编码 2：仅 S2 翻译 | lookup/响应输入取 2 | 输入改变 | 输入数据无复位值 | `E-RTL-MATCH` |

以上 `s2xlate` 编码是外部协议公开编码，决定响应匹配时采用 S1、S2 或两者组合的页级覆盖规则。模块没有其他公开状态或状态机编码；条目的有效位与已发送标记属于内部资源生命周期，不作为对外状态输出。复位为异步高有效，清有效位、已发送标记与快速提示寄存器；数据载荷不赋复位值。

## 附录 C：范围、文档控制、证据与版本变更

### 范围与文档控制

| 项目 | 内容 |
| --- | --- |
| 使用模板版本 | v6.0.0 |
| DUT / 顶层模块 | `PTWFilterEntry` |
| Elaborated RTL 顶层 | `PTWFilterEntry` |
| 文档状态 | Draft |
| RTL/source 基线 | `XiangShan f82cf10a7a0685de7d2cb529bd0bd86fb166bf2e8f99109871250f13ab9eef92；manifest source_baseline f82cf10a7a0685de7d2cb529bd0bd86fb166bf2e8f99109871250f13ab9eef92` |
| 适用配置 | `Generic` |
| RTL 生成状态 | `provided` |
| RTL 证据 | `outputs/evidence/manifest.json；rtl_sha256 740dd28d91bde6b3393b85038b6e477c87717646b6664f6d1ead015dec100468；65 ports` |
| Mermaid 图形源码 | `1` |
| 生成日期 | `2026-12-10` |

| 范围或条件 | 裁定 | 理由 / 证据 |
| --- | --- | --- |
| DUT 边界 | `included：过滤、分配、发射、回收与提示接口` | `E-RTL-PORTS`、P-ACCEPT 至 P-FLUSH |
| 相关模块源码（支撑正文的） | `none` | 仅顶层 `inputs/PTWFilterEntry/PTWFilterEntry.sv` 提供全部行为证据，无独立依赖源文件 |
| 未覆盖验证 | `仿真、回归、断言编译、formal、覆盖率` | `OPEN-VERIFY-01`、`OPEN-FORMAL-01` |
| 特性门控 | `not applicable` | 无参数、宏或条件编译分支；单一配置 |

### 证据与版本变更

| Evidence ID | 类型 | 来源位置 | Commit / 配置 | 支持内容 |
| --- | --- | --- | --- | --- |
| `E-RTL-PORTS` | RTL/ports | `inputs/PTWFilterEntry/PTWFilterEntry.sv:46-112` | `e716c765/Generic` | 65 个端口的名称、方向与位宽 |
| `E-RTL-MATCH` | RTL | `inputs/PTWFilterEntry/PTWFilterEntry.sv:205-316` | `e716c765/Generic` | ASID/VMID/全局位与页级覆盖匹配规则 |
| `E-RTL-ALLOC` | RTL | `inputs/PTWFilterEntry/PTWFilterEntry.sv:1812-2284` | `e716c765/Generic` | 去重、bank 分配、满边界与入队优先级 |
| `E-RTL-ISSUE` | RTL | `inputs/PTWFilterEntry/PTWFilterEntry.sv:2300-2361` | `e716c765/Generic` | 最高编号优先的单端口发射仲裁 |
| `E-RTL-RESP` | RTL | `inputs/PTWFilterEntry/PTWFilterEntry.sv:1795-2439` | `e716c765/Generic` | 最高命中索引、refill 与 replay_all 计数 |
| `E-RTL-HINT` | RTL | `inputs/PTWFilterEntry/PTWFilterEntry.sv:3128-3133` | `e716c765/Generic` | hint 请求 id/full 组合输出 |
| `E-RTL-FAST` | RTL | `inputs/PTWFilterEntry/PTWFilterEntry.sv:2440-2663` | `e716c765/Generic` | 快速提示 VPN 构造、寄存匹配与 id 编码 |
| `E-RTL-FLUSH` | RTL | `inputs/PTWFilterEntry/PTWFilterEntry.sv:2511-3119` | `e716c765/Generic` | flush 优先级、异步复位与复位值 |
| `E-RTL-CFG` | RTL | `inputs/PTWFilterEntry/PTWFilterEntry.sv:205-316` | `e716c765/Generic` | ASID/VMID 实时比较，无锁存 |

| 版本变更 ID | 变更类型 | 本次变更 | 影响范围 | 依据 |
| --- | --- | --- | --- | --- |
| `CHANGE-01` | Initial | 初始中文设计与功能检测点文档 | 全部章节 | `E-RTL-*`、`OPEN-*` |

## 附录 D：CK 追溯矩阵

### 功能组与 FC

| FC | 所属 FG | 验证目标 | 关联行为 | Testplan 行 |
| --- | --- | --- | --- | --- |
| `FC-INPUT-CONTRACT` | `FG-API` | lookup 稳定性、响应与 CSR 输入合法性 | `P-ACCEPT` | 1 |
| `FC-BEHAVIOR` | `FG-CORE` | 去重、分配、回收、hint 与快速提示一致性 | `P-ACCEPT`、`P-REFILL`、`P-HINT`、`P-FASTHINT` | 2,4-8 |
| `FC-ISSUE` | `FG-CORE` | 单端口发射与不重发 | `P-ISSUE` | 3 |
| `FC-RECOVERY` | `FG-RECOVERY` | flush 与复位清空及恢复 | `P-FLUSH` | 9 |

### CK 追溯

| CK | FC | 检查目标 | Style | 属性状态 | Test Case | Coverage | 签核状态 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `CK-API-INPUT` | `FC-INPUT-CONTRACT` | 输入与响应稳定性 | Assume | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-ACCEPT` | `FC-BEHAVIOR` | 接受与分配一致 | Assert/Seq | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-ISSUE` | `FC-ISSUE` | 发射仲裁与不重发 | Assert/Seq | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-REFILL` | `FC-BEHAVIOR` | 回收集合与完成指示 | Assert/Seq | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-SUPPRESS` | `FC-BEHAVIOR` | 同周期响应抑制入队 | Assert/Seq | Planned | `CASE-BOUNDARY` | `COV-BOUNDARY` | OPEN |
| `CK-COVER-BOUNDARY` | `FC-BEHAVIOR` | 满、并发与多命中可达 | Cover | Planned | `CASE-BOUNDARY` | `COV-BOUNDARY` | OPEN |
| `CK-HINT` | `FC-BEHAVIOR` | hint 索引与指示一致 | Assert/Seq | Planned | `CASE-NORMAL` | `COV-HINT` | OPEN |
| `CK-FAST` | `FC-BEHAVIOR` | 一拍延迟与编码正确 | Assert/Seq | Planned | `CASE-BOUNDARY` | `COV-HINT` | OPEN |
| `CK-FLUSH` | `FC-RECOVERY` | 清空与恢复 | Assert/Seq | Planned | `CASE-RECOVERY` | `COV-RECOVERY` | OPEN |

## 附录 E：场景视角 Test Case

### CASE-NORMAL：接受、发射与单命中回收

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| TLB、DUT、PTW、hint 消费者 | 条目表为空或部分占用；`ptw.req.ready` 为高 | 2 路不同 VPN 的 lookup；随后对其中一条返回命中响应 | `ptw.req` 发射对应请求；`refill`、`hint.resp` 报告命中索引 | `FC-INPUT-CONTRACT`, `FC-BEHAVIOR`, `FC-ISSUE`, `CK-API-INPUT`, `CK-ACCEPT`, `CK-ISSUE`, `CK-REFILL`, `CK-HINT` |

**参与者与前置条件**：TLB 驱动 2 路合法 lookup，PTW 可接受请求；条目表初始为空。

1. 驱动 2 路不同 VPN 的 lookup，保持 payload 稳定。
2. 观察条目分配索引与 `ptw.req` 逐周期发射，`ptw.req.bits` 与条目内容一致。
3. 对其中一条返回合法 PTW 响应，观察 `refill`、`hint.resp.valid`、`get_gpa` 与对应条目失效。

**验收标准**：分配、发射与回收结果与参考模型一致；相关检查通过后计入 `COV-NORMAL`。

### CASE-BOUNDARY：bank 满、并发与多命中

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| TLB、DUT、PTW | 某 bank 已占满；另有同周期 4 路请求与大页响应 | 满 bank 的同路请求、4 路同拍请求、覆盖多个条目的响应 | 满 bank 的 `full` 为高且不入队；4 路并发各自分配；多命中置 `replay_all` | `FC-BEHAVIOR`, `CK-SUPPRESS`, `CK-COVER-BOUNDARY` |

**参与者与前置条件**：构造一个 bank 的 4 条全部有效；同周期驱动 4 路请求并施加覆盖多个条目的响应。

1. 施加满 bank 请求，检查 `hint.reqN.full` 为高且条目数不增加。
2. 施加 4 路不同键请求，检查四路分别写入各自 bank。
3. 施加同周期响应覆盖某路 lookup，检查该路不分配。

**验收标准**：`full`、`replay_all` 与回收数量符合参考模型；相关检查通过后计入 `COV-BOUNDARY`。

### CASE-RECOVERY：flush 与复位恢复

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| 控制环境、DUT、PTW | 存在多个在途条目，其中部分已发射 | `control.flush` 脉冲；随后 `control.reset` 脉冲 | 清空后无 `ptw.req.valid`、无 `refill`/`fast.hint`；释放后可从空表重新接受 | `FC-RECOVERY`, `CK-FLUSH` |

**参与者与前置条件**：先建立多个有效条目并发射部分请求，再分别施加 flush 与 reset。

1. 施加 `control.flush`，观察条目清空且完成脉冲为 0。
2. 施加 `control.reset`，观察有效位、已发送标记与快速提示清 0。
3. 复位释放后驱动新 lookup，观察重新分配与发射。

**验收标准**：清空后无发射与完成脉冲，释放后可重新工作；相关检查通过后计入 `COV-RECOVERY`。

<!-- rtl2spec: {"config": "Generic", "date": "2026-12-10", "generation_status": "provided", "module": "PTWFilterEntry", "rtl_sha256": "740dd28d91bde6b3393b85038b6e477c87717646b6664f6d1ead015dec100468", "source_baseline": "f82cf10a7a0685de7d2cb529bd0bd86fb166bf2e8f99109871250f13ab9eef92", "template_version": "v6.0.0"} -->
