
# BitmapCache 设计与功能检测点文档

> 模板结构版本：v6.0.0

## 文档摘要

**模块职责**

BitmapCache 是以 32 组 × 4 路保存 `{tag, data}` 条目的组相联缓存，并维护每组 4 位的占用/有效位图。它接收携带 36 位地址标签与 8 位顺序号的查询请求，返回是否命中、命中条目中的一个 8 位 `cfs` 位图以及原请求的顺序号；同时提供一条独立的重填写入通道和一条 MBIST 旁路总线。模块不负责产生索引或判断页表语义，也不产生错误响应。

**输入与生产者**

- `req` 请求通道：由上游查询方提供，用于按 `tag` 查找条目。
- `refill` 重填通道：由上游填充方提供，用于向某组写入一条新条目。
- `flush` 取消控制：由 SFENCE 与 CSR 变更事件提供，用于丢弃在途查询与响应。
- `config.bclear`：由 CSR 控制位提供，用于清除占用位图。
- `mbist`：由 MBIST 控制器提供，用于直接访问底层 SRAM。
- `sram` 状态与门控输入：由 SRAM 宏与时钟门控控制提供，用于 SRAM 保持、旁路、时钟与测试。

**输出与消费者**

- `resp` 响应通道：由上游查询方消费，返回命中、`cfs` 与顺序号。
- `mbist.ack`、`mbist.outdata`：由 MBIST 控制器消费，确认访问完成并取回数据。
- `control.clock`、`control.reset`：时钟与异步复位；SRAM 使用经门控的派生时钟。

**关键概念**

- **组相联条目**：每个 set 有 4 路，每路保存 25 位标签与 64 位数据，数据在内部按两片 45 位 SRAM 存放。
- **占用位图**：每个 set 4 位，记录自上次 `config.bclear` 以来被重填过的路，用于判定该路是否参与命中。
- **替换状态**：每个 set 3 位替换历史，仅在占用位图已满时用于选择受害路。
- **`cfs` 位图**：命中条目的 64 位数据中、由 `req.tag[5:3]` 选中的那个字节，作为 8 个单比特响应输出。

**关键延迟与容量**

- 典型时延：从 `req` 被接受的时钟沿到 `resp.valid` 拉高为 2 个时钟周期；响应未被消费或 `refill` 占用入口时可变长。
- 吞吐与容量：入口与响应各只有一级缓冲，稳态吞吐为每周期 1 个请求；容量为 32 set × 4 way × 90 位（含标签），占用位图共 128 位。

**验证范围**

本文覆盖请求接受与背压、命中与 `cfs` 提取、响应交付、重填与替换、占用位图清除、`flush` 取消、异步复位、MBIST 访问和时钟门控的行为、边界与环境假设。未运行仿真、综合、回归、断言编译、形式化或覆盖率工具，相关项目保持 Unrun/Open。

**开放项**

`OPEN-CFS-01`（`cfs` 系统语义未知）、`OPEN-ACCEPT-01`（`flush` 期间 ready 仍可为高）、`OPEN-BITMAP-01`（替换与位图更新语义未仿真核验）、`OPEN-FLUSH-01`（`flush` 逐拍撤销未仿真核验）、`OPEN-ENV-01`（MBIST 与功能访问的环境互斥）、`OPEN-SIM-01`、`OPEN-FORMAL-01`。详见“Sign-off 与开放项”。

## 设计概览

### 职责与边界

BitmapCache 位于查询方与底层 SRAM 之间：它把一次查询按其 `tag` 拆分为组索引、标签比较键和 `cfs` 字节选择，读取 4 路条目并给出命中结果；把重填事务写入选定受害路；把 MBIST 事务透传到 4 组 SRAM。模块边界内包含 SRAM 内容、占用位图、替换状态、一级请求与一级响应缓冲；边界外由生产者负责 `valid` 与载荷稳定、由消费者负责 `ready`、由系统负责 `flush`/`refill`/MBIST 的时序互斥。P-REQ-ACCEPT、P-LOOKUP-HIT、P-RESP-DELIVER、P-REFILL-EVICT、P-BCLEAR、P-FLUSH、P-RESET、P-MBIST、P-CLOC&#75;-GATE，E-RTL-PORTS。

### 事务模型

1. **产生**：查询方在 `req.valid` 有效时给出稳定的 `req.tag` 与 `req.order`；填充方在 `refill.valid` 有效时给出稳定的 `refill.tag` 与 `refill.data`。两者由不同生产者驱动。
2. **接受**：入口接受由 `req.ready` 与 `req.valid` 同周期为高定义。`req.ready` 依赖响应缓冲是否空闲以及 `refill` 是否占用写通道，因此响应未消费或重填进行中时入口被反压；未接受时 `req` 载荷必须保持不变。`refill` 没有 ready，`refill.valid` 即视为接受。
3. **处理**：已接受查询同时发出对目标 set 的 SRAM 读，并锁存顺序号、标签与当时该 set 的占用位图快照；下一周期用读回的 4 路标签与该快照计算命中向量与命中路；再下一周期形成响应载荷。
4. **完成**：消费者以 `resp.valid` 与 `resp.ready` 同时为高完成消费。`resp.valid` 保持到被消费，期间 `hit`、`cfs`、`order` 保持不变。
5. **取消与恢复**：`flush` 在时钟沿清除入口有效、响应有效与内部采样有效标记，丢弃在途查询和未消费响应，且不产生响应；`control.reset` 异步清除占用位图、替换状态与全部有效标记。`flush` 同时抑制同周期的重填写入（由门控时钟实现）。被取消的事务不会重放。

### 数据与控制通路

| 逻辑接口 | 生产者 / 消费者 | 方向 | 事务阶段 | 有效与背压约束 |
| --- | --- | --- | --- | --- |
| `control.clock` | 时钟系统 / DUT | 控制 | 全局 | 同步时钟；SRAM 使用门控派生时钟 |
| `control.reset` | 系统复位 / DUT | 控制 | 取消/恢复 | 异步高有效；释放后首事务按空位图处理 |
| `flush` | SFENCE 与 CSR / DUT | 控制 | 取消/恢复 | 实时组合合并；单周期事件假设 |
| `config.bclear` | CSR / DUT | 配置 | 取消/恢复 | 每个时钟沿采样；与重填同周期时清除优先 |
| `req` | 查询方 / DUT | 输入 | 产生/接受 | `valid`/`ready` 握手；`refill` 期间或响应未消费时反压；未接受时载荷保持 |
| `resp` | DUT / 查询方 | 输出 | 完成 | `valid` 保持至 `ready`；`hit` 为 0 时 `cfs` 无意义 |
| `refill` | 填充方 / DUT | 输入 | 处理 | 无 ready；`valid` 即写入；进行中阻断 `req` 接受 |
| `mbist` | MBIST 控制器 / DUT | 输入/输出 | 处理/完成 | `req` 与 `ack` 相隔一拍；旁路功能通道 |
| `sram` | SRAM 宏 / DUT | 控制 | 不适用 | 保持、旁路、时钟与测试直通；无事务语义 |
| `clock.gate.te` | 测试控制 / DUT | 控制 | 不适用 | 门控测试使能，强制开启 SRAM 时钟 |

正常数据路径为 `req` → 入口缓冲 → SRAM 4 路读 → 命中比较与 `cfs` 选择 → `resp`。独立写路径为 `refill` → 受害路选择 → SRAM 4 路写。MBIST 路径为 `mbist` → 捕获寄存器 → 4 组 SRAM 直通端口 → `mbist.ack`/`mbist.outdata`，在 SRAM 端口上优先于功能读写。`flush` 只影响功能流水与重填写入，不影响 MBIST 路径。P-REQ-ACCEPT、P-RESP-DELIVER、P-MBIST、P-FLUSH，E-RTL-ACCEPT、E-RTL-SRAM。

### 关键资源与冲突

| 资源 | 类型 / 容量 | 写入 / 产生 | 读取 / 消费 | 冲突 / 优先级 | 观测点 |
| --- | --- | --- | --- | --- | --- |
| 条目存储 | SRAM，32 set × 4 way × 90 位 | `refill` 写入受害路 | 每次接受查询读 4 路 | 读与 `refill` 由入口 ready 互斥；MBIST 覆盖二者 | `resp`、`mbist.outdata` |
| 占用位图 | 寄存器，32 × 4 位 | `refill` 置位；`config.bclear` 清零 | 接受查询时快照该 set 4 位 | `config.bclear` 优先于同周期置位 | `resp.hit` |
| 替换状态 | 寄存器，32 × 3 位 | 命中或重填时更新该 set | 占用位图已满时选受害路 | 重填选择优先于命中更新（不同周期） | 受害路与后续命中分布 |
| 请求缓冲 | 1 项，`data`/`tag` 载荷寄存器 | 入口接受时写入 | 下一周期送入命中计算 | 仅当响应缓冲可推进时接受 | `req.ready` |
| 响应缓冲 | 1 项，`valid`/`data` 载荷寄存器 | 命中计算完成后写入 | 消费者 `resp.ready` | 未消费时反压入口 | `resp.valid`、`resp.ready` |
| MBIST 捕获寄存器 | 1 组，地址/数据/使能 | `mbist.req` 激活时写入 | 驱动 4 组 SRAM | 与功能读写冲突时 SRAM 端选 MBIST | `mbist.ack`、`mbist.outdata` |

### 时序与状态

入口接受与 SRAM 读在同一时钟沿发生；读数据在一个周期后可用，命中比较与 `cfs` 选择在响应缓冲装载的时钟沿完成，因此无停顿时的查询到响应为 2 个时钟周期。响应未被消费时 `resp.valid` 与载荷保持，同时入口 `ready` 被拉低；`refill.valid` 期间入口 `ready` 也为低，保证读写不撞同一 SRAM 端口。`flush` 有效后的第一个时钟沿清除全部功能有效标记，已接受未完成事务不会产生响应；`flush` 与 `refill` 同周期时门控时钟不使能，重填写入不生效。`config.bclear` 在每个时钟沿采样，清除后所有条目因位图为 0 而表现为未命中，直到再次重填。`control.reset` 为异步高有效，清除位图、替换状态与有效标记；SRAM 内容与响应数据寄存器不复位，因此复位后、首次响应有效之前 `resp.hit` 与 `cfs` 不可解释。公开输出只有逐事务的 `hit`/`cfs`/`order`，不存在跨事务的公开状态编码。P-FLUSH、P-RESET、P-CLOC&#75;-GATE，E-RTL-FLUSH、E-RTL-RESET、E-RTL-CLOCKGATE。

```mermaid
flowchart LR
    P[查询方]
    F[填充方]
    M[MBIST 控制器]
    C[响应消费者]
    R[SFENCE / CSR]
    subgraph DUT["DUT: BitmapCache"]
        IN[req 入口缓冲]
        SRAM[32 set x 4 way SRAM]
        HIT[命中比较与 cfs 选择]
        OUT[resp 响应缓冲]
        WR[受害路选择与重填写]
        BD[MBIST 直通]
    end
    P -->|req| IN
    IN --> SRAM
    SRAM --> HIT
    HIT --> OUT
    OUT -->|resp| C
    F -->|refill| WR
    WR --> SRAM
    M -->|mbist| BD
    BD --> SRAM
    R -.->|flush / bclear| IN
    R -.->|flush| OUT
```

## 功能行为

### P-REQ-ACCEPT：入口接受与背压

该行为定义查询事务何时被入口缓冲接受，以及接受条件如何受重填和响应消费影响。

**激励条件**：`req.valid` 为高；`req.tag` 与 `req.order` 在握手完成前保持稳定；`refill.valid` 决定写通道是否占用；`resp.ready` 决定响应缓冲能否腾空。

**处理过程**：入口 `ready` 等于“响应缓冲可推进且当前无重填”。响应缓冲可推进的条件为空闲或消费者已 `ready`。握手成立时，同一时钟沿锁存 `order`、`tag`，并向目标 set 发出 SRAM 读，同时把该 set 当时的 4 位占用位图锁存为本次查询的命中快照。

**输出与状态结果**：`req.ready` 反映上述组合条件；接受后请求进入一级缓冲并驱动 SRAM 读；`refill.valid` 为高时 `req.ready` 为低，查询不被接受。

**时延与顺序**：接受与 SRAM 读同周期；无停顿时可每周期接受一个请求。请求顺序由单级缓冲保持，不存在乱序完成。

**边界与恢复**：响应未消费时入口被反压，`req` 载荷必须保持；`flush` 有效期间 `req.ready` 可能仍为高，但内部有效标记被抑制，该握手不会产生响应，见 `OPEN-ACCEPT-01`；`refill` 与请求同周期时以重填优先。

**配置裁剪**：无参数或特性开关；组数、路数、位宽均为固定常量，`refill` 阻断行为在当前配置下始终生效。

**证据**：E-RTL-ACCEPT、E-RTL-OUT。完整位置见附录 C。

### P-LOOKUP-HIT：组相联查找与命中路选择

该行为定义如何用读回的四路标签与占用位图快照判定命中，并选出唯一命中路。

**激励条件**：一级缓冲有效，SRAM 读数据已返回（或已保存到响应采样寄存器）；本次查询的占用位图快照已锁存；`req.tag` 的标签比较字段与 `cfs` 字节选择字段保持稳定。

**处理过程**：目标 set 由 `req.tag[10:6]` 给出；每路把存储标签与 `req.tag[35:11]` 比较，并把比较结果与该路在占用位图快照中的位相与，得到该路命中位；四路命中位相或得到总命中。命中路按 0、1、2、3 的固定优先级选取第一个命中路，用于选择 `cfs` 数据源并更新替换状态。

**输出与状态结果**：`resp.hit` 为四路命中位之或；命中路的数据在下一阶段被选为 `cfs` 来源；命中还会更新该 set 的替换历史，重填则更新受害路对应的替换历史。

**时延与顺序**：命中向量在响应缓冲装载的时钟沿计算，与命中数据一起在响应周期呈现；同一周期多路标签相同则取最低索引路。

**边界与恢复**：占用位图为 0 时，即使存储标签匹配也判为未命中，因此 `config.bclear` 后所有查询表现为未命中；`flush` 不清除条目，只丢弃在途查询；复位后首次查询同样因位图为 0 而未命中。

**配置裁剪**：无参数；32 组、4 路、25 位标签为固定常量，位图快照始终参与命中判定。

**证据**：E-RTL-HIT、E-RTL-RESP。完整位置见附录 C。

### P-RESP-DELIVER：响应交付与消费

该行为定义命中结果如何形成响应载荷、如何保持以及如何被消费者取走。

**激励条件**：响应缓冲有效；消费者 `resp.ready` 为高时完成消费；`resp.ready` 为低时执行保持。

**处理过程**：`resp.valid` 直接取自响应缓冲有效位；`resp.order` 取自二级缓冲保存的顺序号；`resp.hit` 取命中比较结果；`resp.cfs` 取命中路 64 位数据中由 `req.tag[5:3]` 选中的字节，按位展开为 `cfs_0` 至 `cfs_7`。响应缓冲的推进条件为空闲或消费者已 `ready`，该条件同时作为入口可接受的条件之一。

**输出与状态结果**：`resp.valid`、`resp.hit`、`resp.cfs`、`resp.order`；消费成立后响应缓冲释放，允许下一个响应进入；未命中时 `cfs` 仍被驱动，但消费者必须忽略。

**时延与顺序**：请求被接受后 2 个时钟周期出现 `resp.valid`；消费者反压时 `valid` 与全部载荷保持，恢复后不改变内容；响应对应请求的接受顺序。

**边界与恢复**：`resp.ready` 为低时入口同时被反压，不能继续接受；`flush` 在时钟沿清除响应有效位，即使同周期 `resp.ready` 为高也不产生完成；`control.reset` 同样清除响应有效位。

**配置裁剪**：无参数；`cfs` 宽度固定为 8 位，字节选择固定使用 `req.tag[5:3]`，`req.tag[2:0]` 不参与本模块逻辑。

**证据**：E-RTL-OUT、E-RTL-RESP。完整位置见附录 C。

### P-REFILL-EVICT：重填写入与受害路选择

该行为定义重填事务如何选择受害路、写入四路 SRAM，并更新占用位图与替换状态。

**激励条件**：`refill.valid` 为高，`refill.tag[35:0]` 与 `refill.data[63:0]` 稳定；入口是否已被占用不影响重填；同周期 `flush` 与 `config.bclear` 可能同时有效。

**处理过程**：目标 set 由 `refill.tag[10:6]` 给出；受害路从该 set 的 4 位占用位图与 3 位替换状态推出：位图未满时按低索引优先的固定顺序选取尚未置位的路，位图四位全满时依据替换状态选择受害路。写使能仅选中受害路，写入的标签为 `refill.tag[35:11]`，数据为 `refill.data`，四路中其余路保持。随后把该 set 的替换历史更新为“受害路为最近使用”，并把占用位图中该 set 的受害路位置 1。

**输出与状态结果**：SRAM 中该 set 的受害路条目被覆盖；占用位图与替换状态更新；本行为不产生 `resp` 事务，也不返回完成信号。

**时延与顺序**：写入与功能读互斥：`refill.valid` 期间入口 `ready` 为低；重填不改变已接受查询的位图快照，因此不会追溯影响在途查询的命中结果。

**边界与恢复**：`config.bclear` 与重填同周期时位图清除优先，重填的置位被丢弃；`flush` 与重填同周期时门控时钟不使能，SRAM 写不生效，但替换状态更新位于原始时钟域，见 `OPEN-FLUSH-01`；MBIST 访问确认有效时 SRAM 写端口被 MBIST 覆盖，见 `OPEN-ENV-01`。位图呈现非顺序填充的非常规取值时，受害路选择不再等价于“首个空位”，见 `OPEN-BITMAP-01`。

**配置裁剪**：无参数；受害者策略与写掩码宽度固定为 4 路，`refill` 始终只写一路。

**证据**：E-RTL-REFILL、E-RTL-SRAM、E-REL-CF77209740A5、E-RTL-CLOCKGATE。完整位置见附录 C。

### P-BCLEAR：占用位图清除

该行为定义 CSR 清除位图后，缓存条目如何从“可命中”变为“不可命中”。

**激励条件**：`config.bclear` 在时钟沿为高；可与重填或查询同周期。

**处理过程**：每个时钟沿若 `config.bclear` 有效，则把 128 位占用位图整体清 0；重填的置位在同周期被覆盖。条目标签、数据、替换状态与 SRAM 内容均不修改。

**输出与状态结果**：此后所有 set 的位图快照为 0，`resp.hit` 恒为 0，`cfs` 与 `order` 仍按普通命中路径驱动但无意义；被清除的条目要重新经过重填才再次参与命中。

**时延与顺序**：清除在采样时钟沿生效；已接受但尚未完成命中计算的查询使用其接受时锁存的旧快照，因此不受清除影响；清除之后的接受使用全 0 快照。

**边界与恢复**：与重填同周期时清除优先，重填写入的条目在本次不置位；`flush` 与 `control.reset` 均不清除标签但会通过位图或有效位改变可观察行为。该配置为实时采样配置，无需先锁存。

**配置裁剪**：`config.bclear` 为独立 CSR 控制位，始终生效；无参数控制其存在性。

**证据**：E-RTL-REFILL、E-RTL-HIT。完整位置见附录 C。

### P-FLUSH：在途事务取消

该行为定义地址空间/权限变更事件如何丢弃在途查询和未消费响应。

**激励条件**：`flush` 的任一来源（SFENCE、SATP 变更、VSATP 变更、HGATP 变更、特权/虚拟化变更）在时钟沿有效。

**处理过程**：`flush` 为五源实时相或，不做锁存。时钟沿上，`flush` 清除入口有效、响应有效、响应采样有效与直接读数有效标记；已接受查询与已装载响应被丢弃。`flush` 不修改 SRAM 内容、占用位图与替换状态。`flush` 有效期间入口 `ready` 可能仍为高，但有效标记更新被抑制；`flush` 与重填同周期时门控时钟不使能，重填写入不生效。

**输出与状态结果**：`resp.valid` 在 `flush` 后的第一个时钟沿撤销；不会为被丢弃事务产生响应；`flush` 撤销且无新事务后模块回到空闲入口状态。

**时延与顺序**：寄存器形式的有效标记在时钟沿生效，响应撤销最迟一个周期；`flush` 的组合形式同时改变入口接受语义，但 `req.ready` 本身不由 `flush` 直接拉低。

**边界与恢复**：`flush` 优先于同周期的事务完成；不重放、不缓存被取消事务；`config.bclear` 与 `flush` 相互独立，`flush` 不清位图；逐拍撤销与重填状态更新的精确关系未由仿真核验，见 `OPEN-FLUSH-01`。

**配置裁剪**：五个 `flush` 来源固定相连，无参数可单独屏蔽；`sfence` 与各 CSR 变更对有效标记的作用完全相同。

**证据**：E-RTL-FLUSH、E-RTL-VALID、E-RTL-ACCEPT、E-RTL-CLOCKGATE。完整位置见附录 C。

### P-RESET：异步复位

该行为定义复位期间与释放后模块的外部可观察状态。

**激励条件**：`control.reset` 为高；时钟可在复位期间保持运行或停止。

**处理过程**：复位异步清零 32 个 set 的替换状态、128 位占用位图、入口有效、响应有效、响应采样有效与直接读数有效标记。SRAM 内容、命中向量寄存器、命中数据寄存器、顺序号与标签载荷寄存器不在复位分支中赋值，仅在可选的随机初始化流程中被赋值。

**输出与状态结果**：`resp.valid` 为 0；入口 `ready` 在无重填时为高，因此复位释放后可立即接受查询，但因位图为 0 而必然未命中；`resp.hit` 与 `cfs` 在首次有效响应之前来自未复位寄存器，消费者只能在 `resp.valid` 为高时解释。

**时延与顺序**：复位为异步高有效，释放后第一个时钟沿正常采样输入；复位释放不额外插入等待周期，也不自动清空 SRAM。

**边界与恢复**：复位与 `flush` 独立，复位比 `flush` 多清除位图与替换状态；复位期间 `refill` 仍可能驱动 SRAM 写（写端口不受复位分支控制），是否允许取决于系统，见 `OPEN-ENV-01`；复位后首个重填按空位图选择受害路。

**配置裁剪**：随机初始化宏只影响仿真初值，不改变综合后复位行为；当前配置未覆盖参数。

**证据**：E-RTL-RESET、E-RTL-PORTS、E-RTL-HIT。完整位置见附录 C。

### P-MBIST：MBIST 直通访问

该行为定义 MBIST 控制器如何在不经过功能流水的情况下访问底层 SRAM。

**激励条件**：`mbist.req` 为高且 `mbist.array` 属于缓存阵列编号范围，或 `mbist.all` 为高；同周期给出写使能、字节掩码、地址、输入数据、读使能与读地址。

**处理过程**：激活时捕获阵列号、全选、读写使能、掩码、地址、输入数据与读地址；下一周期向对应阵列输出捕获后的地址与数据，`mbist.ack` 由请求寄存器产生，比 `mbist.req` 晚一拍。读回数据由被选阵列的读数据或全选时的按位或组成。

**输出与状态结果**：`mbist.ack`、`mbist.outdata`；在 SRAM 端口上 MBIST 的读写确认优先于功能重填与查询读，功能路径不产生错误响应。

**时延与顺序**：`req` 到 `ack` 为 1 个时钟周期；读数据再经一级寄存后输出；同一时刻只对一个阵列产生选择有效信号，全选时对所有阵列广播。

**边界与恢复**：MBIST 路径不受 `flush` 影响，仅受 `control.reset` 清除捕获寄存器；功能 `refill` 与 MBIST 写同周期时 SRAM 端选择 MBIST；阵列号不在范围内且非全选时访问不激活。

**配置裁剪**：阵列编号 0x28 至 0x2B 对应本模块四个阵列，固定硬连；无参数裁剪。

**证据**：E-RTL-MBIST、E-REL-20438BADEF92、E-REL-D70708A8E2E4。完整位置见附录 C。

### P-CLOC&#75;-GATE：SRAM 时钟门控

该行为定义 SRAM 派生时钟何时开启，以及门控对功能与 MBIST 的影响。

**激励条件**：功能读请求被接受、非 `flush` 期间的重填有效、或 MBIST 请求有效；测试使能可用于强制开启。

**处理过程**：门控使能为“读请求接受或（非 `flush` 的重填有效）或 MBIST 请求”与测试使能的相或；锁存器在时钟低电平期间采样该使能，输出时钟为输入时钟与该使能的与。门控输出只驱动四组 SRAM 的时钟，功能流水寄存器仍由原始时钟驱动。

**输出与状态结果**：SRAM 时钟在需要读写时开启；空闲周期关闭以降低功耗；`flush` 与重填同周期时门控不开启，重填不写入。

**时延与顺序**：组合门控，不引入额外周期；使能在时钟低电平采样，避免输出时钟毛刺。

**边界与恢复**：MBIST 请求可单独开启时钟；`flush` 抑制重填使能；测试使能可覆盖正常门控。门控只影响 SRAM，不影响复位、替换状态与位图的更新时序。

**配置裁剪**：`clock.gate.te` 为测试使能输入，功能模式下由系统驱动；无参数。

**证据**：E-RTL-CLOCKGATE、E-REL-071FEF85F4A5。完整位置见附录 C。

## 验证策略与 Testplan

### 验证策略

采用参考模型加记分板验证请求-响应语义：模型维护每个 set 的 4 路标签、占用位图与替换状态，按 RTL 规则预测命中、受害路与 `cfs`，与 DUT 的 `resp` 逐事务比较；对入口与响应握手、`flush` 撤销、复位后首事务使用断言；对重填、`config.bclear` 与 MBIST 使用定向序列。风险集中在数据通路正确性、反压下的载荷保持、取消后不产生残留响应，以及重填与功能访问的端口冲突；覆盖率只统计在检查通过时的事件。

**优先级原则**

- `P0`：命中/未命中与 `cfs` 正确性、响应与请求的对应顺序、反压不死锁、`flush` 不产生残留响应。
- `P1`：满组替换与位图边界、`config.bclear` 与重填竞争、复位后首事务、MBIST 与功能隔离、时钟门控使能。
- `P2`：非常规位图取值、`cfs` 字节选择的边界组合等可观测性补充。

### 验证架构与采样点

| 组件 | 责任 | 输入 / 输出 | 采样点或工件 |
| --- | --- | --- | --- |
| `stimulus` | 产生查询、重填、`flush`、`bclear`、MBIST 序列 | `req`、`refill`、`flush`、`config.bclear`、`mbist` | 驱动前的有效条件 |
| `monitor` | 采集接受、完成、取消事件 | `req`、`resp`、`mbist` | `valid`&`ready` 同时为高的时钟沿 |
| `checker` | 与参考模型比较命中、`cfs`、顺序号与位图状态 | monitor / reference | 事务记分板 |
| `formal harness` | 约束复位、输入稳定与 `flush` 互斥，观察响应撤销 | DUT / assumptions | 未编译（OPEN-FORMAL-01） |

### 功能分组

`<FG-API>`

- FC-INPUT-CONTRACT：`req`/`resp` 握手、载荷稳定、重填与查询互斥、`flush` 与需完成请求的时序假设。

`<FG-CORE>`

- FC-LOOKUP-RESPONSE：命中判定、命中路选择、`cfs` 提取、响应保持与顺序。
- FC-REFILL-REPLACE：受害路选择、位图与替换状态更新、满组替换。
- FC-CONFIG-CLEAR：`config.bclear` 清除位图后的命中行为。

`<FG-RECOVERY>`

- FC-FLUSH-RESET：`flush` 取消在途事务、异步复位后的可观察状态与首事务。

`<FG-MBIST>`

- FC-MBIST：MBIST 访问、对功能通道的隔离与 SRAM 端口优先级。

`<FG-CLOCK>`

- FC-CLOC&#75;-GATING：门控使能条件与对重填写入的影响。

### Testplan

| 优先级 | FC | CK | Style | 关联行为 | 检查机制 | 激励 / 前置条件 | 可观察结果 | Coverage / 场景 | 关闭标准 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| P0 | `FC-INPUT-CONTRACT` | `CK-API-INPUT` | Assume | `P-REQ-ACCEPT` | Assertion | `req.valid` 时载荷稳定；`flush` 不与需完成的请求同周期 | `req.ready`、`resp.valid` | `COV-NORMAL` / `CASE-NORMAL` | 假设检查在全部激励上成立 |
| P0 | `FC-INPUT-CONTRACT` | `CK-REQ-ACCEPT` | Seq | `P-REQ-ACCEPT` | Scoreboard | 在 `refill.valid` 与 `resp.ready=0` 期间驱动 `req.valid` | `req.ready` 低、载荷不丢失、无错误响应 | `COV-BOUNDARY` / `CASE-BOUNDARY` | 反压期间无接受、恢复后请求正确完成 |
| P0 | `FC-LOOKUP-RESPONSE` | `CK-HIT-RESP` | Seq | `P-LOOKUP-HIT`, `P-RESP-DELIVER` | Scoreboard | 重填后以相同/不同标签查询，覆盖各命中路 | `resp.hit`、`resp.cfs`、`resp.order` | `COV-NORMAL` / `CASE-NORMAL` | 每次响应与参考模型一致 |
| P0 | `FC-REFILL-REPLACE` | `CK-REFILL-EVICT` | Seq | `P-REFILL-EVICT` | Scoreboard | 对同一 set 连续重填 4 个以上不同标签 | 受害路、位图与命中分布符合模型 | `COV-NORMAL` / `CASE-NORMAL` | 顺序填充与满替换均一致 |
| P1 | `FC-CONFIG-CLEAR` | `CK-BCLEAR` | Seq | `P-BCLEAR` | Scoreboard | 先重填再置 `config.bclear`，随后查询并再次重填 | `resp.hit` 先为 0 后恢复为 1 | `COV-CONFIG` / `CASE-CONFIG` | 清除与恢复行为均一致 |
| P0 | `FC-FLUSH-RESET` | `CK-FLUSH` | Assert | `P-FLUSH` | Assertion | 查询在途或响应未消费时置 `flush` | `resp.valid` 撤销，无残留完成 | `COV-RECOVERY` / `CASE-RECOVERY` | 取消后无响应、无死锁 |
| P1 | `FC-FLUSH-RESET` | `CK-RESET` | Seq | `P-RESET` | Scoreboard | 复位释放后立即查询并重填 | 首查询未命中，重填后命中 | `COV-RECOVERY` / `CASE-RECOVERY` | 复位后首事务语义与模型一致 |
| P1 | `FC-MBIST` | `CK-MBIST` | Seq | `P-MBIST` | Scoreboard | MBIST 访问阵列 0x28–0x2B，含全选与写读 | `mbist.ack`、`mbist.outdata`、功能隔离 | `COV-MBIST` / `CASE-MBIST` | MBIST 完成后功能读一致 |
| P1 | `FC-CLOC&#75;-GATING` | `CK-CLOCKGATE` | Assert | `P-CLOC&#75;-GATE` | Assertion | 空闲、读接受、重填、`flush`+重填、MBIST 请求 | SRAM 时钟使能符合使能表达式 | `COV-CLOCKGATE` / `CASE-CLOCKGATE` | 各条件的使能状态均符合 |
| P1 | `FC-REFILL-REPLACE` | `CK-COVER-BOUNDARY` | Cover | `P-REFILL-EVICT` | Coverage | 同一 set 的空组填充与满组替换 | 替换边界事件在检查通过时命中 | `COV-BOUNDARY` / `CASE-BOUNDARY` | 空组与满组分箱均命中 |

### Coverage Summary

| Coverage ID | 目标行为 | 观察事件 | 重要取值 / 分箱 | 依赖 / 交叉 | 非法 / 忽略条件 | 有效性保护 | 关闭标准 | 状态 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `COV-NORMAL` | 正常查询与重填 | `resp` 握手完成且检查通过 | 命中路 0/1/2/3、未命中、`cfs` 各字节 | 命中路 × `cfs` 字节 | `resp.valid=0` 不采样 | 记分板一致 | 各命中路与非命中均命中 | Planned |
| `COV-BOUNDARY` | 入口与替换边界 | 接受握手、`req.ready` 因反压或重填为低的事件 | 空组、满组、`resp.ready=0`、`refill` 占用 | 反压 × 重填 | 未发生握手不按完成采样 | 边界后事务检查通过 | 三个分箱均命中 | Planned |
| `COV-RECOVERY` | `flush` 与复位恢复 | `flush` 后 `resp.valid` 撤销、复位释放后首事务完成 | 在途查询、未消费响应、复位后首查询 | 取消类型 × 在途阶段 | 复位期间不采样功能完成 | 取消检查与首事务检查通过 | 两类恢复均命中 | Planned |
| `COV-CONFIG` | `config.bclear` | 清除后查询与重新重填后的查询 | 清除前命中、清除后未命中、重填后命中 | 位图状态 × 查询 | `resp.valid=0` 不采样 | 记分板一致 | 三态均命中 | Planned |
| `COV-MBIST` | MBIST 访问 | `mbist.ack` 与随后功能访问 | 单阵列、全选、写、读 | 阵列号 × 读写 | `mbist.req=0` 不采样 | MBIST 数据与功能隔离检查通过 | 读写与全选均命中 | Planned |
| `COV-CLOCKGATE` | SRAM 门控使能 | 每个采样周期的使能取值 | 空闲、读接受、重填、`flush`+重填、MBIST | 使能源 × `flush` | 复位期间不采样 | 使能断言通过 | 各条件分箱均命中 | Planned |

## 形式化属性契约

### 契约边界与执行条件

| 项目 | 约束或定义 | 依据 / 状态 |
| --- | --- | --- |
| 时钟与复位 | `control.clock` 单时钟；`control.reset` 异步高有效，复位期间不检查功能完成 | `E-RTL-RESET` |
| X 态与未知值 | 仅在 `resp.valid` 为高时比较 `hit`/`cfs`/`order`；`req` 无 X | `OPEN-FORMAL-01` |
| 公平性与等待界限 | 无仲裁；假设消费者最终给出 `resp.ready`，生产者不在 `refill` 期间要求完成 | `OPEN-ACCEPT-01` |
| Harness 边界 | 绑定顶层全部端口；约束 `flush` 与需完成请求不同周期，观察 `resp` 与 `mbist` | `E-RTL-PORTS` |

### 属性实现状态

| CK | 类型 | 契约 | 当前实现 | 属性状态 | 签核状态 |
| --- | --- | --- | --- | --- | --- |
| `CK-API-INPUT` | Assume | `req.valid` 时载荷稳定，且 `flush` 不与需完成请求同周期 | 待实现 | Planned | OPEN |
| `CK-REQ-ACCEPT` | Assert | `refill.valid` 或响应未消费时 `req.ready` 为低；接受后请求不被静默丢弃 | 待实现 | Planned | OPEN |
| `CK-HIT-RESP` | Assert | 响应与参考模型的 `hit`/`cfs`/`order` 一致且顺序保持 | 待实现 | Planned | OPEN |
| `CK-REFILL-EVICT` | Assert | 重填只写受害路，位图与替换状态按规则更新 | 待实现 | Planned | OPEN |
| `CK-BCLEAR` | Assert | 清除后至下一次重填前查询均未命中 | 待实现 | Planned | OPEN |
| `CK-FLUSH` | Assert | `flush` 后在途事务不产生完成，响应有效撤销 | 待实现 | Planned | OPEN |
| `CK-RESET` | Assert | 复位后位图与替换状态为初值，首查询未命中 | 待实现 | Planned | OPEN |
| `CK-MBIST` | Assert | MBIST 访问不改变功能响应的正确性 | 待实现 | Planned | OPEN |
| `CK-CLOCKGATE` | Assert | SRAM 时钟使能等于“功能读接受或非 `flush` 重填或 MBIST 请求或测试使能” | 待实现 | Planned | OPEN |
| `CK-COVER-BOUNDARY` | Cover | 空组、满组、反压三类边界可达 | 待实现 | Planned | OPEN |

### Assume

`CK-API-INPUT`：`req.valid` 为高时 `req.tag` 与 `req.order` 保持稳定直到握手；`refill.valid` 为高时 `refill.tag` 与 `refill.data` 稳定；系统保证 `flush` 不与一个必须完成的请求同周期出现（该假设见 `OPEN-ACCEPT-01`）。以上约束只限定输入环境，不约束 DUT 输出。

### Assert

`CK-REQ-ACCEPT`：`refill.valid` 为高或响应有效且未消费时 `req.ready` 应为低；握手成立且无 `flush` 时，后续必须出现对应响应。`CK-HIT-RESP`：每个响应与参考模型的 `hit`、`cfs`、`order` 一致，且响应顺序与接受顺序相同。`CK-REFILL-EVICT`：重填只改变一个路，且位图置位与替换历史更新符合规则。`CK-BCLEAR`：清除后在重填之前所有响应 `hit` 为 0。`CK-FLUSH`：`flush` 后不存在由被取消事务产生的响应。`CK-RESET`：复位期间 `resp.valid` 为 0，释放后首查询未命中。`CK-MBIST`：MBIST 访问期间及之后的功能查询结果不受影响。`CK-CLOCKGATE`：门控使能表达式成立。上述属性均未编译或运行。

### Cover

`CK-COVER-BOUNDARY`：在检查通过时分别到达空组填充、满组替换与 `resp.ready=0` 反压；采样点为对应接受或等待条件成立的时钟沿，不要求反压期间发生完成握手。此处仅定义目标，尚无覆盖结果。

## Sign-off 与开放项

### 开放项

| ID | 缺口或问题 | 影响 | 关闭动作与所需证据 | 状态 |
| --- | --- | --- | --- | --- |
| `OPEN-CFS-01` | `cfs` 位图的系统语义（每个 `cfs_i` 对应何物、与 `order` 的关系）无法仅由 RTL 确定 | 响应解释 | 查阅上游规格并补充交叉引用 | Open |
| `OPEN-ACCEPT-01` | `flush` 期间 `req.ready` 仍可保持为高，而有效标记更新被抑制，该事务不保留也不产生响应 | I/O 与入口接受 | 在系统层确认 `flush` 与需完成请求互斥并记录假设 | Open |
| `OPEN-BITMAP-01` | 受害路选择与位图/替换状态更新为组合与时序表达式组合，机器未确定性核验，非常规位图取值下的行为未仿真 | 行为与验证 | 仿真覆盖非常规位图与满组替换并固化模型 | Open |
| `OPEN-FLUSH-01` | `flush` 对有效标记的逐拍撤销及与重填状态更新/门控的关系未由仿真核验 | 恢复行为 | 定向仿真 `flush` 与在途事务、重填同周期场景 | Open |
| `OPEN-ENV-01` | MBIST 与功能访问在 SRAM 端以 MBIST 确认优先，复位期间重填写也不被阻止 | 环境假设 | 系统层保证 MBIST 与功能访问互斥及复位期写安全 | Open |
| `OPEN-SIM-01` | 未运行仿真、回归与覆盖率工具 | 动态验证 | 搭建环境运行 Testplan 并保存工件 | Open |
| `OPEN-FORMAL-01` | 未编译或运行断言与形式化属性 | 形式验证 | 编译属性并运行证明，保存工件 | Open |

### 签核状态

| 项目 | 状态 | 依据 |
| --- | --- | --- |
| I/O mapping | Pass | 附录 A / `E-RTL-PORTS` |
| Testplan | Review | `FC-*`、`CK-*` 追溯 |
| Formal / assertion | Unrun | `OPEN-FORMAL-01` |
| Regression / coverage | Unrun | `OPEN-SIM-01` |
| 当前文档状态 | Draft | `OPEN-SIM-01`、`OPEN-FORMAL-01` |

## 附录 A：I/O 定义与接口约束

下表逐行覆盖 `ports.csv` 的全部 67 个端口，方向与位宽与解析结果完全一致；`控制`、`请求`、`响应`、`重填`、`MBIST`、`SRAM 控制` 列给出正文逻辑分组，协议列说明对端与握手约束。

| IO-ID | 正文逻辑接口 | 源字段 / 端口分组 | 定义位置 | 方向 / 位宽 | 配置状态 | 精确 RTL I/O | 协议 / 对端 | 证据 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `IO-000` | `control.clock` | `clock` / 控制 | `inputs/BitmapCache/BitmapCache.sv:47` | `I/1` | Generated | `clock` | 时钟系统；同步时钟 | `E-RTL-PORTS` |
| `IO-001` | `control.reset` | `reset` / 控制 | `inputs/BitmapCache/BitmapCache.sv:48` | `I/1` | Generated | `reset` | 系统复位；异步高有效 | `E-RTL-PORTS` |
| `IO-002` | `flush` | `io_sfence_valid` / 控制 | `inputs/BitmapCache/BitmapCache.sv:49` | `I/1` | Generated | `io_sfence_valid` | SFENCE 源；实时置位 | `E-RTL-PORTS` |
| `IO-003` | `flush` | `io_csr_satp_changed` / 控制 | `inputs/BitmapCache/BitmapCache.sv:50` | `I/1` | Generated | `io_csr_satp_changed` | CSR 源；实时置位 | `E-RTL-PORTS` |
| `IO-004` | `flush` | `io_csr_vsatp_changed` / 控制 | `inputs/BitmapCache/BitmapCache.sv:51` | `I/1` | Generated | `io_csr_vsatp_changed` | CSR 源；实时置位 | `E-RTL-PORTS` |
| `IO-005` | `flush` | `io_csr_hgatp_changed` / 控制 | `inputs/BitmapCache/BitmapCache.sv:52` | `I/1` | Generated | `io_csr_hgatp_changed` | CSR 源；实时置位 | `E-RTL-PORTS` |
| `IO-006` | `config.bclear` | `io_csr_mbmc_BCLEAR` / 配置 | `inputs/BitmapCache/BitmapCache.sv:53` | `I/1` | Generated | `io_csr_mbmc_BCLEAR` | CSR 控制位；时钟沿采样 | `E-RTL-PORTS` |
| `IO-007` | `flush` | `io_csr_priv_virt_changed` / 控制 | `inputs/BitmapCache/BitmapCache.sv:54` | `I/1` | Generated | `io_csr_priv_virt_changed` | CSR 源；实时置位 | `E-RTL-PORTS` |
| `IO-008` | `req` | `io_req_ready` / 请求 | `inputs/BitmapCache/BitmapCache.sv:55` | `O/1` | Generated | `io_req_ready` | 查询方；与 `req.valid` 握手 | `E-RTL-PORTS` |
| `IO-009` | `req` | `io_req_valid` / 请求 | `inputs/BitmapCache/BitmapCache.sv:56` | `I/1` | Generated | `io_req_valid` | 查询方；载荷稳定 | `E-RTL-PORTS` |
| `IO-010` | `req` | `io_req_bits_order` / 请求 | `inputs/BitmapCache/BitmapCache.sv:57` | `I/8` | Generated | `io_req_bits_order` | 查询方；顺序号直通响应 | `E-RTL-PORTS` |
| `IO-011` | `req` | `io_req_bits_tag` / 请求 | `inputs/BitmapCache/BitmapCache.sv:58` | `I/36` | Generated | `io_req_bits_tag` | 查询方；`.tag[10:6]` 组索引、`.tag[35:11]` 比较、`.tag[5:3]` 字节选 | `E-RTL-PORTS` |
| `IO-012` | `resp` | `io_resp_ready` / 响应 | `inputs/BitmapCache/BitmapCache.sv:59` | `I/1` | Generated | `io_resp_ready` | 消费者；反压响应 | `E-RTL-PORTS` |
| `IO-013` | `resp` | `io_resp_valid` / 响应 | `inputs/BitmapCache/BitmapCache.sv:60` | `O/1` | Generated | `io_resp_valid` | 消费者；保持至 `ready` | `E-RTL-PORTS` |
| `IO-014` | `resp` | `io_resp_bits_hit` / 响应 | `inputs/BitmapCache/BitmapCache.sv:61` | `O/1` | Generated | `io_resp_bits_hit` | 消费者；仅 `valid` 时解释 | `E-RTL-PORTS` |
| `IO-015` | `resp` | `io_resp_bits_cfs_0` / 响应 | `inputs/BitmapCache/BitmapCache.sv:62` | `O/1` | Generated | `io_resp_bits_cfs_0` | 消费者；命中字节位 0 | `E-RTL-PORTS` |
| `IO-016` | `resp` | `io_resp_bits_cfs_1` / 响应 | `inputs/BitmapCache/BitmapCache.sv:63` | `O/1` | Generated | `io_resp_bits_cfs_1` | 消费者；命中字节位 1 | `E-RTL-PORTS` |
| `IO-017` | `resp` | `io_resp_bits_cfs_2` / 响应 | `inputs/BitmapCache/BitmapCache.sv:64` | `O/1` | Generated | `io_resp_bits_cfs_2` | 消费者；命中字节位 2 | `E-RTL-PORTS` |
| `IO-018` | `resp` | `io_resp_bits_cfs_3` / 响应 | `inputs/BitmapCache/BitmapCache.sv:65` | `O/1` | Generated | `io_resp_bits_cfs_3` | 消费者；命中字节位 3 | `E-RTL-PORTS` |
| `IO-019` | `resp` | `io_resp_bits_cfs_4` / 响应 | `inputs/BitmapCache/BitmapCache.sv:66` | `O/1` | Generated | `io_resp_bits_cfs_4` | 消费者；命中字节位 4 | `E-RTL-PORTS` |
| `IO-020` | `resp` | `io_resp_bits_cfs_5` / 响应 | `inputs/BitmapCache/BitmapCache.sv:67` | `O/1` | Generated | `io_resp_bits_cfs_5` | 消费者；命中字节位 5 | `E-RTL-PORTS` |
| `IO-021` | `resp` | `io_resp_bits_cfs_6` / 响应 | `inputs/BitmapCache/BitmapCache.sv:68` | `O/1` | Generated | `io_resp_bits_cfs_6` | 消费者；命中字节位 6 | `E-RTL-PORTS` |
| `IO-022` | `resp` | `io_resp_bits_cfs_7` / 响应 | `inputs/BitmapCache/BitmapCache.sv:69` | `O/1` | Generated | `io_resp_bits_cfs_7` | 消费者；命中字节位 7 | `E-RTL-PORTS` |
| `IO-023` | `resp` | `io_resp_bits_order` / 响应 | `inputs/BitmapCache/BitmapCache.sv:70` | `O/8` | Generated | `io_resp_bits_order` | 消费者；回传请求顺序号 | `E-RTL-PORTS` |
| `IO-024` | `refill` | `io_refill_valid` / 重填 | `inputs/BitmapCache/BitmapCache.sv:71` | `I/1` | Generated | `io_refill_valid` | 填充方；无 ready，`valid` 即写 | `E-RTL-PORTS` |
| `IO-025` | `refill` | `io_refill_bits_tag` / 重填 | `inputs/BitmapCache/BitmapCache.sv:72` | `I/36` | Generated | `io_refill_bits_tag` | 填充方；`.tag[10:6]` 组索引、`.tag[35:11]` 存储标签 | `E-RTL-PORTS` |
| `IO-026` | `refill` | `io_refill_bits_data` / 重填 | `inputs/BitmapCache/BitmapCache.sv:73` | `I/64` | Generated | `io_refill_bits_data` | 填充方；64 位条目数据 | `E-RTL-PORTS` |
| `IO-027` | `mbist` | `boreChildrenBd_bore_array` / MBIST | `inputs/BitmapCache/BitmapCache.sv:74` | `I/6` | Generated | `boreChildrenBd_bore_array` | MBIST 控制器；阵列选择 | `E-RTL-PORTS` |
| `IO-028` | `mbist` | `boreChildrenBd_bore_all` / MBIST | `inputs/BitmapCache/BitmapCache.sv:75` | `I/1` | Generated | `boreChildrenBd_bore_all` | MBIST 控制器；全阵列选择 | `E-RTL-PORTS` |
| `IO-029` | `mbist` | `boreChildrenBd_bore_req` / MBIST | `inputs/BitmapCache/BitmapCache.sv:76` | `I/1` | Generated | `boreChildrenBd_bore_req` | MBIST 控制器；请求脉冲 | `E-RTL-PORTS` |
| `IO-030` | `mbist` | `boreChildrenBd_bore_ack` / MBIST | `inputs/BitmapCache/BitmapCache.sv:77` | `O/1` | Generated | `boreChildrenBd_bore_ack` | MBIST 控制器；请求后一拍 | `E-RTL-PORTS` |
| `IO-031` | `mbist` | `boreChildrenBd_bore_writeen` / MBIST | `inputs/BitmapCache/BitmapCache.sv:78` | `I/1` | Generated | `boreChildrenBd_bore_writeen` | MBIST 控制器；写使能 | `E-RTL-PORTS` |
| `IO-032` | `mbist` | `boreChildrenBd_bore_be` / MBIST | `inputs/BitmapCache/BitmapCache.sv:79` | `I/2` | Generated | `boreChildrenBd_bore_be` | MBIST 控制器；字节写掩码 | `E-RTL-PORTS` |
| `IO-033` | `mbist` | `boreChildrenBd_bore_addr` / MBIST | `inputs/BitmapCache/BitmapCache.sv:80` | `I/6` | Generated | `boreChildrenBd_bore_addr` | MBIST 控制器；写地址 | `E-RTL-PORTS` |
| `IO-034` | `mbist` | `boreChildrenBd_bore_indata` / MBIST | `inputs/BitmapCache/BitmapCache.sv:81` | `I/90` | Generated | `boreChildrenBd_bore_indata` | MBIST 控制器；写数据 | `E-RTL-PORTS` |
| `IO-035` | `mbist` | `boreChildrenBd_bore_readen` / MBIST | `inputs/BitmapCache/BitmapCache.sv:82` | `I/1` | Generated | `boreChildrenBd_bore_readen` | MBIST 控制器；读使能 | `E-RTL-PORTS` |
| `IO-036` | `mbist` | `boreChildrenBd_bore_addr_rd` / MBIST | `inputs/BitmapCache/BitmapCache.sv:83` | `I/6` | Generated | `boreChildrenBd_bore_addr_rd` | MBIST 控制器；读地址 | `E-RTL-PORTS` |
| `IO-037` | `mbist` | `boreChildrenBd_bore_outdata` / MBIST | `inputs/BitmapCache/BitmapCache.sv:84` | `O/90` | Generated | `boreChildrenBd_bore_outdata` | MBIST 控制器；读数据 | `E-RTL-PORTS` |
| `IO-038` | `sram` | `sigFromSrams_bore_ram_hold` / SRAM 控制 | `inputs/BitmapCache/BitmapCache.sv:85` | `I/1` | Generated | `sigFromSrams_bore_ram_hold` | SRAM 宏；保持请求 | `E-RTL-PORTS` |
| `IO-039` | `sram` | `sigFromSrams_bore_ram_bypass` / SRAM 控制 | `inputs/BitmapCache/BitmapCache.sv:86` | `I/1` | Generated | `sigFromSrams_bore_ram_bypass` | SRAM 宏；DFT 旁路 | `E-RTL-PORTS` |
| `IO-040` | `sram` | `sigFromSrams_bore_ram_bp_clken` / SRAM 控制 | `inputs/BitmapCache/BitmapCache.sv:87` | `I/1` | Generated | `sigFromSrams_bore_ram_bp_clken` | SRAM 宏；旁路时钟使能 | `E-RTL-PORTS` |
| `IO-041` | `sram` | `sigFromSrams_bore_ram_aux_clk` / SRAM 控制 | `inputs/BitmapCache/BitmapCache.sv:88` | `I/1` | Generated | `sigFromSrams_bore_ram_aux_clk` | SRAM 宏；辅助时钟 | `E-RTL-PORTS` |
| `IO-042` | `sram` | `sigFromSrams_bore_ram_aux_ckbp` / SRAM 控制 | `inputs/BitmapCache/BitmapCache.sv:89` | `I/1` | Generated | `sigFromSrams_bore_ram_aux_ckbp` | SRAM 宏；辅助反相时钟 | `E-RTL-PORTS` |
| `IO-043` | `sram` | `sigFromSrams_bore_ram_mcp_hold` / SRAM 控制 | `inputs/BitmapCache/BitmapCache.sv:90` | `I/1` | Generated | `sigFromSrams_bore_ram_mcp_hold` | SRAM 宏；MCP 保持 | `E-RTL-PORTS` |
| `IO-044` | `sram` | `sigFromSrams_bore_cgen` / SRAM 控制 | `inputs/BitmapCache/BitmapCache.sv:91` | `I/1` | Generated | `sigFromSrams_bore_cgen` | SRAM 宏；时钟门控使能 | `E-RTL-PORTS` |
| `IO-045` | `sram` | `sigFromSrams_bore_1_ram_hold` / SRAM 控制 | `inputs/BitmapCache/BitmapCache.sv:92` | `I/1` | Generated | `sigFromSrams_bore_1_ram_hold` | SRAM 宏；保持请求 | `E-RTL-PORTS` |
| `IO-046` | `sram` | `sigFromSrams_bore_1_ram_bypass` / SRAM 控制 | `inputs/BitmapCache/BitmapCache.sv:93` | `I/1` | Generated | `sigFromSrams_bore_1_ram_bypass` | SRAM 宏；DFT 旁路 | `E-RTL-PORTS` |
| `IO-047` | `sram` | `sigFromSrams_bore_1_ram_bp_clken` / SRAM 控制 | `inputs/BitmapCache/BitmapCache.sv:94` | `I/1` | Generated | `sigFromSrams_bore_1_ram_bp_clken` | SRAM 宏；旁路时钟使能 | `E-RTL-PORTS` |
| `IO-048` | `sram` | `sigFromSrams_bore_1_ram_aux_clk` / SRAM 控制 | `inputs/BitmapCache/BitmapCache.sv:95` | `I/1` | Generated | `sigFromSrams_bore_1_ram_aux_clk` | SRAM 宏；辅助时钟 | `E-RTL-PORTS` |
| `IO-049` | `sram` | `sigFromSrams_bore_1_ram_aux_ckbp` / SRAM 控制 | `inputs/BitmapCache/BitmapCache.sv:96` | `I/1` | Generated | `sigFromSrams_bore_1_ram_aux_ckbp` | SRAM 宏；辅助反相时钟 | `E-RTL-PORTS` |
| `IO-050` | `sram` | `sigFromSrams_bore_1_ram_mcp_hold` / SRAM 控制 | `inputs/BitmapCache/BitmapCache.sv:97` | `I/1` | Generated | `sigFromSrams_bore_1_ram_mcp_hold` | SRAM 宏；MCP 保持 | `E-RTL-PORTS` |
| `IO-051` | `sram` | `sigFromSrams_bore_1_cgen` / SRAM 控制 | `inputs/BitmapCache/BitmapCache.sv:98` | `I/1` | Generated | `sigFromSrams_bore_1_cgen` | SRAM 宏；时钟门控使能 | `E-RTL-PORTS` |
| `IO-052` | `sram` | `sigFromSrams_bore_2_ram_hold` / SRAM 控制 | `inputs/BitmapCache/BitmapCache.sv:99` | `I/1` | Generated | `sigFromSrams_bore_2_ram_hold` | SRAM 宏；保持请求 | `E-RTL-PORTS` |
| `IO-053` | `sram` | `sigFromSrams_bore_2_ram_bypass` / SRAM 控制 | `inputs/BitmapCache/BitmapCache.sv:100` | `I/1` | Generated | `sigFromSrams_bore_2_ram_bypass` | SRAM 宏；DFT 旁路 | `E-RTL-PORTS` |
| `IO-054` | `sram` | `sigFromSrams_bore_2_ram_bp_clken` / SRAM 控制 | `inputs/BitmapCache/BitmapCache.sv:101` | `I/1` | Generated | `sigFromSrams_bore_2_ram_bp_clken` | SRAM 宏；旁路时钟使能 | `E-RTL-PORTS` |
| `IO-055` | `sram` | `sigFromSrams_bore_2_ram_aux_clk` / SRAM 控制 | `inputs/BitmapCache/BitmapCache.sv:102` | `I/1` | Generated | `sigFromSrams_bore_2_ram_aux_clk` | SRAM 宏；辅助时钟 | `E-RTL-PORTS` |
| `IO-056` | `sram` | `sigFromSrams_bore_2_ram_aux_ckbp` / SRAM 控制 | `inputs/BitmapCache/BitmapCache.sv:103` | `I/1` | Generated | `sigFromSrams_bore_2_ram_aux_ckbp` | SRAM 宏；辅助反相时钟 | `E-RTL-PORTS` |
| `IO-057` | `sram` | `sigFromSrams_bore_2_ram_mcp_hold` / SRAM 控制 | `inputs/BitmapCache/BitmapCache.sv:104` | `I/1` | Generated | `sigFromSrams_bore_2_ram_mcp_hold` | SRAM 宏；MCP 保持 | `E-RTL-PORTS` |
| `IO-058` | `sram` | `sigFromSrams_bore_2_cgen` / SRAM 控制 | `inputs/BitmapCache/BitmapCache.sv:105` | `I/1` | Generated | `sigFromSrams_bore_2_cgen` | SRAM 宏；时钟门控使能 | `E-RTL-PORTS` |
| `IO-059` | `sram` | `sigFromSrams_bore_3_ram_hold` / SRAM 控制 | `inputs/BitmapCache/BitmapCache.sv:106` | `I/1` | Generated | `sigFromSrams_bore_3_ram_hold` | SRAM 宏；保持请求 | `E-RTL-PORTS` |
| `IO-060` | `sram` | `sigFromSrams_bore_3_ram_bypass` / SRAM 控制 | `inputs/BitmapCache/BitmapCache.sv:107` | `I/1` | Generated | `sigFromSrams_bore_3_ram_bypass` | SRAM 宏；DFT 旁路 | `E-RTL-PORTS` |
| `IO-061` | `sram` | `sigFromSrams_bore_3_ram_bp_clken` / SRAM 控制 | `inputs/BitmapCache/BitmapCache.sv:108` | `I/1` | Generated | `sigFromSrams_bore_3_ram_bp_clken` | SRAM 宏；旁路时钟使能 | `E-RTL-PORTS` |
| `IO-062` | `sram` | `sigFromSrams_bore_3_ram_aux_clk` / SRAM 控制 | `inputs/BitmapCache/BitmapCache.sv:109` | `I/1` | Generated | `sigFromSrams_bore_3_ram_aux_clk` | SRAM 宏；辅助时钟 | `E-RTL-PORTS` |
| `IO-063` | `sram` | `sigFromSrams_bore_3_ram_aux_ckbp` / SRAM 控制 | `inputs/BitmapCache/BitmapCache.sv:110` | `I/1` | Generated | `sigFromSrams_bore_3_ram_aux_ckbp` | SRAM 宏；辅助反相时钟 | `E-RTL-PORTS` |
| `IO-064` | `sram` | `sigFromSrams_bore_3_ram_mcp_hold` / SRAM 控制 | `inputs/BitmapCache/BitmapCache.sv:111` | `I/1` | Generated | `sigFromSrams_bore_3_ram_mcp_hold` | SRAM 宏；MCP 保持 | `E-RTL-PORTS` |
| `IO-065` | `sram` | `sigFromSrams_bore_3_cgen` / SRAM 控制 | `inputs/BitmapCache/BitmapCache.sv:112` | `I/1` | Generated | `sigFromSrams_bore_3_cgen` | SRAM 宏；时钟门控使能 | `E-RTL-PORTS` |
| `IO-066` | `clock.gate.te` | `cg_bore_cgen` / 时钟控制 | `inputs/BitmapCache/BitmapCache.sv:113` | `I/1` | Generated | `cg_bore_cgen` | 测试控制；门控测试使能 | `E-RTL-PORTS` |

入口侧 `req` 为 `valid`/`ready` 握手，`refill` 为单向 `valid`；响应侧 `resp` 为 `valid`/`ready` 握手，`valid` 为高期间 `hit`、`cfs` 与 `order` 保持不变。`mbist` 为请求/确认式单向总线，`ack` 固定比 `req` 晚一拍；`sram` 组为宏控制直通，无事务语义。

## 附录 B：参数、编码、状态与复位

### 参数与配置

| 参数 ID | 参数 / 派生常量 | 配置值 | 约束或裁剪 | 证据 |
| --- | --- | --- | --- | --- |
| `PARAM-01` | set 数量 | `32` | 由 `req.tag[10:6]` 5 位索引确定 | `E-RTL-PORTS` |
| `PARAM-02` | way 数量 | `4` | 固定四路，位图与掩码宽度为 4 | `E-RTL-REFILL` |
| `PARAM-03` | 存储标签宽度 | `25` | `req.tag[35:11]` 参与比较 | `E-RTL-HIT` |
| `PARAM-04` | 条目数据宽度 | `64` | `refill.data` 宽度；`cfs` 取其中一字节 | `E-RTL-PORTS` |
| `PARAM-05` | `cfs` 位图宽度 | `8` | 由 `req.tag[5:3]` 选择字节后按位展开 | `E-RTL-OUT` |
| `PARAM-06` | 占用位图宽度 | `128` | 32 set × 4 way | `E-RTL-REFILL` |
| `PARAM-07` | 每个 way 的 SRAM 组织 | `32 × 90`（拆为两片 `32 × 45`） | 每 way 两片，奇数片含标签与高 20 位数据 | `E-REL-CF77209740A5` |
| `PARAM-08` | MBIST 阵列编号 | `0x28`–`0x2B` | 固定映射到四个 way 的 SRAM | `E-REL-20438BADEF92` |

上述均为源码派生常量，不存在顶层可覆盖参数；`rtl2spec.json` 的 `parameters` 为空。`req.tag[2:0]` 在本模块内不参与任何逻辑。

### 编码、状态与复位

| 状态/编码 ID | 名称或编码 | 进入条件 | 退出条件 | reset 值 / 复位行为 | 证据 |
| --- | --- | --- | --- | --- | --- |
| `STATE-01` | `resp.valid`：`1` 表示响应载荷可用，`0` 表示无响应 | 命中结果装载且未 `flush` | 消费者 `resp.ready` 成立或 `flush`/`reset` 清除 | 复位后为 `0` | `E-RTL-OUT`、`E-RTL-RESET` |

`STATE-01` 是唯一对外的协议编码，仅描述 `resp` 握手；模块内部不存在需在文档中展开的控制状态机。`resp.hit`、`resp.cfs`、`resp.order` 均为随单次响应出现的组合/寄存结果。复位清空占用位图（128 位）与替换状态（32 × 3 位），并清除入口/响应/采样有效标记；不清除 SRAM 内容（`E-RTL-RESET`）。

## 附录 C：范围、文档控制、证据与版本变更

### 范围与文档控制

| 项目 | 内容 |
| --- | --- |
| 使用模板版本 | v6.0.0 |
| DUT / 顶层模块 | `BitmapCache` |
| Elaborated RTL 顶层 | `BitmapCache` |
| 文档状态 | Draft |
| RTL/source 基线 | `71c688568227cae036daa8572b644cb7ebd9222833446710ce9142a9abb4fce5` |
| 适用配置 | `Generic` |
| RTL 生成状态 | `provided` |
| RTL 证据 | `outputs/evidence/manifest.json`；`rtl_sha256=fab63a96efcb249b1baaf56d0667ddd4bc7c43340aa3dde22e4cbb24ce9c8f1f`；67 ports |
| Mermaid 图形源码 | `1` |
| 生成日期 | `2026-12-10` |

| 范围或条件 | 裁定 | 理由 / 证据 |
| --- | --- | --- |
| DUT 边界 | `included` | 顶层 `BitmapCache` 及其例化的 SRAM、MBIST 与时钟门控 |
| 相关模块源码（支撑正文的） | `ClockGate, MbistBitmapCache, SRAMTemplate_286, SplittedSRAM, array_32x90, sram_array_1p32x90m45s1h0l1b_bitmap` | `E-REL-071FEF85F4A5`、`E-REL-20438BADEF92`、`E-REL-D70708A8E2E4`、`E-REL-CF77209740A5`、`E-REL-EB2E4120EF12`、`E-REL-86D56A0E2886` |
| 未覆盖验证 | `仿真、回归、断言编译、形式化、覆盖率` | `OPEN-SIM-01`、`OPEN-FORMAL-01` |
| 特性门控 | `not applicable` | 无顶层参数覆盖，`rtl2spec.json` 的 `parameters` 为空 |

### 证据与版本变更

| Evidence ID | 类型 | 来源位置 | Commit / 配置 | 支持内容 |
| --- | --- | --- | --- | --- |
| `E-RTL-PORTS` | RTL/ports | `outputs/evidence/BitmapCache.preprocessed.sv:46-114` | `Generic` | 67 个端口声明与方向/位宽 |
| `E-RTL-ACCEPT` | RTL | `outputs/evidence/BitmapCache.preprocessed.sv:179-191` | `Generic` | 入口/响应 ready 与流水有效条件 |
| `E-RTL-OUT` | RTL | `outputs/evidence/BitmapCache.preprocessed.sv:848-861` | `Generic` | 顶层输出驱动，`hit`/`cfs`/`order` |
| `E-RTL-HIT` | RTL | `outputs/evidence/BitmapCache.preprocessed.sv:238-307` | `Generic` | 命中向量、命中路与受害路选择 |
| `E-RTL-RESP` | RTL | `outputs/evidence/BitmapCache.preprocessed.sv:497-534` | `Generic` | 响应数据与命中向量的采样 |
| `E-RTL-REFILL` | RTL | `outputs/evidence/BitmapCache.preprocessed.sv:349-481` | `Generic` | 替换状态、占用位图与清除更新 |
| `E-RTL-FLUSH` | RTL | `outputs/evidence/BitmapCache.preprocessed.sv:143-145` | `Generic` | 五源 `flush` 合并 |
| `E-RTL-VALID` | RTL | `outputs/evidence/BitmapCache.preprocessed.sv:482-485` | `Generic` | `flush` 对入口/响应/采样有效标记的清除 |
| `E-RTL-RESET` | RTL | `outputs/evidence/BitmapCache.preprocessed.sv:308-347` | `Generic` | 异步复位初值与复位分支 |
| `E-RTL-MBIST` | RTL | `outputs/evidence/BitmapCache.preprocessed.sv:787-841` | `Generic` | MBIST 子模块例化与端口映射 |
| `E-RTL-CLOCKGATE` | RTL | `outputs/evidence/BitmapCache.preprocessed.sv:842-847` | `Generic` | 门控使能组合与时钟连接 |
| `E-RTL-SRAM` | RTL | `outputs/evidence/BitmapCache.preprocessed.sv:694-786` | `Generic` | SRAM 读写端口连接与写掩码 |
| `E-REL-071FEF85F4A5` | Related source | `inputs/BitmapCache/ClockGate.sv:3-14` | `Generic；sha256=da7f23bc71410e8f05f5a7d53585530c2cb6dfe16dde763b4844333f57d16e95` | 锁存式时钟门控实现 |
| `E-REL-CF77209740A5` | Related source | `inputs/BitmapCache/SplittedSRAM.sv:104-243` | `Generic；sha256=b68b5ad0d744fa5444dacd2a339276d498eb0d36ba863ab635fc45c2544490fc` | 四路 SRAM 拆分、标签/数据拼接 |
| `E-REL-20438BADEF92` | Related source | `inputs/BitmapCache/MbistBitmapCache.sv:115-236` | `Generic；sha256=02f4ff895e58de5f6adfab5838ccec33c9312b13e4c86d89c585745c569d4626` | MBIST 捕获、选择与 ack 生成 |
| `E-REL-D70708A8E2E4` | Related source | `inputs/BitmapCache/SRAMTemplate_286.sv:78-148` | `Generic；sha256=2b40ed80d5e47b14ad4b52032190b5d732f09516c3a2f2a2dbc30fde1ddeac96` | SRAM 模板读写仲裁与响应寄存 |
| `E-REL-EB2E4120EF12` | Related source | `inputs/BitmapCache/array_32x90.sv:60-105` | `Generic；sha256=a9bfbec6a526019f1d2335d9dbbbb04ebabfb6447caed253c6d683da602f2766` | 32×90 存储阵列与写掩码 |
| `E-REL-86D56A0E2886` | Related source | `inputs/BitmapCache/sram_array_1p32x90m45s1h0l1b_bitmap.sv:2-27` | `Generic；sha256=424abfaf97ef3b9476dbde8233b64782a9cf681b9ac46ba720eb85bb4f555e64` | 存储阵列包装与掩码传递 |

| 版本变更 ID | 变更类型 | 本次变更 | 影响范围 | 依据 |
| --- | --- | --- | --- | --- |
| `CHANGE-01` | Initial | 依据当前 Generic 证据生成初版设计文档与质量报告 | 全部章节 | `E-RTL-PORTS` / `OPEN-SIM-01` / `OPEN-FORMAL-01` |

## 附录 D：CK 追溯矩阵

### 功能组与 FC

| FC | 所属 FG | 验证目标 | 关联行为 | Testplan 行 |
| --- | --- | --- | --- | --- |
| `FC-INPUT-CONTRACT` | `FG-API` | 握手、载荷稳定与通道互斥 | `P-REQ-ACCEPT` | 1,2 |
| `FC-LOOKUP-RESPONSE` | `FG-CORE` | 命中判定与响应一致性 | `P-LOOKUP-HIT`, `P-RESP-DELIVER` | 3 |
| `FC-REFILL-REPLACE` | `FG-CORE` | 受害路选择、位图与替换更新 | `P-REFILL-EVICT` | 4,10 |
| `FC-CONFIG-CLEAR` | `FG-CORE` | 位图清除后的命中行为 | `P-BCLEAR` | 5 |
| `FC-FLUSH-RESET` | `FG-RECOVERY` | 取消与复位后的可观察状态 | `P-FLUSH`, `P-RESET` | 6,7 |
| `FC-MBIST` | `FG-MBIST` | MBIST 访问与功能隔离 | `P-MBIST` | 8 |
| `FC-CLOC&#75;-GATING` | `FG-CLOCK` | 门控使能与重填写入 | `P-CLOC&#75;-GATE` | 9 |

### CK 追溯

| CK | FC | 检查目标 | Style | 属性状态 | Test Case | Coverage | 签核状态 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `CK-API-INPUT` | `FC-INPUT-CONTRACT` | 输入稳定与 `flush` 互斥假设 | Assume | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-REQ-ACCEPT` | `FC-INPUT-CONTRACT` | 反压与重填期间不接受、不丢失请求 | Seq | Planned | `CASE-BOUNDARY` | `COV-BOUNDARY` | OPEN |
| `CK-HIT-RESP` | `FC-LOOKUP-RESPONSE` | 命中、`cfs`、顺序与模型一致 | Seq | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-REFILL-EVICT` | `FC-REFILL-REPLACE` | 受害路与位图/替换更新符合规则 | Seq | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-BCLEAR` | `FC-CONFIG-CLEAR` | 清除后未命中、重填后恢复 | Seq | Planned | `CASE-CONFIG` | `COV-CONFIG` | OPEN |
| `CK-FLUSH` | `FC-FLUSH-RESET` | 取消后无残留完成 | Assert | Planned | `CASE-RECOVERY` | `COV-RECOVERY` | OPEN |
| `CK-RESET` | `FC-FLUSH-RESET` | 复位后首事务未命中且无有效响应 | Seq | Planned | `CASE-RECOVERY` | `COV-RECOVERY` | OPEN |
| `CK-MBIST` | `FC-MBIST` | MBIST 访问正确且不影响功能结果 | Seq | Planned | `CASE-MBIST` | `COV-MBIST` | OPEN |
| `CK-CLOCKGATE` | `FC-CLOC&#75;-GATING` | SRAM 门控使能条件成立 | Assert | Planned | `CASE-CLOCKGATE` | `COV-CLOCKGATE` | OPEN |
| `CK-COVER-BOUNDARY` | `FC-REFILL-REPLACE` | 空组、满组、反压边界可达 | Cover | Planned | `CASE-BOUNDARY` | `COV-BOUNDARY` | OPEN |

## 附录 E：场景视角 Test Case

### CASE-NORMAL：命中与未命中查询

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| 填充方、查询方、DUT、消费者 | 复位释放，位图为空 | 重填若干标签后以相同/不同标签查询 | 相同标签 `hit=1` 且 `cfs`/`order` 匹配；不同标签 `hit=0` | `FC-LOOKUP-RESPONSE`, `CK-HIT-RESP` |

**参与者与前置条件**：填充方先建立条目，查询方给出稳定标签，消费者始终 `ready`。

1. 对目标 set 重填一个标签并给出 64 位数据。
2. 以相同标签查询并接收响应。
3. 以不同标签查询并接收响应。

**验收标准**：两次响应与参考模型一致；引用 P-LOOKUP-HIT、P-RESP-DELIVER、CK-HIT-RESP、COV-NORMAL。

### CASE-BOUNDARY：填充顺序、满组替换与反压

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| 填充方、查询方、消费者 | 同一 set，先空后满 | 连续重填、`resp.ready=0` 反压 | 前四次按序占位，之后按替换状态选路；反压期间响应保持、入口 ready 为低 | `FC-REFILL-REPLACE`, `CK-REQ-ACCEPT`, `CK-COVER-BOUNDARY` |

**参与者与前置条件**：固定一个 set，逐步填满四路；消费者间歇拉低 `ready`。

1. 连续重填四个不同标签，观察命中分布。
2. 再重填第五个标签，观察受害路。
3. 保持 `resp.ready=0` 一段时间后释放。

**验收标准**：受害路与位图符合模型，反压期间 `resp` 载荷保持且无丢失；引用 P-REQ-ACCEPT、P-REFILL-EVICT、COV-BOUNDARY。

### CASE-RECOVERY：flush 与复位

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| 查询方、控制方、DUT、消费者 | 查询在途或响应未消费 | 置 `flush`；另一次测试使用 `control.reset` | 被取消事务无响应；复位后首查询未命中 | `FC-FLUSH-RESET`, `CK-FLUSH`, `CK-RESET` |

**参与者与前置条件**：分别在入口占用、响应未消费两种时刻施加 `flush`；复位场景中保持 `reset` 一段时间后释放。

1. 发起查询使流水非空。
2. 置 `flush` 并观察响应撤销。
3. 复位释放后立即查询，再重填后查询。

**验收标准**：取消后无残留 `resp.valid`；复位后首查询 `hit=0`、重填后 `hit=1`；引用 P-FLUSH、P-RESET、COV-RECOVERY。

### CASE-CONFIG：位图清除

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| 控制方、填充方、查询方 | 已重填并可命中 | 置 `config.bclear`，随后查询并重填 | 清除后 `hit=0`，重填后恢复 `hit=1` | `FC-CONFIG-CLEAR`, `CK-BCLEAR` |

**参与者与前置条件**：先建立可命中条目，再施加清除。

1. 重填并确认命中。
2. 置 `config.bclear` 一个周期后查询。
3. 再次重填同一标签后查询。

**验收标准**：三阶段 `hit` 依次为 1、0、1；引用 P-BCLEAR、CK-BCLEAR、COV-CONFIG。

### CASE-MBIST：MBIST 访问与功能隔离

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| MBIST 控制器、查询方、填充方 | 复位释放，功能空闲 | 访问阵列 0x28–0x2B 的写与读 | `ack` 一拍后有效，`outdata` 与写入一致，功能查询结果不变 | `FC-MBIST`, `CK-MBIST` |

**参与者与前置条件**：MBIST 控制器按阵列号访问，功能侧保持空闲或在访问间隙发起查询。

1. 发起单阵列写与读，检查 `ack` 与 `outdata`。
2. 发起全选访问，检查四个阵列响应。
3. 在 MBIST 完成后发起功能查询。

**验收标准**：MBIST 数据正确且功能结果不受影响；引用 P-MBIST、CK-MBIST、COV-MBIST。

### CASE-CLOCKGATE：门控使能组合

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| 测试控制、查询方、填充方、DUT | 复位释放 | 空闲、读接受、重填、`flush`+重填、MBIST 请求 | SRAM 时钟使能符合使能表达式 | `FC-CLOC&#75;-GATING`, `CK-CLOCKGATE` |

**参与者与前置条件**：逐项构造使能来源，观察派生时钟是否开启。

1. 空闲保持若干周期。
2. 接受查询、重填、`flush` 与重填同周期、MBIST 请求。
3. 比较各情形的 SRAM 时钟使能。

**验收标准**：空闲关闭，读/重填/MBIST 开启，`flush` 同周期关闭；引用 P-CLOC&#75;-GATE、CK-CLOCKGATE、COV-CLOCKGATE。

<!-- rtl2spec: {"config": "Generic", "date": "2026-12-10", "generation_status": "provided", "module": "BitmapCache", "rtl_sha256": "fab63a96efcb249b1baaf56d0667ddd4bc7c43340aa3dde22e4cbb24ce9c8f1f", "source_baseline": "71c688568227cae036daa8572b644cb7ebd9222833446710ce9142a9abb4fce5", "template_version": "v6.0.0"} -->
