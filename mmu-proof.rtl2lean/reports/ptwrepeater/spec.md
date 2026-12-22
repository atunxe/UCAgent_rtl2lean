
# PTWRepeaterNB 设计与功能检测点文档

> 模板结构版本：v6.0.0

## 文档摘要

**模块职责**

PTWRepeaterNB 是 TLB 与 PTW 之间的一级寄存式中继：把 TLB 发出的页表遍历请求整流后转发给 PTW，并把 PTW 返回的页表项响应整流后回送给 TLB。它只做单事务寄存、握手与维护清零，不解析 vpn、不做权限判定、不匹配请求与响应，也不修改任何页表字段。

**输入与生产者**

- `tlb.request`：由 TLB 请求方提供，携带 vpn 与 s2xlate，用于发起一次页表遍历。
- `ptw.response`：由 PTW 提供，携带一级/二级页表项全部字段与错误标志，用于返回遍历结果。
- `control.flush`：由 TLB/CSR 维护逻辑提供，汇总 sfence 与 satp/vsatp/hgatp/priv_virt 变化，用于放弃当前中继占用。
- `control.clock`、`control.reset`：由时钟复位控制提供；复位为异步高有效。

**输出与消费者**

- `ptw.request`：由 PTW 接收，携带锁存的 vpn 与 s2xlate。
- `tlb.response`：由 TLB 请求方接收，逐字段回送 PTW 返回的页表项结果。
- `tlb.request.ready`、`ptw.response.ready`：由 TLB 请求方与 PTW 观察，表示中继当前可接收新事务。

**关键概念**

- **入口接受**：`tlb.request.valid` 与 `tlb.request.ready` 同拍为 1 的时钟沿，请求载荷被锁存。
- **目标接受**：`ptw.request.valid` 与 `ptw.request.ready` 同拍为 1 的时钟沿，PTW 接收中继转发的请求。
- **响应进入缓冲**：`ptw.response.valid` 与 `ptw.response.ready` 同拍为 1 的时钟沿，响应字段被锁存。
- **响应消费**：`tlb.response.valid` 与 `tlb.response.ready` 同拍为 1 的时钟沿，TLB 取走响应。
- **维护清零**：五个维护输入经两级延迟后统一清除请求与响应占用，使中继回到可接受状态。

**关键延迟与容量**

- 典型时延：入口接受后 1 个时钟周期出现 `ptw.request.valid`；响应进入缓冲后 1 个时钟周期出现 `tlb.response.valid`；维护源有效到外部可观察到占用清除约 3 个时钟周期。
- 吞吐与容量：请求槽 1 项、响应缓冲 1 项，二者可同时占用；同一方向背靠背事务最小间隔为 2 个时钟周期。

**验证范围**

覆盖请求入口接受/拒绝、请求转发与目标接受、响应进入缓冲/背压、响应消费、维护清零与复位恢复；不覆盖 PTW 内部行为、TLB 内部行为、跨时钟域以及页表语义正确性。本次未运行仿真、综合、回归、形式化或覆盖率统计。

**开放项**

- `OPEN-VERIFY-01`：未运行任何动态或形式化验证。
- `OPEN-RESET-01`：延迟链寄存器无复位，复位后值不确定，可能产生非预期清零。
- `OPEN-FLUSH-01`：维护清零不携带事务标识，清零后到达的旧响应可能被当作新响应回送。
- `OPEN-ENV-01`：载荷稳定与响应合法性依赖外部环境保证，RTL 不检查。

## 设计概览

### 职责与边界

PTWRepeaterNB 位于 TLB 与 PTW 之间，负责四条握手边界的事务寄存与转发：TLB 请求入口接受、PTW 请求目标接受、PTW 响应进入缓冲、TLB 响应消费。模块内部只有请求槽和响应缓冲各一项，不包含地址译码、页表项合法性判断、请求-响应配对、超时重试或错误上报。`control.flush` 与 `control.reset` 是该模块仅有的取消与恢复手段。P-ENTRY-REQ、P-FORWARD-REQ、P-ACCEPT-RESP、P-DELIVER-RESP、P-FLUSH、P-RESET。

### 事务模型

1. **产生**：TLB 在 `tlb.request.valid` 为 1 时给出 vpn 与 s2xlate；PTW 在 `ptw.response.valid` 为 1 时给出完整响应字段。
2. **接受**：请求入口接受要求 `tlb.request.ready` 为 1，即请求槽空闲；响应入口接受要求 `ptw.response.ready` 为 1，即响应缓冲空闲。未接受时生产者必须保持 valid 与载荷不变。
3. **处理**：请求在入口沿锁存 vpn 与 s2xlate，下一周期以 `ptw.request` 呈现并保持到 PTW 接受；PTW 响应在入口沿锁存全部字段，下一周期以 `tlb.response` 呈现并保持到 TLB 消费。
4. **完成**：请求以 PTW 接受为完成；响应以 TLB 消费为完成。两者分别在各自握手沿释放对应占用。
5. **取消与恢复**：`control.flush` 任一来源有效，经两级延迟后在时钟沿清除请求与响应占用；`control.reset` 异步清除占用。已完成的握手不被回滚；仍在占用中的事务被丢弃。

### 数据与控制通路

| 逻辑接口 | 生产者 / 消费者 | 方向 | 事务阶段 | 有效与背压约束 |
| --- | --- | --- | --- | --- |
| `control.clock` | 时钟控制 / DUT | 控制 | 全部时序 | 单时钟上升沿；无握手，仅要求稳定时钟 |
| `tlb.request` | TLB 请求方 / DUT | 输入 | 产生、入口接受 | valid/ready；未接受时 vpn、s2xlate 必须保持稳定 |
| `ptw.request` | DUT / PTW | 输出 | 目标接受 | valid 由 DUT 驱动；PTW 以 ready 背压，valid 与载荷保持到握手 |
| `ptw.response` | PTW / DUT | 输入 | 响应进入缓冲 | valid/ready；响应缓冲满时 PTW 必须保持载荷 |
| `tlb.response` | DUT / TLB 请求方 | 输出 | 响应消费 | valid 由 DUT 驱动；TLB 以 ready 背压，valid 与载荷保持到握手 |
| `control.flush` | 维护逻辑 / DUT | 控制 | 取消/恢复 | 实时电平输入，不锁存；有效后约 3 个周期清除占用 |
| `control.reset` | 复位控制 / DUT | 控制 | 恢复 | 异步高有效；立即清除占用，但不复位载荷与延迟链 |

正常请求路径为 `tlb.request` → 请求槽 → `ptw.request`；正常响应路径为 `ptw.response` → 响应缓冲 → `tlb.response`。两条路径各自独立，可同时承载一项事务。没有错误路径、旁路路径或请求-响应关联逻辑；`control.flush` 与 `control.reset` 是唯一的取消路径。

### 关键资源与冲突

| 资源 | 类型 / 容量 | 写入 / 产生 | 读取 / 消费 | 冲突 / 优先级 | 观测点 |
| --- | --- | --- | --- | --- | --- |
| 请求槽 | `entry` / 1 项（vpn 38 位 + s2xlate 2 位） | 入口接受时锁存 | PTW 接受或维护清零时释放 | 占用期间拒绝新入口；维护清零优先于入口接受和保持 | `tlb.request.ready`、`ptw.request.valid` |
| 响应缓冲 | `entry` / 1 项（全部响应字段） | 响应进入缓冲时锁存 | TLB 消费或维护清零时释放 | 占用期间拒绝新响应；维护清零优先于进入和消费保持 | `ptw.response.ready`、`tlb.response.valid` |
| 维护延迟链 | `register` / 2 级 | 每周期采样五路维护输入的或 | 延迟脉冲用于下一级占用清除 | 延迟脉冲与正常握手同拍时清零优先；握手已完成的传输不回滚 | `control.flush`、`tlb.request.ready`、`tlb.response.valid` |

### 时序与状态

单时钟域，所有握手在 `control.clock` 上升沿完成。入口接受后下一周期才在目标侧出现 valid，因此请求与响应各有一拍寄存延迟，不存在组合旁路。请求槽占用期间 `tlb.request.ready` 为 0；PTW 接受后下一周期恢复为 1。响应缓冲占用期间 `ptw.response.ready` 为 0；TLB 消费后下一周期恢复为 1。同一方向连续事务因此至少间隔 2 个时钟周期。`control.flush` 的五路输入先组合相或，再经两级寄存；以维护源有效周期为起点，外部可观察到占用清除发生在第 3 个时钟周期。`control.reset` 为异步高有效，立即把两个 ready 置 1、两个 valid 置 0。模块没有对外公开的状态编码，只有 ready/valid 握手电平，附录 B 状态表据此说明不适用。

```mermaid
flowchart LR
    TLB[TLB 请求方]
    PTW[PTW]
    FL[维护/CSR 控制]
    subgraph DUT["DUT: PTWRepeaterNB"]
        REQ[请求槽 1 项]
        RSP[响应缓冲 1 项]
        DLY[两级维护延迟]
    end
    TLB -->|tlb.request| REQ
    REQ -->|ptw.request| PTW
    PTW -->|ptw.response| RSP
    RSP -->|tlb.response| TLB
    FL -.->|control.flush| DLY
    DLY -.->|维护清零| REQ
    DLY -.->|维护清零| RSP
```

## 功能行为

### P-ENTRY-REQ：TLB 请求入口接受

该行为决定 TLB 请求何时可以进入中继的请求槽，是请求通路的入口边界。

**激励条件**：`control.reset` 为 0；`tlb.request.valid` 为 1；请求槽空闲，因此 `tlb.request.ready` 为 1。vpn 与 s2xlate 在该拍稳定。

**处理过程**：在 `control.clock` 上升沿，中继同时接受请求并锁存 vpn 与 s2xlate；随后请求槽进入占用，`tlb.request.ready` 变 0，直到 PTW 接受或维护清零释放。

**输出与状态结果**：接受后的下一周期 `ptw.request.valid` 为 1，`ptw.request.bits_vpn`、`ptw.request.bits_s2xlate` 等于入口锁存值；`tlb.request.ready` 保持 0 直至释放。

**时延与顺序**：入口接受到 `ptw.request.valid` 置起为 1 个寄存器周期；同一请求槽连续两次入口接受之间至少间隔 2 个时钟周期。载荷在 `ptw.request.valid` 为 1 期间保持不变。

**边界与恢复**：请求槽占用时 `tlb.request.ready` 为 0，新请求不被接受，生产者必须保持 valid 与载荷。若维护清零沿与入口接受同拍，清零优先，请求不进入可观察的 `ptw.request`，`tlb.request.ready` 仍为 1；入口锁存动作对下游不可见。

**配置裁剪**：没有参数或条件编译分支影响该行为；唯一实时控制是 `control.flush`，它在入口沿可抢占接受结果。

**证据**：E-RTL-02、E-RTL-03。完整位置见附录 C。

### P-FORWARD-REQ：请求转发与目标接受

该行为把请求槽中的事务呈现在 PTW 侧，并在 PTW 接受后释放请求槽。

**激励条件**：请求槽已占用；`ptw.request.ready` 由 PTW 按自身能力给出。`control.reset` 为 0。

**处理过程**：`ptw.request.valid` 持续为 1，vpn 与 s2xlate 来自入口锁存值。PTW 在 `ptw.request.valid` 与 `ptw.request.ready` 同拍为 1 的时钟沿接受请求；该沿同时释放请求槽。

**输出与状态结果**：PTW 接受后的下一周期 `ptw.request.valid` 变 0，`tlb.request.ready` 恢复 1，允许 TLB 发起下一次请求。

**时延与顺序**：从入口接受到目标接受至少 1 个寄存器周期；`ptw.request.ready` 长时间为 0 时，valid 与载荷保持不变，不重试、不超时、不改变字段。释放后下一事务的 `ptw.request.valid` 最早在再下一周期出现。

**边界与恢复**：若 PTW 接受与维护清零同拍，请求已到达 PTW，清零只释放本地占用；之后 PTW 返回的响应不受本次清零约束，仍可能被响应缓冲接收并回送。若维护清零先于 PTW 接受，`ptw.request.valid` 被撤销，该请求被丢弃且不会重发。

**配置裁剪**：行为不受参数或条件编译影响；`control.flush` 可实时撤销尚未被 PTW 接受的请求。

**证据**：E-RTL-02、E-RTL-03。完整位置见附录 C。

### P-ACCEPT-RESP：PTW 响应进入缓冲

该行为决定 PTW 响应何时可以进入响应缓冲，是响应通路的入口边界。

**激励条件**：`control.reset` 为 0；`ptw.response.valid` 为 1；响应缓冲空闲，因此 `ptw.response.ready` 为 1。全部响应字段在该拍稳定。

**处理过程**：在 `control.clock` 上升沿锁存 s2xlate、一级/二级页表项字段、权限位、level、pf/af、gpf/gaf 等全部输入字段；随后响应缓冲进入占用，`ptw.response.ready` 变 0，直到 TLB 消费或维护清零释放。

**输出与状态结果**：接受后的下一周期 `tlb.response.valid` 为 1，`tlb.response.bits_*` 各字段等于入口锁存值；`ptw.response.ready` 保持 0 直至释放。

**时延与顺序**：响应进入缓冲到 `tlb.response.valid` 置起为 1 个寄存器周期；缓冲占用期间 PTW 不得改变或撤销响应载荷，否则无法保证回送值。同一缓冲连续两次进入之间至少间隔 2 个时钟周期。

**边界与恢复**：响应缓冲占用时 `ptw.response.ready` 为 0，新响应不被接受，PTW 必须保持 valid 与载荷。若维护清零沿与响应进入同拍，清零优先，响应不进入可观察的 `tlb.response`，`ptw.response.ready` 保持 1。

**配置裁剪**：没有参数或条件编译分支影响该行为；`control.flush` 在入口沿可抢占响应进入。

**证据**：E-RTL-02、E-RTL-03。完整位置见附录 C。

### P-DELIVER-RESP：响应回送与消费

该行为把响应缓冲中的事务呈现在 TLB 侧，并在 TLB 消费后释放响应缓冲。

**激励条件**：响应缓冲已占用，`tlb.response.valid` 为 1；`tlb.response.ready` 由 TLB 给出。`control.reset` 为 0。

**处理过程**：`tlb.response.valid` 持续为 1，全部响应字段来自缓冲锁存值。TLB 在 `tlb.response.valid` 与 `tlb.response.ready` 同拍为 1 的时钟沿消费响应；该沿同时释放响应缓冲。

**输出与状态结果**：TLB 消费后的下一周期 `tlb.response.valid` 变 0，`ptw.response.ready` 恢复 1，允许 PTW 返回下一次响应。

**时延与顺序**：从响应进入缓冲到可被消费至少 1 个寄存器周期；`tlb.response.ready` 长时间为 0 时，valid 与载荷保持不变，不重试、不超时。响应字段按位直通，不做拼接、截断或符号扩展。

**边界与恢复**：若 TLB 消费与维护清零同拍，响应已交付，清零只释放本地占用；若维护清零先于消费，`tlb.response.valid` 被撤销，该响应被丢弃且不会重发。

**配置裁剪**：行为不受参数或条件编译影响；`control.flush` 可实时撤销尚未被 TLB 消费的响应。

**证据**：E-RTL-02、E-RTL-03。完整位置见附录 C。

### P-FLUSH：维护清零与重放

该行为在架构维护事件后放弃当前中继占用，使后续请求可以从干净状态重新开始。

**激励条件**：`control.reset` 为 0；`control.flush` 的五路输入（sfence、satp、vsatp、hgatp、priv_virt 变化）中任意一路为 1。

**处理过程**：五路输入组合相或后送入两级寄存器延迟；延迟后的单拍脉冲在时钟沿清除请求槽与响应缓冲占用。清除动作只撤销本地占用，不改变已锁存的载荷内容，也不向 TLB 或 PTW 发送显式取消消息。

**输出与状态结果**：以维护源有效周期为起点，约 3 个时钟周期后 `tlb.request.ready` 与 `ptw.response.ready` 恢复为 1，`ptw.request.valid` 与 `tlb.response.valid` 变为 0；载荷寄存器保持原值但不可观察。

**时延与顺序**：两级延迟贡献 2 个时钟沿，占用更新再贡献 1 个时钟沿，共约 3 个周期；延迟脉冲宽度与输入高电平宽度对应，维护源持续为 1 时每周期产生一次清除。该清除与正常握手同拍时，清除优先于占用保持。

**边界与恢复**：握手已在清零沿之前完成的事务不回滚；清零沿仍占用的事务被丢弃。窗口内新接受的请求或响应若在清零沿仍未完成对端握手，也会被丢弃。已被 PTW 接受但响应尚未返回的请求无法被本机制取消，之后到达的响应仍会被当作有效响应进入缓冲并回送，这是无事务标识带来的恢复缺口（`OPEN-FLUSH-01`）。

**配置裁剪**：五路维护输入是实时电平，不随请求锁存，也不受参数或条件编译控制；无维护事件时该路径不产生任何可见效果。

**证据**：E-RTL-02、E-RTL-03、E-REL-7D8F3C7B79FE。完整位置见附录 C。

### P-RESET：异步复位恢复

该行为定义复位期间与复位释放后的外部可见状态。

**激励条件**：`control.reset` 由 0 变 1。该输入为异步高有效，不要求 `control.clock` 出现边沿。

**处理过程**：复位立即清除请求槽与响应缓冲占用；载荷寄存器没有复位分支，保持原值；维护延迟链寄存器也没有复位分支，保持原值或未初始化值。

**输出与状态结果**：复位有效期间 `tlb.request.ready` 与 `ptw.response.ready` 为 1，`ptw.request.valid` 与 `tlb.response.valid` 为 0；TLB 与 PTW 观察不到任何在途事务。复位释放后从空闲开始接受新事务。

**时延与顺序**：占用清除是异步的，相对 `control.reset` 上升沿没有时钟周期要求；恢复后第一个入口接受仍遵循 1 个周期寄存延迟与 2 个周期背靠背间隔。

**边界与恢复**：复位不回滚已经完成的 PTW 接受或 TLB 消费，也不清空载荷与延迟链。若复位前已有维护事件进入延迟链，或延迟链寄存器在复位后为未知值，可能在释放后产生一次非预期清除，冲掉新接受的请求或响应（`OPEN-RESET-01`）。环境应在复位释放后保持维护输入为 0，并对首个事务预留隔离窗口。

**配置裁剪**：复位极性固定为高有效、异步；没有参数或条件编译控制。

**证据**：E-RTL-02、E-RTL-03、E-REL-7D8F3C7B79FE。完整位置见附录 C。

## 验证策略与 Testplan

### 验证策略

采用约束随机激励加记分板核对四条握手边界：请求入口载荷与 `ptw.request` 载荷逐字段一致；PTW 响应载荷与 `tlb.response` 载荷逐字段一致；ready/valid 的阻塞与恢复符合单槽容量；维护清零与复位只影响未完成事务。形式化重点放在互斥占用、载荷保持和清零优先级；覆盖率用于确认背压、背靠背、同时占用与各维护来源可达。由于本次没有运行任何工具，所有动态与形式化项目保持未执行。

**优先级原则**

- `P0`：请求与响应载荷一致性、握手完成、死锁与维护清零正确性。
- `P1`：单槽满时背压、同拍竞争、背靠背吞吐与复位恢复。
- `P2`：维护来源组合、字段取值多样性与可观测性覆盖。

### 验证架构与采样点

| 组件 | 责任 | 输入 / 输出 | 采样点或工件 |
| --- | --- | --- | --- |
| `stimulus` | 产生合法与边界请求、响应及维护脉冲 | `tlb.request`、`ptw.response`、`control.flush`、`control.reset` | 各 valid/ready 同拍为 1 的时钟沿 |
| `monitor` | 采集入口接受、目标接受、响应进入、响应消费与清零事件 | 四条逻辑接口、`control.flush` | 握手事件与载荷快照 |
| `checker` | 核对载荷一致、容量互斥、保持与释放时机 | monitor 事件、参考队列 | 逐字段比较与协议断言 |
| `formal harness` | 约束时钟复位、输入保持与环境合法性 | DUT 端口、假设集合 | 未编译，保持 Planned |

### 功能分组

`<FG-API>`

- FC-INPUT-CONTRACT：生产者载荷稳定性、响应合法性与握手协议风险。

`<FG-CORE>`

- FC-REQ-FORWARD：请求入口接受、请求槽占用、PTW 目标接受与释放。
- FC-RESP-FORWARD：响应进入缓冲、响应缓冲占用、TLB 响应消费与释放。

`<FG-RECOVERY>`

- FC-RECOVERY：维护清零、清零竞争、复位恢复与在途事务处理。

`<FG-BOUNDARY>`

- FC-BOUNDARY：单槽满、背靠背间隔、同时双占用与边界取值。

### Testplan

| 优先级 | FC | CK | Style | 关联行为 | 检查机制 | 激励 / 前置条件 | 可观察结果 | Coverage / 场景 | 关闭标准 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| P0 | `FC-INPUT-CONTRACT` | `CK-API-REQ` | Assume | `P-ENTRY-REQ` | Assertion | `tlb.request.valid` 为 1 时 vpn、s2xlate 保持到 ready 或取消 | 入口采样值稳定 | `COV-NORMAL` / `CASE-NORMAL` | 假设在全部激励中成立 |
| P0 | `FC-REQ-FORWARD` | `CK-REQ-ACCEPT` | Seq | `P-ENTRY-REQ`、`P-FORWARD-REQ` | Scoreboard | 空闲请求槽发起一次请求 | 下一周期 `ptw.request` 载荷等于入口值，PTW 接受后 ready 恢复 | `COV-NORMAL` / `CASE-NORMAL` | 载荷与释放时机全部匹配 |
| P1 | `FC-REQ-FORWARD` | `CK-REQ-BACKPRESSURE` | Seq | `P-ENTRY-REQ`、`P-FORWARD-REQ` | Assertion + scoreboard | PTW 长时间不就绪，同时 TLB 继续请求 | `tlb.request.ready` 为 0，载荷保持，接受后下一周期恢复 | `COV-BACKPRESSURE` / `CASE-BACKPRESSURE` | 等待期间无丢失、无重复 |
| P0 | `FC-RESP-FORWARD` | `CK-RESP-ACCEPT` | Seq | `P-ACCEPT-RESP`、`P-DELIVER-RESP` | Scoreboard | PTW 返回一次响应 | 下一周期 `tlb.response` 全字段等于 PTW 值，TLB 消费后 ready 恢复 | `COV-NORMAL` / `CASE-NORMAL` | 全字段一致且释放正确 |
| P1 | `FC-RESP-FORWARD` | `CK-RESP-BACKPRESSURE` | Seq | `P-ACCEPT-RESP` | Assertion + scoreboard | TLB 长时间不消费，PTW 保持响应 | `ptw.response.ready` 为 0，TLB 侧载荷保持不变 | `COV-BACKPRESSURE` / `CASE-BACKPRESSURE` | 无覆盖、无丢失 |
| P0 | `FC-RECOVERY` | `CK-FLUSH` | Assert | `P-FLUSH` | Assertion + scoreboard | 分别施加五路维护源单拍脉冲 | 约 3 周期后 ready 恢复、valid 撤销，已完成事务不回滚 | `COV-RECOVERY` / `CASE-RECOVERY` | 各来源与在途组合均符合 |
| P1 | `FC-RECOVERY` | `CK-FLUSH-RACE` | Seq | `P-FLUSH` | Scoreboard | 清零沿同拍发生 PTW 接受、TLB 消费或新入口接受 | 已握手事务保留，未握手事务丢弃 | `COV-RECOVERY` / `CASE-RECOVERY` | 竞争结果与优先级一致 |
| P0 | `FC-RECOVERY` | `CK-RESET` | Assert | `P-RESET` | Assertion | 复位在空闲、请求占用、响应占用时分别拉高 | 立即 ready=1、valid=0，释放后可重新接受 | `COV-RECOVERY` / `CASE-RESET` | 复位与释放行为一致 |
| P1 | `FC-BOUNDARY` | `CK-COVER-BOUNDARY` | Cover | `P-ENTRY-REQ`、`P-DELIVER-RESP` | Coverage | 单槽满、背靠背与同时双占用 | 对应阻塞与恢复事件可达 | `COV-BOUNDARY` / `CASE-BOUNDARY` | 全部分箱命中且检查通过 |
| P2 | `FC-RECOVERY` | `CK-COVER-FLUSH` | Cover | `P-FLUSH` | Coverage | 五路维护源单独与组合、清零时有/无在途事务 | 各来源与在途状态交叉可达 | `COV-RECOVERY` / `CASE-RECOVERY` | 交叉分箱命中且检查通过 |

### Coverage Summary

| Coverage ID | 目标行为 | 观察事件 | 重要取值 / 分箱 | 依赖 / 交叉 | 非法 / 忽略条件 | 有效性保护 | 关闭标准 | 状态 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `COV-NORMAL` | 正常请求与响应往返 | 入口接受、PTW 接受、响应进入、TLB 消费握手 | vpn 高/中/低值；s2xlate 四种编码；响应全字段代表值 | 请求 x 响应；载荷 x 时序 | 复位或清零期间不采样 | 载荷比较通过 | 两类往返各命中多种取值 | Planned |
| `COV-BACKPRESSURE` | 单槽背压与双占用 | 在 ready=0 期间按等待拍采样；双占用同时有效 | PTW ready 等待、TLB ready 等待、请求与响应同时占用 | 方向 x 等待来源 | 未建立 valid 的拍不采样 | 等待期间载荷保持检查通过 | 各等待来源与双占用均命中 | Planned |
| `COV-RECOVERY` | 维护清零与复位恢复 | 维护源有效拍、清零生效拍、复位生效与释放拍 | sfence、satp、vsatp、hgatp、priv_virt、复位；有/无在途事务 | 来源 x 在途历史 | 复位与清零同时有效时归入复位分箱 | 恢复后状态与丢弃规则检查通过 | 全部来源与在途组合均命中 | Planned |
| `COV-BOUNDARY` | 容量与背靠背边界 | 满槽拒绝、释放后下一拍接受、同拍消费与新接受 | 单槽满、背靠背最小间隔、同时双占用、复位释放首拍 | 容量 x 时序 | 未完成握手的采样不计数 | 边界结果检查通过 | 全部分箱命中 | Planned |

## 形式化属性契约

### 契约边界与执行条件

| 项目 | 约束或定义 | 依据 / 状态 |
| --- | --- | --- |
| 时钟与复位 | 单时钟上升沿；`control.reset` 异步高有效且释放时时钟稳定 | E-RTL-02、E-RTL-03 |
| X 态与未知值 | 所有输入在采样沿为已知值；延迟链复位后的未知值单独列为 OPEN-RESET-01 | `OPEN-RESET-01` |
| 公平性与等待界限 | 不假设 PTW 或 TLB 必然就绪，无最大等待周期；协议只能证明保持，不能证明最终完成 | E-RTL-03 / `OPEN-VERIFY-01` |
| Harness 边界 | 绑定 `PTWRepeaterNB` 顶层，约束四条握手接口与五路维护输入，观察 ready/valid 与载荷 | E-RTL-01 / `OPEN-VERIFY-01` |

### 属性实现状态

| CK | 类型 | 契约 | 当前实现 | 属性状态 | 签核状态 |
| --- | --- | --- | --- | --- | --- |
| `CK-API-REQ` | Assume | valid 期间 vpn、s2xlate 保持到握手或清零 | 未实现 | Planned | OPEN |
| `CK-REQ-ACCEPT` | Assert | 入口接受后下一周期目标 valid 与载荷正确，接受后释放 | 未实现 | Planned | OPEN |
| `CK-REQ-BACKPRESSURE` | Assert | 占用期间 ready 为 0 且 valid/载荷保持 | 未实现 | Planned | OPEN |
| `CK-RESP-ACCEPT` | Assert | 响应进入后下一周期 TLB valid 与全字段正确，消费后释放 | 未实现 | Planned | OPEN |
| `CK-RESP-BACKPRESSURE` | Assert | 缓冲占用期间 ready 为 0 且载荷保持 | 未实现 | Planned | OPEN |
| `CK-FLUSH` | Assert | 维护源有效后约 3 周期清除占用，已完成事务不回滚 | 未实现 | Planned | OPEN |
| `CK-FLUSH-RACE` | Assert | 同拍竞争时清零优先于未完成保持，已握手事务保留 | 未实现 | Planned | OPEN |
| `CK-RESET` | Assert | 复位立即 ready=1、valid=0，释放后恢复空闲 | 未实现 | Planned | OPEN |
| `CK-COVER-BOUNDARY` | Cover | 满槽、背靠背、双占用、复位释放首拍可达 | 未实现 | Planned | OPEN |
| `CK-COVER-FLUSH` | Cover | 五路维护源与在途状态交叉可达 | 未实现 | Planned | OPEN |

### Assume

`CK-API-REQ`：`tlb.request.valid` 为 1 而 `tlb.request.ready` 为 0 期间，vpn 与 s2xlate 保持不变，直到入口接受或维护清零撤销请求。`ptw.response` 侧同理：valid 期间全部字段保持，且不返回与请求无关或重复的响应。`control.flush` 被视为维护事件电平，不要求与时钟对齐；`control.reset` 释放时 `control.clock` 稳定。形式化约束只描述环境输入合法性，不约束 DUT 输出正确性。

### Assert

`CK-REQ-ACCEPT`：入口接受后的下一周期，`ptw.request.valid` 为 1 且 vpn、s2xlate 等于入口锁存值；PTW 接受后的下一周期 `tlb.request.ready` 为 1。`CK-REQ-BACKPRESSURE`：请求槽占用期间 `tlb.request.ready` 为 0，`ptw.request` 的 valid 与载荷保持，直到 PTW 接受或维护清零。`CK-RESP-ACCEPT`：响应进入后的下一周期 `tlb.response.valid` 为 1 且全字段等于 PTW 输入；TLB 消费后的下一周期 `ptw.response.ready` 为 1。`CK-RESP-BACKPRESSURE`：响应缓冲占用期间 `ptw.response.ready` 为 0 且 TLB 侧载荷保持。`CK-FLUSH`：维护源有效后，清除脉冲到达的时钟沿优先于占用保持，未完成事务被丢弃且不产生显式取消。`CK-FLUSH-RACE`：同拍握手完成的事务不回滚，未完成事务被丢弃。`CK-RESET`：复位有效即强制两个 ready 为 1、两个 valid 为 0。上述属性当前均未实现或运行，签核为 OPEN。

### Cover

`CK-COVER-BOUNDARY`：在载荷检查通过的前提下，分别到达请求槽满拒绝、响应缓冲满拒绝、同拍消费与新接受、请求与响应同时占用、复位释放后首个接受。`CK-COVER-FLUSH`：分别在 sfence、satp、vsatp、hgatp、priv_virt 单独有效以及组合有效时到达清零生效，并交叉请求占用、响应占用、双占用和无在途事务。等待类分箱按 `valid=1 且 ready=0` 的有效等待拍采样，不要求完成握手。当前仅定义目标，没有覆盖结果。

## Sign-off 与开放项

### 开放项

| ID | 缺口或问题 | 影响 | 关闭动作与所需证据 | 状态 |
| --- | --- | --- | --- | --- |
| `OPEN-VERIFY-01` | 本次未运行仿真、综合、回归、断言编译、formal 或 coverage | 验证结论 | 建立 testbench 与属性，运行并保存日志/覆盖报告 | Open |
| `OPEN-RESET-01` | 维护延迟链两级寄存器无复位，复位后可能为未知值并产生非预期清零 | 复位恢复、首个事务 | 增加复位或门控，或用仿真/formal 证明复位释放后不会误清除 | Open |
| `OPEN-FLUSH-01` | 清零不携带事务标识，已被 PTW 接受但尚未返回的请求无法取消，旧响应可能在新事务期间回送 | 维护一致性 | 明确 PTW/TLB 侧维护协议，或增加在途标记与响应过滤 | Open |
| `OPEN-ENV-01` | 载荷稳定、响应合法性、无重复响应等前提由环境保证，RTL 不校验 | 协议正确性 | 在验证环境中加入 assume 与协议检查，并取得签核 | Open |

### 签核状态

| 项目 | 状态 | 依据 |
| --- | --- | --- |
| I/O mapping | Pass | 附录 A、E-RTL-PORTS |
| Testplan | Review | FC/CK 追溯，见附录 D |
| Formal / assertion | Unrun | `OPEN-VERIFY-01` |
| Regression / coverage | Unrun | `OPEN-VERIFY-01` |
| 当前文档状态 | Draft | `OPEN-VERIFY-01`、`OPEN-RESET-01` |

## 附录 A：I/O 定义与接口约束

| IO-ID | 正文逻辑接口 | 源字段 / 端口分组 | 定义位置 | 方向 / 位宽 | 配置状态 | 精确 RTL I/O | 协议 / 对端 | 证据 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `IO-000` | `control.clock` | `clock` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:47` | `I/1` | Generated | `clock` | 单时钟域时钟 | `E-RTL-PORTS` |
| `IO-001` | `control.reset` | `reset` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:48` | `I/1` | Generated | `reset` | 异步高有效复位 | `E-RTL-PORTS` |
| `IO-002` | `control.flush` | `flush` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:49` | `I/1` | Generated | `io_sfence_valid` | 维护事件：sfence | `E-RTL-PORTS` |
| `IO-003` | `control.flush` | `flush` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:50` | `I/1` | Generated | `io_csr_satp_changed` | 维护事件：satp 变化 | `E-RTL-PORTS` |
| `IO-004` | `control.flush` | `flush` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:51` | `I/1` | Generated | `io_csr_vsatp_changed` | 维护事件：vsatp 变化 | `E-RTL-PORTS` |
| `IO-005` | `control.flush` | `flush` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:52` | `I/1` | Generated | `io_csr_hgatp_changed` | 维护事件：hgatp 变化 | `E-RTL-PORTS` |
| `IO-006` | `control.flush` | `flush` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:53` | `I/1` | Generated | `io_csr_priv_virt_changed` | 维护事件：priv/virt 变化 | `E-RTL-PORTS` |
| `IO-007` | `tlb.request` | `tlb_req_0` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:54` | `O/1` | Generated | `io_tlb_req_0_ready` | TLB 请求通道 ready | `E-RTL-PORTS` |
| `IO-008` | `tlb.request` | `tlb_req_0` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:55` | `I/1` | Generated | `io_tlb_req_0_valid` | TLB 请求通道 valid | `E-RTL-PORTS` |
| `IO-009` | `tlb.request` | `tlb_req_0` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:56` | `I/38` | Generated | `io_tlb_req_0_bits_vpn` | TLB 请求 vpn | `E-RTL-PORTS` |
| `IO-010` | `tlb.request` | `tlb_req_0` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:57` | `I/2` | Generated | `io_tlb_req_0_bits_s2xlate` | TLB 请求两阶段转换类型 | `E-RTL-PORTS` |
| `IO-011` | `tlb.response` | `tlb_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:58` | `I/1` | Generated | `io_tlb_resp_ready` | TLB 响应通道 ready | `E-RTL-PORTS` |
| `IO-012` | `tlb.response` | `tlb_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:59` | `O/1` | Generated | `io_tlb_resp_valid` | TLB 响应通道 valid | `E-RTL-PORTS` |
| `IO-013` | `tlb.response` | `tlb_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:60` | `O/2` | Generated | `io_tlb_resp_bits_s2xlate` | 响应两阶段转换类型 | `E-RTL-PORTS` |
| `IO-014` | `tlb.response` | `tlb_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:61` | `O/35` | Generated | `io_tlb_resp_bits_s1_entry_tag` | 一级页表项 tag | `E-RTL-PORTS` |
| `IO-015` | `tlb.response` | `tlb_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:62` | `O/16` | Generated | `io_tlb_resp_bits_s1_entry_asid` | 一级页表项 asid | `E-RTL-PORTS` |
| `IO-016` | `tlb.response` | `tlb_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:63` | `O/14` | Generated | `io_tlb_resp_bits_s1_entry_vmid` | 一级页表项 vmid | `E-RTL-PORTS` |
| `IO-017` | `tlb.response` | `tlb_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:64` | `O/1` | Generated | `io_tlb_resp_bits_s1_entry_n` | 一级页表项 N 位 | `E-RTL-PORTS` |
| `IO-018` | `tlb.response` | `tlb_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:65` | `O/2` | Generated | `io_tlb_resp_bits_s1_entry_pbmt` | 一级页表项 pbmt | `E-RTL-PORTS` |
| `IO-019` | `tlb.response` | `tlb_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:66` | `O/1` | Generated | `io_tlb_resp_bits_s1_entry_perm_d` | 一级页表项 D 权限 | `E-RTL-PORTS` |
| `IO-020` | `tlb.response` | `tlb_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:67` | `O/1` | Generated | `io_tlb_resp_bits_s1_entry_perm_a` | 一级页表项 A 权限 | `E-RTL-PORTS` |
| `IO-021` | `tlb.response` | `tlb_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:68` | `O/1` | Generated | `io_tlb_resp_bits_s1_entry_perm_g` | 一级页表项 G 权限 | `E-RTL-PORTS` |
| `IO-022` | `tlb.response` | `tlb_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:69` | `O/1` | Generated | `io_tlb_resp_bits_s1_entry_perm_u` | 一级页表项 U 权限 | `E-RTL-PORTS` |
| `IO-023` | `tlb.response` | `tlb_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:70` | `O/1` | Generated | `io_tlb_resp_bits_s1_entry_perm_x` | 一级页表项 X 权限 | `E-RTL-PORTS` |
| `IO-024` | `tlb.response` | `tlb_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:71` | `O/1` | Generated | `io_tlb_resp_bits_s1_entry_perm_w` | 一级页表项 W 权限 | `E-RTL-PORTS` |
| `IO-025` | `tlb.response` | `tlb_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:72` | `O/1` | Generated | `io_tlb_resp_bits_s1_entry_perm_r` | 一级页表项 R 权限 | `E-RTL-PORTS` |
| `IO-026` | `tlb.response` | `tlb_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:73` | `O/2` | Generated | `io_tlb_resp_bits_s1_entry_level` | 一级页表项 level | `E-RTL-PORTS` |
| `IO-027` | `tlb.response` | `tlb_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:74` | `O/1` | Generated | `io_tlb_resp_bits_s1_entry_v` | 一级页表项 V 位 | `E-RTL-PORTS` |
| `IO-028` | `tlb.response` | `tlb_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:75` | `O/41` | Generated | `io_tlb_resp_bits_s1_entry_ppn` | 一级页表项 ppn | `E-RTL-PORTS` |
| `IO-029` | `tlb.response` | `tlb_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:76` | `O/3` | Generated | `io_tlb_resp_bits_s1_addr_low` | 一级地址低位 | `E-RTL-PORTS` |
| `IO-030` | `tlb.response` | `tlb_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:77` | `O/3` | Generated | `io_tlb_resp_bits_s1_ppn_low_0` | 一级 ppn 低位 0 | `E-RTL-PORTS` |
| `IO-031` | `tlb.response` | `tlb_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:78` | `O/3` | Generated | `io_tlb_resp_bits_s1_ppn_low_1` | 一级 ppn 低位 1 | `E-RTL-PORTS` |
| `IO-032` | `tlb.response` | `tlb_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:79` | `O/3` | Generated | `io_tlb_resp_bits_s1_ppn_low_2` | 一级 ppn 低位 2 | `E-RTL-PORTS` |
| `IO-033` | `tlb.response` | `tlb_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:80` | `O/3` | Generated | `io_tlb_resp_bits_s1_ppn_low_3` | 一级 ppn 低位 3 | `E-RTL-PORTS` |
| `IO-034` | `tlb.response` | `tlb_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:81` | `O/3` | Generated | `io_tlb_resp_bits_s1_ppn_low_4` | 一级 ppn 低位 4 | `E-RTL-PORTS` |
| `IO-035` | `tlb.response` | `tlb_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:82` | `O/3` | Generated | `io_tlb_resp_bits_s1_ppn_low_5` | 一级 ppn 低位 5 | `E-RTL-PORTS` |
| `IO-036` | `tlb.response` | `tlb_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:83` | `O/3` | Generated | `io_tlb_resp_bits_s1_ppn_low_6` | 一级 ppn 低位 6 | `E-RTL-PORTS` |
| `IO-037` | `tlb.response` | `tlb_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:84` | `O/3` | Generated | `io_tlb_resp_bits_s1_ppn_low_7` | 一级 ppn 低位 7 | `E-RTL-PORTS` |
| `IO-038` | `tlb.response` | `tlb_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:85` | `O/1` | Generated | `io_tlb_resp_bits_s1_valididx_0` | 一级有效索引 0 | `E-RTL-PORTS` |
| `IO-039` | `tlb.response` | `tlb_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:86` | `O/1` | Generated | `io_tlb_resp_bits_s1_valididx_1` | 一级有效索引 1 | `E-RTL-PORTS` |
| `IO-040` | `tlb.response` | `tlb_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:87` | `O/1` | Generated | `io_tlb_resp_bits_s1_valididx_2` | 一级有效索引 2 | `E-RTL-PORTS` |
| `IO-041` | `tlb.response` | `tlb_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:88` | `O/1` | Generated | `io_tlb_resp_bits_s1_valididx_3` | 一级有效索引 3 | `E-RTL-PORTS` |
| `IO-042` | `tlb.response` | `tlb_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:89` | `O/1` | Generated | `io_tlb_resp_bits_s1_valididx_4` | 一级有效索引 4 | `E-RTL-PORTS` |
| `IO-043` | `tlb.response` | `tlb_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:90` | `O/1` | Generated | `io_tlb_resp_bits_s1_valididx_5` | 一级有效索引 5 | `E-RTL-PORTS` |
| `IO-044` | `tlb.response` | `tlb_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:91` | `O/1` | Generated | `io_tlb_resp_bits_s1_valididx_6` | 一级有效索引 6 | `E-RTL-PORTS` |
| `IO-045` | `tlb.response` | `tlb_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:92` | `O/1` | Generated | `io_tlb_resp_bits_s1_valididx_7` | 一级有效索引 7 | `E-RTL-PORTS` |
| `IO-046` | `tlb.response` | `tlb_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:93` | `O/1` | Generated | `io_tlb_resp_bits_s1_pteidx_0` | 一级 pte 索引 0 | `E-RTL-PORTS` |
| `IO-047` | `tlb.response` | `tlb_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:94` | `O/1` | Generated | `io_tlb_resp_bits_s1_pteidx_1` | 一级 pte 索引 1 | `E-RTL-PORTS` |
| `IO-048` | `tlb.response` | `tlb_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:95` | `O/1` | Generated | `io_tlb_resp_bits_s1_pteidx_2` | 一级 pte 索引 2 | `E-RTL-PORTS` |
| `IO-049` | `tlb.response` | `tlb_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:96` | `O/1` | Generated | `io_tlb_resp_bits_s1_pteidx_3` | 一级 pte 索引 3 | `E-RTL-PORTS` |
| `IO-050` | `tlb.response` | `tlb_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:97` | `O/1` | Generated | `io_tlb_resp_bits_s1_pteidx_4` | 一级 pte 索引 4 | `E-RTL-PORTS` |
| `IO-051` | `tlb.response` | `tlb_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:98` | `O/1` | Generated | `io_tlb_resp_bits_s1_pteidx_5` | 一级 pte 索引 5 | `E-RTL-PORTS` |
| `IO-052` | `tlb.response` | `tlb_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:99` | `O/1` | Generated | `io_tlb_resp_bits_s1_pteidx_6` | 一级 pte 索引 6 | `E-RTL-PORTS` |
| `IO-053` | `tlb.response` | `tlb_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:100` | `O/1` | Generated | `io_tlb_resp_bits_s1_pteidx_7` | 一级 pte 索引 7 | `E-RTL-PORTS` |
| `IO-054` | `tlb.response` | `tlb_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:101` | `O/1` | Generated | `io_tlb_resp_bits_s1_pf` | 一级页故障标志 | `E-RTL-PORTS` |
| `IO-055` | `tlb.response` | `tlb_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:102` | `O/1` | Generated | `io_tlb_resp_bits_s1_af` | 一级访问故障标志 | `E-RTL-PORTS` |
| `IO-056` | `tlb.response` | `tlb_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:103` | `O/38` | Generated | `io_tlb_resp_bits_s2_entry_tag` | 二级页表项 tag | `E-RTL-PORTS` |
| `IO-057` | `tlb.response` | `tlb_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:104` | `O/14` | Generated | `io_tlb_resp_bits_s2_entry_vmid` | 二级页表项 vmid | `E-RTL-PORTS` |
| `IO-058` | `tlb.response` | `tlb_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:105` | `O/1` | Generated | `io_tlb_resp_bits_s2_entry_n` | 二级页表项 N 位 | `E-RTL-PORTS` |
| `IO-059` | `tlb.response` | `tlb_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:106` | `O/2` | Generated | `io_tlb_resp_bits_s2_entry_pbmt` | 二级页表项 pbmt | `E-RTL-PORTS` |
| `IO-060` | `tlb.response` | `tlb_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:107` | `O/38` | Generated | `io_tlb_resp_bits_s2_entry_ppn` | 二级页表项 ppn | `E-RTL-PORTS` |
| `IO-061` | `tlb.response` | `tlb_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:108` | `O/1` | Generated | `io_tlb_resp_bits_s2_entry_perm_d` | 二级页表项 D 权限 | `E-RTL-PORTS` |
| `IO-062` | `tlb.response` | `tlb_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:109` | `O/1` | Generated | `io_tlb_resp_bits_s2_entry_perm_a` | 二级页表项 A 权限 | `E-RTL-PORTS` |
| `IO-063` | `tlb.response` | `tlb_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:110` | `O/1` | Generated | `io_tlb_resp_bits_s2_entry_perm_x` | 二级页表项 X 权限 | `E-RTL-PORTS` |
| `IO-064` | `tlb.response` | `tlb_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:111` | `O/1` | Generated | `io_tlb_resp_bits_s2_entry_perm_w` | 二级页表项 W 权限 | `E-RTL-PORTS` |
| `IO-065` | `tlb.response` | `tlb_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:112` | `O/1` | Generated | `io_tlb_resp_bits_s2_entry_perm_r` | 二级页表项 R 权限 | `E-RTL-PORTS` |
| `IO-066` | `tlb.response` | `tlb_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:113` | `O/2` | Generated | `io_tlb_resp_bits_s2_entry_level` | 二级页表项 level | `E-RTL-PORTS` |
| `IO-067` | `tlb.response` | `tlb_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:114` | `O/1` | Generated | `io_tlb_resp_bits_s2_gpf` | 二级客户页故障标志 | `E-RTL-PORTS` |
| `IO-068` | `tlb.response` | `tlb_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:115` | `O/1` | Generated | `io_tlb_resp_bits_s2_gaf` | 二级客户访问故障标志 | `E-RTL-PORTS` |
| `IO-069` | `ptw.request` | `ptw_req_0` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:116` | `I/1` | Generated | `io_ptw_req_0_ready` | PTW 请求通道 ready | `E-RTL-PORTS` |
| `IO-070` | `ptw.request` | `ptw_req_0` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:117` | `O/1` | Generated | `io_ptw_req_0_valid` | PTW 请求通道 valid | `E-RTL-PORTS` |
| `IO-071` | `ptw.request` | `ptw_req_0` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:118` | `O/38` | Generated | `io_ptw_req_0_bits_vpn` | 转发 vpn | `E-RTL-PORTS` |
| `IO-072` | `ptw.request` | `ptw_req_0` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:119` | `O/2` | Generated | `io_ptw_req_0_bits_s2xlate` | 转发两阶段转换类型 | `E-RTL-PORTS` |
| `IO-073` | `ptw.response` | `ptw_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:120` | `O/1` | Generated | `io_ptw_resp_ready` | PTW 响应通道 ready | `E-RTL-PORTS` |
| `IO-074` | `ptw.response` | `ptw_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:121` | `I/1` | Generated | `io_ptw_resp_valid` | PTW 响应通道 valid | `E-RTL-PORTS` |
| `IO-075` | `ptw.response` | `ptw_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:122` | `I/2` | Generated | `io_ptw_resp_bits_s2xlate` | 响应两阶段转换类型 | `E-RTL-PORTS` |
| `IO-076` | `ptw.response` | `ptw_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:123` | `I/35` | Generated | `io_ptw_resp_bits_s1_entry_tag` | 一级页表项 tag | `E-RTL-PORTS` |
| `IO-077` | `ptw.response` | `ptw_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:124` | `I/16` | Generated | `io_ptw_resp_bits_s1_entry_asid` | 一级页表项 asid | `E-RTL-PORTS` |
| `IO-078` | `ptw.response` | `ptw_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:125` | `I/14` | Generated | `io_ptw_resp_bits_s1_entry_vmid` | 一级页表项 vmid | `E-RTL-PORTS` |
| `IO-079` | `ptw.response` | `ptw_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:126` | `I/1` | Generated | `io_ptw_resp_bits_s1_entry_n` | 一级页表项 N 位 | `E-RTL-PORTS` |
| `IO-080` | `ptw.response` | `ptw_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:127` | `I/2` | Generated | `io_ptw_resp_bits_s1_entry_pbmt` | 一级页表项 pbmt | `E-RTL-PORTS` |
| `IO-081` | `ptw.response` | `ptw_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:128` | `I/1` | Generated | `io_ptw_resp_bits_s1_entry_perm_d` | 一级页表项 D 权限 | `E-RTL-PORTS` |
| `IO-082` | `ptw.response` | `ptw_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:129` | `I/1` | Generated | `io_ptw_resp_bits_s1_entry_perm_a` | 一级页表项 A 权限 | `E-RTL-PORTS` |
| `IO-083` | `ptw.response` | `ptw_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:130` | `I/1` | Generated | `io_ptw_resp_bits_s1_entry_perm_g` | 一级页表项 G 权限 | `E-RTL-PORTS` |
| `IO-084` | `ptw.response` | `ptw_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:131` | `I/1` | Generated | `io_ptw_resp_bits_s1_entry_perm_u` | 一级页表项 U 权限 | `E-RTL-PORTS` |
| `IO-085` | `ptw.response` | `ptw_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:132` | `I/1` | Generated | `io_ptw_resp_bits_s1_entry_perm_x` | 一级页表项 X 权限 | `E-RTL-PORTS` |
| `IO-086` | `ptw.response` | `ptw_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:133` | `I/1` | Generated | `io_ptw_resp_bits_s1_entry_perm_w` | 一级页表项 W 权限 | `E-RTL-PORTS` |
| `IO-087` | `ptw.response` | `ptw_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:134` | `I/1` | Generated | `io_ptw_resp_bits_s1_entry_perm_r` | 一级页表项 R 权限 | `E-RTL-PORTS` |
| `IO-088` | `ptw.response` | `ptw_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:135` | `I/2` | Generated | `io_ptw_resp_bits_s1_entry_level` | 一级页表项 level | `E-RTL-PORTS` |
| `IO-089` | `ptw.response` | `ptw_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:136` | `I/1` | Generated | `io_ptw_resp_bits_s1_entry_v` | 一级页表项 V 位 | `E-RTL-PORTS` |
| `IO-090` | `ptw.response` | `ptw_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:137` | `I/41` | Generated | `io_ptw_resp_bits_s1_entry_ppn` | 一级页表项 ppn | `E-RTL-PORTS` |
| `IO-091` | `ptw.response` | `ptw_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:138` | `I/3` | Generated | `io_ptw_resp_bits_s1_addr_low` | 一级地址低位 | `E-RTL-PORTS` |
| `IO-092` | `ptw.response` | `ptw_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:139` | `I/3` | Generated | `io_ptw_resp_bits_s1_ppn_low_0` | 一级 ppn 低位 0 | `E-RTL-PORTS` |
| `IO-093` | `ptw.response` | `ptw_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:140` | `I/3` | Generated | `io_ptw_resp_bits_s1_ppn_low_1` | 一级 ppn 低位 1 | `E-RTL-PORTS` |
| `IO-094` | `ptw.response` | `ptw_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:141` | `I/3` | Generated | `io_ptw_resp_bits_s1_ppn_low_2` | 一级 ppn 低位 2 | `E-RTL-PORTS` |
| `IO-095` | `ptw.response` | `ptw_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:142` | `I/3` | Generated | `io_ptw_resp_bits_s1_ppn_low_3` | 一级 ppn 低位 3 | `E-RTL-PORTS` |
| `IO-096` | `ptw.response` | `ptw_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:143` | `I/3` | Generated | `io_ptw_resp_bits_s1_ppn_low_4` | 一级 ppn 低位 4 | `E-RTL-PORTS` |
| `IO-097` | `ptw.response` | `ptw_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:144` | `I/3` | Generated | `io_ptw_resp_bits_s1_ppn_low_5` | 一级 ppn 低位 5 | `E-RTL-PORTS` |
| `IO-098` | `ptw.response` | `ptw_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:145` | `I/3` | Generated | `io_ptw_resp_bits_s1_ppn_low_6` | 一级 ppn 低位 6 | `E-RTL-PORTS` |
| `IO-099` | `ptw.response` | `ptw_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:146` | `I/3` | Generated | `io_ptw_resp_bits_s1_ppn_low_7` | 一级 ppn 低位 7 | `E-RTL-PORTS` |
| `IO-100` | `ptw.response` | `ptw_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:147` | `I/1` | Generated | `io_ptw_resp_bits_s1_valididx_0` | 一级有效索引 0 | `E-RTL-PORTS` |
| `IO-101` | `ptw.response` | `ptw_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:148` | `I/1` | Generated | `io_ptw_resp_bits_s1_valididx_1` | 一级有效索引 1 | `E-RTL-PORTS` |
| `IO-102` | `ptw.response` | `ptw_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:149` | `I/1` | Generated | `io_ptw_resp_bits_s1_valididx_2` | 一级有效索引 2 | `E-RTL-PORTS` |
| `IO-103` | `ptw.response` | `ptw_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:150` | `I/1` | Generated | `io_ptw_resp_bits_s1_valididx_3` | 一级有效索引 3 | `E-RTL-PORTS` |
| `IO-104` | `ptw.response` | `ptw_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:151` | `I/1` | Generated | `io_ptw_resp_bits_s1_valididx_4` | 一级有效索引 4 | `E-RTL-PORTS` |
| `IO-105` | `ptw.response` | `ptw_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:152` | `I/1` | Generated | `io_ptw_resp_bits_s1_valididx_5` | 一级有效索引 5 | `E-RTL-PORTS` |
| `IO-106` | `ptw.response` | `ptw_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:153` | `I/1` | Generated | `io_ptw_resp_bits_s1_valididx_6` | 一级有效索引 6 | `E-RTL-PORTS` |
| `IO-107` | `ptw.response` | `ptw_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:154` | `I/1` | Generated | `io_ptw_resp_bits_s1_valididx_7` | 一级有效索引 7 | `E-RTL-PORTS` |
| `IO-108` | `ptw.response` | `ptw_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:155` | `I/1` | Generated | `io_ptw_resp_bits_s1_pteidx_0` | 一级 pte 索引 0 | `E-RTL-PORTS` |
| `IO-109` | `ptw.response` | `ptw_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:156` | `I/1` | Generated | `io_ptw_resp_bits_s1_pteidx_1` | 一级 pte 索引 1 | `E-RTL-PORTS` |
| `IO-110` | `ptw.response` | `ptw_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:157` | `I/1` | Generated | `io_ptw_resp_bits_s1_pteidx_2` | 一级 pte 索引 2 | `E-RTL-PORTS` |
| `IO-111` | `ptw.response` | `ptw_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:158` | `I/1` | Generated | `io_ptw_resp_bits_s1_pteidx_3` | 一级 pte 索引 3 | `E-RTL-PORTS` |
| `IO-112` | `ptw.response` | `ptw_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:159` | `I/1` | Generated | `io_ptw_resp_bits_s1_pteidx_4` | 一级 pte 索引 4 | `E-RTL-PORTS` |
| `IO-113` | `ptw.response` | `ptw_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:160` | `I/1` | Generated | `io_ptw_resp_bits_s1_pteidx_5` | 一级 pte 索引 5 | `E-RTL-PORTS` |
| `IO-114` | `ptw.response` | `ptw_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:161` | `I/1` | Generated | `io_ptw_resp_bits_s1_pteidx_6` | 一级 pte 索引 6 | `E-RTL-PORTS` |
| `IO-115` | `ptw.response` | `ptw_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:162` | `I/1` | Generated | `io_ptw_resp_bits_s1_pteidx_7` | 一级 pte 索引 7 | `E-RTL-PORTS` |
| `IO-116` | `ptw.response` | `ptw_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:163` | `I/1` | Generated | `io_ptw_resp_bits_s1_pf` | 一级页故障标志 | `E-RTL-PORTS` |
| `IO-117` | `ptw.response` | `ptw_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:164` | `I/1` | Generated | `io_ptw_resp_bits_s1_af` | 一级访问故障标志 | `E-RTL-PORTS` |
| `IO-118` | `ptw.response` | `ptw_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:165` | `I/38` | Generated | `io_ptw_resp_bits_s2_entry_tag` | 二级页表项 tag | `E-RTL-PORTS` |
| `IO-119` | `ptw.response` | `ptw_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:166` | `I/14` | Generated | `io_ptw_resp_bits_s2_entry_vmid` | 二级页表项 vmid | `E-RTL-PORTS` |
| `IO-120` | `ptw.response` | `ptw_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:167` | `I/1` | Generated | `io_ptw_resp_bits_s2_entry_n` | 二级页表项 N 位 | `E-RTL-PORTS` |
| `IO-121` | `ptw.response` | `ptw_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:168` | `I/2` | Generated | `io_ptw_resp_bits_s2_entry_pbmt` | 二级页表项 pbmt | `E-RTL-PORTS` |
| `IO-122` | `ptw.response` | `ptw_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:169` | `I/38` | Generated | `io_ptw_resp_bits_s2_entry_ppn` | 二级页表项 ppn | `E-RTL-PORTS` |
| `IO-123` | `ptw.response` | `ptw_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:170` | `I/1` | Generated | `io_ptw_resp_bits_s2_entry_perm_d` | 二级页表项 D 权限 | `E-RTL-PORTS` |
| `IO-124` | `ptw.response` | `ptw_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:171` | `I/1` | Generated | `io_ptw_resp_bits_s2_entry_perm_a` | 二级页表项 A 权限 | `E-RTL-PORTS` |
| `IO-125` | `ptw.response` | `ptw_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:172` | `I/1` | Generated | `io_ptw_resp_bits_s2_entry_perm_x` | 二级页表项 X 权限 | `E-RTL-PORTS` |
| `IO-126` | `ptw.response` | `ptw_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:173` | `I/1` | Generated | `io_ptw_resp_bits_s2_entry_perm_w` | 二级页表项 W 权限 | `E-RTL-PORTS` |
| `IO-127` | `ptw.response` | `ptw_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:174` | `I/1` | Generated | `io_ptw_resp_bits_s2_entry_perm_r` | 二级页表项 R 权限 | `E-RTL-PORTS` |
| `IO-128` | `ptw.response` | `ptw_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:175` | `I/2` | Generated | `io_ptw_resp_bits_s2_entry_level` | 二级页表项 level | `E-RTL-PORTS` |
| `IO-129` | `ptw.response` | `ptw_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:176` | `I/1` | Generated | `io_ptw_resp_bits_s2_gpf` | 二级客户页故障标志 | `E-RTL-PORTS` |
| `IO-130` | `ptw.response` | `ptw_resp` | `inputs/PTWRepeaterNB/PTWRepeaterNB.sv:177` | `I/1` | Generated | `io_ptw_resp_bits_s2_gaf` | 二级客户访问故障标志 | `E-RTL-PORTS` |

端口表覆盖当前 RTL 的全部 131 个端口，无 inout、无 unpacked 数组。各通道的接受条件与载荷保持约束如下：`tlb.request.ready` 仅在请求槽空闲时为 1；`ptw.request` 的 valid 与载荷保持到 PTW 接受或维护清零；`ptw.response.ready` 仅在响应缓冲空闲时为 1；`tlb.response` 的 valid 与载荷保持到 TLB 消费或维护清零。

## 附录 B：参数、编码、状态与复位

### 参数与配置

| 参数 ID | 参数 / 派生常量 | 配置值 | 约束或裁剪 | 证据 |
| --- | --- | --- | --- | --- |
| `PARAM-01` | Elaboration 参数与宏覆盖 | 无；`files` 为 `DelayN_6.sv` 与 `PTWRepeaterNB.sv`，`defines`、`parameters`、`include_dirs` 均为空 | 端口宽度与行为由源码固定，不可通过本配置裁剪 | `E-MAN-01` |
| `PARAM-02` | 请求槽载荷宽度 | vpn 38 位、s2xlate 2 位 | 与 `tlb.request` 和 `ptw.request` 声明一致 | `E-RTL-01` |
| `PARAM-03` | 维护延迟深度 | 2 级寄存器 | 由 `DelayN_6` 实例固定，无参数化 | `E-RTL-03`、`E-REL-7D8F3C7B79FE` |

### 编码、状态与复位

| 状态/编码 ID | 名称或编码 | 进入条件 | 退出条件 | reset 值 / 复位行为 | 证据 |
| --- | --- | --- | --- | --- | --- |

模块没有对外公开的状态或协议编码，只有 ready/valid 握手电平；因此上表不适用，保留表头并以 E-RTL-01 说明。`control.reset` 为异步高有效：复位有效时立即把 `tlb.request.ready`、`ptw.response.ready` 置 1，把 `ptw.request.valid`、`tlb.response.valid` 置 0；载荷寄存器与两级维护延迟不受复位影响。E-RTL-02、E-RTL-03。

## 附录 C：范围、文档控制、证据与版本变更

### 范围与文档控制

| 项目 | 内容 |
| --- | --- |
| 使用模板版本 | v6.0.0 |
| DUT / 顶层模块 | `PTWRepeaterNB` |
| Elaborated RTL 顶层 | `PTWRepeaterNB` |
| 文档状态 | Draft |
| RTL/source 基线 | `adec9a8851352dafdd7141eede86d183f9c657f4c07201914bd35a51fa2b08bc`（manifest）；上游提交 `e716c765824900ff78816b92ac827fd4aa2cab35`（source.json） |
| 适用配置 | `Generic` |
| RTL 生成状态 | `provided` |
| RTL 证据 | `outputs/evidence/manifest.json`；131 ports；`rtl_sha256=2c78ee77ff0a0bed04033e02fa3651b99db49069529a057a789ee28490a3baa4` |
| Mermaid 图形源码 | `1` |
| 生成日期 | `2026-12-10` |

| 范围或条件 | 裁定 | 理由 / 证据 |
| --- | --- | --- |
| DUT 边界 | `included：PTWRepeaterNB 顶层及其 DelayN_6 实例` | `E-RTL-01`、`E-REL-7D8F3C7B79FE` |
| 相关模块源码（支撑正文的） | `DelayN_6.sv` | `E-REL-7D8F3C7B79FE` |
| 未覆盖验证 | `仿真、综合、回归、断言编译、formal、coverage` | `OPEN-VERIFY-01` |
| 特性门控 | `not applicable：无参数与条件编译分支影响功能` | `E-MAN-01` |

### 证据与版本变更

| Evidence ID | 类型 | 来源位置 | Commit / 配置 | 支持内容 |
| --- | --- | --- | --- | --- |
| `E-RTL-01` | RTL/ports | `outputs/evidence/PTWRepeaterNB.sv:46-178` | `e716c7658/Generic` | 顶层端口声明与方向位宽 |
| `E-RTL-02` | RTL | `outputs/evidence/PTWRepeaterNB.preprocessed.sv:322-395` | `e716c7658/Generic` | 请求与响应字段锁存、占用更新、异步复位分支（预处理视图） |
| `E-RTL-03` | RTL | `outputs/evidence/PTWRepeaterNB.preprocessed.sv:479-547` | `e716c7658/Generic` | DelayN_6 实例、ready/valid 与响应字段输出驱动（预处理视图） |
| `E-RTL-PORTS` | RTL/ports | `outputs/evidence/ports.csv:1-132` | `e716c7658/Generic` | 131 个端口的解析后方向、位宽与原始声明行 |
| `E-REL-7D8F3C7B79FE` | Related source | `inputs/PTWRepeaterNB/DelayN_6.sv:46-78` | `e716c7658/Generic；sha256=2974e300874a9b0873745582b8d995a81907d274866b97e143ae7787ee21ed25` | 两级同步延迟，`io_out` 为 `io_in` 延迟两拍 |
| `E-MAN-01` | Manifest | `outputs/evidence/manifest.json:1-66` | `e716c7658/Generic` | 配置、基线摘要、端口统计与工具版本 |

| 版本变更 ID | 变更类型 | 本次变更 | 影响范围 | 依据 |
| --- | --- | --- | --- | --- |
| `CHANGE-01` | Initial | 初始文档，覆盖请求/响应中继、维护清零与复位 | 全部章节 | `E-RTL-01`、`E-RTL-02`、`E-RTL-03`、`E-REL-7D8F3C7B79FE`、`OPEN-VERIFY-01` |

## 附录 D：CK 追溯矩阵

### 功能组与 FC

| FC | 所属 FG | 验证目标 | 关联行为 | Testplan 行 |
| --- | --- | --- | --- | --- |
| `FC-INPUT-CONTRACT` | `FG-API` | 生产者载荷稳定与响应合法 | `P-ENTRY-REQ` | 1 |
| `FC-REQ-FORWARD` | `FG-CORE` | 请求入口、目标接受与释放 | `P-ENTRY-REQ`、`P-FORWARD-REQ` | 2,3 |
| `FC-RESP-FORWARD` | `FG-CORE` | 响应进入、消费与释放 | `P-ACCEPT-RESP`、`P-DELIVER-RESP` | 4,5 |
| `FC-RECOVERY` | `FG-RECOVERY` | 维护清零、竞争与复位恢复 | `P-FLUSH`、`P-RESET` | 6,7,8,10 |
| `FC-BOUNDARY` | `FG-BOUNDARY` | 单槽容量、背靠背与同时占用 | `P-ENTRY-REQ`、`P-DELIVER-RESP` | 9 |

### CK 追溯

| CK | FC | 检查目标 | Style | 属性状态 | Test Case | Coverage | 签核状态 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `CK-API-REQ` | `FC-INPUT-CONTRACT` | 输入载荷稳定 | Assume | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-REQ-ACCEPT` | `FC-REQ-FORWARD` | 请求载荷一致与释放 | Seq | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-REQ-BACKPRESSURE` | `FC-REQ-FORWARD` | 请求背压保持 | Seq | Planned | `CASE-BACKPRESSURE` | `COV-BACKPRESSURE` | OPEN |
| `CK-RESP-ACCEPT` | `FC-RESP-FORWARD` | 响应全字段一致与释放 | Seq | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-RESP-BACKPRESSURE` | `FC-RESP-FORWARD` | 响应背压保持 | Seq | Planned | `CASE-BACKPRESSURE` | `COV-BACKPRESSURE` | OPEN |
| `CK-FLUSH` | `FC-RECOVERY` | 维护清零与延迟 | Assert | Planned | `CASE-RECOVERY` | `COV-RECOVERY` | OPEN |
| `CK-FLUSH-RACE` | `FC-RECOVERY` | 清零同拍竞争 | Seq | Planned | `CASE-RECOVERY` | `COV-RECOVERY` | OPEN |
| `CK-RESET` | `FC-RECOVERY` | 异步复位恢复 | Assert | Planned | `CASE-RESET` | `COV-RECOVERY` | OPEN |
| `CK-COVER-BOUNDARY` | `FC-BOUNDARY` | 容量与背靠背可达 | Cover | Planned | `CASE-BOUNDARY` | `COV-BOUNDARY` | OPEN |
| `CK-COVER-FLUSH` | `FC-RECOVERY` | 维护来源交叉可达 | Cover | Planned | `CASE-RECOVERY` | `COV-RECOVERY` | OPEN |

## 附录 E：场景视角 Test Case

### CASE-NORMAL：单次请求响应往返

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| TLB 请求方、DUT、PTW | 请求槽与响应缓冲均空闲，复位已释放 | `tlb.request` 一次合法请求；随后 `ptw.response` 一次合法响应 | `ptw.request` 载荷等于入口值；`tlb.response` 全字段等于 PTW 值 | `FC-REQ-FORWARD`、`FC-RESP-FORWARD`，`CK-REQ-ACCEPT`、`CK-RESP-ACCEPT` |

**参与者与前置条件**：TLB 在请求槽空闲时发起请求并保持载荷；PTW 在看到 `ptw.request.valid` 后按 ready 接受，并在若干周期后返回响应；TLB 在 `tlb.response.valid` 后按 ready 消费。

1. TLB 驱动 `tlb.request.valid=1`，携带已知 vpn 与 s2xlate。
2. 入口握手后等待下一周期，检查 `ptw.request` 载荷并保持到 PTW 接受。
3. PTW 返回响应，检查下一周期 `tlb.response` 全字段一致，并在 TLB 消费后检查 ready 恢复。

**验收标准**：两处载荷逐字段一致，两次释放后的下一周期 ready 为 1；引用 P-ENTRY-REQ、P-FORWARD-REQ、P-ACCEPT-RESP、P-DELIVER-RESP、CK-REQ-ACCEPT、CK-RESP-ACCEPT、COV-NORMAL。

### CASE-BACKPRESSURE：单槽背压与双占用

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| TLB 请求方、DUT、PTW | 请求已进入请求槽，PTW 暂不就绪 | PTW 保持 `ptw.request.ready=0` 多个周期；TLB 保持 valid 或再次请求 | `tlb.request.ready=0`，`ptw.request` 载荷保持；释放后恢复 | `FC-REQ-FORWARD`、`FC-RESP-FORWARD`，`CK-REQ-BACKPRESSURE`、`CK-RESP-BACKPRESSURE` |

**参与者与前置条件**：请求与响应可同时各占一项；PTW 或 TLB 的 ready 长时间为 0。等待分箱按 `valid=1 且 ready=0` 的拍采样，不要求完成握手。

1. 接受一个请求后保持 PTW ready 为 0，观察 `tlb.request.ready` 与载荷保持。
2. 同时让 PTW 返回响应并保持 TLB ready 为 0，观察 `ptw.response.ready` 与载荷保持。
3. 分别释放 PTW 与 TLB ready，观察下一周期恢复。

**验收标准**：等待期间无覆盖、无丢失，释放后的载荷与释放前一致；引用 P-ENTRY-REQ、P-FORWARD-REQ、P-ACCEPT-RESP、P-DELIVER-RESP、CK-REQ-BACKPRESSURE、CK-RESP-BACKPRESSURE、COV-BACKPRESSURE。

### CASE-RECOVERY：维护清零与竞争

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| TLB 请求方、DUT、PTW、维护控制 | 请求或响应处于占用，或二者同时占用 | 五路维护源单拍或组合脉冲 | 约 3 周期后 ready 恢复、valid 撤销；已握手事务不回滚 | `FC-RECOVERY`，`CK-FLUSH`、`CK-FLUSH-RACE` |

**参与者与前置条件**：分别构造请求占用、响应占用、双占用和无在途事务四种历史，并对五路维护源逐一施加。

1. 建立指定在途历史后施加维护脉冲。
2. 在清零生效沿同时安排或不安排 PTW 接受、TLB 消费与新入口接受。
3. 观察 ready/valid 与已完成事务的结果。

**验收标准**：清零沿前完成的事务保留，清零沿仍占用的事务丢弃，恢复后的新事务载荷正确；引用 P-FLUSH、CK-FLUSH、CK-FLUSH-RACE、COV-RECOVERY。

### CASE-RESET：复位恢复

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| 复位控制、DUT、TLB 请求方、PTW | 空闲、请求占用或响应占用 | `control.reset` 异步拉高后再释放 | 立即 ready=1、valid=0；释放后可重新接受 | `FC-RECOVERY`，`CK-RESET` |

**参与者与前置条件**：复位可在任意在途状态下拉高；释放时应保持维护输入为 0，并对首个事务预留隔离窗口。

1. 在指定状态下拉高 `control.reset`，不依赖时钟边沿观察四个握手输出。
2. 释放复位，施加一次新请求。
3. 检查新请求的接受、转发与响应回送。

**验收标准**：复位期间两个 ready 为 1、两个 valid 为 0；释放后首个事务行为正确，或记录延迟链导致的非预期清除；引用 P-RESET、CK-RESET、COV-RECOVERY。

### CASE-BOUNDARY：容量与背靠背边界

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| TLB 请求方、DUT、PTW | 单槽容量边界 | 背靠背请求/响应，满槽时继续请求 | 满槽拒绝并保持；释放后下一周期接受 | `FC-BOUNDARY`，`CK-COVER-BOUNDARY` |

**参与者与前置条件**：在请求槽或响应缓冲占用时继续驱动 valid，并在释放的同拍或下一拍发起新事务。

1. 占满请求槽并继续请求，观察 `tlb.request.ready` 与载荷保持。
2. PTW 接受后立即发起下一请求，测量最小间隔。
3. 对响应缓冲重复相同步骤，并构造请求与响应同时占用。

**验收标准**：满槽拒绝、释放后恢复、背靠背间隔与双占用均符合；引用 P-ENTRY-REQ、P-DELIVER-RESP、CK-COVER-BOUNDARY、COV-BOUNDARY。

<!-- rtl2spec: {"config": "Generic", "date": "2026-12-10", "generation_status": "provided", "module": "PTWRepeaterNB", "rtl_sha256": "2c78ee77ff0a0bed04033e02fa3651b99db49069529a057a789ee28490a3baa4", "source_baseline": "adec9a8851352dafdd7141eede86d183f9c657f4c07201914bd35a51fa2b08bc", "template_version": "v6.0.0"} -->
