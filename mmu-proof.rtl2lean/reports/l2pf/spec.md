
# L2TlbPrefetch 设计与功能检测点文档

> 模板结构版本：v6.0.0

## 文档摘要

**模块职责**

L2TlbPrefetch 是位于二级 TLB 预取路径上的请求生成单元：它观测上游送入的一个虚拟页号，按“组索引加一”的规律推导下一组候选页号，并用 4 项已发出历史做去重，最终通过单条 ready/valid 请求通道把候选请求连同地址级翻译模式提示交给下游。模块不执行地址翻译、不访问存储阵列、不接收翻译响应。

**输入与生产者**

- `request.valid`、`request.vpn`：由上游 TLB 流水提供，用于给出触发预取计算的虚拟页号；接口没有输入 ready。
- `config.vsatp_mode`、`config.hgatp_mode`、`config.priv_virt`：由 CSR/特权状态提供，用于实时合成输出翻译模式提示。
- `config.satp_changed`、`config.vsatp_changed`、`config.hgatp_changed`、`config.priv_virt_changed`、`recovery.sfence`：由 CSR 与 sfence 控制提供，用于取消在途候选并失效历史。
- `control.clock`、`control.reset`：由系统时钟与复位控制提供。

**输出与消费者**

- `response.valid`、`response.vpn`、`response.s2xlate`：由下游预取消费者接收，用于发起一次下一组页表预取请求。
- `response.ready`：由下游消费者给出，表示当拍接受该请求。

**关键概念**

- **候选组**：由输入页号的高位组索引加一、低 3 位清零得到的页号，作为一次预取目标。
- **发出历史**：记录最近被下游接受的 4 个候选组号及其有效位，用于抑制重复预取。
- **翻译模式提示**：由 `priv_virt`、`vsatp_mode`、`hgatp_mode` 实时合成的 2 位编码，不随请求锁存。

**关键延迟与容量**

- 典型时延：输入在时钟沿被采样后，候选页号与输出有效在下一拍可见；翻译模式提示为同拍组合输出。
- 吞吐与容量：输出通道每拍最多接受 1 个请求；发出历史上限 4 项；输入侧不排队，背压期间的新输入会覆盖尚未消费的候选。

**验证范围**

本次覆盖候选生成、去重抑制、输出保持与消费、4 项历史轮转、翻译模式实时编码以及 flush/复位取消；未执行仿真、综合、断言编译、形式化与覆盖率统计。

**开放项**

OPEN-VERIF-01（未运行动态/形式化验证）、OPEN-API-01（背压期间输出载荷可被新输入覆盖的协议前提）、OPEN-SEM-01（输出翻译模式位与上游符号命名的对应关系未核对）。

## 设计概览

### 职责与边界

L2TlbPrefetch 负责把一次输入页号转换为“下一组”预取候选，并在未被历史命中的情况下把它作为请求推给下游。边界内的职责包括：输入采样、候选计算、历史去重、单条请求的输出握手、4 项发出历史的维护、flush 与复位导致的取消。边界外的工作包括：页表遍历、翻译结果生成、预取响应处理、预取调度和请求排序；本模块没有响应输入通道，下游的 `response.ready` 是唯一反馈。相关行为见 P-CANDIDATE、P-OUTPUT-VALID、P-HISTORY、P-S2XLATE、P-FLUSH，证据见 E-RTL-01 与 E-RTL-PORTS。

### 事务模型

1. **产生**：上游在需要预取时给出 `request.valid` 与稳定的 `request.vpn`。
2. **接受**：输入侧没有 ready，DUT 在 `request.valid` 为高的每个时钟沿采样页号并更新候选寄存器；不排队、不反压。输出侧只有在 `response.valid` 与 `response.ready` 同拍为高时才视为目标接受并消费。
3. **处理**：由输入页号的高位组索引加一、低 3 位清零形成候选组；与 4 项已发出历史比较，未命中且无 flush 时把候选作为新的待发请求；翻译模式提示由当前配置实时合成。
4. **完成**：下游置起 `response.ready` 接受请求后，该候选在下一拍写入发出历史的当前轮转槽位，轮转指针前进，历史有效位置位。
5. **取消与恢复**：`recovery.sfence` 或任一 `*_changed` 事件为高时形成 flush，在同一时钟沿清除输出有效与全部历史有效位，不写历史；异步复位清除输出有效、历史有效位与轮转指针。已消费的历史条目在 flush 后不再参与去重。

### 数据与控制通路

| 逻辑接口 | 生产者 / 消费者 | 方向 | 事务阶段 | 有效与背压约束 |
| --- | --- | --- | --- | --- |
| `control.clock` | 时钟源 / DUT | 控制 | 全局 | 上升沿采样 |
| `control.reset` | 复位源 / DUT | 控制 | 取消、恢复 | 异步高有效 |
| `recovery.sfence` | sfence 控制 / DUT | 控制 | 取消、恢复 | 为高即参与 flush |
| `config.satp_changed` | CSR / DUT | 控制 | 取消、恢复 | 为高即参与 flush |
| `config.vsatp_mode` | CSR / DUT | 配置 | 处理 | 组合参与 `response.s2xlate`，不锁存 |
| `config.vsatp_changed` | CSR / DUT | 控制 | 取消、恢复 | 为高即参与 flush |
| `config.hgatp_mode` | CSR / DUT | 配置 | 处理 | 组合参与 `response.s2xlate`，不锁存 |
| `config.hgatp_changed` | CSR / DUT | 控制 | 取消、恢复 | 为高即参与 flush |
| `config.priv_virt` | CSR / DUT | 配置 | 处理 | 组合参与 `response.s2xlate`，不锁存 |
| `config.priv_virt_changed` | CSR / DUT | 控制 | 取消、恢复 | 为高即参与 flush |
| `request.valid` | 上游 TLB 流水 / DUT | 输入 | 产生、接受 | 无 ready，当拍采样 |
| `request.vpn` | 上游 TLB 流水 / DUT | 输入 | 产生、接受 | 无 ready；valid 为高时须稳定 |
| `response.ready` | 下游消费者 / DUT | 输入 | 完成 | 与 valid 同拍为高才消费并推进历史 |
| `response.valid` | DUT / 下游预取消费者 | 输出 | 处理、完成 | 由输出寄存器保持到被接受 |
| `response.vpn` | DUT / 下游预取消费者 | 输出 | 处理、完成 | 背压期间可能被新输入改写（OPEN-API-01） |
| `response.s2xlate` | DUT / 下游预取消费者 | 输出 | 处理、完成 | 实时组合值，不随请求锁存 |

正常数据路径是 `request.vpn` → 候选计算 → 去重判定 → 输出寄存器 → `response.*`。控制路径是 flush 与 reset，它们清除输出有效和历史有效位。没有错误通道，也没有响应回流；被 flush 取消的候选不会在恢复后重放。P-CANDIDATE、P-FLUSH。

### 关键资源与冲突

| 资源 | 类型 / 容量 | 写入 / 产生 | 读取 / 消费 | 冲突 / 优先级 | 观测点 |
| --- | --- | --- | --- | --- | --- |
| 输出有效与载荷寄存器 | `entry` / 1 项 | `request.valid` 命中新候选或保持 | `response.ready` 消费或 flush/复位清除 | 同拍消费时可用新输入替换；flush/复位优先清零 | `response.valid`、`response.vpn` |
| 发出历史组号 | `entry` / 4 项 | 每次输出被消费写入当前轮转槽位 | 候选去重比较 | flush 使全部条目失效 | 去重抑制事件、`response.valid` |
| 历史有效位 | `entry` / 4 位 | 消费时置位 | 去重比较 | flush 清零 | 去重抑制事件 |
| 轮转指针 | 计数器 / 2 位 | 每次消费后加一，满后回零 | 选择写入槽位 | 与消费同拍推进 | 历史写入序列 |

模块没有 SRAM、队列或仲裁器；唯一冲突是同一拍“消费旧请求”与“采样新输入”同时发生，此时旧请求写入历史、新候选进入输出寄存器，两者互不阻塞。P-OUTPUT-VALID、P-HISTORY。

### 时序与状态

输入在 `request.valid` 为高的时钟沿被采样，候选页号与输出有效在下一拍建立；若下游迟迟不就绪，输出有效保持，候选页号也可能因新的输入采样而改变。`response.ready` 与 `response.valid` 同拍为高的那个时钟沿完成消费，并在下一拍写入历史与推进轮转指针。`response.s2xlate` 是当前配置的组合函数，和输出寄存器无关，配置变化会立即反映到尚未被消费的请求上。复位异步拉低输出有效并清除历史有效位与轮转指针；复位不改变候选寄存器与历史组号寄存器的内容，因此复位期间 `response.vpn` 不作为有效数据。无公开的运行状态机，公开编码仅为 `response.s2xlate`。E-RTL-01、E-RTL-09。

```mermaid
flowchart LR
    P[上游 TLB 流水]
    C[下游预取消费者]
    R[flush / reset 控制]
    subgraph DUT["DUT: L2TlbPrefetch"]
        IN[request 采样与候选计算]
        CORE[去重与输出保持]
        HIST[4 项发出历史]
        OUT[response 输出]
        IN --> CORE
        CORE --> OUT
        OUT -.->|消费后记录| HIST
        HIST -.->|去重抑制| CORE
    end
    P -->|request.valid / request.vpn| IN
    OUT -->|response.valid / vpn / s2xlate| C
    C -->|response.ready| OUT
    R -.->|flush 优先| CORE
```

## 功能行为

### P-CANDIDATE：下一组候选生成与输入采样

该行为把上游页号转换为下一组预取候选，并驱动输出载荷。它是整个模块的数据入口。

**激励条件**：`request.valid` 为高，`request.vpn` 为 38 位虚拟页号；输入侧没有 ready，因此每个有效拍都会被采样。

**处理过程**：取 `request.vpn[37:3]` 作为组索引，按 35 位无符号加一（溢出回绕），再把低 3 位清零拼成 38 位候选组；`request.valid` 为高的时钟沿把该候选写入候选寄存器。输出载荷 `response.vpn` 直接来自该候选寄存器。

**输出与状态结果**：在采样后的下一拍，`response.vpn` 等于 `{(request.vpn[37:3] + 1), 3'b000}`；若本拍没有新的有效输入，候选寄存器保持原值。候选寄存器不因 flush 或复位而清零。E-RTL-02、E-RTL-03、E-RTL-04、E-RTL-09。

**时延与顺序**：输入到候选寄存器为 1 拍寄存延迟；同一拍多个输入只保留当拍页号对应的候选，没有输入队列。`response.vpn` 变更相对 `request.vpn` 晚 1 拍。

**边界与恢复**：组索引 35 位全 1 时加一回绕到 0；低 3 位恒被清零。若候选尚未被下游消费而 `request.valid` 又为高，候选寄存器会被改写，导致 `response.valid` 保持但 `response.vpn` 改变（OPEN-API-01）。flush/复位不会清除候选寄存器，因此恢复后 `response.vpn` 可能仍是旧值，但此时 `response.valid` 已为低。

**配置裁剪**：无参数与条件编译分支；组索引宽度 35、低 3 位清零和 38 位页号宽度由端口声明固定。

**证据**：E-RTL-02、E-RTL-03、E-RTL-04、E-RTL-09。完整位置见附录 C。

### P-OUTPUT-VALID：输出有效置位、去重抑制与保持

该行为决定下游何时看到 `response.valid`，并负责“同一候选不重复发”的抑制规则。

**激励条件**：`request.valid`、`request.vpn`（用于计算候选）、4 项历史组号与历史有效位、`response.ready`、输出有效寄存器自身状态，以及 flush 条件。

**处理过程**：当拍候选与任一有效历史条目的组索引相等时视为历史命中；否则为未命中。未命中且无 flush 时，下一拍输出有效置位；已被消费（`response.valid & response.ready`）且没有新有效输入时输出有效清除；未被消费时输出有效保持；flush 为高时输出有效强制清除。

**输出与状态结果**：`response.valid` 由输出有效寄存器驱动。历史命中不会产生新的待发请求，也不会清除正在保持的请求；只有在同拍已消费且没有新请求的情况下才降为低。E-RTL-05、E-RTL-06、E-RTL-09。

**时延与顺序**：置位、清除、保持均发生在时钟沿，输出有效与候选寄存器同拍更新，因此二者在下一拍对应同一候选。

**边界与恢复**：同拍“消费 + 新未命中候选”时，输出有效保持为高并承载新候选；同拍“消费 + 历史命中”时，输出有效清除。flush 与 set 同拍时 flush 优先，输出有效清零。对尚未被消费的候选做历史比较不会命中，因为历史只记录已消费请求（OPEN-API-01 的重复候选行为依赖这一点）。复位异步清除输出有效。

**配置裁剪**：无参数或条件编译分支参与该判定；历史深度固定为 4。

**证据**：E-RTL-05、E-RTL-06、E-RTL-09。完整位置见附录 C。

### P-HISTORY：发出历史记录与轮转指针

该行为维护用于去重的 4 项“已发出候选组”历史和选择写入槽位的轮转指针。

**激励条件**：`response.valid & response.ready`（消费事件）、当前轮转指针值、`response.vpn` 对应的候选寄存器内容，以及 flush。

**处理过程**：消费发生的时钟沿，把当前候选组号写入轮转指针选中的历史槽位、置位该槽位有效位，并把 2 位轮转指针加一（3 后回 0）。flush 为高时所有历史有效位清零且不写入新条目。

**输出与状态结果**：4 个历史槽位的有效位在消费后置位并保持到 flush；组号保存最近 4 次被接受的候选。历史内容不会直接出现在输出端口，只通过 P-OUTPUT-VALID 的去重抑制被观测。E-RTL-07、E-RTL-08、E-RTL-09。

**时延与顺序**：消费后一拍历史与指针更新；连续消费时槽位按 0→1→2→3→0 循环。历史只记录已消费请求，未消费的待发候选不进入历史。

**边界与恢复**：4 项写满后按轮转覆盖最旧条目，去重窗口仅覆盖最近 4 次已发出候选；flush 使全部条目失效，之后同一候选可以重新发出。复位清除全部有效位并把指针归零；历史组号寄存器本身不复位但有效位为 0，因此不参与比较。

**配置裁剪**：历史深度与指针宽度固定，无可覆盖参数。

**证据**：E-RTL-07、E-RTL-08、E-RTL-09。完整位置见附录 C。

### P-S2XLATE：翻译模式实时编码

该行为生成随请求一起送给下游的 2 位地址级翻译模式提示。

**激励条件**：`config.priv_virt`、`config.vsatp_mode[3:0]`、`config.hgatp_mode[3:0]` 的当前值；不需要请求握手即可组合变化。

**处理过程**：当 `priv_virt` 有效且两个模式字段均非零时输出 `2'b11`；仅 `vsatp_mode` 非零时输出 `2'b01`；其余情况输出 `{priv_virt & (hgatp_mode != 0), 1'b0}`，即两者都无效或 `priv_virt` 无效时为 `2'b00`，仅 `hgatp_mode` 非零且 `priv_virt` 有效时为 `2'b10`。

**输出与状态结果**：`response.s2xlate` 直接反映当前配置，不随候选寄存器锁存，也不受 flush/复位驱动。配置在请求等待期间变化会立即改变该字段。E-RTL-11。

**时延与顺序**：纯组合，无寄存器延迟；与 `response.valid` 没有时序绑定，消费时应按当拍值采样。

**边界与恢复**：模式字段全 0 或 `priv_virt=0` 时输出 `2'b00`；flush/复位不会强制该字段为某值，只有 `response.valid` 为低才表示该字段无效。

**配置裁剪**：模式字段宽度为 4，只使用其非零性质（按位或），具体模式数值不参与编码；无可覆盖参数。

**证据**：E-RTL-11。完整位置见附录 C。

### P-FLUSH：flush 与复位取消

该行为定义取消事件对在途候选和历史的影响。

**激励条件**：`recovery.sfence`、`config.satp_changed`、`config.vsatp_changed`、`config.hgatp_changed`、`config.priv_virt_changed` 中任一为高（flush），或异步复位有效。

**处理过程**：flush 在时钟沿与正常更新同拍生效，强制清除输出有效和 4 个历史有效位，阻止当拍新候选置位，且不写入历史；轮转指针保持不变。异步复位立即清除输出有效、历史有效位，并把轮转指针归零。

**输出与状态结果**：flush 或复位后 `response.valid` 为低，历史清空，后续同一候选可重新发出。候选寄存器、历史组号寄存器与 `response.s2xlate` 不被 flush/复位清除。E-RTL-10、E-RTL-06、E-RTL-08、E-RTL-09。

**时延与顺序**：flush 为同步事件，在下一个时钟沿完成清除；reset 为异步，复位有效期间持续保持清零。flush 与 set/消费同拍时 flush 优先。

**边界与恢复**：flush 只取消输出有效与历史有效位，不隔离候选载荷；恢复后第一笔新输入会重新建立候选与输出有效。被 flush 取消的未消费候选不会重放。复位期间下游不应依据 `response.vpn`，因为载荷寄存器未复位。

**配置裁剪**：五个 flush 源固定同或，无可覆盖参数或条件编译。

**证据**：E-RTL-10、E-RTL-06、E-RTL-08、E-RTL-09。完整位置见附录 C。

## 验证策略与 Testplan

### 验证策略

用参考模型计算候选页号并与输出比较；用记分板维护 4 项已发出历史以预测去重抑制；用断言检查输出有效与候选寄存器、历史写入与轮转、flush 优先级和实时模式编码。由于没有响应通道，验证只需覆盖请求发出侧。未执行任何工具，所有动态项保持 Planned/Unrun。

**优先级原则**

- `P0`：候选计算、去重、输出握手和历史写入的正确性，以及 flush/复位不产生幽灵请求。
- `P1`：背压等待、4 项覆盖、组索引回绕与实时模式编码。
- `P2`：配置取值组合与观测便利性覆盖。

### 验证架构与采样点

| 组件 | 责任 | 输入 / 输出 | 采样点或工件 |
| --- | --- | --- | --- |
| `stimulus` | 产生合法与边界页号、ready 背压、flush 脉冲 | `request.*`、`response.ready`、`recovery.sfence`、`config.*` | 时钟沿驱动 |
| `monitor` | 采集输入采样、输出接受、flush 事件 | `request.*`、`response.*`、flush 源 | 事务记录 |
| `checker` | 候选期望值、去重窗口、历史写入与轮转、模式编码 | monitor / reference model | 记分板与断言 |
| `formal harness` | 绑定时钟复位、约束输入稳定、观察输出 | DUT / assumptions | 未执行 |

### 功能分组

`<FG-API>`

- FC-INPUT-CONTRACT：输入无 ready 时的采样前提与页号稳定性。

`<FG-CORE>`

- FC-BEHAVIOR：候选计算、去重抑制、输出握手、历史记录与实时模式编码。

`<FG-RECOVERY>`

- FC-RECOVERY：flush 与异步复位对输出有效和历史的取消。

### Testplan

| 优先级 | FC | CK | Style | 关联行为 | 检查机制 | 激励 / 前置条件 | 可观察结果 | Coverage / 场景 | 关闭标准 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| P0 | `FC-INPUT-CONTRACT` | `CK-API-INPUT` | Assume | `P-CANDIDATE` | Assertion | `request.valid=1` 且 `request.vpn` 在采样沿稳定 | `response.vpn` 与输出有效 | `COV-NORMAL` / `CASE-NORMAL` | 采样沿无 X/Z 且页号稳定 |
| P0 | `FC-BEHAVIOR` | `CK-CANDIDATE` | Seq | `P-CANDIDATE` | Scoreboard | 驱动随机页号并保持 1 拍 | 下一拍 `response.vpn={(vpn[37:3]+1),3'b0}` | `COV-NORMAL` / `CASE-NORMAL` | 全部采样点候选值与模型一致 |
| P0 | `FC-BEHAVIOR` | `CK-DEDUP` | Seq | `P-OUTPUT-VALID` | Assertion + scoreboard | 重复发送最近已消费候选，并覆盖 4 项写满 | 历史命中时不产生新 `response.valid` | `COV-BOUNDARY` / `CASE-BOUNDARY` | 命中抑制与 4 项窗口行为全部符合模型 |
| P0 | `FC-BEHAVIOR` | `CK-OUTPUT-HANDSHAKE` | Seq | `P-OUTPUT-VALID`, `P-HISTORY` | Scoreboard | 随机插入 `response.ready` 低电平；同拍消费与新输入 | 消费后历史写入、指针轮转、未消费时 valid 保持 | `COV-NORMAL` / `CASE-NORMAL` | 每次消费的历史槽位与指针序列正确 |
| P1 | `FC-BEHAVIOR` | `CK-S2XLATE` | Assert | `P-S2XLATE` | Assertion | 遍历 `priv_virt`、`vsatp_mode`、`hgatp_mode` 的零/非零组合 | `response.s2xlate` 等于实时编码 | `COV-CONFIG` / `CASE-CONFIG` | 四种编码均按实时配置出现 |
| P0 | `FC-RECOVERY` | `CK-FLUSH` | Seq | `P-FLUSH` | Assertion + scoreboard | 在输出保持或消费同拍注入任一路 flush | 下一拍 `response.valid=0` 且历史清空 | `COV-RECOVERY` / `CASE-RECOVERY` | flush 后无残留有效请求 |
| P0 | `FC-RECOVERY` | `CK-RESET` | Seq | `P-FLUSH` | Assertion | 在输出有效与历史非空时置起异步复位 | `response.valid=0`、历史有效位为 0 | `COV-RECOVERY` / `CASE-RECOVERY` | 复位释放后从空历史重新开始 |
| P1 | `FC-BEHAVIOR` | `CK-COVER-BOUNDARY` | Cover | `P-OUTPUT-VALID` | Coverage | 背压等待、4 项写满、组索引回绕、去重命中 | 有效等待/命中事件被采样 | `COV-BOUNDARY` / `CASE-BOUNDARY` | 各边界分箱在检查通过后命中 |

### Coverage Summary

| Coverage ID | 目标行为 | 观察事件 | 重要取值 / 分箱 | 依赖 / 交叉 | 非法 / 忽略条件 | 有效性保护 | 关闭标准 | 状态 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `COV-NORMAL` | 正常候选生成与输出消费 | `response.valid & response.ready` 且候选检查通过 | 低/中/高页号、随机 ready | 页号取值 × 消费 | reset 有效或 X 输入 | 候选与历史记分板通过 | 代表页号均命中 | Planned |
| `COV-BOUNDARY` | 背压、去重命中与历史边界 | 背压等待拍、历史命中拍、第 4 次写入 | ready=0 持续、4 项写满、35 位回绕 | 等待长度 × 历史占用 | flush 拍不计 | 去重与保持检查通过 | 边界分箱全部命中 | Planned |
| `COV-RECOVERY` | flush/复位取消 | flush 或复位后首个时钟沿 | 五路 flush 源、异步复位 | flush 源 × 在途状态 | 复位期间不采样 | 取消检查通过 | 五路 flush 与复位均命中 | Planned |
| `COV-CONFIG` | 实时翻译模式编码 | `response.valid` 采样时读取 `response.s2xlate` | 00/01/10/11 四值 | 编码 × 配置组合 | 配置含 X | 编码检查通过 | 四种编码均命中 | Planned |

## 形式化属性契约

### 契约边界与执行条件

| 项目 | 约束或定义 | 依据 / 状态 |
| --- | --- | --- |
| 时钟与复位 | `control.clock` 上升沿采样；`control.reset` 异步高有效 | `E-RTL-09` |
| X 态与未知值 | 采样时 `request.*`、`response.ready`、`config.*` 不含 X/Z | `OPEN-VERIF-01` |
| 公平性与等待界限 | 输出有效保持到 ready；不假设 ready 必然到来，活性不作证明 | `OPEN-VERIF-01` |
| Harness 边界 | 绑定 DUT 端口，约束输入稳定，观察 `response.*` | `E-RTL-01` |

### 属性实现状态

| CK | 类型 | 契约 | 当前实现 | 属性状态 | 签核状态 |
| --- | --- | --- | --- | --- | --- |
| `CK-API-INPUT` | Assume | 输入有效时页号稳定且无 X | 未实现 | Planned | OPEN |
| `CK-CANDIDATE` | Assert | 下一拍输出载荷等于候选公式 | 未实现 | Planned | OPEN |
| `CK-DEDUP` | Assert | 历史命中不产生新有效请求 | 未实现 | Planned | OPEN |
| `CK-OUTPUT-HANDSHAKE` | Assert | 消费后历史写入与指针轮转正确 | 未实现 | Planned | OPEN |
| `CK-S2XLATE` | Assert | 输出模式等于实时配置编码 | 未实现 | Planned | OPEN |
| `CK-FLUSH` | Assert | flush 后输出有效与历史有效位为 0 | 未实现 | Planned | OPEN |
| `CK-RESET` | Assert | 复位期间输出有效与历史有效位为 0 | 未实现 | Planned | OPEN |
| `CK-COVER-BOUNDARY` | Cover | 背压、写满与回绕可达 | 未实现 | Planned | OPEN |

### Assume

CK-API-INPUT：`request.valid` 为高时 `request.vpn` 在采样沿保持稳定且为已知值。CK-S2XLATE 的配置输入在采样时为已知值。flush 源为与时钟同步的脉冲或电平，复位为异步高有效。未对下游 ready 的到达时间作假设。

### Assert

CK-CANDIDATE：采样后下一拍 `response.vpn` 等于 `{(request.vpn[37:3]+1),3'b0}`（35 位回绕）。CK-DEDUP：候选命中任一有效历史条目时，下拍不因该输入新置 `response.valid`。CK-OUTPUT-HANDSHAKE：`response.valid & response.ready` 后一拍，历史对应槽位保存该候选且指针加一；未消费时 `response.valid` 保持。CK-S2XLATE：`response.s2xlate` 等于按当前 `priv_virt`、`vsatp_mode`、`hgatp_mode` 的实时编码。CK-FLUSH：flush 后一拍 `response.valid=0` 且全部历史有效位为 0。CK-RESET：复位有效期间 `response.valid=0` 且历史有效位为 0。以上均未实现或运行。

### Cover

CK-COVER-BOUNDARY：在检查通过的前提下分别达到 ready 持续为低、历史 4 项写满、组索引 35 位回绕和去重命中。仅定义目标，无覆盖结果。

## Sign-off 与开放项

### 开放项

| ID | 缺口或问题 | 影响 | 关闭动作与所需证据 | 状态 |
| --- | --- | --- | --- | --- |
| `OPEN-VERIF-01` | 未运行仿真、综合、断言编译、formal 或 coverage | 验证与签核 | 编译并运行对应工件，保存日志与覆盖报告 | Open |
| `OPEN-API-01` | 输出载荷在背压期间可被新的 `request.valid` 改写；未消费的旧候选既不发出也不记录 | I/O 协议、行为 | 与上游协议核对，或仿真确认生产者在该窗口不改变输入；补充稳定性约束 | Open |
| `OPEN-SEM-01` | `response.s2xlate` 的位到上游符号命名（bit1 对应 hgatp、bit0 对应 vsatp）由 RTL 结构推断，未与上游定义核对 | 编码语义 | 核对上游 Scala/规范中的枚举定义并登记 | Open |

### 签核状态

| 项目 | 状态 | 依据 |
| --- | --- | --- |
| I/O mapping | Pass | `E-RTL-PORTS`、附录 A |
| Testplan | Review | 附录 D 的 FC/CK 追溯 |
| Formal / assertion | Unrun | `OPEN-VERIF-01` |
| Regression / coverage | Unrun | `OPEN-VERIF-01` |
| 当前文档状态 | Draft | `OPEN-VERIF-01` |

## 附录 A：I/O 定义与接口约束

| IO-ID | 正文逻辑接口 | 源字段 / 端口分组 | 定义位置 | 方向 / 位宽 | 配置状态 | 精确 RTL I/O | 协议 / 对端 | 证据 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `IO-000` | `control.clock` | 时钟 | `inputs/L2TlbPrefetch/L2TlbPrefetch.sv:47` | `I/1` | Generated | `clock` | 系统时钟，上升沿采样 | `E-RTL-PORTS` |
| `IO-001` | `control.reset` | 复位 | `inputs/L2TlbPrefetch/L2TlbPrefetch.sv:48` | `I/1` | Generated | `reset` | 异步高有效复位 | `E-RTL-PORTS` |
| `IO-002` | `recovery.sfence` | flush | `inputs/L2TlbPrefetch/L2TlbPrefetch.sv:49` | `I/1` | Generated | `io_sfence_valid` | sfence/同步 flush 事件 | `E-RTL-PORTS` |
| `IO-003` | `config.satp_changed` | flush | `inputs/L2TlbPrefetch/L2TlbPrefetch.sv:50` | `I/1` | Generated | `io_csr_satp_changed` | satp 变更脉冲 | `E-RTL-PORTS` |
| `IO-004` | `config.vsatp_mode` | 配置 | `inputs/L2TlbPrefetch/L2TlbPrefetch.sv:51` | `I/4` | Generated | `io_csr_vsatp_mode` | vsatp 模式，实时使用 | `E-RTL-PORTS` |
| `IO-005` | `config.vsatp_changed` | flush | `inputs/L2TlbPrefetch/L2TlbPrefetch.sv:52` | `I/1` | Generated | `io_csr_vsatp_changed` | vsatp 变更脉冲 | `E-RTL-PORTS` |
| `IO-006` | `config.hgatp_mode` | 配置 | `inputs/L2TlbPrefetch/L2TlbPrefetch.sv:53` | `I/4` | Generated | `io_csr_hgatp_mode` | hgatp 模式，实时使用 | `E-RTL-PORTS` |
| `IO-007` | `config.hgatp_changed` | flush | `inputs/L2TlbPrefetch/L2TlbPrefetch.sv:54` | `I/1` | Generated | `io_csr_hgatp_changed` | hgatp 变更脉冲 | `E-RTL-PORTS` |
| `IO-008` | `config.priv_virt` | 配置 | `inputs/L2TlbPrefetch/L2TlbPrefetch.sv:55` | `I/1` | Generated | `io_csr_priv_virt` | 虚拟化特权状态，实时使用 | `E-RTL-PORTS` |
| `IO-009` | `config.priv_virt_changed` | flush | `inputs/L2TlbPrefetch/L2TlbPrefetch.sv:56` | `I/1` | Generated | `io_csr_priv_virt_changed` | priv/virt 变更脉冲 | `E-RTL-PORTS` |
| `IO-010` | `request.valid` | 输入请求 | `inputs/L2TlbPrefetch/L2TlbPrefetch.sv:57` | `I/1` | Generated | `io_in_valid` | 上游请求有效，无 ready | `E-RTL-PORTS` |
| `IO-011` | `request.vpn` | 输入请求 | `inputs/L2TlbPrefetch/L2TlbPrefetch.sv:58` | `I/38` | Generated | `io_in_bits_vpn` | 虚拟页号，valid 高时稳定 | `E-RTL-PORTS` |
| `IO-012` | `response.ready` | 输出握手 | `inputs/L2TlbPrefetch/L2TlbPrefetch.sv:59` | `I/1` | Generated | `io_out_ready` | 下游接受指示 | `E-RTL-PORTS` |
| `IO-013` | `response.valid` | 输出握手 | `inputs/L2TlbPrefetch/L2TlbPrefetch.sv:60` | `O/1` | Generated | `io_out_valid` | 请求有效，保持到被接受 | `E-RTL-PORTS` |
| `IO-014` | `response.vpn` | 输出请求 | `inputs/L2TlbPrefetch/L2TlbPrefetch.sv:61` | `O/38` | Generated | `io_out_bits_req_info_vpn` | 候选组页号，背压期间可能改写（OPEN-API-01） | `E-RTL-PORTS` |
| `IO-015` | `response.s2xlate` | 输出请求 | `inputs/L2TlbPrefetch/L2TlbPrefetch.sv:62` | `O/2` | Generated | `io_out_bits_req_info_s2xlate` | 实时翻译模式提示 | `E-RTL-PORTS` |

端口表覆盖当前 RTL 的全部 16 个端口：13 个输入、3 个输出、无 inout，无 unpacked 数组。输入侧没有 ready，`request.valid` 为高的每个时钟沿都会被采样；输出侧 `response.valid` 保持到 `response.ready` 同拍为高，`response.vpn` 在背压期间可能被新输入改写，`response.s2xlate` 为实时组合值。精确端口事实以 `E-RTL-PORTS` 为准。

## 附录 B：参数、编码、状态与复位

### 参数与配置

| 参数 ID | 参数 / 派生常量 | 配置值 | 约束或裁剪 | 证据 |
| --- | --- | --- | --- | --- |
| `PARAM-01` | 虚拟页号宽度 | `38` | 端口声明固定，不可覆盖 | `E-RTL-PORTS` |
| `PARAM-02` | 组索引宽度 | `35` | 取 `vpn[37:3]`，不可覆盖 | `E-RTL-02` |
| `PARAM-03` | 候选低位清零宽度 | `3` | 拼接 `3'b000` | `E-RTL-03` |
| `PARAM-04` | 发出历史深度 | `4` | 4 个槽位与 2 位轮转指针 | `E-RTL-07` |
| `PARAM-05` | 翻译模式位宽 | `2` | 编码固定，不可覆盖 | `E-RTL-11` |

### 编码、状态与复位

| 状态/编码 ID | 名称或编码 | 进入条件 | 退出条件 | reset 值 / 复位行为 | 证据 |
| --- | --- | --- | --- | --- | --- |
| `STATE-01` | `response.s2xlate=2'b00` | 非（`priv_virt` 且 `vsatp_mode!=0`）且非（`priv_virt` 且 `hgatp_mode!=0`） | 配置变化使其满足其它编码 | 组合值，复位不强制 | `E-RTL-11` |
| `STATE-02` | `response.s2xlate=2'b01` | `priv_virt` 且 `vsatp_mode!=0` 且 `hgatp_mode==0` | 配置变化 | 组合值，复位不强制 | `E-RTL-11` |
| `STATE-03` | `response.s2xlate=2'b10` | `priv_virt` 且 `hgatp_mode!=0` 且 `vsatp_mode==0` | 配置变化 | 组合值，复位不强制 | `E-RTL-11` |
| `STATE-04` | `response.s2xlate=2'b11` | `priv_virt` 且 `vsatp_mode!=0` 且 `hgatp_mode!=0` | 配置变化 | 组合值，复位不强制 | `E-RTL-11` |

公开编码只有 `response.s2xlate`，其值为配置的实时函数。复位与 flush 不驱动该编码，只有 `response.valid` 为高时它才应被采样。`response.valid` 本身不是协议编码，而是握手有效性，见 P-OUTPUT-VALID。

## 附录 C：范围、文档控制、证据与版本变更

### 范围与文档控制

| 项目 | 内容 |
| --- | --- |
| 使用模板版本 | v6.0.0 |
| DUT / 顶层模块 | `L2TlbPrefetch` |
| Elaborated RTL 顶层 | `L2TlbPrefetch` |
| 文档状态 | Draft |
| RTL/source 基线 | `df73fe7f8164b0fd6a0385a68db4a2b843efed161985724d02e4eb1733edd989`（public-e716c7658）；证据摘要 `df73fe7f8164b0fd6a0385a68db4a2b843efed161985724d02e4eb1733edd989` |
| 适用配置 | `Generic` |
| RTL 生成状态 | `provided` |
| RTL 证据 | `outputs/evidence/manifest.json`；`rtl_sha256=4ce16aa49e26f7848ad3f7a700d86b067f485f637bb9e325f1a2175554a5887b`；16 ports |
| Mermaid 图形源码 | `1` |
| 生成日期 | `2026-12-10` |

| 范围或条件 | 裁定 | 理由 / 证据 |
| --- | --- | --- |
| DUT 边界 | `included` | 单文件 `L2TlbPrefetch.sv` 完整模块 |
| 相关模块源码（支撑正文的） | `none` | 无依赖文件，未登记 related_sources |
| 未覆盖验证 | `仿真、综合、断言编译、formal、coverage` | `OPEN-VERIF-01` |
| 特性门控 | `not applicable` | 无参数、宏或条件编译分支影响行为 |

### 证据与版本变更

| Evidence ID | 类型 | 来源位置 | Commit / 配置 | 支持内容 |
| --- | --- | --- | --- | --- |
| `E-RTL-01` | RTL/ports | `outputs/evidence/L2TlbPrefetch.preprocessed.sv:46-168` | `e716c765/Generic` | 模块整体端口与实现 |
| `E-RTL-02` | RTL | `outputs/evidence/L2TlbPrefetch.preprocessed.sv:75` | `e716c765/Generic` | 组索引加一候选计算 |
| `E-RTL-03` | RTL | `outputs/evidence/L2TlbPrefetch.preprocessed.sv:91-92` | `e716c765/Generic` | 输入采样锁存候选 |
| `E-RTL-04` | RTL | `outputs/evidence/L2TlbPrefetch.preprocessed.sv:160-161` | `e716c765/Generic` | 输出有效与载荷驱动 |
| `E-RTL-05` | RTL | `outputs/evidence/L2TlbPrefetch.preprocessed.sv:77` | `e716c765/Generic` | 消费事件定义 |
| `E-RTL-06` | RTL | `outputs/evidence/L2TlbPrefetch.preprocessed.sv:113-119` | `e716c765/Generic` | 输出有效置位/保持/去重 |
| `E-RTL-07` | RTL | `outputs/evidence/L2TlbPrefetch.preprocessed.sv:82-93` | `e716c765/Generic` | 历史写入与候选锁存 |
| `E-RTL-08` | RTL | `outputs/evidence/L2TlbPrefetch.preprocessed.sv:107-112` | `e716c765/Generic` | 历史有效位与轮转指针 |
| `E-RTL-09` | RTL | `outputs/evidence/L2TlbPrefetch.preprocessed.sv:97-121` | `e716c765/Generic` | 异步复位与更新分支 |
| `E-RTL-10` | RTL | `outputs/evidence/L2TlbPrefetch.preprocessed.sv:94-96` | `e716c765/Generic` | flush 合成 |
| `E-RTL-11` | RTL | `outputs/evidence/L2TlbPrefetch.preprocessed.sv:162-167` | `e716c765/Generic` | 翻译模式实时编码 |
| `E-RTL-PORTS` | RTL/ports | `outputs/evidence/ports.csv:1-17` | `e716c765/Generic` | 16 端口方向/位宽/类型 |

| 版本变更 ID | 变更类型 | 本次变更 | 影响范围 | 依据 |
| --- | --- | --- | --- | --- |
| `CHANGE-01` | Initial | 初始设计文档与质量报告 | 全部章节 | `E-RTL-01`～`E-RTL-11`、`E-RTL-PORTS`、`OPEN-VERIF-01` |

## 附录 D：CK 追溯矩阵

### 功能组与 FC

| FC | 所属 FG | 验证目标 | 关联行为 | Testplan 行 |
| --- | --- | --- | --- | --- |
| `FC-INPUT-CONTRACT` | `FG-API` | 输入采样前提与页号稳定性 | `P-CANDIDATE` | 1 |
| `FC-BEHAVIOR` | `FG-CORE` | 候选、去重、握手、历史与模式编码 | `P-CANDIDATE`, `P-OUTPUT-VALID`, `P-HISTORY`, `P-S2XLATE` | 2-5,8 |
| `FC-RECOVERY` | `FG-RECOVERY` | flush 与复位取消 | `P-FLUSH` | 6-7 |

### CK 追溯

| CK | FC | 检查目标 | Style | 属性状态 | Test Case | Coverage | 签核状态 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `CK-API-INPUT` | `FC-INPUT-CONTRACT` | 输入稳定且已知 | Assume | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-CANDIDATE` | `FC-BEHAVIOR` | 候选页号正确 | Assert | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-DEDUP` | `FC-BEHAVIOR` | 历史命中抑制新请求 | Assert/Seq | Planned | `CASE-BOUNDARY` | `COV-BOUNDARY` | OPEN |
| `CK-OUTPUT-HANDSHAKE` | `FC-BEHAVIOR` | 消费、历史写入与保持 | Assert/Seq | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-S2XLATE` | `FC-BEHAVIOR` | 实时模式编码 | Assert | Planned | `CASE-CONFIG` | `COV-CONFIG` | OPEN |
| `CK-FLUSH` | `FC-RECOVERY` | flush 取消无残留 | Assert/Seq | Planned | `CASE-RECOVERY` | `COV-RECOVERY` | OPEN |
| `CK-RESET` | `FC-RECOVERY` | 复位清空有效与历史 | Assert | Planned | `CASE-RECOVERY` | `COV-RECOVERY` | OPEN |
| `CK-COVER-BOUNDARY` | `FC-BEHAVIOR` | 背压、写满与回绕可达 | Cover | Planned | `CASE-BOUNDARY` | `COV-BOUNDARY` | OPEN |

## 附录 E：场景视角 Test Case

### CASE-NORMAL：单笔候选发出与消费

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| 上游流水、DUT、下游消费者 | 历史为空、无 flush、ready 可高 | `request.valid=1`，`request.vpn=V` | `response.valid=1` 且 `response.vpn={(V[37:3]+1),3'b0}` | `FC-INPUT-CONTRACT`, `FC-BEHAVIOR`；`CK-API-INPUT`, `CK-CANDIDATE`, `CK-OUTPUT-HANDSHAKE` |

**参与者与前置条件**：上游驱动有效页号并保持稳定；下游在输出有效后给出 ready。

1. 上游在时钟沿给出 `request.valid` 与页号 V。
2. 下一拍观察 `response.valid` 与候选页号。
3. 下游用 `response.ready` 接受，随后观察历史写入与指针前进。

**验收标准**：候选等于模型值，消费一次只产生一个历史条目；引用 P-CANDIDATE、P-OUTPUT-VALID、P-HISTORY、CK-CANDIDATE、CK-OUTPUT-HANDSHAKE、COV-NORMAL。

### CASE-BOUNDARY：背压、写满与去重

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| 上游流水、DUT、下游消费者 | 历史已写满 4 项；ready 长时间为低 | 重复最近候选、连续新页号、35 位回绕页号 | 命中时无新有效请求；未消费时 valid 保持；第 5 条覆盖最旧条目 | `FC-BEHAVIOR`；`CK-DEDUP`, `CK-COVER-BOUNDARY` |

**参与者与前置条件**：先填满历史，再分别施加背压、重复候选与回绕页号。

1. 保持 `response.ready=0` 观察 valid 保持。
2. 重复发送已消费候选，观察不产生新的待发请求。
3. 连续消费 5 笔以上，观察历史按 0→1→2→3→0 覆盖。

**验收标准**：去重抑制、保持和覆盖顺序符合模型；引用 P-OUTPUT-VALID、P-HISTORY、CK-DEDUP、CK-COVER-BOUNDARY、COV-BOUNDARY。

### CASE-RECOVERY：flush 与复位

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| flush 控制、复位源、DUT | 输出有效且历史非空 | 任一路 flush 脉冲或异步复位 | 下一拍 `response.valid=0`，历史有效位清零 | `FC-RECOVERY`；`CK-FLUSH`, `CK-RESET` |

**参与者与前置条件**：在输出保持或消费同拍注入 flush，并在历史非空时置起复位。

1. 施加任一路 flush，观察下一拍输出有效为低、历史清空。
2. 在历史非空时置起异步复位，观察输出有效与历史有效位为 0。
3. 释放后重新发送同一候选，观察其可再次发出。

**验收标准**：flush 与复位后无残留有效请求，恢复后从空历史开始；引用 P-FLUSH、CK-FLUSH、CK-RESET、COV-RECOVERY。

### CASE-CONFIG：实时翻译模式编码

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| CSR 配置、DUT、下游消费者 | 输出有效已建立 | 遍历 `priv_virt` 与两路模式的零/非零组合 | `response.s2xlate` 实时取 00/01/10/11 | `FC-BEHAVIOR`；`CK-S2XLATE` |

**参与者与前置条件**：在输出保持期间改变配置，验证编码随配置实时变化。

1. 令 `priv_virt=0`，观察编码为 00。
2. 令 `priv_virt=1` 且仅 `vsatp_mode` 非零，观察编码为 01。
3. 令 `priv_virt=1` 且仅 `hgatp_mode` 非零，观察编码为 10。
4. 令 `priv_virt=1` 且两者均非零，观察编码为 11。

**验收标准**：四种编码均按实时配置出现且不依赖请求锁存；引用 P-S2XLATE、CK-S2XLATE、COV-CONFIG。

<!-- rtl2spec: {"config": "Generic", "date": "2026-12-10", "generation_status": "provided", "module": "L2TlbPrefetch", "rtl_sha256": "4ce16aa49e26f7848ad3f7a700d86b067f485f637bb9e325f1a2175554a5887b", "source_baseline": "df73fe7f8164b0fd6a0385a68db4a2b843efed161985724d02e4eb1733edd989", "template_version": "v6.0.0"} -->
