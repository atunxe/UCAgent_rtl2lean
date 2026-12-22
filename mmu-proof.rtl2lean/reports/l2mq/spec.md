
# L2TlbMissQueue 设计与功能检测点文档

> 模板结构版本：v6.0.0

## 文档摘要

**模块职责**

L2TlbMissQueue 是二级 TLB 未命中请求的 40 项先进先出缓冲，位于 L2 TLB 未命中产生方与页表遍历请求消费方之间。它在入口按 ready/valid 接受未命中请求，在出口按 FIFO 顺序向消费方呈现，并在全局刷新条件下丢弃全部在队请求。模块不产生页表遍历响应，也不负责页表遍历本身。

**输入与生产者**

- `ingress`：由 L2 TLB 未命中产生方提供，携带请求虚拟页号、两阶段转换属性、请求来源与长延迟页表遍历标记。
- `recovery.global_flush`：由 sfence 与 CSR/特权级变更事件提供，用于取消当前全部在队请求。
- `control.clock`、`control.reset`：由时钟复位控制提供。

**输出与消费者**

- `egress`：由下游页表遍历请求消费方接收，按入队顺序取走请求。
- `egress.valid` / `ingress.ready`：由上下游握手逻辑消费，用于判断可接受与可出队。

**关键概念**

- **全局刷新**：任一刷新源有效即在同一时钟沿清空队列占用，不区分来源与在队内容。
- **顺序缓冲**：请求按接受顺序排列，只有队首可被消费方取走，不存在旁路。
- **入口接受与目标接受分离**：入口接受只取决于队列是否有空位，目标（下游）接受只取决于队首是否有效与下游是否就绪。

**关键延迟与容量**

- 典型时延：请求被接受后，若队列原先为空，则下一时钟周期即可在出口观察到有效；否则需等待前序请求被消费。
- 吞吐与容量：深度 40 项、每项 47 位；当既不空也不满时可同时接受一个请求并消费一个请求。

**验证范围**

覆盖入口接受与背压、FIFO 顺序与容量边界、同周期入出队、出口载荷映射、五种刷新源的取消行为与复位恢复。未运行仿真、综合、形式化与覆盖率统计，相关结论为静态阅读结论。

**开放项**

`OPEN-SEMANTICS-01`（出口 `isHptwReq` 与 `hptwId` 在写入时被固定为 0，字段意图无法从 RTL 判定）、`OPEN-ENV-01`（复位不清存储体，空队时出口载荷来自未初始化/历史存储）、`OPEN-ENV-02`（刷新拍仍可能完成入口/出口握手但不保留数据，依赖上游容忍）、`OPEN-TIMING-01`（存储读出按组合读建模，实际宏时序未确认）、`OPEN-FORMAL-01`（未运行任何动态或形式化验证）。

## 设计概览

### 职责与边界

DUT 只做“未命中请求排队与顺序转发”。入口侧由 `ingress` 的 ready/valid 完成接受；出口侧由 `egress` 的 valid/ready 完成目标接受；`recovery.global_flush` 只做全局取消；`control.reset` 只恢复队列占用。DUT 不解析 VPN 内容，不做地址翻译、优先级仲裁、合并或去重，也不产生响应通道；下游对请求的响应由系统其他路径返回，超出本模块边界。P-ENQ、P-STORE、P-DEQ、E-RTL-01。

### 事务模型

1. **产生**：未命中产生方在 `ingress.valid` 有效时给出完整请求载荷（VPN、s2xlate、source、isLLptw），并在被接受前保持稳定。
2. **接受**：当 `ingress.ready` 与 `ingress.valid` 同拍为高时，DUT 在时钟沿把请求写入队尾并推进占用；`ingress.ready` 只在队列未满时为高。未被接受时 DUT 不缓存载荷，产生方必须保持 `ingress.valid` 与载荷不变。
3. **处理**：请求按接受顺序保存在 40 项缓冲中，只有队首项可被读出；不存在旁路，也不存在乱序或优先级插入。
4. **完成**：`egress.valid` 表示队首有效；当 `egress.valid` 与 `egress.ready` 同拍为高时完成一次目标接受，队首被释放，下一项在下一周期成为队首。DUT 没有独立“响应”输出；请求的响应由下游消费方经其他路径返回给原请求方，不在本模块观察。
5. **取消与恢复**：`recovery.global_flush` 任一源有效时，在同一时钟沿把占用与读写位置整体清除，所有在队请求被取消；`control.reset` 优先级高于刷新与正常入出队，异步清除占用。刷新与复位都不逐项保留请求，也不支持部分取消或重放。P-FLUSH、P-RESET。

### 数据与控制通路

| 逻辑接口 | 生产者 / 消费者 | 方向 | 事务阶段 | 有效与背压约束 |
| --- | --- | --- | --- | --- |
| `ingress` | L2 TLB 未命中产生方 / DUT | 输入 | 产生、接受 | `valid` 与 `ready` 同拍为高才接受；`valid` 为高而 `ready` 为低时载荷必须保持 |
| `egress` | DUT / 页表遍历请求消费方 | 输出 | 完成（目标接受） | 仅当 `valid` 为高时载荷有效；`ready` 为低时队首保持并阻塞后续项 |
| `recovery.global_flush` | sfence / CSR / 特权级变更源 / DUT | 控制 | 取消 | 五个源按位或，任一拍有效即整体取消；不等待握手 |
| `control.clock` | 时钟控制 / DUT | 控制 | 全局 | 同步写入、占用更新均在该时钟沿发生 |
| `control.reset` | 复位控制 / DUT | 控制 | 恢复 | 异步有效，优先级最高；清除占用与读写位置 |

正常路径为 `ingress` 接受 → 40 项顺序缓冲 → `egress` 目标接受。控制路径为 `recovery.global_flush` 与 `control.reset` 对缓冲占用的清除。没有错误路径、无响应通道、无 bypass 路径。E-RTL-01、E-REL-491CEADAD8A9。

### 关键资源与冲突

| 资源 | 类型 / 容量 | 写入 / 产生 | 读取 / 消费 | 冲突 / 优先级 | 观测点 |
| --- | --- | --- | --- | --- | --- |
| 请求存储体 | `SRAM/Queue`，40 项 × 47 位 | 入口接受时写入队尾（`ingress.ready & ingress.valid`） | 每次读出队首供 `egress` 呈现 | 满时拒绝写入；同拍入出队时读写不同项，无同址竞争 | `ingress` / `egress` |
| 队首/队尾位置与占用标志 | 计数器/寄存器，6 位回绕 + 1 位满标志 | 接受、消费、刷新、复位 | 生成 `ingress.ready` 与 `egress.valid` | 优先级：复位 > 刷新 > 入出队 | `ingress.ready` / `egress.valid` |
| 全局刷新 | 组合或，无存储 | 五个刷新源 | 清除占用 | 覆盖同拍入出队的保留效果 | `recovery.global_flush` |

### 时序与状态

接受与消费均在 `control.clock` 上升沿生效。`ingress.ready`、`egress.valid` 由当前占用组合生成，因此同一拍内的握手判断使用时钟沿前的占用状态。向空队列接受一项后，`egress.valid` 在下一周期变高；出口载荷由存储体组合读出，故有效建立后同拍可得。`control.reset` 异步清占用，释放后 `ingress.ready` 为高、`egress.valid` 为低。刷新在当前沿清占用，下一周期起表现为空队。无公开协议状态编码；`valid/ready` 为单比特握手，不构成多值状态编码。P-CONCUR、P-FLUSH。

```mermaid
flowchart LR
    P[L2 TLB 未命中产生方]
    C[页表遍历请求消费方]
    R[刷新源: sfence / CSR / 特权级]
    subgraph DUT["DUT: L2TlbMissQueue"]
        IN[入口接受]
        CORE[40 项顺序缓冲]
        OUT[出口呈现]
        IN --> CORE --> OUT
    end
    P -->|ingress| IN
    OUT -->|egress| C
    R -.->|global_flush| CORE
```

## 功能行为

### P-ENQ：入口接受与背压

入口把合法未命中请求接收进队列；接受与否只由队列占用决定，不由下游是否就绪决定。

**激励条件**：`ingress.valid` 为高且载荷完整；队列未满，即 `ingress.ready` 为高。`recovery.global_flush` 与 `control.reset` 均无效。

**处理过程**：当 `ingress.ready` 与 `ingress.valid` 同拍为高时，DUT 在时钟沿把 VPN、s2xlate、source、isLLptw 连同固定低位写入队尾项，并把占用加一。

**输出与状态结果**：`ingress.ready` 在非满时为高；接受后新项成为队尾，若此前为空则同时成为队首，`egress.valid` 于下一周期为高。未被接受的请求不进入存储体。

**时延与顺序**：接受发生在单一时钟沿，当拍即可判断；从接受沿到出口可见的最短时延为一周期（空队情形）。

**边界与恢复**：满时 `ingress.ready` 为低，产生方必须保持 `valid` 与载荷；DUT 没有输入侧 skid buffer，因此不支持在未 ready 时丢弃或暂存载荷。刷新拍或复位有效时接受结果不保留，见 P-FLUSH、P-RESET。下游未就绪不阻止入口接受（只要未满）。

**配置裁剪**：无运行期配置或参数可关闭入口；深度与位宽为固定常量，`Generic` 标签不改变行为。

**证据**：E-REL-491CEADAD8A9、E-RTL-01、E-RTL-PREP。完整位置见附录 C。

### P-STORE：顺序存储与容量

队列按接受顺序保存请求，深度固定为 40 项，不合并、不去重、不插队。

**激励条件**：存在已接受的请求；队列占用在 0 到 40 项之间变化。

**处理过程**：写入位置随每次接受前进，读出位置随每次目标接受前进，两者都在到达第 40 项后回绕到第 0 项。占用标志区分“读写位置相同且空”和“读写位置相同且满”。

**输出与状态结果**：已接受请求按 FIFO 顺序排列；消费方只能看到队首。第 41 项在队满时无法进入，必须先消费一项才能继续接受。

**时延与顺序**：顺序严格保持，无乱序完成；新项在最坏情况下需等待前序 39 项全部被消费后才被呈现。

**边界与恢复**：39 项与 40 项为容量边界；第 40 项写入后队列为满，`ingress.ready` 拉低。刷新与复位清空占用但不擦除存储内容，残留内容不会被当作有效项，见 P-FLUSH、P-RESET。

**配置裁剪**：深度 40、项宽 47 位为生成常量，无参数可改；不存在按配置裁剪的分支。

**证据**：E-REL-491CEADAD8A9、E-REL-93CD52C2A22B、E-RTL-PREP。完整位置见附录 C。

### P-DEQ：出口呈现与载荷映射

DUT 把队首项呈现在 `egress` 上，并在下游就绪时释放队首。

**激励条件**：队列非空，`egress.valid` 为高；下游给出 `egress.ready`。`recovery.global_flush` 与 `control.reset` 无效。

**处理过程**：队首存储内容组合读出并映射到出口字段：VPN 取高位 38 位，s2xlate 取 2 位，source 取 2 位，isLLptw 取 1 位，isHptwReq 取 1 位，hptwId 取低 3 位。`egress.valid` 与 `egress.ready` 同拍为高时释放队首并推进读出位置。

**输出与状态结果**：出口载荷等于入队时写入值；其中 `isHptwReq` 恒为 0、`hptwId` 恒为 0，因为入队写入时这两处被固定接 0。目标接受后下一项在下一周期成为队首；未接受时队首与载荷保持不变。

**时延与顺序**：队首有效后载荷组合可得，无额外读延迟；每次目标接受释放一项，严格按入队顺序。

**边界与恢复**：空队时 `egress.valid` 为低，此时出口载荷来自未初始化或历史存储内容，不具意义，消费方必须忽略。刷新拍 `egress.valid` 仍按刷新前占用计算，可能完成一次握手但该项随即被取消，见 P-FLUSH。

**配置裁剪**：出口字段固定为 38/2/2/1/1/3 位，无参数化；`isHptwReq`、`hptwId` 的常量 0 行为在所有配置下相同（`OPEN-SEMANTICS-01`）。

**证据**：E-REL-491CEADAD8A9、E-REL-93CD52C2A22B、E-RTL-01、E-RTL-PREP。完整位置见附录 C。

### P-CONCUR：同周期入出队与空满边界

DUT 在非满非空时允许同一周期接受一项并消费一项，占用保持不变。

**激励条件**：`ingress.valid` 与 `egress.ready` 同拍为高，且队列既不空也不满。

**处理过程**：同拍写入队尾、读出队首并同时推进写位置与读位置；写地址与读地址在该情形下指向不同项。满时只允许消费（`ingress.ready` 为低），空时只允许接受（`egress.valid` 为低）。

**输出与状态结果**：每周期最多一进一出；占用不变时 `ingress.ready`、`egress.valid` 保持。满且下游就绪时，本拍不接受新项，下一拍才重新可接受。

**时延与顺序**：同时入出队不改变相对顺序；回绕发生在第 39 项到第 0 项的转换处，跨回绕仍保持 FIFO。

**边界与恢复**：满边界、空边界、仅一项、39 项与 40 项、回绕点为关键边界。刷新优先于同拍入出队的保留效果；复位优先于刷新。

**配置裁剪**：容量固定 40，故边界值固定；不存在可配置的 almost-full 或预留槽位。

**证据**：E-REL-491CEADAD8A9、E-RTL-PREP。完整位置见附录 C。

### P-FLUSH：全局刷新与事务取消

任一刷新源有效时，DUT 整体取消在队请求，并在下一周期表现为空队。

**激励条件**：`recovery.global_flush` 的五个源——sfence 有效、satp 变更、vsatp 变更、hgatp 变更、特权/虚拟化模式变更——任意一个为高。`control.reset` 无效。

**处理过程**：在时钟沿把读写位置与占用标志整体清零，不逐项判断、不保留部分请求、不产生重放。刷新与正常入出队同拍时，刷新结果覆盖保留效果。

**输出与状态结果**：刷新沿之后 `egress.valid` 为低、`ingress.ready` 为高。刷新拍内的 `ingress.ready`、`egress.valid` 不被刷新屏蔽，仍按刷新前占用计算，因此上游可能在刷新拍完成一次入口握手、下游可能完成一次出口握手，但这些请求不会保留，属于被取消事务。

**时延与顺序**：取消在单个时钟沿完成，无逐项排空；刷新后新请求从空队开始，与旧请求无顺序关系。

**边界与恢复**：刷新与满状态、空状态、同拍入出队、复位同拍均需覆盖；复位优先于刷新。刷新不擦除存储体，残留内容在空队时不得被消费。

**配置裁剪**：五个刷新源固定按位或，无屏蔽位或配置开关；`Generic` 配置下全部生效。

**证据**：E-RTL-02、E-REL-491CEADAD8A9、E-RTL-PREP。完整位置见附录 C。

### P-RESET：复位恢复

异步复位清除队列占用，使 DUT 回到可接受新请求的空状态。

**激励条件**：`control.reset` 有效；与刷新、入队、出队可同拍。

**处理过程**：复位异步清零读写位置与占用标志，不写存储体；复位期间存储内容保持不变。复位释放后从第 0 项开始写入。

**输出与状态结果**：复位有效期间与释放后 `egress.valid` 为低、`ingress.ready` 为高；首个接受请求写入第 0 项，并在下一周期成为队首。

**时延与顺序**：复位不依赖时钟沿即可清除占用；释放后第一拍即可接受，恢复时延为一拍。

**边界与恢复**：复位优先级最高，覆盖同拍刷新与入出队。存储体未复位，空队时出口载荷可能为未初始化值，消费方不得在 `egress.valid` 为低时使用载荷（`OPEN-ENV-01`）。

**配置裁剪**：复位为异步高有效；条件编译仅影响仿真初始化分支，不改变综合后的复位行为。

**证据**：E-REL-491CEADAD8A9、E-REL-93CD52C2A22B、E-RTL-PREP。完整位置见附录 C。

## 验证策略与 Testplan

### 验证策略

以参考模型（FIFO 影子队列）为主，对入口接受、出口目标接受、载荷与顺序做逐事务比对；对刷新与复位使用断言加参考模型检查取消完整性；对满、空、同拍与回绕使用定向激励加覆盖。未编写或运行任何属性与测试，本节只定义计划与观察点。

**优先级原则**

- `P0`：顺序错误、丢失/重复请求、刷新未取消、死锁或 ready/valid 违约。
- `P1`：满/空边界、同周期入出队、回绕、载荷字段固定 0 的可观测性。
- `P2`：随机载荷与背压时长分布等非关键覆盖。

### 验证架构与采样点

| 组件 | 责任 | 输入 / 输出 | 采样点或工件 |
| --- | --- | --- | --- |
| `stimulus` | 产生合法请求、满/空、同拍入出队与刷新/复位序列 | `ingress`、`recovery.global_flush`、`control.reset` | 每次驱动前后的接口值 |
| `monitor` | 采集入口接受、出口目标接受、刷新与复位事件 | `ingress`、`egress`、`recovery.global_flush` | 按 `clock` 上升沿采样 |
| `checker` | 与影子 FIFO 比对载荷与顺序，检查刷新后清空 | monitor 事件 / 参考模型 | 事务日志与断言结果 |
| `formal harness` | 约束 ready/valid 与载荷稳定，观察顺序与取消 | DUT / assumptions | 未编译（`OPEN-FORMAL-01`） |

### 功能分组

`<FG-API>`

- FC-INPUT-CONTRACT：入口与出口握手合法性、载荷在等待期间保持、空队载荷不被消费。

`<FG-CORE>`

- FC-BEHAVIOR：接受、存储、顺序与目标接受的一致性。
- FC-PAYLOAD：出口字段与入队载荷的逐位对应，含固定 0 字段。
- FC-CAPACITY：满/空、同周期入出队、40 项容量与回绕边界。

`<FG-RECOVERY>`

- FC-RECOVERY：五种刷新源的全局取消与复位恢复，含同拍优先级。

### Testplan

| 优先级 | FC | CK | Style | 关联行为 | 检查机制 | 激励 / 前置条件 | 可观察结果 | Coverage / 场景 | 关闭标准 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| P0 | `FC-INPUT-CONTRACT` | `CK-API-INPUT` | Assume | `P-ENQ` | Assertion | `ingress.valid` 为高且未 ready 时保持载荷稳定 | `ingress.ready`/`ingress.valid` 采样 | `COV-NORMAL` / `CASE-NORMAL` | 整个回归无载荷漂移违例 |
| P0 | `FC-BEHAVIOR` | `CK-ENQ-STORE` | Seq | `P-ENQ`, `P-STORE` | Scoreboard | 连续接受 1 至 40 个不同载荷请求 | 影子 FIFO 与队尾内容一致 | `COV-NORMAL` / `CASE-NORMAL` | 全部接受事务无丢失或改写 |
| P0 | `FC-BEHAVIOR` | `CK-FIFO-ORDER` | Seq | `P-STORE`, `P-CONCUR` | Scoreboard | 随机入队/出队混合流 | 出口顺序等于入队顺序 | `COV-NORMAL` / `CASE-NORMAL` | 所有出队项与影子模型逐项相等 |
| P1 | `FC-PAYLOAD` | `CK-EGRESS-PAYLOAD` | Seq | `P-DEQ` | Scoreboard | VPN 全 0/全 1、s2xlate 四值、source 四值、isLLptw 两值 | 出口字段逐位匹配，`isHptwReq`=0、`hptwId`=0 | `COV-PAYLOAD` / `CASE-PAYLOAD` | 各字段边界组合均匹配 |
| P1 | `FC-CAPACITY` | `CK-BOUNDARY` | Cover | `P-CONCUR`, `P-STORE` | Coverage | 填满 40 项、满时继续入队、空时出队、同拍入出队、回绕 | `ingress.ready`、`egress.valid` 与占用变化 | `COV-BOUNDARY` / `CASE-BOUNDARY` | 各边界分箱均命中且检查通过 |
| P0 | `FC-RECOVERY` | `CK-FLUSH` | Seq | `P-FLUSH` | Assertion + scoreboard | 五个刷新源分别单独与组合触发，含与入出队同拍 | 刷新后 `egress.valid`=0，无旧项再现 | `COV-RECOVERY` / `CASE-RECOVERY` | 每种刷新源与同拍组合均无残留项 |
| P1 | `FC-RECOVERY` | `CK-RESET` | Seq | `P-RESET` | Seq + assertion | 队列非空时施加复位，释放后入队 | 复位后 valid=0、ready=1，首项写第 0 项 | `COV-RECOVERY` / `CASE-RECOVERY` | 复位后首个事务顺序与载荷正确 |

### Coverage Summary

| Coverage ID | 目标行为 | 观察事件 | 重要取值 / 分箱 | 依赖 / 交叉 | 非法 / 忽略条件 | 有效性保护 | 关闭标准 | 状态 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `COV-NORMAL` | 正常接受、存储与顺序出队 | 入队接受沿与出口目标接受沿 | VPN 代表值、s2xlate/source 组合 | 入队载荷 × 出队顺序 | `egress.valid`=0 期间不采样载荷 | scoreboard 通过 | 至少 3 组不同载荷完整入出 | Planned |
| `COV-PAYLOAD` | 出口字段逐位映射 | 出口目标接受沿 | VPN 全 0/全 1、s2xlate 0-3、source 0-3、isLLptw 0/1 | 字段 × 取值 | 未知或空队载荷不采样 | scoreboard 通过 | 各字段边界均命中 | Planned |
| `COV-BOUNDARY` | 满/空/同拍/回绕 | 入队/出队握手沿与 ready/valid 等待条件 | 占用 0/1/39/40，满时等待，同拍入出，回绕 | 占用 × 同拍动作 | 刷新与复位拍不计入正常分箱 | 边界检查通过 | 各分箱命中且无首项丢失 | Planned |
| `COV-RECOVERY` | 刷新取消与复位恢复 | 刷新源有效沿、复位沿、恢复后首个接受 | 五种刷新源、单独/组合、同拍入出、复位 | 恢复类型 × 在途历史 | 复位有效期间不采样 | 恢复检查通过 | 每种源与组合均命中 | Planned |

## 形式化属性契约

### 契约边界与执行条件

| 项目 | 约束或定义 | 依据 / 状态 |
| --- | --- | --- |
| 时钟与复位 | 单时钟上升沿；`control.reset` 异步高有效，复位优先于刷新与入出队 | `E-REL-491CEADAD8A9` |
| X 态与未知值 | 空队时出口载荷可能为 X；只在 `egress.valid` 为高时约束载荷有效 | `OPEN-ENV-01` |
| 公平性与等待界限 | 无仲裁与公平性要求；满时入口等待时间取决于下游消费，不设最大等待界 | `E-REL-491CEADAD8A9` |
| Harness 边界 | 绑定 DUT 顶层，假设入口载荷在等待期间稳定，观察 `ingress.ready`、`egress.valid` 与出口载荷 | `E-RTL-01` |

### 属性实现状态

| CK | 类型 | 契约 | 当前实现 | 属性状态 | 签核状态 |
| --- | --- | --- | --- | --- | --- |
| `CK-API-INPUT` | Assume | valid 未 ready 时载荷保持 | 未实现 | Planned | OPEN |
| `CK-ENQ-STORE` | Assert | 接受项按序进入且不丢失 | 未实现 | Planned | OPEN |
| `CK-FIFO-ORDER` | Assert | 出口顺序等于入队顺序 | 未实现 | Planned | OPEN |
| `CK-EGRESS-PAYLOAD` | Assert | 出口字段等于该次入队载荷，固定 0 字段保持 0 | 未实现 | Planned | OPEN |
| `CK-BOUNDARY` | Cover | 满/空/同拍/回绕可达 | 未实现 | Planned | OPEN |
| `CK-FLUSH` | Assert | 刷新后无旧项可被消费 | 未实现 | Planned | OPEN |
| `CK-RESET` | Assert | 复位后为空且可接受 | 未实现 | Planned | OPEN |

### Assume

`CK-API-INPUT`：在 `ingress.valid` 为高且 `ingress.ready` 为低期间，VPN、s2xlate、source、isLLptw 保持不变；`egress.ready` 与 `egress.valid` 在采样沿为确定值；空队时不约束出口载荷，但也不同意消费。五个刷新源与复位为环境自由输入，不假设不会同拍。

### Assert

`CK-ENQ-STORE`：每个 `ingress.ready & ingress.valid` 对应的请求在后续第 N 次目标接受时按序出现且只出现一次。`CK-FIFO-ORDER`：目标接受序列与入口接受序列在去除刷新取消项后同序。`CK-EGRESS-PAYLOAD`：目标接受时出口 VPN/s2xlate/source/isLLptw 等于对应入队值，`isHptwReq` 与 `hptwId` 恒为 0。`CK-FLUSH`：`recovery.global_flush` 有效的沿之后，刷新前在队项不再出现在出口。`CK-RESET`：`control.reset` 有效后 `egress.valid` 为低，释放后接受的首项按空队语义出现在出口。属性均未实现或编译。

### Cover

`CK-BOUNDARY`：在检查通过前提下分别到达满（40 项）、空、同拍入出队、读写位置回绕，以及满时 `ingress.valid` 持续等待。等待分箱按 `ingress.valid & ~ingress.ready` 采样，空分箱按 `~egress.valid` 采样，不要求不存在的完成握手。尚无覆盖结果。

## Sign-off 与开放项

### 开放项

| ID | 缺口或问题 | 影响 | 关闭动作与所需证据 | 状态 |
| --- | --- | --- | --- | --- |
| `OPEN-SEMANTICS-01` | 入队时 `isHptwReq` 与 `hptwId` 固定写 0，出口恒为 0；字段设计意图与下游是否依赖无法从 RTL 判定 | 行为/载荷 | 结合上游 Chisel 源或系统协议确认字段用途，或明确其恒 0 约定 | Open |
| `OPEN-ENV-01` | 复位与刷新不清存储体，空队时出口载荷来自未初始化或历史数据；仿真中可能为 X | I/O 观测 | 约定消费方仅在 `egress.valid` 为高时使用载荷，并在验证中屏蔽空队载荷 | Open |
| `OPEN-ENV-02` | 刷新拍 `ingress.ready`、`egress.valid` 未被屏蔽，可能完成握手但数据被取消；上游是否容忍未由 RTL 证明 | 行为/恢复 | 获取上游接口约定或在验证中覆盖刷新同拍握手 | Open |
| `OPEN-TIMING-01` | 存储读取按组合读建模（`R0_en` 被忽略），实际 SRAM 宏与读延迟未确认 | 时序 | 结合综合/存储宏替换结果确认读时序 | Open |
| `OPEN-FORMAL-01` | 未运行仿真、综合、回归、断言编译、formal 或 coverage | 验证 | 建立验证环境并保存工件 | Open |

### 签核状态

| 项目 | 状态 | 依据 |
| --- | --- | --- |
| I/O mapping | Pass | `E-RTL-PORTS` |
| Testplan | Review | `FC-*` / `CK-*` 追溯 |
| Formal / assertion | Unrun | `OPEN-FORMAL-01` |
| Regression / coverage | Unrun | `OPEN-FORMAL-01` |
| 当前文档状态 | Draft | `OPEN-FORMAL-01` |

## 附录 A：I/O 定义与接口约束

| IO-ID | 正文逻辑接口 | 源字段 / 端口分组 | 定义位置 | 方向 / 位宽 | 配置状态 | 精确 RTL I/O | 协议 / 对端 | 证据 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `IO-000` | `control.clock` | 时钟 | `inputs/L2TlbMissQueue/L2TlbMissQueue.sv:3` | `I/1` | Generated | `clock` | 时钟输入，上升沿采样 | `E-RTL-PORTS` |
| `IO-001` | `control.reset` | 复位 | `inputs/L2TlbMissQueue/L2TlbMissQueue.sv:4` | `I/1` | Generated | `reset` | 异步高有效复位 | `E-RTL-PORTS` |
| `IO-002` | `recovery.global_flush` | 刷新源 / sfence | `inputs/L2TlbMissQueue/L2TlbMissQueue.sv:5` | `I/1` | Generated | `io_sfence_valid` | sfence 事件，单比特电平 | `E-RTL-PORTS` |
| `IO-003` | `recovery.global_flush` | 刷新源 / satp | `inputs/L2TlbMissQueue/L2TlbMissQueue.sv:6` | `I/1` | Generated | `io_csr_satp_changed` | satp 变更事件 | `E-RTL-PORTS` |
| `IO-004` | `recovery.global_flush` | 刷新源 / vsatp | `inputs/L2TlbMissQueue/L2TlbMissQueue.sv:7` | `I/1` | Generated | `io_csr_vsatp_changed` | vsatp 变更事件 | `E-RTL-PORTS` |
| `IO-005` | `recovery.global_flush` | 刷新源 / hgatp | `inputs/L2TlbMissQueue/L2TlbMissQueue.sv:8` | `I/1` | Generated | `io_csr_hgatp_changed` | hgatp 变更事件 | `E-RTL-PORTS` |
| `IO-006` | `recovery.global_flush` | 刷新源 / priv_virt | `inputs/L2TlbMissQueue/L2TlbMissQueue.sv:9` | `I/1` | Generated | `io_csr_priv_virt_changed` | 特权/虚拟化模式变更事件 | `E-RTL-PORTS` |
| `IO-007` | `ingress` | 入口握手 / ready | `inputs/L2TlbMissQueue/L2TlbMissQueue.sv:10` | `O/1` | Generated | `io_in_ready` | 入口 ready，非满为高 | `E-RTL-PORTS` |
| `IO-008` | `ingress` | 入口握手 / valid | `inputs/L2TlbMissQueue/L2TlbMissQueue.sv:11` | `I/1` | Generated | `io_in_valid` | 入口 valid，未 ready 时保持 | `E-RTL-PORTS` |
| `IO-009` | `ingress` | 入口载荷 / vpn | `inputs/L2TlbMissQueue/L2TlbMissQueue.sv:12` | `I/38` | Generated | `io_in_bits_req_info_vpn` | 请求虚拟页号 | `E-RTL-PORTS` |
| `IO-010` | `ingress` | 入口载荷 / s2xlate | `inputs/L2TlbMissQueue/L2TlbMissQueue.sv:13` | `I/2` | Generated | `io_in_bits_req_info_s2xlate` | 两阶段转换属性 | `E-RTL-PORTS` |
| `IO-011` | `ingress` | 入口载荷 / source | `inputs/L2TlbMissQueue/L2TlbMissQueue.sv:14` | `I/2` | Generated | `io_in_bits_req_info_source` | 请求来源编码 | `E-RTL-PORTS` |
| `IO-012` | `ingress` | 入口载荷 / isLLptw | `inputs/L2TlbMissQueue/L2TlbMissQueue.sv:15` | `I/1` | Generated | `io_in_bits_isLLptw` | 长延迟页表遍历标记 | `E-RTL-PORTS` |
| `IO-013` | `egress` | 出口握手 / ready | `inputs/L2TlbMissQueue/L2TlbMissQueue.sv:16` | `I/1` | Generated | `io_out_ready` | 下游 ready，低时阻塞队首 | `E-RTL-PORTS` |
| `IO-014` | `egress` | 出口握手 / valid | `inputs/L2TlbMissQueue/L2TlbMissQueue.sv:17` | `O/1` | Generated | `io_out_valid` | 出口 valid，非空为高 | `E-RTL-PORTS` |
| `IO-015` | `egress` | 出口载荷 / vpn | `inputs/L2TlbMissQueue/L2TlbMissQueue.sv:18` | `O/38` | Generated | `io_out_bits_req_info_vpn` | 回声请求虚拟页号 | `E-RTL-PORTS` |
| `IO-016` | `egress` | 出口载荷 / s2xlate | `inputs/L2TlbMissQueue/L2TlbMissQueue.sv:19` | `O/2` | Generated | `io_out_bits_req_info_s2xlate` | 回声两阶段转换属性 | `E-RTL-PORTS` |
| `IO-017` | `egress` | 出口载荷 / source | `inputs/L2TlbMissQueue/L2TlbMissQueue.sv:20` | `O/2` | Generated | `io_out_bits_req_info_source` | 回声请求来源编码 | `E-RTL-PORTS` |
| `IO-018` | `egress` | 出口载荷 / isHptwReq | `inputs/L2TlbMissQueue/L2TlbMissQueue.sv:21` | `O/1` | Generated | `io_out_bits_isHptwReq` | 恒 0（写入固定 0） | `E-RTL-PORTS` |
| `IO-019` | `egress` | 出口载荷 / isLLptw | `inputs/L2TlbMissQueue/L2TlbMissQueue.sv:22` | `O/1` | Generated | `io_out_bits_isLLptw` | 回声长延迟页表遍历标记 | `E-RTL-PORTS` |
| `IO-020` | `egress` | 出口载荷 / hptwId | `inputs/L2TlbMissQueue/L2TlbMissQueue.sv:23` | `O/3` | Generated | `io_out_bits_hptwId` | 恒 0（写入固定 0） | `E-RTL-PORTS` |

端口表覆盖当前 RTL 全部 21 个端口：13 个输入、8 个输出，无 inout，无 unpacked 数组。入口接受条件为 `ingress.ready & ingress.valid`；出口目标接受条件为 `egress.valid & egress.ready`。入口在未接受时无内部缓存，载荷保持由产生方负责；出口在未接受时队首与载荷保持。`egress.valid` 为低时载荷无效，不得消费。

## 附录 B：参数、编码、状态与复位

### 参数与配置

| 参数 ID | 参数 / 派生常量 | 配置值 | 约束或裁剪 | 证据 |
| --- | --- | --- | --- | --- |
| `PARAM-01` | 队列深度 | `40` | 固定常量，不是可覆盖参数 | `E-REL-93CD52C2A22B` |
| `PARAM-02` | 存储项宽 | `47` | 固定常量，由字段总宽决定 | `E-REL-491CEADAD8A9` |
| `PARAM-03` | 位置计数器宽度 | `6` | 固定常量，回绕值 39 | `E-REL-491CEADAD8A9` |
| `PARAM-04` | 入口 VPN 宽度 | `38` | 固定端口宽度 | `E-RTL-PORTS` |
| `PARAM-05` | s2xlate/source 宽度 | `2` / `2` | 固定端口宽度 | `E-RTL-PORTS` |
| `PARAM-06` | hptwId 宽度 | `3` | 固定端口宽度，写入固定 0 | `E-RTL-PORTS` |

### 编码、状态与复位

| 状态/编码 ID | 名称或编码 | 进入条件 | 退出条件 | reset 值 / 复位行为 | 证据 |
| --- | --- | --- | --- | --- | --- |
| `STATE-01` | 空（`egress.valid`=0） | 复位后、刷新后或最后一项被消费 | 接受一项后下一周期退出 | 异步复位后为空 | `E-REL-491CEADAD8A9` |
| `STATE-02` | 满（`ingress.ready`=0） | 已存入 40 项 | 消费一项后退出 | 异步复位后为非满 | `E-REL-491CEADAD8A9` |

表中只列出可由公开握手观察的空/满状态；DUT 没有其他公开状态或协议编码。内部读写位置与占用标志不构成对外编码。

## 附录 C：范围、文档控制、证据与版本变更

### 范围与文档控制

| 项目 | 内容 |
| --- | --- |
| 使用模板版本 | v6.0.0 |
| DUT / 顶层模块 | `L2TlbMissQueue` |
| Elaborated RTL 顶层 | `L2TlbMissQueue` |
| 文档状态 | Draft |
| RTL/source 基线 | `ef5ea110274f5ca0c711166ee8af71d98a8746476bbf1ce7505ab8cc25b39a10` / `ef5ea110274f5ca0c711166ee8af71d98a8746476bbf1ce7505ab8cc25b39a10` |
| 适用配置 | `Generic` |
| RTL 生成状态 | `provided` |
| RTL 证据 | `outputs/evidence/manifest.json`，`rtl_sha256=45e06483e64375e7afb45778c0d55178b209c2e2bfc2c8f0ca04572ef8fd968d`，21 ports |
| Mermaid 图形源码 | `1` |
| 生成日期 | `2026-12-10` |

| 范围或条件 | 裁定 | 理由 / 证据 |
| --- | --- | --- |
| DUT 边界 | `included`：L2TlbMissQueue 及其 40×47 队列 | 顶层仅例化队列，见 `E-RTL-01` |
| 相关模块源码（支撑正文的） | `Queue40_L2TlbMQBundle.sv`、`ram_40x47.sv` | `E-REL-491CEADAD8A9`、`E-REL-93CD52C2A22B` |
| 未覆盖验证 | 仿真、综合、回归、断言编译、formal、coverage | `OPEN-FORMAL-01` |
| 特性门控 | `not applicable` | 无参数、无运行期配置开关 |

### 证据与版本变更

| Evidence ID | 类型 | 来源位置 | Commit / 配置 | 支持内容 |
| --- | --- | --- | --- | --- |
| `E-RTL-01` | RTL/ports | `inputs/L2TlbMissQueue/L2TlbMissQueue.sv:1-47` | `e716c7658/Generic` | 21 个端口、队列例化与 flush 连接 |
| `E-RTL-02` | RTL | `inputs/L2TlbMissQueue/L2TlbMissQueue.sv:43-45` | `e716c7658/Generic` | 五个刷新源按位或 |
| `E-RTL-03` | Captured RTL | `outputs/evidence/L2TlbMissQueue.sv:1-47` | `e716c7658/Generic` | 与输入字节一致的捕获副本 |
| `E-RTL-PREP` | Preprocessed RTL | `outputs/evidence/L2TlbMissQueue.preprocessed.sv:1-285` | `Generic` / `sha256=fd70e18d459ae5f87ff15ac3dabfafa609d668c30eddaa49b8c159d4a7495a4a` | 宏展开后的唯一编译单元视图，支撑赋值事实提取 |
| `E-RTL-PORTS` | RTL/ports | `outputs/evidence/ports.csv:1-22` | `e716c7658/Generic` | 21 端口的精确方向与位宽 |
| `E-RTL-MANIFEST` | Manifest | `outputs/evidence/manifest.json:1-72` | `e716c7658/Generic` | 输入摘要、编译配置与端口计数 |
| `E-REL-491CEADAD8A9` | Related source | `inputs/L2TlbMissQueue/Queue40_L2TlbMQBundle.sv:1-145` | `Generic` / `sha256=5dfd6d1d64cbfa46efcdaf073dfcdc430759c302182f791563c9a0ee0651ad66` | 空/满判定、入出队条件、复位与刷新优先级、存储例化与载荷映射 |
| `E-REL-93CD52C2A22B` | Related source | `inputs/L2TlbMissQueue/ram_40x47.sv:1-92` | `Generic` / `sha256=d6319ce48d3ec5ed5dac3daa1efedcca47dae75cba2f3ff601a5ed0fee873875` | 40×47 存储体、写使能与组合读 |

| 版本变更 ID | 变更类型 | 本次变更 | 影响范围 | 依据 |
| --- | --- | --- | --- | --- |
| `CHANGE-01` | Initial | 初始文档，覆盖 6 个行为与 7 个检查项 | 全部章节 | `E-RTL-01` / `E-REL-491CEADAD8A9` / `OPEN-FORMAL-01` |

## 附录 D：CK 追溯矩阵

### 功能组与 FC

| FC | 所属 FG | 验证目标 | 关联行为 | Testplan 行 |
| --- | --- | --- | --- | --- |
| `FC-INPUT-CONTRACT` | `FG-API` | 握手合法与等待期间载荷稳定 | `P-ENQ` | 1 |
| `FC-BEHAVIOR` | `FG-CORE` | 接受、存储、顺序与目标接受一致 | `P-ENQ`, `P-STORE`, `P-CONCUR` | 2,3 |
| `FC-PAYLOAD` | `FG-CORE` | 出口字段与入队载荷逐位一致 | `P-DEQ` | 4 |
| `FC-CAPACITY` | `FG-CORE` | 满/空/同拍/回绕边界 | `P-STORE`, `P-CONCUR` | 5 |
| `FC-RECOVERY` | `FG-RECOVERY` | 刷新全局取消与复位恢复 | `P-FLUSH`, `P-RESET` | 6,7 |

### CK 追溯

| CK | FC | 检查目标 | Style | 属性状态 | Test Case | Coverage | 签核状态 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `CK-API-INPUT` | `FC-INPUT-CONTRACT` | 等待期间载荷保持 | Assume | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-ENQ-STORE` | `FC-BEHAVIOR` | 接受项按序进入且不丢失 | Assert/Seq | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-FIFO-ORDER` | `FC-BEHAVIOR` | 出口顺序等于入队顺序 | Assert/Seq | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-EGRESS-PAYLOAD` | `FC-PAYLOAD` | 出口字段逐位匹配，固定 0 字段保持 0 | Assert/Seq | Planned | `CASE-PAYLOAD` | `COV-PAYLOAD` | OPEN |
| `CK-BOUNDARY` | `FC-CAPACITY` | 满/空/同拍/回绕可达 | Cover | Planned | `CASE-BOUNDARY` | `COV-BOUNDARY` | OPEN |
| `CK-FLUSH` | `FC-RECOVERY` | 刷新后无旧项可被消费 | Assert/Seq | Planned | `CASE-RECOVERY` | `COV-RECOVERY` | OPEN |
| `CK-RESET` | `FC-RECOVERY` | 复位后为空且可接受 | Assert/Seq | Planned | `CASE-RECOVERY` | `COV-RECOVERY` | OPEN |

## 附录 E：场景视角 Test Case

### CASE-NORMAL：入队后顺序出队

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| L2 TLB 未命中产生方、DUT、页表遍历请求消费方 | 复位释放后空队 | 连续 3 个不同载荷请求，下游就绪 | 出口按相同顺序给出相同载荷 | `FC-INPUT-CONTRACT`, `FC-BEHAVIOR`, `CK-API-INPUT`, `CK-ENQ-STORE`, `CK-FIFO-ORDER` |

**参与者与前置条件**：空队、下游 `egress.ready` 为高；产生方给出三个不同 VPN 与不同 s2xlate/source 组合。

1. 依次在 `ingress.valid` 为高时给出请求，观察每次 `ingress.ready` 为高。
2. 保持下游就绪，观察 `egress.valid` 与载荷。
3. 逐项比对出口载荷与入队顺序。

**验收标准**：三次出口载荷与入队内容逐位相等且顺序一致；引用 P-ENQ、P-STORE、P-DEQ、CK-API-INPUT、CK-ENQ-STORE、CK-FIFO-ORDER、COV-NORMAL。

### CASE-PAYLOAD：载荷字段边界

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| 产生方、DUT、消费方 | 空队 | VPN 全 0 与全 1、s2xlate 四值、source 四值、isLLptw 两值 | 出口对应字段一致，`isHptwReq`=0、`hptwId`=0 | `FC-PAYLOAD`, `CK-EGRESS-PAYLOAD` |

**参与者与前置条件**：逐组驱动字段边界值，每次单请求入队后由下游消费。

1. 驱动一组边界载荷并接受。
2. 下游消费并采样出口字段。
3. 对每组字段组合重复。

**验收标准**：各字段逐位一致，固定 0 字段保持 0；引用 P-DEQ、CK-EGRESS-PAYLOAD、COV-PAYLOAD（`OPEN-SEMANTICS-01` 记录字段恒 0 的未决意图）。

### CASE-BOUNDARY：满、空、同拍与回绕

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| 产生方、DUT、消费方 | 队列从空到满再到回绕 | 连续 40 项入队、满时继续入队、空时出队、同拍入出队 | 满时 ready 为低、空时 valid 为低、同拍保持占用、回绕后顺序正确 | `FC-CAPACITY`, `CK-BOUNDARY` |

**参与者与前置条件**：下游先不就绪以填满队列，再交替就绪与不就绪制造同拍入出队。

1. 连续接受 40 项，观察第 40 项后 `ingress.ready` 为低。
2. 满时继续给出 `ingress.valid`，确认无接受发生。
3. 下游消费同时入口给出新请求，观察占用保持与顺序。
4. 让读写位置跨过第 39 项到第 0 项回绕。

**验收标准**：满/空握手与占用变化一致，回绕后无首项丢失；引用 P-STORE、P-CONCUR、CK-BOUNDARY、COV-BOUNDARY。

### CASE-RECOVERY：刷新取消与复位恢复

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| 刷新源、复位控制、产生方、DUT、消费方 | 队列存在 1 至 40 项在队请求 | 五个刷新源单独/组合触发，含与入出队同拍；随后复位 | 刷新后 valid=0 且无旧项再现；复位后 ready=1、valid=0 | `FC-RECOVERY`, `CK-FLUSH`, `CK-RESET` |

**参与者与前置条件**：先填充若干项，再分别触发 sfence、satp、vsatp、hgatp、priv/virt 变更及组合，并在刷新拍同时给出入口 valid 与下游 ready。

1. 填充队列并记录在队载荷。
2. 触发单个刷新源，观察下一周期 `egress.valid` 为低，随后入队新请求确认只出现新项。
3. 对五种源与同拍握手组合重复，观察刷新拍握手完成但不保留。
4. 队列非空时施加复位并释放，确认首项从空队开始。

**验收标准**：刷新后无旧项出现在出口，复位后为空且首项正确；引用 P-FLUSH、P-RESET、CK-FLUSH、CK-RESET、COV-RECOVERY，环境假设见 `OPEN-ENV-02`。

<!-- rtl2spec: {"config": "Generic", "date": "2026-12-10", "generation_status": "provided", "module": "L2TlbMissQueue", "rtl_sha256": "45e06483e64375e7afb45778c0d55178b209c2e2bfc2c8f0ca04572ef8fd968d", "source_baseline": "ef5ea110274f5ca0c711166ee8af71d98a8746476bbf1ce7505ab8cc25b39a10", "template_version": "v6.0.0"} -->
