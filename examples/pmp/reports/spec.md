
# PMP 设计与功能检测点文档

> 模板结构版本：v6.0.0

## 文档摘要

**模块职责**

PMP 是物理内存保护（PMP）与物理内存属性（PMA）的配置寄存器集合。它只负责接收 CSR 分发写总线的写事务，把配置维护为可观察的配置状态，并持续向外输出每个 PMP 条目的权限编码、地址与匹配掩码，以及每个 PMA 条目的属性编码、地址与匹配掩码。本模块不做访存请求的权限判定，也不产生许可/拒绝结果；实际判定由下游消费者使用这些输出完成。

**输入与生产者**

- `csr.write`：由 CSR 分发网络提供，包含写有效、12 位 CSR 地址与 64 位写数据，用于更新 PMP/PMA 配置状态。
- `control.clock`、`control.reset`：由系统时钟与复位控制提供，用于同步更新与异步复位配置状态。

**输出与消费者**

- `pmp.cfg`：由权限判定消费者接收，给出 32 个 PMP 条目的 L/A/X/W/R 权限编码。
- `pmp.range`：由权限判定消费者接收，给出 32 个 PMP 条目的地址与匹配掩码。
- `pma.attr`：由内存属性消费者接收，给出 32 个 PMA 条目的 C/atomic/A/X/W/R 属性编码。
- `pma.range`：由内存属性消费者接收，给出 32 个 PMA 条目的地址与匹配掩码。

**关键概念**

- **PMP 条目**：32 个固定条目，条目 i 的 8 位配置字节位于 64 位配置组的第 i 字节；L 为锁定位，A 为地址匹配模式，X/W/R 为权限位。
- **PMA 条目**：32 个固定条目，字节布局与 PMP 类似，但 bit6 为 C、bit5 为 atomic，且 L 位只在内部用于写保护、不对外输出。
- **配置状态**：4 个 64 位 PMP 配置组、32 个 PMP 地址、32 个 PMP 掩码，以及 4 个 64 位 PMA 配置组、32 个 PMA 地址、32 个 PMA 掩码，全部为寄存器。
- **写选通**：每个目标 CSR 地址对应一个寄存写选通，选通由“上一拍写有效且地址匹配”生成，因此写效果相对写总线有排队寄存。

**关键延迟与容量**

- 典型时延：一次 `csr.write` 写事务被采样后，配置状态在下一个时钟沿更新，端口在写有效拍之后第 2 个周期可观察到新值；该路径没有可变延迟。
- 吞吐与容量：每个时钟周期最多接受 1 个写事务；无 ready/反压，32 个 PMP 与 32 个 PMA 条目全部为常驻寄存器。

**验证范围**

覆盖写事务入口接受与捕获、PMP/PMA 配置/地址/掩码更新、锁定位固化、复位默认值以及输出位映射。未执行仿真、综合、断言编译、formal 与覆盖率统计。

**开放项**

OPEN-PMP-A-ENCODING-01、OPEN-MASK-FORMULA-01、OPEN-PMA-DEFAULTS-01、OPEN-PHYS-ADDR-01、OPEN-COMPLEX-UPDATE-01、OPEN-VERIF-01。

## 设计概览

### 职责与边界

DUT 的职责是把 `csr.write` 上的写事务转换为 PMP/PMA 配置状态，并把这些状态连续暴露给下游消费者；边界内包含写捕获、地址译码选通、按条目的锁定位保护、A 位规范化与匹配掩码计算。边界外不包含访存请求输入、权限判定、异常产生、CSR 读通路或写响应，因此 DUT 没有“访问允许/拒绝”输出，也没有读写握手。P-CSR-WRITE-CAPTURE、P-PMP-CFG-UPDATE、P-PMA-CFG-UPDATE、P-OUTPUT-VIEW。

### 事务模型

1. **产生**：生产者（CSR 分发网络）在某一拍给出 `csr.write.valid=1`、稳定的 12 位地址和 64 位写数据。
2. **接受**：DUT 无 ready，写有效拍即视为入口接受；`csr.write.valid` 为 1 时数据被无条件捕获到写数据寄存器。DUT 不对地址做合法性拒绝，非法地址只是不产生任何目标选通。
3. **处理**：每个目标 CSR 地址的写选通在采样拍之后寄存一拍；下一拍用捕获的数据和选通更新对应的配置组、地址或掩码寄存器。每个条目独立检查锁定位；配置组写只影响本组 8 个条目。
4. **完成**：DUT 没有完成响应。外部消费者通过持续观察 `pmp.entry[*]` 与 `pma.entry[*]` 输出确认结果；等价地，“目标接受”发生在配置寄存器写入的那个时钟沿，“响应消费”是消费者在之后的周期采样这些输出。
5. **取消与恢复**：没有 flush、replay 或 cancel。异步 `control.reset` 有效时，所有配置状态被强制到复位值，尚未落地的寄存选通被清零，捕获但未生效的写被丢弃；复位释放后从复位值重新开始，不需要外部隔离旧事务。

### 数据与控制通路

| 逻辑接口 | 生产者 / 消费者 | 方向 | 事务阶段 | 有效与背压约束 |
| --- | --- | --- | --- | --- |
| `csr.write` | CSR 分发网络 / DUT | 输入 | 产生、入口接受 | `valid` 为 1 即接受；无 ready，无背压；addr/data 须在采样沿稳定 |
| `control.clock` | 时钟控制 / DUT | 控制 | 处理 | 上升沿采样 |
| `control.reset` | 复位控制 / DUT | 控制 | 取消与恢复 | 高有效异步复位，优先于时钟写入 |
| `pmp.cfg` | DUT / 权限判定消费者 | 输出 | 目标接受、响应消费 | 无握手；32 个条目的 L/A/X/W/R 寄存器输出连续有效 |
| `pmp.range` | DUT / 权限判定消费者 | 输出 | 目标接受、响应消费 | 无握手；32 个条目的地址与掩码寄存器输出连续有效 |
| `pma.attr` | DUT / 内存属性消费者 | 输出 | 目标接受、响应消费 | 无握手；32 个条目的 C/atomic/A/X/W/R 寄存器输出连续有效 |
| `pma.range` | DUT / 内存属性消费者 | 输出 | 目标接受、响应消费 | 无握手；32 个条目的地址与掩码寄存器输出连续有效 |

正常路径是 `csr.write` → 写数据捕获与地址选通 → 配置/地址/掩码寄存器 → 组合输出映射。没有错误路径、取消路径或响应缓冲；被锁定的条目在写入时被静默跳过，生产者不会收到任何错误提示，这是本设计对环境的显式假设之一。P-OUTPUT-VIEW。

### 关键资源与冲突

| 资源 | 类型 / 容量 | 写入 / 产生 | 读取 / 消费 | 冲突 / 优先级 | 观测点 |
| --- | --- | --- | --- | --- | --- |
| 写数据寄存器 | `register/64-bit` | `csr.write.valid=1` 时捕获数据 | 选通有效时作为写入源 | 每拍覆盖；后一拍覆盖前一拍 | 无外部观测点，仅影响写结果 |
| 目标写选通 | `register/72-bit`（32 PMP 地址 + 4 PMP 配置组 + 32 PMA 地址 + 4 PMA 配置组） | 写有效且地址匹配 | 下一拍驱动对应寄存器更新 | 同拍只有匹配地址的 1 位有效；任意时刻最多 1 个目标 | `pmp.entry[*]`、`pma.entry[*]` 输出变化 |
| PMP 配置组 | `register/4x64-bit` | 对应 PMP 配置 CSR 写 | 输出位域拆分 | 同组 8 条目并行更新，锁定位逐条目生效 | `pmp.entry[i].cfg` |
| PMP 地址/掩码 | `register/32x46-bit + 32x48-bit` | 地址写或相关配置写 | 输出直连 | 地址写与掩码写来自同一时钟沿，后写覆盖前写 | `pmp.entry[i].range` |
| PMA 配置组 | `register/4x64-bit` | 对应 PMA 配置 CSR 写 | 输出位域拆分 | 同组 8 条目并行更新，锁定位逐条目生效 | `pma.entry[i].attr` |
| PMA 地址/掩码 | `register/32x46-bit + 32x48-bit` | 地址写或相关配置写 | 输出直连 | 同 PMP | `pma.entry[i].range` |

### 时序与状态

写事务的接受发生在写有效拍；数据与选通在同一时钟上升沿分别进入写数据寄存器与选通寄存器，因此状态更新发生在写有效拍之后的下一个上升沿，配置输出在再下一个周期稳定可见，合计相对写有效拍 2 个周期。连续背靠背写可以每拍接受一个，按接受顺序依次生效，不合并、不重排。`control.reset` 为高有效异步复位：复位期间输出直接呈现复位默认值，且选通寄存器被清零，因此复位前已接受但未落地的写被丢弃。复位不改变写数据寄存器，但该寄存器在无选通时不被使用。

```mermaid
flowchart LR
    P[CSR 分发网络]
    C1[权限判定消费者]
    C2[内存属性消费者]
    R[复位控制]
    subgraph DUT["DUT: PMP"]
        IN[csr.write 捕获与选通]
        CORE[PMP/PMA 配置·地址·掩码寄存器]
        OUT[输出位域映射]
        IN --> CORE --> OUT
    end
    P -->|csr.write| IN
    OUT -->|pmp.entry[*].cfg / range| C1
    OUT -->|pma.entry[*].attr / range| C2
    R -.->|control.reset| CORE
```

## 功能行为

### P-CSR-WRITE-CAPTURE：写事务捕获与地址选通

该行为定义 `csr.write` 的入口接受、写数据保存和目标写选通的生成，是全部配置更新的公共前置。

**激励条件**：`csr.write.valid=1`，`csr.write.addr` 为 12 位 CSR 地址，`csr.write.data` 为 64 位写数据；地址与数据在采样时钟沿稳定。

**处理过程**：写有效拍同时完成两件事：写数据被无条件保存到 64 位写数据寄存器；72 个选通寄存器分别采样“写有效且地址等于本目标地址”，其中 32 个对应 PMP 地址 CSR、4 个对应 PMP 配置组 CSR、32 个对应 PMA 地址 CSR、4 个对应 PMA 配置组 CSR。地址不在支持集合内时所有选通为 0，写事务被静默忽略。

**输出与状态结果**：不直接改变外部输出；结果为下一拍生效的选通集合与写数据。目标接受发生在选通为 1 时的配置寄存器写入沿；响应消费由外部消费者在输出上观察到。

**时延与顺序**：入口接受与数据捕获为 1 个寄存器级；配置写入再晚 1 个时钟沿，端口相对写有效拍延迟 2 个周期。多个有效拍按顺序逐拍接受，不合并、不阻塞。

**边界与恢复**：`valid=0` 时所有选通清零，写数据寄存器保持旧值但不被使用。异步复位把全部选通清零，丢弃尚未落地的写；写数据寄存器无复位，但其内容只有在选通为 1 时才可能影响状态。

**配置裁剪**：无参数、无功能条件编译；生成文件头部的随机初始化宏只影响仿真初始化，不改变写通路结构。

**证据**：E-RTL-WDATA、E-RTL-WEN、E-RTL-REG。完整位置见附录 C。

### P-PMP-CFG-UPDATE：PMP 配置组更新与 A 位规范化

该行为把 64 位配置组写拆成 8 个条目字节并逐条目更新。

**激励条件**：对应 PMP 配置组 CSR 的写选通为 1（由 P-CSR-WRITE-CAPTURE 产生），写数据寄存器保存 64 位新值。

**处理过程**：按条目字节更新。若该条目当前 L=1，则整个 8 位字节保持不变；否则 L 取新数据 bit7，保留位 bit6:5 取新数据，A 取 `{data[4], |data[4:3]}`（即 A=2 的 NA4 编码被改写为 A=3 的 NAPOT 编码），X 取 bit2，W 取 `data[1] & data[0]`（W 必须与 R 同时为 1 才生效），R 取 bit0。同一配置地址一次更新该组全部 8 个条目，各条目独立受自身 L 保护。

**输出与状态结果**：`pmp.entry[8g..8g+7].cfg` 在写入沿之后呈现新的 L/A/X/W/R；未解锁条目与未写组保持不变。

**时延与顺序**：与写选通同拍更新，相对写有效拍共 2 个周期；同组 8 条目同沿更新，组间顺序由地址决定。

**边界与恢复**：锁定位为 1 的条目对写完全免疫；写入 W=1、R=0 会得到 W=0；写入 A=0 关闭匹配；复位通过 P-RESET-DEFAULTS 恢复默认。没有部分写入或错误上报。

**配置裁剪**：A 位规范化与 W/R 耦合是固定硬件行为，没有参数开关。

**证据**：E-RTL-PMPCFG、E-RTL-CFGVEC。完整位置见附录 C。

### P-PMP-ADDR-UPDATE：PMP 地址更新与锁保护

该行为定义 32 个 PMP 地址寄存器的写入。

**激励条件**：对应 PMP 地址 CSR 的写选通为 1。

**处理过程**：条目 i 的地址写入被两类锁条件阻止：条目 i 自身 L=1；或条目 i+1 的 L=1 且条目 i+1 的 A 为 TOR（这样该地址决定下一条目的下界，必须一起冻结）。未被阻止时，地址取写数据低 46 位。

**输出与状态结果**：`pmp.entry[i].range.addr` 更新；被阻止时保持旧值。

**时延与顺序**：与选通同拍更新，相对写有效拍 2 个周期；同一拍最多命中一个地址 CSR。

**边界与恢复**：条目 31 没有“下一条目”，只受自身 L 保护；复位把全部地址清零。

**配置裁剪**：宽度固定 46 位，不做地址对齐截断或掩码处理，对齐由掩码寄存器承担。

**证据**：E-RTL-PMPADDR、E-RTL-CFGVEC。完整位置见附录 C。

### P-PMP-MASK-GEN：PMP 匹配掩码生成与刷新

该行为维护每个 PMP 条目的 48 位匹配掩码，使下游可以直接用于地址比较。

**激励条件**：以下任一条件成立：条目 i 的 PMP 地址写未被锁阻止；或条目 i 所属配置组被写、条目未解锁且写入后的 A 最高位为 1（TOR 或 NAPOT/NA4 类别）。

**处理过程**：以 46 位地址的低 45 位与 A 的最低位拼成 46 位基值，强制低 10 位为 1，再计算 `基值 & ~(基值+1)` 得到 46 位掩码，最后在低 2 位补 `2'b11` 形成 48 位输出。配置组写路径使用当前存储地址与写入后的 A；地址写路径使用新地址与当前 A 最低位。其余情况的写入保持掩码不变。

**输出与状态结果**：`pmp.entry[i].range.mask` 更新为新的 48 位掩码；被锁或无关写不改变掩码。

**时延与顺序**：与触发的配置/地址写同沿更新，相对写有效拍 2 个周期。

**边界与恢复**：掩码是寄存器而非组合派生，因此必须先写地址/配置再观察；A=OFF 时掩码不再被配置写刷新，但地址写仍会刷新。复位把全部 PMP 掩码清零。

**配置裁剪**：掩码公式与低 2 位填充固定，无参数。

**证据**：E-RTL-PMPMASK、E-RTL-MASKWIRE。完整位置见附录 C。

### P-PMA-CFG-UPDATE：PMA 属性组更新与 A 位规范化

该行为把 64 位属性组写拆成 8 个条目字节并逐条目更新。

**激励条件**：对应 PMA 配置组 CSR 的写选通为 1。

**处理过程**：若条目当前 L=1 则整字节不变；否则 L 取 bit7（内部锁定位，不输出），C 取 bit6，atomic 取 bit5，A 取 `{data[4], |data[4:3]}`，X/W/R 与 PMP 相同（W=`data[1]&data[0]`）。

**输出与状态结果**：`pma.entry[8g..8g+7].attr` 更新 C/atomic/A/X/W/R；L 只影响后续可写性。

**时延与顺序**：与 PMP 配置组一致，相对写有效拍 2 个周期。

**边界与恢复**：锁定条目写无效；复位默认值见 P-RESET-DEFAULTS。

**配置裁剪**：无参数；属性位定义固定。

**证据**：E-RTL-PMACFG、E-RTL-CFGVEC。完整位置见附录 C。

### P-PMA-ADDR-UPDATE：PMA 地址更新与锁保护

该行为定义 32 个 PMA 地址寄存器的写入。

**激励条件**：对应 PMA 地址 CSR 的写选通为 1。

**处理过程**：与 PMP 地址相同的双重锁规则：条目 i 自身 L=1，或条目 i+1 L=1 且条目 i+1 A 为 TOR 时阻止写入；否则地址取写数据低 46 位。

**输出与状态结果**：`pma.entry[i].range.addr` 更新或被保持。

**时延与顺序**：相对写有效拍 2 个周期；单地址 CSR 独占命中。

**边界与恢复**：复位默认值不是全零，见 P-RESET-DEFAULTS；条目 31 只受自身 L 保护。

**配置裁剪**：宽度固定 46 位。

**证据**：E-RTL-PMAADDR、E-RTL-CFGVEC。完整位置见附录 C。

### P-PMA-MASK-GEN：PMA 匹配掩码生成与刷新

该行为维护每个 PMA 条目的 48 位匹配掩码。

**激励条件**：PMA 地址写未被锁阻止，或所属配置组写且条目未解锁、写入后 A 最高位为 1。

**处理过程**：与 PMP 掩码相同的基值、`基值 & ~(基值+1)` 与低 2 位 `2'b11` 填充；配置写路径使用存储地址，地址写路径使用新地址。

**输出与状态结果**：`pma.entry[i].range.mask` 更新或保持。

**时延与顺序**：相对写有效拍 2 个周期。

**边界与恢复**：复位默认值中条目 31 的掩码为全 1，其余为 0xFFF，见 P-RESET-DEFAULTS。

**配置裁剪**：无参数。

**证据**：E-RTL-PMAMASK、E-RTL-MASKWIRE。完整位置见附录 C。

### P-LOCK‑IMMUTABILITY：锁定位固化与地址冻结

该行为描述 L 位对后续写入的持续保护，是配置安全性的核心。

**激励条件**：某条目在配置写后 L=1；随后出现针对该条目配置或地址的写事务，或针对其前一地址且本条目 A=TOR 的地址写。

**处理过程**：配置写时 L=1 的条目整字节保持，因此 L 本身不会被后续写清除，只有复位能清除；地址写检查自身 L 与“下一条目 L&TOR”条件，阻止对应地址变化。由于 L 一旦置位即不可写回 0，保护在复位前持续有效。

**输出与状态结果**：被锁条目的 `cfg` 与 `range` 输出保持不变；未锁条目继续响应写。

**时延与顺序**：保护判断与写同沿生效；不存在保护延迟窗口。

**边界与恢复**：只有 `control.reset` 能解除锁定；复位前所有被锁条目的地址也可能因下一条目 TOR+L 被冻结。

**配置裁剪**：无参数。

**证据**：E-RTL-PMPCFG、E-RTL-PMPADDR、E-RTL-PMACFG、E-RTL-PMAADDR。完整位置见附录 C。

### P-RESET-DEFAULTS：复位默认配置

该行为定义异步复位后的可观察配置状态。

**激励条件**：`control.reset=1`。

**处理过程**：异步复位立即把全部 PMP 配置组、PMP 地址、PMP 掩码清零；把 PMA 配置组 0/1 清零，PMA 配置组 2/3 置为固定常量；把 PMA 地址与掩码置为平台默认常量表。

**输出与状态结果**：复位期间 `pmp.entry[*]` 全部为 0（L/A/X/W/R 均 0）；`pma.entry[*]` 呈现下列默认属性与范围；复位释放后保持，直到第一次有效写。

**时延与顺序**：异步，不依赖时钟沿；复位优先级高于同一沿的写选通。

**边界与恢复**：复位丢弃未落地的写；不要求生产者撤回已接受事务，因为复位本身就是全局隔离。

**配置裁剪**：默认常量是生成 RTL 的固定值，无参数覆盖。

**证据**：E-RTL-RESET。完整位置见附录 C。

### P-OUTPUT-VIEW：配置状态到输出端口的位域映射

该行为定义内部配置寄存器如何连续映射到 480 个输出。

**激励条件**：无写事件要求；输出始终反映当前配置寄存器。

**处理过程**：纯组合赋值。PMP 第 i 条目取配置组第 i 字节：bit7→L、bit4:3→A、bit2→X、bit1→W、bit0→R；地址与掩码整字输出。PMA 第 i 条目取第 i 字节：bit6→C、bit5→atomic、bit4:3→A、bit2→X、bit1→W、bit0→R；地址与掩码整字输出。PMA 的 L 位不输出。

**输出与状态结果**：外部消费者看到的 480 个输出与内部寄存器逐位一致，无附加锁存、无掩码、无反压。

**时延与顺序**：组合延迟，无时钟周期；相对于寄存器更新沿在同一仿真时刻稳定。

**边界与恢复**：复位期间输出直接呈现复位默认值；没有输出使能或三态。

**配置裁剪**：固定 32+32 条目结构，无裁剪参数。

**证据**：E-RTL-OUT、E-RTL-PORTS。完整位置见附录 C。

## 验证策略与 Testplan

### 验证策略

以 CSR 写事务为唯一激励，用参考模型维护期望的 4 组 PMP/PMA 配置、32+32 地址与掩码，按 2 周期可见性比较全部 480 个输出。优先使用断言检查位域映射与锁保护，用 scoreboard 检查更新顺序与掩码公式，用覆盖检查 A 编码、锁状态、边界条目与非法地址无副作用。由于本次没有运行任何仿真或 formal，所有检查项状态保持 Planned/OPEN。

**优先级原则**

- `P0`：写捕获与选通、输出位映射、锁保护、复位默认值——错误会导致权限或属性被错误放宽。
- `P1`：配置/地址更新语义、A 位规范化、掩码刷新、非法地址无副作用。
- `P2`：边界条目与随机地址取值覆盖。

### 验证架构与采样点

| 组件 | 责任 | 输入 / 输出 | 采样点或工件 |
| --- | --- | --- | --- |
| `stimulus` | 产生合法与边界 CSR 写，覆盖全部地址 | `csr.write` | 写有效拍采样 |
| `monitor` | 采集写事务和在 2 周期后的输出快照 | `csr.write`、`pmp.entry[*]`、`pma.entry[*]` | 写有效拍与 +2 周期 |
| `checker` | 参考模型比较配置/地址/掩码与位域 | monitor / reference | 逐字段比较结果 |
| `formal harness` | 约束写有效与地址稳定，观察输出 | DUT / assumptions | 未实现 |

### 功能分组

`<FG-API>`

- FC-CSR-CONTRACT：写总线有效拍接受、地址译码与捕获延迟。
- FC-OUTPUT-MAP：配置状态到 480 个输出的位域映射。

`<FG-CORE>`

- FC-PMP-CONFIG：PMP 配置组与地址更新语义。
- FC-PMA-CONFIG：PMA 属性组与地址更新语义。

`<FG-MASK>`

- FC-RANGE-MASK：PMP/PMA 掩码生成与刷新条件。

`<FG-LOCK>`

- FC-LOCK‑IMMUTABILITY：锁定位固化与地址冻结。

`<FG-RECOVERY>`

- FC-RESET-RECOVERY：异步复位默认值与未落地写丢弃。

### Testplan

| 优先级 | FC | CK | Style | 关联行为 | 检查机制 | 激励 / 前置条件 | 可观察结果 | Coverage / 场景 | 关闭标准 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| P0 | `FC-CSR-CONTRACT` | `CK-CSR-ACCEPT` | Assume | `P-CSR-WRITE-CAPTURE` | Assertion | `csr.write.valid=1` 且 addr/data 在采样沿稳定 | 无 ready，有效即接受 | `COV-NORMAL` / `CASE-NORMAL` | 连续 10 拍随机写无悬空假设失败 |
| P0 | `FC-CSR-CONTRACT` | `CK-CSR-CAPTURE` | Seq | `P-CSR-WRITE-CAPTURE` | Scoreboard | 写有效拍后等 2 周期 | 目标配置/地址/掩码按顺序更新 | `COV-NORMAL` / `CASE-NORMAL` | 每个支持地址至少命中一次且输出与模型一致 |
| P0 | `FC-PMP-CONFIG` | `CK-PMP-CFG` | Seq | `P-PMP-CFG-UPDATE` | Scoreboard | 写 4 个 PMP 配置组，覆盖 A/X/W/R/L 组合 | `pmp.entry[*].cfg` 与参考模型一致 | `COV-NORMAL` / `CASE-NORMAL` | 全部 32 条目至少被写过一次 |
| P0 | `FC-PMP-CONFIG` | `CK-PMP-ADDR` | Seq | `P-PMP-ADDR-UPDATE` | Scoreboard | 写 32 个 PMP 地址 CSR | `pmp.entry[*].range.addr` 一致 | `COV-NORMAL` / `CASE-NORMAL` | 32 地址全部命中且顺序正确 |
| P1 | `FC-RANGE-MASK` | `CK-PMP-MASK` | Seq | `P-PMP-MASK-GEN` | Scoreboard | 先写地址再写配置，覆盖 A=0/1/2/3 | `pmp.entry[*].range.mask` 与公式一致 | `COV-MASK` / `CASE-BOUNDARY` | 每种 A 编码至少命中一次 |
| P0 | `FC-LOCK‑IMMUTABILITY` | `CK-PMP-LOCK` | Seq | `P-LOCK‑IMMUTABILITY` | Assertion + scoreboard | 置 L 后再写同条目配置与地址 | 被锁条目输出不变 | `COV-RECOVERY` / `CASE-RECOVERY` | 锁定后任意写均不改变输出，直至复位 |
| P1 | `FC-PMA-CONFIG` | `CK-PMA-CFG` | Seq | `P-PMA-CFG-UPDATE` | Scoreboard | 写 4 个 PMA 配置组，覆盖 C/atomic/A | `pma.entry[*].attr` 一致 | `COV-NORMAL` / `CASE-NORMAL` | 32 条目全部覆盖 |
| P1 | `FC-PMA-CONFIG` | `CK-PMA-ADDR` | Seq | `P-PMA-ADDR-UPDATE` | Scoreboard | 写 32 个 PMA 地址 CSR，含锁组合 | `pma.entry[*].range.addr` 一致 | `COV-NORMAL` / `CASE-NORMAL` | 32 地址全部命中 |
| P1 | `FC-RANGE-MASK` | `CK-PMA-MASK` | Seq | `P-PMA-MASK-GEN` | Scoreboard | 覆盖 PMA 地址与配置写顺序 | `pma.entry[*].range.mask` 一致 | `COV-MASK` / `CASE-BOUNDARY` | 掩码刷新两种触发路径均命中 |
| P0 | `FC-RESET-RECOVERY` | `CK-RESET` | Seq | `P-RESET-DEFAULTS` | Assertion | 任意时刻拉高 `control.reset` | 输出等于复位默认表 | `COV-RECOVERY` / `CASE-RECOVERY` | 复位中与释放后首拍均匹配默认表 |
| P0 | `FC-OUTPUT-MAP` | `CK-OUTPUT-MAP` | Assert | `P-OUTPUT-VIEW` | Assertion | 任意配置状态下逐位比较 | 480 输出位域一致 | `COV-NORMAL` / `CASE-NORMAL` | 全部 480 端口逐位通过 |
| P1 | `FC-CSR-CONTRACT` | `CK-NO-EFFECT` | Seq | `P-CSR-WRITE-CAPTURE` | Scoreboard | 写未映射 CSR 地址 | 无配置变化 | `COV-BOUNDARY` / `CASE-NO-EFFECT` | 随机非法地址写后所有输出不变 |
| P2 | `FC-PMP-CONFIG` | `CK-COVER-BOUNDARY` | Cover | `P-PMP-CFG-UPDATE` | Coverage | 写全 0/全 1 配置组、首末条目、W 无 R | 边界位域正确 | `COV-BOUNDARY` / `CASE-BOUNDARY` | 所有边界分箱在检查通过后命中 |

### Coverage Summary

| Coverage ID | 目标行为 | 观察事件 | 重要取值 / 分箱 | 依赖 / 交叉 | 非法 / 忽略条件 | 有效性保护 | 关闭标准 | 状态 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `COV-NORMAL` | 写捕获与配置/地址更新 | 写有效拍及其 +2 周期输出 | 4 组 PMP、4 组 PMA、16 个抽样地址 | 地址 x 数据 | addr 未知时不采样 | 逐字段比较通过 | 全部支持地址至少命中一次 | Planned |
| `COV-BOUNDARY` | 配置取值边界 | 写入后的输出稳定事件 | 全 0、全 1、A=0/1/2/3、W=1/R=0、条目 0/31 | A 编码 x 锁状态 | 选中锁定条目时按“应保持”处理 | 边界比较通过 | 全部分箱命中 | Planned |
| `COV-MASK` | 掩码刷新 | 地址写或配置写后的掩码变化 | TOR/NAPOT、对齐与非对齐地址、全 1 掩码 | 写类型 x A 编码 | 无关写不采样 | 掩码比较通过 | 两种触发路径与两种 A 类别均命中 | Planned |
| `COV-RECOVERY` | 复位与锁定恢复 | 复位中、释放首拍、锁定后写 | reset=0/1、L=0/1 | 复位 x 锁定历史 | 复位期间不采样写结果 | 复位表比较通过 | 复位与锁定分箱均命中 | Planned |

## 形式化属性契约

### 契约边界与执行条件

| 项目 | 约束或定义 | 依据 / 状态 |
| --- | --- | --- |
| 时钟与复位 | 上升沿采样；`control.reset` 高有效异步且优先 | `E-RTL-RESET` |
| X 态与未知值 | 采样时 addr/data/valid 为已知值；写数据寄存器无复位但不影响无选通场景 | `OPEN-VERIF-01` |
| 公平性与等待界限 | 不适用，无仲裁与等待 | `E-RTL-WEN` |
| Harness 边界 | 绑定 `csr.write` 与全部 480 个输出，假设生产者稳定 | `OPEN-VERIF-01` |

### 属性实现状态

| CK | 类型 | 契约 | 当前实现 | 属性状态 | 签核状态 |
| --- | --- | --- | --- | --- | --- |
| `CK-CSR-ACCEPT` | Assume | 写有效拍 addr/data 稳定且已知 | 未实现 | Planned | OPEN |
| `CK-CSR-CAPTURE` | Assert | 写有效且地址匹配后 2 周期目标输出等于写入模型 | 未实现 | Planned | OPEN |
| `CK-PMP-CFG` | Assert | 未锁条目配置字节等于规范化后的写数据 | 未实现 | Planned | OPEN |
| `CK-PMP-ADDR` | Assert | 未锁地址等于写数据低 46 位 | 未实现 | Planned | OPEN |
| `CK-PMP-MASK` | Assert | 掩码等于规定公式结果 | 未实现 | Planned | OPEN |
| `CK-PMP-LOCK` | Assert | L=1 后条目输出不随写变化 | 未实现 | Planned | OPEN |
| `CK-PMA-CFG` | Assert | PMA 属性字节按同规则更新 | 未实现 | Planned | OPEN |
| `CK-PMA-ADDR` | Assert | PMA 地址按锁规则更新 | 未实现 | Planned | OPEN |
| `CK-PMA-MASK` | Assert | PMA 掩码等于规定公式结果 | 未实现 | Planned | OPEN |
| `CK-RESET` | Assert | 复位期间及释放首拍输出等于默认表 | 未实现 | Planned | OPEN |
| `CK-OUTPUT-MAP` | Assert | 输出与配置寄存器逐位一致 | 未实现 | Planned | OPEN |
| `CK-NO-EFFECT` | Assert | 未映射地址写不改变任何输出 | 未实现 | Planned | OPEN |
| `CK-COVER-BOUNDARY` | Cover | 边界取值可达且检查通过 | 未实现 | Planned | OPEN |

### Assume

生产者须在 `csr.write.valid=1` 的采样时钟沿保持 addr 与 data 稳定且为已知值；本模块无 ready，不能反压生产者，因此生产者必须自行保证不丢失写。复位可随时异步到达。不假设外部存在读回通路，也不假设消费者在写后立即采样输出。

### Assert

CK-CSR-CAPTURE/CK-OUTPUT-MAP 断言“写有效拍 + 2 周期”的输出与参考模型一致，且 480 个输出位域与配置寄存器逐位相等。CK-PMP-CFG/CK-PMA-CFG 断言未锁条目的 L/A/X/W/R（PMA 另含 C/atomic）等于规范化后的写数据；CK-PMP-ADDR/CK-PMA-ADDR 断言未锁地址等于写数据低 46 位；CK-PMP-MASK/CK-PMA-MASK 断言掩码公式；CK-PMP-LOCK 断言锁定后输出不随写变化；CK-RESET 断言复位期间与释放首拍等于默认表；CK-NO-EFFECT 断言非法地址无副作用。全部属性尚未实现。

### Cover

CK-COVER-BOUNDARY 在有效写导致输出稳定后，分别覆盖全 0/全 1 配置、A=0/1/2/3、W=1/R=0、条目 0 与 31、TOR/NAPOT 掩码刷新；锁定分箱在“写被保持”事件上采样，不要求任何完成握手。当前无覆盖结果。

## Sign-off 与开放项

### 开放项

| ID | 缺口或问题 | 影响 | 关闭动作与所需证据 | 状态 |
| --- | --- | --- | --- | --- |
| `OPEN-PMP-A-ENCODING-01` | 写路径把 A=2（NA4）改写为 A=3（NAPOT），输入资料未说明是否有意禁用 NA4 | 行为/验证 | 对照上游生成语义与架构规范，并加定向仿真确认 | Open |
| `OPEN-MASK-FORMULA-01` | 掩码采用 `基值 & ~(基值+1)` 且低 2 位补 11，输入资料未给出与下游比较器的完整约定 | 行为/验证 | 获取下游地址比较规范并做等价性检查 | Open |
| `OPEN-PMA-DEFAULTS-01` | PMA 配置组 2/3 与 32 个 PMA 地址/掩码的复位常量是生成值，未在输入中说明平台含义 | 行为/复位 | 对照平台内存属性表确认每个默认区间 | Open |
| `OPEN-PHYS-ADDR-01` | 地址 46 位、掩码 48 位，位宽关系未在 DUT 内体现 | 接口/验证 | 由消费者接口规范确认 addr/mask 拼接方式 | Open |
| `OPEN-COMPLEX-UPDATE-01` | 配置/地址/掩码更新为大型生成级联条件，未提取确定性赋值事实 | 复核 | 以定向仿真或等价性检查覆盖每个条目的分支 | Open |
| `OPEN-VERIF-01` | 未执行仿真、综合、断言编译、formal 与覆盖率统计 | 验证 | 运行相应工具并保存工件 | Open |

### 签核状态

| 项目 | 状态 | 依据 |
| --- | --- | --- |
| I/O mapping | Pass | 附录 A 与 `E-RTL-PORTS` |
| Testplan | Review | `FC-*` / `CK-*` 追溯 |
| Formal / assertion | Unrun | `OPEN-VERIF-01` |
| Regression / coverage | Unrun | `OPEN-VERIF-01` |
| 当前文档状态 | Draft | `OPEN-VERIF-01` |

## 附录 A：I/O 定义与接口约束

| IO-ID | 正文逻辑接口 | 源字段 / 端口分组 | 定义位置 | 方向 / 位宽 | 配置状态 | 精确 RTL I/O | 协议 / 对端 | 证据 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `IO-000` | `control.clock` | `clock` | `inputs/PMP/PMP.sv:47` | `I/1` | Generated | `clock` | 系统时钟 | `E-RTL-PORTS` |
| `IO-001` | `control.reset` | `reset` | `inputs/PMP/PMP.sv:48` | `I/1` | Generated | `reset` | 高有效异步复位 | `E-RTL-PORTS` |
| `IO-002` | `csr.write` | `valid` | `inputs/PMP/PMP.sv:49` | `I/1` | Generated | `io_distribute_csr_w_valid` | 无 ready 的写有效 | `E-RTL-PORTS` |
| `IO-003` | `csr.write` | `addr` | `inputs/PMP/PMP.sv:50` | `I/12` | Generated | `io_distribute_csr_w_bits_addr` | 随 valid 稳定的 CSR 地址 | `E-RTL-PORTS` |
| `IO-004` | `csr.write` | `data` | `inputs/PMP/PMP.sv:51` | `I/64` | Generated | `io_distribute_csr_w_bits_data` | 随 valid 稳定的 CSR 写数据 | `E-RTL-PORTS` |
| `IO-005` | `pmp.cfg` | `pmp_0.cfg_l` | `inputs/PMP/PMP.sv:52` | `O/1` | Generated | `io_pmp_0_cfg_l` | 无握手 | `E-RTL-PORTS` |
| `IO-006` | `pmp.cfg` | `pmp_0.cfg_a` | `inputs/PMP/PMP.sv:53` | `O/2` | Generated | `io_pmp_0_cfg_a` | 无握手 | `E-RTL-PORTS` |
| `IO-007` | `pmp.cfg` | `pmp_0.cfg_x` | `inputs/PMP/PMP.sv:54` | `O/1` | Generated | `io_pmp_0_cfg_x` | 无握手 | `E-RTL-PORTS` |
| `IO-008` | `pmp.cfg` | `pmp_0.cfg_w` | `inputs/PMP/PMP.sv:55` | `O/1` | Generated | `io_pmp_0_cfg_w` | 无握手 | `E-RTL-PORTS` |
| `IO-009` | `pmp.cfg` | `pmp_0.cfg_r` | `inputs/PMP/PMP.sv:56` | `O/1` | Generated | `io_pmp_0_cfg_r` | 无握手 | `E-RTL-PORTS` |
| `IO-010` | `pmp.range` | `pmp_0.addr` | `inputs/PMP/PMP.sv:57` | `O/46` | Generated | `io_pmp_0_addr` | 无握手 | `E-RTL-PORTS` |
| `IO-011` | `pmp.range` | `pmp_0.mask` | `inputs/PMP/PMP.sv:58` | `O/48` | Generated | `io_pmp_0_mask` | 无握手 | `E-RTL-PORTS` |
| `IO-012` | `pmp.cfg` | `pmp_1.cfg_l` | `inputs/PMP/PMP.sv:59` | `O/1` | Generated | `io_pmp_1_cfg_l` | 无握手 | `E-RTL-PORTS` |
| `IO-013` | `pmp.cfg` | `pmp_1.cfg_a` | `inputs/PMP/PMP.sv:60` | `O/2` | Generated | `io_pmp_1_cfg_a` | 无握手 | `E-RTL-PORTS` |
| `IO-014` | `pmp.cfg` | `pmp_1.cfg_x` | `inputs/PMP/PMP.sv:61` | `O/1` | Generated | `io_pmp_1_cfg_x` | 无握手 | `E-RTL-PORTS` |
| `IO-015` | `pmp.cfg` | `pmp_1.cfg_w` | `inputs/PMP/PMP.sv:62` | `O/1` | Generated | `io_pmp_1_cfg_w` | 无握手 | `E-RTL-PORTS` |
| `IO-016` | `pmp.cfg` | `pmp_1.cfg_r` | `inputs/PMP/PMP.sv:63` | `O/1` | Generated | `io_pmp_1_cfg_r` | 无握手 | `E-RTL-PORTS` |
| `IO-017` | `pmp.range` | `pmp_1.addr` | `inputs/PMP/PMP.sv:64` | `O/46` | Generated | `io_pmp_1_addr` | 无握手 | `E-RTL-PORTS` |
| `IO-018` | `pmp.range` | `pmp_1.mask` | `inputs/PMP/PMP.sv:65` | `O/48` | Generated | `io_pmp_1_mask` | 无握手 | `E-RTL-PORTS` |
| `IO-019` | `pmp.cfg` | `pmp_2.cfg_l` | `inputs/PMP/PMP.sv:66` | `O/1` | Generated | `io_pmp_2_cfg_l` | 无握手 | `E-RTL-PORTS` |
| `IO-020` | `pmp.cfg` | `pmp_2.cfg_a` | `inputs/PMP/PMP.sv:67` | `O/2` | Generated | `io_pmp_2_cfg_a` | 无握手 | `E-RTL-PORTS` |
| `IO-021` | `pmp.cfg` | `pmp_2.cfg_x` | `inputs/PMP/PMP.sv:68` | `O/1` | Generated | `io_pmp_2_cfg_x` | 无握手 | `E-RTL-PORTS` |
| `IO-022` | `pmp.cfg` | `pmp_2.cfg_w` | `inputs/PMP/PMP.sv:69` | `O/1` | Generated | `io_pmp_2_cfg_w` | 无握手 | `E-RTL-PORTS` |
| `IO-023` | `pmp.cfg` | `pmp_2.cfg_r` | `inputs/PMP/PMP.sv:70` | `O/1` | Generated | `io_pmp_2_cfg_r` | 无握手 | `E-RTL-PORTS` |
| `IO-024` | `pmp.range` | `pmp_2.addr` | `inputs/PMP/PMP.sv:71` | `O/46` | Generated | `io_pmp_2_addr` | 无握手 | `E-RTL-PORTS` |
| `IO-025` | `pmp.range` | `pmp_2.mask` | `inputs/PMP/PMP.sv:72` | `O/48` | Generated | `io_pmp_2_mask` | 无握手 | `E-RTL-PORTS` |
| `IO-026` | `pmp.cfg` | `pmp_3.cfg_l` | `inputs/PMP/PMP.sv:73` | `O/1` | Generated | `io_pmp_3_cfg_l` | 无握手 | `E-RTL-PORTS` |
| `IO-027` | `pmp.cfg` | `pmp_3.cfg_a` | `inputs/PMP/PMP.sv:74` | `O/2` | Generated | `io_pmp_3_cfg_a` | 无握手 | `E-RTL-PORTS` |
| `IO-028` | `pmp.cfg` | `pmp_3.cfg_x` | `inputs/PMP/PMP.sv:75` | `O/1` | Generated | `io_pmp_3_cfg_x` | 无握手 | `E-RTL-PORTS` |
| `IO-029` | `pmp.cfg` | `pmp_3.cfg_w` | `inputs/PMP/PMP.sv:76` | `O/1` | Generated | `io_pmp_3_cfg_w` | 无握手 | `E-RTL-PORTS` |
| `IO-030` | `pmp.cfg` | `pmp_3.cfg_r` | `inputs/PMP/PMP.sv:77` | `O/1` | Generated | `io_pmp_3_cfg_r` | 无握手 | `E-RTL-PORTS` |
| `IO-031` | `pmp.range` | `pmp_3.addr` | `inputs/PMP/PMP.sv:78` | `O/46` | Generated | `io_pmp_3_addr` | 无握手 | `E-RTL-PORTS` |
| `IO-032` | `pmp.range` | `pmp_3.mask` | `inputs/PMP/PMP.sv:79` | `O/48` | Generated | `io_pmp_3_mask` | 无握手 | `E-RTL-PORTS` |
| `IO-033` | `pmp.cfg` | `pmp_4.cfg_l` | `inputs/PMP/PMP.sv:80` | `O/1` | Generated | `io_pmp_4_cfg_l` | 无握手 | `E-RTL-PORTS` |
| `IO-034` | `pmp.cfg` | `pmp_4.cfg_a` | `inputs/PMP/PMP.sv:81` | `O/2` | Generated | `io_pmp_4_cfg_a` | 无握手 | `E-RTL-PORTS` |
| `IO-035` | `pmp.cfg` | `pmp_4.cfg_x` | `inputs/PMP/PMP.sv:82` | `O/1` | Generated | `io_pmp_4_cfg_x` | 无握手 | `E-RTL-PORTS` |
| `IO-036` | `pmp.cfg` | `pmp_4.cfg_w` | `inputs/PMP/PMP.sv:83` | `O/1` | Generated | `io_pmp_4_cfg_w` | 无握手 | `E-RTL-PORTS` |
| `IO-037` | `pmp.cfg` | `pmp_4.cfg_r` | `inputs/PMP/PMP.sv:84` | `O/1` | Generated | `io_pmp_4_cfg_r` | 无握手 | `E-RTL-PORTS` |
| `IO-038` | `pmp.range` | `pmp_4.addr` | `inputs/PMP/PMP.sv:85` | `O/46` | Generated | `io_pmp_4_addr` | 无握手 | `E-RTL-PORTS` |
| `IO-039` | `pmp.range` | `pmp_4.mask` | `inputs/PMP/PMP.sv:86` | `O/48` | Generated | `io_pmp_4_mask` | 无握手 | `E-RTL-PORTS` |
| `IO-040` | `pmp.cfg` | `pmp_5.cfg_l` | `inputs/PMP/PMP.sv:87` | `O/1` | Generated | `io_pmp_5_cfg_l` | 无握手 | `E-RTL-PORTS` |
| `IO-041` | `pmp.cfg` | `pmp_5.cfg_a` | `inputs/PMP/PMP.sv:88` | `O/2` | Generated | `io_pmp_5_cfg_a` | 无握手 | `E-RTL-PORTS` |
| `IO-042` | `pmp.cfg` | `pmp_5.cfg_x` | `inputs/PMP/PMP.sv:89` | `O/1` | Generated | `io_pmp_5_cfg_x` | 无握手 | `E-RTL-PORTS` |
| `IO-043` | `pmp.cfg` | `pmp_5.cfg_w` | `inputs/PMP/PMP.sv:90` | `O/1` | Generated | `io_pmp_5_cfg_w` | 无握手 | `E-RTL-PORTS` |
| `IO-044` | `pmp.cfg` | `pmp_5.cfg_r` | `inputs/PMP/PMP.sv:91` | `O/1` | Generated | `io_pmp_5_cfg_r` | 无握手 | `E-RTL-PORTS` |
| `IO-045` | `pmp.range` | `pmp_5.addr` | `inputs/PMP/PMP.sv:92` | `O/46` | Generated | `io_pmp_5_addr` | 无握手 | `E-RTL-PORTS` |
| `IO-046` | `pmp.range` | `pmp_5.mask` | `inputs/PMP/PMP.sv:93` | `O/48` | Generated | `io_pmp_5_mask` | 无握手 | `E-RTL-PORTS` |
| `IO-047` | `pmp.cfg` | `pmp_6.cfg_l` | `inputs/PMP/PMP.sv:94` | `O/1` | Generated | `io_pmp_6_cfg_l` | 无握手 | `E-RTL-PORTS` |
| `IO-048` | `pmp.cfg` | `pmp_6.cfg_a` | `inputs/PMP/PMP.sv:95` | `O/2` | Generated | `io_pmp_6_cfg_a` | 无握手 | `E-RTL-PORTS` |
| `IO-049` | `pmp.cfg` | `pmp_6.cfg_x` | `inputs/PMP/PMP.sv:96` | `O/1` | Generated | `io_pmp_6_cfg_x` | 无握手 | `E-RTL-PORTS` |
| `IO-050` | `pmp.cfg` | `pmp_6.cfg_w` | `inputs/PMP/PMP.sv:97` | `O/1` | Generated | `io_pmp_6_cfg_w` | 无握手 | `E-RTL-PORTS` |
| `IO-051` | `pmp.cfg` | `pmp_6.cfg_r` | `inputs/PMP/PMP.sv:98` | `O/1` | Generated | `io_pmp_6_cfg_r` | 无握手 | `E-RTL-PORTS` |
| `IO-052` | `pmp.range` | `pmp_6.addr` | `inputs/PMP/PMP.sv:99` | `O/46` | Generated | `io_pmp_6_addr` | 无握手 | `E-RTL-PORTS` |
| `IO-053` | `pmp.range` | `pmp_6.mask` | `inputs/PMP/PMP.sv:100` | `O/48` | Generated | `io_pmp_6_mask` | 无握手 | `E-RTL-PORTS` |
| `IO-054` | `pmp.cfg` | `pmp_7.cfg_l` | `inputs/PMP/PMP.sv:101` | `O/1` | Generated | `io_pmp_7_cfg_l` | 无握手 | `E-RTL-PORTS` |
| `IO-055` | `pmp.cfg` | `pmp_7.cfg_a` | `inputs/PMP/PMP.sv:102` | `O/2` | Generated | `io_pmp_7_cfg_a` | 无握手 | `E-RTL-PORTS` |
| `IO-056` | `pmp.cfg` | `pmp_7.cfg_x` | `inputs/PMP/PMP.sv:103` | `O/1` | Generated | `io_pmp_7_cfg_x` | 无握手 | `E-RTL-PORTS` |
| `IO-057` | `pmp.cfg` | `pmp_7.cfg_w` | `inputs/PMP/PMP.sv:104` | `O/1` | Generated | `io_pmp_7_cfg_w` | 无握手 | `E-RTL-PORTS` |
| `IO-058` | `pmp.cfg` | `pmp_7.cfg_r` | `inputs/PMP/PMP.sv:105` | `O/1` | Generated | `io_pmp_7_cfg_r` | 无握手 | `E-RTL-PORTS` |
| `IO-059` | `pmp.range` | `pmp_7.addr` | `inputs/PMP/PMP.sv:106` | `O/46` | Generated | `io_pmp_7_addr` | 无握手 | `E-RTL-PORTS` |
| `IO-060` | `pmp.range` | `pmp_7.mask` | `inputs/PMP/PMP.sv:107` | `O/48` | Generated | `io_pmp_7_mask` | 无握手 | `E-RTL-PORTS` |
| `IO-061` | `pmp.cfg` | `pmp_8.cfg_l` | `inputs/PMP/PMP.sv:108` | `O/1` | Generated | `io_pmp_8_cfg_l` | 无握手 | `E-RTL-PORTS` |
| `IO-062` | `pmp.cfg` | `pmp_8.cfg_a` | `inputs/PMP/PMP.sv:109` | `O/2` | Generated | `io_pmp_8_cfg_a` | 无握手 | `E-RTL-PORTS` |
| `IO-063` | `pmp.cfg` | `pmp_8.cfg_x` | `inputs/PMP/PMP.sv:110` | `O/1` | Generated | `io_pmp_8_cfg_x` | 无握手 | `E-RTL-PORTS` |
| `IO-064` | `pmp.cfg` | `pmp_8.cfg_w` | `inputs/PMP/PMP.sv:111` | `O/1` | Generated | `io_pmp_8_cfg_w` | 无握手 | `E-RTL-PORTS` |
| `IO-065` | `pmp.cfg` | `pmp_8.cfg_r` | `inputs/PMP/PMP.sv:112` | `O/1` | Generated | `io_pmp_8_cfg_r` | 无握手 | `E-RTL-PORTS` |
| `IO-066` | `pmp.range` | `pmp_8.addr` | `inputs/PMP/PMP.sv:113` | `O/46` | Generated | `io_pmp_8_addr` | 无握手 | `E-RTL-PORTS` |
| `IO-067` | `pmp.range` | `pmp_8.mask` | `inputs/PMP/PMP.sv:114` | `O/48` | Generated | `io_pmp_8_mask` | 无握手 | `E-RTL-PORTS` |
| `IO-068` | `pmp.cfg` | `pmp_9.cfg_l` | `inputs/PMP/PMP.sv:115` | `O/1` | Generated | `io_pmp_9_cfg_l` | 无握手 | `E-RTL-PORTS` |
| `IO-069` | `pmp.cfg` | `pmp_9.cfg_a` | `inputs/PMP/PMP.sv:116` | `O/2` | Generated | `io_pmp_9_cfg_a` | 无握手 | `E-RTL-PORTS` |
| `IO-070` | `pmp.cfg` | `pmp_9.cfg_x` | `inputs/PMP/PMP.sv:117` | `O/1` | Generated | `io_pmp_9_cfg_x` | 无握手 | `E-RTL-PORTS` |
| `IO-071` | `pmp.cfg` | `pmp_9.cfg_w` | `inputs/PMP/PMP.sv:118` | `O/1` | Generated | `io_pmp_9_cfg_w` | 无握手 | `E-RTL-PORTS` |
| `IO-072` | `pmp.cfg` | `pmp_9.cfg_r` | `inputs/PMP/PMP.sv:119` | `O/1` | Generated | `io_pmp_9_cfg_r` | 无握手 | `E-RTL-PORTS` |
| `IO-073` | `pmp.range` | `pmp_9.addr` | `inputs/PMP/PMP.sv:120` | `O/46` | Generated | `io_pmp_9_addr` | 无握手 | `E-RTL-PORTS` |
| `IO-074` | `pmp.range` | `pmp_9.mask` | `inputs/PMP/PMP.sv:121` | `O/48` | Generated | `io_pmp_9_mask` | 无握手 | `E-RTL-PORTS` |
| `IO-075` | `pmp.cfg` | `pmp_10.cfg_l` | `inputs/PMP/PMP.sv:122` | `O/1` | Generated | `io_pmp_10_cfg_l` | 无握手 | `E-RTL-PORTS` |
| `IO-076` | `pmp.cfg` | `pmp_10.cfg_a` | `inputs/PMP/PMP.sv:123` | `O/2` | Generated | `io_pmp_10_cfg_a` | 无握手 | `E-RTL-PORTS` |
| `IO-077` | `pmp.cfg` | `pmp_10.cfg_x` | `inputs/PMP/PMP.sv:124` | `O/1` | Generated | `io_pmp_10_cfg_x` | 无握手 | `E-RTL-PORTS` |
| `IO-078` | `pmp.cfg` | `pmp_10.cfg_w` | `inputs/PMP/PMP.sv:125` | `O/1` | Generated | `io_pmp_10_cfg_w` | 无握手 | `E-RTL-PORTS` |
| `IO-079` | `pmp.cfg` | `pmp_10.cfg_r` | `inputs/PMP/PMP.sv:126` | `O/1` | Generated | `io_pmp_10_cfg_r` | 无握手 | `E-RTL-PORTS` |
| `IO-080` | `pmp.range` | `pmp_10.addr` | `inputs/PMP/PMP.sv:127` | `O/46` | Generated | `io_pmp_10_addr` | 无握手 | `E-RTL-PORTS` |
| `IO-081` | `pmp.range` | `pmp_10.mask` | `inputs/PMP/PMP.sv:128` | `O/48` | Generated | `io_pmp_10_mask` | 无握手 | `E-RTL-PORTS` |
| `IO-082` | `pmp.cfg` | `pmp_11.cfg_l` | `inputs/PMP/PMP.sv:129` | `O/1` | Generated | `io_pmp_11_cfg_l` | 无握手 | `E-RTL-PORTS` |
| `IO-083` | `pmp.cfg` | `pmp_11.cfg_a` | `inputs/PMP/PMP.sv:130` | `O/2` | Generated | `io_pmp_11_cfg_a` | 无握手 | `E-RTL-PORTS` |
| `IO-084` | `pmp.cfg` | `pmp_11.cfg_x` | `inputs/PMP/PMP.sv:131` | `O/1` | Generated | `io_pmp_11_cfg_x` | 无握手 | `E-RTL-PORTS` |
| `IO-085` | `pmp.cfg` | `pmp_11.cfg_w` | `inputs/PMP/PMP.sv:132` | `O/1` | Generated | `io_pmp_11_cfg_w` | 无握手 | `E-RTL-PORTS` |
| `IO-086` | `pmp.cfg` | `pmp_11.cfg_r` | `inputs/PMP/PMP.sv:133` | `O/1` | Generated | `io_pmp_11_cfg_r` | 无握手 | `E-RTL-PORTS` |
| `IO-087` | `pmp.range` | `pmp_11.addr` | `inputs/PMP/PMP.sv:134` | `O/46` | Generated | `io_pmp_11_addr` | 无握手 | `E-RTL-PORTS` |
| `IO-088` | `pmp.range` | `pmp_11.mask` | `inputs/PMP/PMP.sv:135` | `O/48` | Generated | `io_pmp_11_mask` | 无握手 | `E-RTL-PORTS` |
| `IO-089` | `pmp.cfg` | `pmp_12.cfg_l` | `inputs/PMP/PMP.sv:136` | `O/1` | Generated | `io_pmp_12_cfg_l` | 无握手 | `E-RTL-PORTS` |
| `IO-090` | `pmp.cfg` | `pmp_12.cfg_a` | `inputs/PMP/PMP.sv:137` | `O/2` | Generated | `io_pmp_12_cfg_a` | 无握手 | `E-RTL-PORTS` |
| `IO-091` | `pmp.cfg` | `pmp_12.cfg_x` | `inputs/PMP/PMP.sv:138` | `O/1` | Generated | `io_pmp_12_cfg_x` | 无握手 | `E-RTL-PORTS` |
| `IO-092` | `pmp.cfg` | `pmp_12.cfg_w` | `inputs/PMP/PMP.sv:139` | `O/1` | Generated | `io_pmp_12_cfg_w` | 无握手 | `E-RTL-PORTS` |
| `IO-093` | `pmp.cfg` | `pmp_12.cfg_r` | `inputs/PMP/PMP.sv:140` | `O/1` | Generated | `io_pmp_12_cfg_r` | 无握手 | `E-RTL-PORTS` |
| `IO-094` | `pmp.range` | `pmp_12.addr` | `inputs/PMP/PMP.sv:141` | `O/46` | Generated | `io_pmp_12_addr` | 无握手 | `E-RTL-PORTS` |
| `IO-095` | `pmp.range` | `pmp_12.mask` | `inputs/PMP/PMP.sv:142` | `O/48` | Generated | `io_pmp_12_mask` | 无握手 | `E-RTL-PORTS` |
| `IO-096` | `pmp.cfg` | `pmp_13.cfg_l` | `inputs/PMP/PMP.sv:143` | `O/1` | Generated | `io_pmp_13_cfg_l` | 无握手 | `E-RTL-PORTS` |
| `IO-097` | `pmp.cfg` | `pmp_13.cfg_a` | `inputs/PMP/PMP.sv:144` | `O/2` | Generated | `io_pmp_13_cfg_a` | 无握手 | `E-RTL-PORTS` |
| `IO-098` | `pmp.cfg` | `pmp_13.cfg_x` | `inputs/PMP/PMP.sv:145` | `O/1` | Generated | `io_pmp_13_cfg_x` | 无握手 | `E-RTL-PORTS` |
| `IO-099` | `pmp.cfg` | `pmp_13.cfg_w` | `inputs/PMP/PMP.sv:146` | `O/1` | Generated | `io_pmp_13_cfg_w` | 无握手 | `E-RTL-PORTS` |
| `IO-100` | `pmp.cfg` | `pmp_13.cfg_r` | `inputs/PMP/PMP.sv:147` | `O/1` | Generated | `io_pmp_13_cfg_r` | 无握手 | `E-RTL-PORTS` |
| `IO-101` | `pmp.range` | `pmp_13.addr` | `inputs/PMP/PMP.sv:148` | `O/46` | Generated | `io_pmp_13_addr` | 无握手 | `E-RTL-PORTS` |
| `IO-102` | `pmp.range` | `pmp_13.mask` | `inputs/PMP/PMP.sv:149` | `O/48` | Generated | `io_pmp_13_mask` | 无握手 | `E-RTL-PORTS` |
| `IO-103` | `pmp.cfg` | `pmp_14.cfg_l` | `inputs/PMP/PMP.sv:150` | `O/1` | Generated | `io_pmp_14_cfg_l` | 无握手 | `E-RTL-PORTS` |
| `IO-104` | `pmp.cfg` | `pmp_14.cfg_a` | `inputs/PMP/PMP.sv:151` | `O/2` | Generated | `io_pmp_14_cfg_a` | 无握手 | `E-RTL-PORTS` |
| `IO-105` | `pmp.cfg` | `pmp_14.cfg_x` | `inputs/PMP/PMP.sv:152` | `O/1` | Generated | `io_pmp_14_cfg_x` | 无握手 | `E-RTL-PORTS` |
| `IO-106` | `pmp.cfg` | `pmp_14.cfg_w` | `inputs/PMP/PMP.sv:153` | `O/1` | Generated | `io_pmp_14_cfg_w` | 无握手 | `E-RTL-PORTS` |
| `IO-107` | `pmp.cfg` | `pmp_14.cfg_r` | `inputs/PMP/PMP.sv:154` | `O/1` | Generated | `io_pmp_14_cfg_r` | 无握手 | `E-RTL-PORTS` |
| `IO-108` | `pmp.range` | `pmp_14.addr` | `inputs/PMP/PMP.sv:155` | `O/46` | Generated | `io_pmp_14_addr` | 无握手 | `E-RTL-PORTS` |
| `IO-109` | `pmp.range` | `pmp_14.mask` | `inputs/PMP/PMP.sv:156` | `O/48` | Generated | `io_pmp_14_mask` | 无握手 | `E-RTL-PORTS` |
| `IO-110` | `pmp.cfg` | `pmp_15.cfg_l` | `inputs/PMP/PMP.sv:157` | `O/1` | Generated | `io_pmp_15_cfg_l` | 无握手 | `E-RTL-PORTS` |
| `IO-111` | `pmp.cfg` | `pmp_15.cfg_a` | `inputs/PMP/PMP.sv:158` | `O/2` | Generated | `io_pmp_15_cfg_a` | 无握手 | `E-RTL-PORTS` |
| `IO-112` | `pmp.cfg` | `pmp_15.cfg_x` | `inputs/PMP/PMP.sv:159` | `O/1` | Generated | `io_pmp_15_cfg_x` | 无握手 | `E-RTL-PORTS` |
| `IO-113` | `pmp.cfg` | `pmp_15.cfg_w` | `inputs/PMP/PMP.sv:160` | `O/1` | Generated | `io_pmp_15_cfg_w` | 无握手 | `E-RTL-PORTS` |
| `IO-114` | `pmp.cfg` | `pmp_15.cfg_r` | `inputs/PMP/PMP.sv:161` | `O/1` | Generated | `io_pmp_15_cfg_r` | 无握手 | `E-RTL-PORTS` |
| `IO-115` | `pmp.range` | `pmp_15.addr` | `inputs/PMP/PMP.sv:162` | `O/46` | Generated | `io_pmp_15_addr` | 无握手 | `E-RTL-PORTS` |
| `IO-116` | `pmp.range` | `pmp_15.mask` | `inputs/PMP/PMP.sv:163` | `O/48` | Generated | `io_pmp_15_mask` | 无握手 | `E-RTL-PORTS` |
| `IO-117` | `pmp.cfg` | `pmp_16.cfg_l` | `inputs/PMP/PMP.sv:164` | `O/1` | Generated | `io_pmp_16_cfg_l` | 无握手 | `E-RTL-PORTS` |
| `IO-118` | `pmp.cfg` | `pmp_16.cfg_a` | `inputs/PMP/PMP.sv:165` | `O/2` | Generated | `io_pmp_16_cfg_a` | 无握手 | `E-RTL-PORTS` |
| `IO-119` | `pmp.cfg` | `pmp_16.cfg_x` | `inputs/PMP/PMP.sv:166` | `O/1` | Generated | `io_pmp_16_cfg_x` | 无握手 | `E-RTL-PORTS` |
| `IO-120` | `pmp.cfg` | `pmp_16.cfg_w` | `inputs/PMP/PMP.sv:167` | `O/1` | Generated | `io_pmp_16_cfg_w` | 无握手 | `E-RTL-PORTS` |
| `IO-121` | `pmp.cfg` | `pmp_16.cfg_r` | `inputs/PMP/PMP.sv:168` | `O/1` | Generated | `io_pmp_16_cfg_r` | 无握手 | `E-RTL-PORTS` |
| `IO-122` | `pmp.range` | `pmp_16.addr` | `inputs/PMP/PMP.sv:169` | `O/46` | Generated | `io_pmp_16_addr` | 无握手 | `E-RTL-PORTS` |
| `IO-123` | `pmp.range` | `pmp_16.mask` | `inputs/PMP/PMP.sv:170` | `O/48` | Generated | `io_pmp_16_mask` | 无握手 | `E-RTL-PORTS` |
| `IO-124` | `pmp.cfg` | `pmp_17.cfg_l` | `inputs/PMP/PMP.sv:171` | `O/1` | Generated | `io_pmp_17_cfg_l` | 无握手 | `E-RTL-PORTS` |
| `IO-125` | `pmp.cfg` | `pmp_17.cfg_a` | `inputs/PMP/PMP.sv:172` | `O/2` | Generated | `io_pmp_17_cfg_a` | 无握手 | `E-RTL-PORTS` |
| `IO-126` | `pmp.cfg` | `pmp_17.cfg_x` | `inputs/PMP/PMP.sv:173` | `O/1` | Generated | `io_pmp_17_cfg_x` | 无握手 | `E-RTL-PORTS` |
| `IO-127` | `pmp.cfg` | `pmp_17.cfg_w` | `inputs/PMP/PMP.sv:174` | `O/1` | Generated | `io_pmp_17_cfg_w` | 无握手 | `E-RTL-PORTS` |
| `IO-128` | `pmp.cfg` | `pmp_17.cfg_r` | `inputs/PMP/PMP.sv:175` | `O/1` | Generated | `io_pmp_17_cfg_r` | 无握手 | `E-RTL-PORTS` |
| `IO-129` | `pmp.range` | `pmp_17.addr` | `inputs/PMP/PMP.sv:176` | `O/46` | Generated | `io_pmp_17_addr` | 无握手 | `E-RTL-PORTS` |
| `IO-130` | `pmp.range` | `pmp_17.mask` | `inputs/PMP/PMP.sv:177` | `O/48` | Generated | `io_pmp_17_mask` | 无握手 | `E-RTL-PORTS` |
| `IO-131` | `pmp.cfg` | `pmp_18.cfg_l` | `inputs/PMP/PMP.sv:178` | `O/1` | Generated | `io_pmp_18_cfg_l` | 无握手 | `E-RTL-PORTS` |
| `IO-132` | `pmp.cfg` | `pmp_18.cfg_a` | `inputs/PMP/PMP.sv:179` | `O/2` | Generated | `io_pmp_18_cfg_a` | 无握手 | `E-RTL-PORTS` |
| `IO-133` | `pmp.cfg` | `pmp_18.cfg_x` | `inputs/PMP/PMP.sv:180` | `O/1` | Generated | `io_pmp_18_cfg_x` | 无握手 | `E-RTL-PORTS` |
| `IO-134` | `pmp.cfg` | `pmp_18.cfg_w` | `inputs/PMP/PMP.sv:181` | `O/1` | Generated | `io_pmp_18_cfg_w` | 无握手 | `E-RTL-PORTS` |
| `IO-135` | `pmp.cfg` | `pmp_18.cfg_r` | `inputs/PMP/PMP.sv:182` | `O/1` | Generated | `io_pmp_18_cfg_r` | 无握手 | `E-RTL-PORTS` |
| `IO-136` | `pmp.range` | `pmp_18.addr` | `inputs/PMP/PMP.sv:183` | `O/46` | Generated | `io_pmp_18_addr` | 无握手 | `E-RTL-PORTS` |
| `IO-137` | `pmp.range` | `pmp_18.mask` | `inputs/PMP/PMP.sv:184` | `O/48` | Generated | `io_pmp_18_mask` | 无握手 | `E-RTL-PORTS` |
| `IO-138` | `pmp.cfg` | `pmp_19.cfg_l` | `inputs/PMP/PMP.sv:185` | `O/1` | Generated | `io_pmp_19_cfg_l` | 无握手 | `E-RTL-PORTS` |
| `IO-139` | `pmp.cfg` | `pmp_19.cfg_a` | `inputs/PMP/PMP.sv:186` | `O/2` | Generated | `io_pmp_19_cfg_a` | 无握手 | `E-RTL-PORTS` |
| `IO-140` | `pmp.cfg` | `pmp_19.cfg_x` | `inputs/PMP/PMP.sv:187` | `O/1` | Generated | `io_pmp_19_cfg_x` | 无握手 | `E-RTL-PORTS` |
| `IO-141` | `pmp.cfg` | `pmp_19.cfg_w` | `inputs/PMP/PMP.sv:188` | `O/1` | Generated | `io_pmp_19_cfg_w` | 无握手 | `E-RTL-PORTS` |
| `IO-142` | `pmp.cfg` | `pmp_19.cfg_r` | `inputs/PMP/PMP.sv:189` | `O/1` | Generated | `io_pmp_19_cfg_r` | 无握手 | `E-RTL-PORTS` |
| `IO-143` | `pmp.range` | `pmp_19.addr` | `inputs/PMP/PMP.sv:190` | `O/46` | Generated | `io_pmp_19_addr` | 无握手 | `E-RTL-PORTS` |
| `IO-144` | `pmp.range` | `pmp_19.mask` | `inputs/PMP/PMP.sv:191` | `O/48` | Generated | `io_pmp_19_mask` | 无握手 | `E-RTL-PORTS` |
| `IO-145` | `pmp.cfg` | `pmp_20.cfg_l` | `inputs/PMP/PMP.sv:192` | `O/1` | Generated | `io_pmp_20_cfg_l` | 无握手 | `E-RTL-PORTS` |
| `IO-146` | `pmp.cfg` | `pmp_20.cfg_a` | `inputs/PMP/PMP.sv:193` | `O/2` | Generated | `io_pmp_20_cfg_a` | 无握手 | `E-RTL-PORTS` |
| `IO-147` | `pmp.cfg` | `pmp_20.cfg_x` | `inputs/PMP/PMP.sv:194` | `O/1` | Generated | `io_pmp_20_cfg_x` | 无握手 | `E-RTL-PORTS` |
| `IO-148` | `pmp.cfg` | `pmp_20.cfg_w` | `inputs/PMP/PMP.sv:195` | `O/1` | Generated | `io_pmp_20_cfg_w` | 无握手 | `E-RTL-PORTS` |
| `IO-149` | `pmp.cfg` | `pmp_20.cfg_r` | `inputs/PMP/PMP.sv:196` | `O/1` | Generated | `io_pmp_20_cfg_r` | 无握手 | `E-RTL-PORTS` |
| `IO-150` | `pmp.range` | `pmp_20.addr` | `inputs/PMP/PMP.sv:197` | `O/46` | Generated | `io_pmp_20_addr` | 无握手 | `E-RTL-PORTS` |
| `IO-151` | `pmp.range` | `pmp_20.mask` | `inputs/PMP/PMP.sv:198` | `O/48` | Generated | `io_pmp_20_mask` | 无握手 | `E-RTL-PORTS` |
| `IO-152` | `pmp.cfg` | `pmp_21.cfg_l` | `inputs/PMP/PMP.sv:199` | `O/1` | Generated | `io_pmp_21_cfg_l` | 无握手 | `E-RTL-PORTS` |
| `IO-153` | `pmp.cfg` | `pmp_21.cfg_a` | `inputs/PMP/PMP.sv:200` | `O/2` | Generated | `io_pmp_21_cfg_a` | 无握手 | `E-RTL-PORTS` |
| `IO-154` | `pmp.cfg` | `pmp_21.cfg_x` | `inputs/PMP/PMP.sv:201` | `O/1` | Generated | `io_pmp_21_cfg_x` | 无握手 | `E-RTL-PORTS` |
| `IO-155` | `pmp.cfg` | `pmp_21.cfg_w` | `inputs/PMP/PMP.sv:202` | `O/1` | Generated | `io_pmp_21_cfg_w` | 无握手 | `E-RTL-PORTS` |
| `IO-156` | `pmp.cfg` | `pmp_21.cfg_r` | `inputs/PMP/PMP.sv:203` | `O/1` | Generated | `io_pmp_21_cfg_r` | 无握手 | `E-RTL-PORTS` |
| `IO-157` | `pmp.range` | `pmp_21.addr` | `inputs/PMP/PMP.sv:204` | `O/46` | Generated | `io_pmp_21_addr` | 无握手 | `E-RTL-PORTS` |
| `IO-158` | `pmp.range` | `pmp_21.mask` | `inputs/PMP/PMP.sv:205` | `O/48` | Generated | `io_pmp_21_mask` | 无握手 | `E-RTL-PORTS` |
| `IO-159` | `pmp.cfg` | `pmp_22.cfg_l` | `inputs/PMP/PMP.sv:206` | `O/1` | Generated | `io_pmp_22_cfg_l` | 无握手 | `E-RTL-PORTS` |
| `IO-160` | `pmp.cfg` | `pmp_22.cfg_a` | `inputs/PMP/PMP.sv:207` | `O/2` | Generated | `io_pmp_22_cfg_a` | 无握手 | `E-RTL-PORTS` |
| `IO-161` | `pmp.cfg` | `pmp_22.cfg_x` | `inputs/PMP/PMP.sv:208` | `O/1` | Generated | `io_pmp_22_cfg_x` | 无握手 | `E-RTL-PORTS` |
| `IO-162` | `pmp.cfg` | `pmp_22.cfg_w` | `inputs/PMP/PMP.sv:209` | `O/1` | Generated | `io_pmp_22_cfg_w` | 无握手 | `E-RTL-PORTS` |
| `IO-163` | `pmp.cfg` | `pmp_22.cfg_r` | `inputs/PMP/PMP.sv:210` | `O/1` | Generated | `io_pmp_22_cfg_r` | 无握手 | `E-RTL-PORTS` |
| `IO-164` | `pmp.range` | `pmp_22.addr` | `inputs/PMP/PMP.sv:211` | `O/46` | Generated | `io_pmp_22_addr` | 无握手 | `E-RTL-PORTS` |
| `IO-165` | `pmp.range` | `pmp_22.mask` | `inputs/PMP/PMP.sv:212` | `O/48` | Generated | `io_pmp_22_mask` | 无握手 | `E-RTL-PORTS` |
| `IO-166` | `pmp.cfg` | `pmp_23.cfg_l` | `inputs/PMP/PMP.sv:213` | `O/1` | Generated | `io_pmp_23_cfg_l` | 无握手 | `E-RTL-PORTS` |
| `IO-167` | `pmp.cfg` | `pmp_23.cfg_a` | `inputs/PMP/PMP.sv:214` | `O/2` | Generated | `io_pmp_23_cfg_a` | 无握手 | `E-RTL-PORTS` |
| `IO-168` | `pmp.cfg` | `pmp_23.cfg_x` | `inputs/PMP/PMP.sv:215` | `O/1` | Generated | `io_pmp_23_cfg_x` | 无握手 | `E-RTL-PORTS` |
| `IO-169` | `pmp.cfg` | `pmp_23.cfg_w` | `inputs/PMP/PMP.sv:216` | `O/1` | Generated | `io_pmp_23_cfg_w` | 无握手 | `E-RTL-PORTS` |
| `IO-170` | `pmp.cfg` | `pmp_23.cfg_r` | `inputs/PMP/PMP.sv:217` | `O/1` | Generated | `io_pmp_23_cfg_r` | 无握手 | `E-RTL-PORTS` |
| `IO-171` | `pmp.range` | `pmp_23.addr` | `inputs/PMP/PMP.sv:218` | `O/46` | Generated | `io_pmp_23_addr` | 无握手 | `E-RTL-PORTS` |
| `IO-172` | `pmp.range` | `pmp_23.mask` | `inputs/PMP/PMP.sv:219` | `O/48` | Generated | `io_pmp_23_mask` | 无握手 | `E-RTL-PORTS` |
| `IO-173` | `pmp.cfg` | `pmp_24.cfg_l` | `inputs/PMP/PMP.sv:220` | `O/1` | Generated | `io_pmp_24_cfg_l` | 无握手 | `E-RTL-PORTS` |
| `IO-174` | `pmp.cfg` | `pmp_24.cfg_a` | `inputs/PMP/PMP.sv:221` | `O/2` | Generated | `io_pmp_24_cfg_a` | 无握手 | `E-RTL-PORTS` |
| `IO-175` | `pmp.cfg` | `pmp_24.cfg_x` | `inputs/PMP/PMP.sv:222` | `O/1` | Generated | `io_pmp_24_cfg_x` | 无握手 | `E-RTL-PORTS` |
| `IO-176` | `pmp.cfg` | `pmp_24.cfg_w` | `inputs/PMP/PMP.sv:223` | `O/1` | Generated | `io_pmp_24_cfg_w` | 无握手 | `E-RTL-PORTS` |
| `IO-177` | `pmp.cfg` | `pmp_24.cfg_r` | `inputs/PMP/PMP.sv:224` | `O/1` | Generated | `io_pmp_24_cfg_r` | 无握手 | `E-RTL-PORTS` |
| `IO-178` | `pmp.range` | `pmp_24.addr` | `inputs/PMP/PMP.sv:225` | `O/46` | Generated | `io_pmp_24_addr` | 无握手 | `E-RTL-PORTS` |
| `IO-179` | `pmp.range` | `pmp_24.mask` | `inputs/PMP/PMP.sv:226` | `O/48` | Generated | `io_pmp_24_mask` | 无握手 | `E-RTL-PORTS` |
| `IO-180` | `pmp.cfg` | `pmp_25.cfg_l` | `inputs/PMP/PMP.sv:227` | `O/1` | Generated | `io_pmp_25_cfg_l` | 无握手 | `E-RTL-PORTS` |
| `IO-181` | `pmp.cfg` | `pmp_25.cfg_a` | `inputs/PMP/PMP.sv:228` | `O/2` | Generated | `io_pmp_25_cfg_a` | 无握手 | `E-RTL-PORTS` |
| `IO-182` | `pmp.cfg` | `pmp_25.cfg_x` | `inputs/PMP/PMP.sv:229` | `O/1` | Generated | `io_pmp_25_cfg_x` | 无握手 | `E-RTL-PORTS` |
| `IO-183` | `pmp.cfg` | `pmp_25.cfg_w` | `inputs/PMP/PMP.sv:230` | `O/1` | Generated | `io_pmp_25_cfg_w` | 无握手 | `E-RTL-PORTS` |
| `IO-184` | `pmp.cfg` | `pmp_25.cfg_r` | `inputs/PMP/PMP.sv:231` | `O/1` | Generated | `io_pmp_25_cfg_r` | 无握手 | `E-RTL-PORTS` |
| `IO-185` | `pmp.range` | `pmp_25.addr` | `inputs/PMP/PMP.sv:232` | `O/46` | Generated | `io_pmp_25_addr` | 无握手 | `E-RTL-PORTS` |
| `IO-186` | `pmp.range` | `pmp_25.mask` | `inputs/PMP/PMP.sv:233` | `O/48` | Generated | `io_pmp_25_mask` | 无握手 | `E-RTL-PORTS` |
| `IO-187` | `pmp.cfg` | `pmp_26.cfg_l` | `inputs/PMP/PMP.sv:234` | `O/1` | Generated | `io_pmp_26_cfg_l` | 无握手 | `E-RTL-PORTS` |
| `IO-188` | `pmp.cfg` | `pmp_26.cfg_a` | `inputs/PMP/PMP.sv:235` | `O/2` | Generated | `io_pmp_26_cfg_a` | 无握手 | `E-RTL-PORTS` |
| `IO-189` | `pmp.cfg` | `pmp_26.cfg_x` | `inputs/PMP/PMP.sv:236` | `O/1` | Generated | `io_pmp_26_cfg_x` | 无握手 | `E-RTL-PORTS` |
| `IO-190` | `pmp.cfg` | `pmp_26.cfg_w` | `inputs/PMP/PMP.sv:237` | `O/1` | Generated | `io_pmp_26_cfg_w` | 无握手 | `E-RTL-PORTS` |
| `IO-191` | `pmp.cfg` | `pmp_26.cfg_r` | `inputs/PMP/PMP.sv:238` | `O/1` | Generated | `io_pmp_26_cfg_r` | 无握手 | `E-RTL-PORTS` |
| `IO-192` | `pmp.range` | `pmp_26.addr` | `inputs/PMP/PMP.sv:239` | `O/46` | Generated | `io_pmp_26_addr` | 无握手 | `E-RTL-PORTS` |
| `IO-193` | `pmp.range` | `pmp_26.mask` | `inputs/PMP/PMP.sv:240` | `O/48` | Generated | `io_pmp_26_mask` | 无握手 | `E-RTL-PORTS` |
| `IO-194` | `pmp.cfg` | `pmp_27.cfg_l` | `inputs/PMP/PMP.sv:241` | `O/1` | Generated | `io_pmp_27_cfg_l` | 无握手 | `E-RTL-PORTS` |
| `IO-195` | `pmp.cfg` | `pmp_27.cfg_a` | `inputs/PMP/PMP.sv:242` | `O/2` | Generated | `io_pmp_27_cfg_a` | 无握手 | `E-RTL-PORTS` |
| `IO-196` | `pmp.cfg` | `pmp_27.cfg_x` | `inputs/PMP/PMP.sv:243` | `O/1` | Generated | `io_pmp_27_cfg_x` | 无握手 | `E-RTL-PORTS` |
| `IO-197` | `pmp.cfg` | `pmp_27.cfg_w` | `inputs/PMP/PMP.sv:244` | `O/1` | Generated | `io_pmp_27_cfg_w` | 无握手 | `E-RTL-PORTS` |
| `IO-198` | `pmp.cfg` | `pmp_27.cfg_r` | `inputs/PMP/PMP.sv:245` | `O/1` | Generated | `io_pmp_27_cfg_r` | 无握手 | `E-RTL-PORTS` |
| `IO-199` | `pmp.range` | `pmp_27.addr` | `inputs/PMP/PMP.sv:246` | `O/46` | Generated | `io_pmp_27_addr` | 无握手 | `E-RTL-PORTS` |
| `IO-200` | `pmp.range` | `pmp_27.mask` | `inputs/PMP/PMP.sv:247` | `O/48` | Generated | `io_pmp_27_mask` | 无握手 | `E-RTL-PORTS` |
| `IO-201` | `pmp.cfg` | `pmp_28.cfg_l` | `inputs/PMP/PMP.sv:248` | `O/1` | Generated | `io_pmp_28_cfg_l` | 无握手 | `E-RTL-PORTS` |
| `IO-202` | `pmp.cfg` | `pmp_28.cfg_a` | `inputs/PMP/PMP.sv:249` | `O/2` | Generated | `io_pmp_28_cfg_a` | 无握手 | `E-RTL-PORTS` |
| `IO-203` | `pmp.cfg` | `pmp_28.cfg_x` | `inputs/PMP/PMP.sv:250` | `O/1` | Generated | `io_pmp_28_cfg_x` | 无握手 | `E-RTL-PORTS` |
| `IO-204` | `pmp.cfg` | `pmp_28.cfg_w` | `inputs/PMP/PMP.sv:251` | `O/1` | Generated | `io_pmp_28_cfg_w` | 无握手 | `E-RTL-PORTS` |
| `IO-205` | `pmp.cfg` | `pmp_28.cfg_r` | `inputs/PMP/PMP.sv:252` | `O/1` | Generated | `io_pmp_28_cfg_r` | 无握手 | `E-RTL-PORTS` |
| `IO-206` | `pmp.range` | `pmp_28.addr` | `inputs/PMP/PMP.sv:253` | `O/46` | Generated | `io_pmp_28_addr` | 无握手 | `E-RTL-PORTS` |
| `IO-207` | `pmp.range` | `pmp_28.mask` | `inputs/PMP/PMP.sv:254` | `O/48` | Generated | `io_pmp_28_mask` | 无握手 | `E-RTL-PORTS` |
| `IO-208` | `pmp.cfg` | `pmp_29.cfg_l` | `inputs/PMP/PMP.sv:255` | `O/1` | Generated | `io_pmp_29_cfg_l` | 无握手 | `E-RTL-PORTS` |
| `IO-209` | `pmp.cfg` | `pmp_29.cfg_a` | `inputs/PMP/PMP.sv:256` | `O/2` | Generated | `io_pmp_29_cfg_a` | 无握手 | `E-RTL-PORTS` |
| `IO-210` | `pmp.cfg` | `pmp_29.cfg_x` | `inputs/PMP/PMP.sv:257` | `O/1` | Generated | `io_pmp_29_cfg_x` | 无握手 | `E-RTL-PORTS` |
| `IO-211` | `pmp.cfg` | `pmp_29.cfg_w` | `inputs/PMP/PMP.sv:258` | `O/1` | Generated | `io_pmp_29_cfg_w` | 无握手 | `E-RTL-PORTS` |
| `IO-212` | `pmp.cfg` | `pmp_29.cfg_r` | `inputs/PMP/PMP.sv:259` | `O/1` | Generated | `io_pmp_29_cfg_r` | 无握手 | `E-RTL-PORTS` |
| `IO-213` | `pmp.range` | `pmp_29.addr` | `inputs/PMP/PMP.sv:260` | `O/46` | Generated | `io_pmp_29_addr` | 无握手 | `E-RTL-PORTS` |
| `IO-214` | `pmp.range` | `pmp_29.mask` | `inputs/PMP/PMP.sv:261` | `O/48` | Generated | `io_pmp_29_mask` | 无握手 | `E-RTL-PORTS` |
| `IO-215` | `pmp.cfg` | `pmp_30.cfg_l` | `inputs/PMP/PMP.sv:262` | `O/1` | Generated | `io_pmp_30_cfg_l` | 无握手 | `E-RTL-PORTS` |
| `IO-216` | `pmp.cfg` | `pmp_30.cfg_a` | `inputs/PMP/PMP.sv:263` | `O/2` | Generated | `io_pmp_30_cfg_a` | 无握手 | `E-RTL-PORTS` |
| `IO-217` | `pmp.cfg` | `pmp_30.cfg_x` | `inputs/PMP/PMP.sv:264` | `O/1` | Generated | `io_pmp_30_cfg_x` | 无握手 | `E-RTL-PORTS` |
| `IO-218` | `pmp.cfg` | `pmp_30.cfg_w` | `inputs/PMP/PMP.sv:265` | `O/1` | Generated | `io_pmp_30_cfg_w` | 无握手 | `E-RTL-PORTS` |
| `IO-219` | `pmp.cfg` | `pmp_30.cfg_r` | `inputs/PMP/PMP.sv:266` | `O/1` | Generated | `io_pmp_30_cfg_r` | 无握手 | `E-RTL-PORTS` |
| `IO-220` | `pmp.range` | `pmp_30.addr` | `inputs/PMP/PMP.sv:267` | `O/46` | Generated | `io_pmp_30_addr` | 无握手 | `E-RTL-PORTS` |
| `IO-221` | `pmp.range` | `pmp_30.mask` | `inputs/PMP/PMP.sv:268` | `O/48` | Generated | `io_pmp_30_mask` | 无握手 | `E-RTL-PORTS` |
| `IO-222` | `pmp.cfg` | `pmp_31.cfg_l` | `inputs/PMP/PMP.sv:269` | `O/1` | Generated | `io_pmp_31_cfg_l` | 无握手 | `E-RTL-PORTS` |
| `IO-223` | `pmp.cfg` | `pmp_31.cfg_a` | `inputs/PMP/PMP.sv:270` | `O/2` | Generated | `io_pmp_31_cfg_a` | 无握手 | `E-RTL-PORTS` |
| `IO-224` | `pmp.cfg` | `pmp_31.cfg_x` | `inputs/PMP/PMP.sv:271` | `O/1` | Generated | `io_pmp_31_cfg_x` | 无握手 | `E-RTL-PORTS` |
| `IO-225` | `pmp.cfg` | `pmp_31.cfg_w` | `inputs/PMP/PMP.sv:272` | `O/1` | Generated | `io_pmp_31_cfg_w` | 无握手 | `E-RTL-PORTS` |
| `IO-226` | `pmp.cfg` | `pmp_31.cfg_r` | `inputs/PMP/PMP.sv:273` | `O/1` | Generated | `io_pmp_31_cfg_r` | 无握手 | `E-RTL-PORTS` |
| `IO-227` | `pmp.range` | `pmp_31.addr` | `inputs/PMP/PMP.sv:274` | `O/46` | Generated | `io_pmp_31_addr` | 无握手 | `E-RTL-PORTS` |
| `IO-228` | `pmp.range` | `pmp_31.mask` | `inputs/PMP/PMP.sv:275` | `O/48` | Generated | `io_pmp_31_mask` | 无握手 | `E-RTL-PORTS` |
| `IO-229` | `pma.attr` | `pma_0.cfg_c` | `inputs/PMP/PMP.sv:276` | `O/1` | Generated | `io_pma_0_cfg_c` | 无握手 | `E-RTL-PORTS` |
| `IO-230` | `pma.attr` | `pma_0.cfg_atomic` | `inputs/PMP/PMP.sv:277` | `O/1` | Generated | `io_pma_0_cfg_atomic` | 无握手 | `E-RTL-PORTS` |
| `IO-231` | `pma.attr` | `pma_0.cfg_a` | `inputs/PMP/PMP.sv:278` | `O/2` | Generated | `io_pma_0_cfg_a` | 无握手 | `E-RTL-PORTS` |
| `IO-232` | `pma.attr` | `pma_0.cfg_x` | `inputs/PMP/PMP.sv:279` | `O/1` | Generated | `io_pma_0_cfg_x` | 无握手 | `E-RTL-PORTS` |
| `IO-233` | `pma.attr` | `pma_0.cfg_w` | `inputs/PMP/PMP.sv:280` | `O/1` | Generated | `io_pma_0_cfg_w` | 无握手 | `E-RTL-PORTS` |
| `IO-234` | `pma.attr` | `pma_0.cfg_r` | `inputs/PMP/PMP.sv:281` | `O/1` | Generated | `io_pma_0_cfg_r` | 无握手 | `E-RTL-PORTS` |
| `IO-235` | `pma.range` | `pma_0.addr` | `inputs/PMP/PMP.sv:282` | `O/46` | Generated | `io_pma_0_addr` | 无握手 | `E-RTL-PORTS` |
| `IO-236` | `pma.range` | `pma_0.mask` | `inputs/PMP/PMP.sv:283` | `O/48` | Generated | `io_pma_0_mask` | 无握手 | `E-RTL-PORTS` |
| `IO-237` | `pma.attr` | `pma_1.cfg_c` | `inputs/PMP/PMP.sv:284` | `O/1` | Generated | `io_pma_1_cfg_c` | 无握手 | `E-RTL-PORTS` |
| `IO-238` | `pma.attr` | `pma_1.cfg_atomic` | `inputs/PMP/PMP.sv:285` | `O/1` | Generated | `io_pma_1_cfg_atomic` | 无握手 | `E-RTL-PORTS` |
| `IO-239` | `pma.attr` | `pma_1.cfg_a` | `inputs/PMP/PMP.sv:286` | `O/2` | Generated | `io_pma_1_cfg_a` | 无握手 | `E-RTL-PORTS` |
| `IO-240` | `pma.attr` | `pma_1.cfg_x` | `inputs/PMP/PMP.sv:287` | `O/1` | Generated | `io_pma_1_cfg_x` | 无握手 | `E-RTL-PORTS` |
| `IO-241` | `pma.attr` | `pma_1.cfg_w` | `inputs/PMP/PMP.sv:288` | `O/1` | Generated | `io_pma_1_cfg_w` | 无握手 | `E-RTL-PORTS` |
| `IO-242` | `pma.attr` | `pma_1.cfg_r` | `inputs/PMP/PMP.sv:289` | `O/1` | Generated | `io_pma_1_cfg_r` | 无握手 | `E-RTL-PORTS` |
| `IO-243` | `pma.range` | `pma_1.addr` | `inputs/PMP/PMP.sv:290` | `O/46` | Generated | `io_pma_1_addr` | 无握手 | `E-RTL-PORTS` |
| `IO-244` | `pma.range` | `pma_1.mask` | `inputs/PMP/PMP.sv:291` | `O/48` | Generated | `io_pma_1_mask` | 无握手 | `E-RTL-PORTS` |
| `IO-245` | `pma.attr` | `pma_2.cfg_c` | `inputs/PMP/PMP.sv:292` | `O/1` | Generated | `io_pma_2_cfg_c` | 无握手 | `E-RTL-PORTS` |
| `IO-246` | `pma.attr` | `pma_2.cfg_atomic` | `inputs/PMP/PMP.sv:293` | `O/1` | Generated | `io_pma_2_cfg_atomic` | 无握手 | `E-RTL-PORTS` |
| `IO-247` | `pma.attr` | `pma_2.cfg_a` | `inputs/PMP/PMP.sv:294` | `O/2` | Generated | `io_pma_2_cfg_a` | 无握手 | `E-RTL-PORTS` |
| `IO-248` | `pma.attr` | `pma_2.cfg_x` | `inputs/PMP/PMP.sv:295` | `O/1` | Generated | `io_pma_2_cfg_x` | 无握手 | `E-RTL-PORTS` |
| `IO-249` | `pma.attr` | `pma_2.cfg_w` | `inputs/PMP/PMP.sv:296` | `O/1` | Generated | `io_pma_2_cfg_w` | 无握手 | `E-RTL-PORTS` |
| `IO-250` | `pma.attr` | `pma_2.cfg_r` | `inputs/PMP/PMP.sv:297` | `O/1` | Generated | `io_pma_2_cfg_r` | 无握手 | `E-RTL-PORTS` |
| `IO-251` | `pma.range` | `pma_2.addr` | `inputs/PMP/PMP.sv:298` | `O/46` | Generated | `io_pma_2_addr` | 无握手 | `E-RTL-PORTS` |
| `IO-252` | `pma.range` | `pma_2.mask` | `inputs/PMP/PMP.sv:299` | `O/48` | Generated | `io_pma_2_mask` | 无握手 | `E-RTL-PORTS` |
| `IO-253` | `pma.attr` | `pma_3.cfg_c` | `inputs/PMP/PMP.sv:300` | `O/1` | Generated | `io_pma_3_cfg_c` | 无握手 | `E-RTL-PORTS` |
| `IO-254` | `pma.attr` | `pma_3.cfg_atomic` | `inputs/PMP/PMP.sv:301` | `O/1` | Generated | `io_pma_3_cfg_atomic` | 无握手 | `E-RTL-PORTS` |
| `IO-255` | `pma.attr` | `pma_3.cfg_a` | `inputs/PMP/PMP.sv:302` | `O/2` | Generated | `io_pma_3_cfg_a` | 无握手 | `E-RTL-PORTS` |
| `IO-256` | `pma.attr` | `pma_3.cfg_x` | `inputs/PMP/PMP.sv:303` | `O/1` | Generated | `io_pma_3_cfg_x` | 无握手 | `E-RTL-PORTS` |
| `IO-257` | `pma.attr` | `pma_3.cfg_w` | `inputs/PMP/PMP.sv:304` | `O/1` | Generated | `io_pma_3_cfg_w` | 无握手 | `E-RTL-PORTS` |
| `IO-258` | `pma.attr` | `pma_3.cfg_r` | `inputs/PMP/PMP.sv:305` | `O/1` | Generated | `io_pma_3_cfg_r` | 无握手 | `E-RTL-PORTS` |
| `IO-259` | `pma.range` | `pma_3.addr` | `inputs/PMP/PMP.sv:306` | `O/46` | Generated | `io_pma_3_addr` | 无握手 | `E-RTL-PORTS` |
| `IO-260` | `pma.range` | `pma_3.mask` | `inputs/PMP/PMP.sv:307` | `O/48` | Generated | `io_pma_3_mask` | 无握手 | `E-RTL-PORTS` |
| `IO-261` | `pma.attr` | `pma_4.cfg_c` | `inputs/PMP/PMP.sv:308` | `O/1` | Generated | `io_pma_4_cfg_c` | 无握手 | `E-RTL-PORTS` |
| `IO-262` | `pma.attr` | `pma_4.cfg_atomic` | `inputs/PMP/PMP.sv:309` | `O/1` | Generated | `io_pma_4_cfg_atomic` | 无握手 | `E-RTL-PORTS` |
| `IO-263` | `pma.attr` | `pma_4.cfg_a` | `inputs/PMP/PMP.sv:310` | `O/2` | Generated | `io_pma_4_cfg_a` | 无握手 | `E-RTL-PORTS` |
| `IO-264` | `pma.attr` | `pma_4.cfg_x` | `inputs/PMP/PMP.sv:311` | `O/1` | Generated | `io_pma_4_cfg_x` | 无握手 | `E-RTL-PORTS` |
| `IO-265` | `pma.attr` | `pma_4.cfg_w` | `inputs/PMP/PMP.sv:312` | `O/1` | Generated | `io_pma_4_cfg_w` | 无握手 | `E-RTL-PORTS` |
| `IO-266` | `pma.attr` | `pma_4.cfg_r` | `inputs/PMP/PMP.sv:313` | `O/1` | Generated | `io_pma_4_cfg_r` | 无握手 | `E-RTL-PORTS` |
| `IO-267` | `pma.range` | `pma_4.addr` | `inputs/PMP/PMP.sv:314` | `O/46` | Generated | `io_pma_4_addr` | 无握手 | `E-RTL-PORTS` |
| `IO-268` | `pma.range` | `pma_4.mask` | `inputs/PMP/PMP.sv:315` | `O/48` | Generated | `io_pma_4_mask` | 无握手 | `E-RTL-PORTS` |
| `IO-269` | `pma.attr` | `pma_5.cfg_c` | `inputs/PMP/PMP.sv:316` | `O/1` | Generated | `io_pma_5_cfg_c` | 无握手 | `E-RTL-PORTS` |
| `IO-270` | `pma.attr` | `pma_5.cfg_atomic` | `inputs/PMP/PMP.sv:317` | `O/1` | Generated | `io_pma_5_cfg_atomic` | 无握手 | `E-RTL-PORTS` |
| `IO-271` | `pma.attr` | `pma_5.cfg_a` | `inputs/PMP/PMP.sv:318` | `O/2` | Generated | `io_pma_5_cfg_a` | 无握手 | `E-RTL-PORTS` |
| `IO-272` | `pma.attr` | `pma_5.cfg_x` | `inputs/PMP/PMP.sv:319` | `O/1` | Generated | `io_pma_5_cfg_x` | 无握手 | `E-RTL-PORTS` |
| `IO-273` | `pma.attr` | `pma_5.cfg_w` | `inputs/PMP/PMP.sv:320` | `O/1` | Generated | `io_pma_5_cfg_w` | 无握手 | `E-RTL-PORTS` |
| `IO-274` | `pma.attr` | `pma_5.cfg_r` | `inputs/PMP/PMP.sv:321` | `O/1` | Generated | `io_pma_5_cfg_r` | 无握手 | `E-RTL-PORTS` |
| `IO-275` | `pma.range` | `pma_5.addr` | `inputs/PMP/PMP.sv:322` | `O/46` | Generated | `io_pma_5_addr` | 无握手 | `E-RTL-PORTS` |
| `IO-276` | `pma.range` | `pma_5.mask` | `inputs/PMP/PMP.sv:323` | `O/48` | Generated | `io_pma_5_mask` | 无握手 | `E-RTL-PORTS` |
| `IO-277` | `pma.attr` | `pma_6.cfg_c` | `inputs/PMP/PMP.sv:324` | `O/1` | Generated | `io_pma_6_cfg_c` | 无握手 | `E-RTL-PORTS` |
| `IO-278` | `pma.attr` | `pma_6.cfg_atomic` | `inputs/PMP/PMP.sv:325` | `O/1` | Generated | `io_pma_6_cfg_atomic` | 无握手 | `E-RTL-PORTS` |
| `IO-279` | `pma.attr` | `pma_6.cfg_a` | `inputs/PMP/PMP.sv:326` | `O/2` | Generated | `io_pma_6_cfg_a` | 无握手 | `E-RTL-PORTS` |
| `IO-280` | `pma.attr` | `pma_6.cfg_x` | `inputs/PMP/PMP.sv:327` | `O/1` | Generated | `io_pma_6_cfg_x` | 无握手 | `E-RTL-PORTS` |
| `IO-281` | `pma.attr` | `pma_6.cfg_w` | `inputs/PMP/PMP.sv:328` | `O/1` | Generated | `io_pma_6_cfg_w` | 无握手 | `E-RTL-PORTS` |
| `IO-282` | `pma.attr` | `pma_6.cfg_r` | `inputs/PMP/PMP.sv:329` | `O/1` | Generated | `io_pma_6_cfg_r` | 无握手 | `E-RTL-PORTS` |
| `IO-283` | `pma.range` | `pma_6.addr` | `inputs/PMP/PMP.sv:330` | `O/46` | Generated | `io_pma_6_addr` | 无握手 | `E-RTL-PORTS` |
| `IO-284` | `pma.range` | `pma_6.mask` | `inputs/PMP/PMP.sv:331` | `O/48` | Generated | `io_pma_6_mask` | 无握手 | `E-RTL-PORTS` |
| `IO-285` | `pma.attr` | `pma_7.cfg_c` | `inputs/PMP/PMP.sv:332` | `O/1` | Generated | `io_pma_7_cfg_c` | 无握手 | `E-RTL-PORTS` |
| `IO-286` | `pma.attr` | `pma_7.cfg_atomic` | `inputs/PMP/PMP.sv:333` | `O/1` | Generated | `io_pma_7_cfg_atomic` | 无握手 | `E-RTL-PORTS` |
| `IO-287` | `pma.attr` | `pma_7.cfg_a` | `inputs/PMP/PMP.sv:334` | `O/2` | Generated | `io_pma_7_cfg_a` | 无握手 | `E-RTL-PORTS` |
| `IO-288` | `pma.attr` | `pma_7.cfg_x` | `inputs/PMP/PMP.sv:335` | `O/1` | Generated | `io_pma_7_cfg_x` | 无握手 | `E-RTL-PORTS` |
| `IO-289` | `pma.attr` | `pma_7.cfg_w` | `inputs/PMP/PMP.sv:336` | `O/1` | Generated | `io_pma_7_cfg_w` | 无握手 | `E-RTL-PORTS` |
| `IO-290` | `pma.attr` | `pma_7.cfg_r` | `inputs/PMP/PMP.sv:337` | `O/1` | Generated | `io_pma_7_cfg_r` | 无握手 | `E-RTL-PORTS` |
| `IO-291` | `pma.range` | `pma_7.addr` | `inputs/PMP/PMP.sv:338` | `O/46` | Generated | `io_pma_7_addr` | 无握手 | `E-RTL-PORTS` |
| `IO-292` | `pma.range` | `pma_7.mask` | `inputs/PMP/PMP.sv:339` | `O/48` | Generated | `io_pma_7_mask` | 无握手 | `E-RTL-PORTS` |
| `IO-293` | `pma.attr` | `pma_8.cfg_c` | `inputs/PMP/PMP.sv:340` | `O/1` | Generated | `io_pma_8_cfg_c` | 无握手 | `E-RTL-PORTS` |
| `IO-294` | `pma.attr` | `pma_8.cfg_atomic` | `inputs/PMP/PMP.sv:341` | `O/1` | Generated | `io_pma_8_cfg_atomic` | 无握手 | `E-RTL-PORTS` |
| `IO-295` | `pma.attr` | `pma_8.cfg_a` | `inputs/PMP/PMP.sv:342` | `O/2` | Generated | `io_pma_8_cfg_a` | 无握手 | `E-RTL-PORTS` |
| `IO-296` | `pma.attr` | `pma_8.cfg_x` | `inputs/PMP/PMP.sv:343` | `O/1` | Generated | `io_pma_8_cfg_x` | 无握手 | `E-RTL-PORTS` |
| `IO-297` | `pma.attr` | `pma_8.cfg_w` | `inputs/PMP/PMP.sv:344` | `O/1` | Generated | `io_pma_8_cfg_w` | 无握手 | `E-RTL-PORTS` |
| `IO-298` | `pma.attr` | `pma_8.cfg_r` | `inputs/PMP/PMP.sv:345` | `O/1` | Generated | `io_pma_8_cfg_r` | 无握手 | `E-RTL-PORTS` |
| `IO-299` | `pma.range` | `pma_8.addr` | `inputs/PMP/PMP.sv:346` | `O/46` | Generated | `io_pma_8_addr` | 无握手 | `E-RTL-PORTS` |
| `IO-300` | `pma.range` | `pma_8.mask` | `inputs/PMP/PMP.sv:347` | `O/48` | Generated | `io_pma_8_mask` | 无握手 | `E-RTL-PORTS` |
| `IO-301` | `pma.attr` | `pma_9.cfg_c` | `inputs/PMP/PMP.sv:348` | `O/1` | Generated | `io_pma_9_cfg_c` | 无握手 | `E-RTL-PORTS` |
| `IO-302` | `pma.attr` | `pma_9.cfg_atomic` | `inputs/PMP/PMP.sv:349` | `O/1` | Generated | `io_pma_9_cfg_atomic` | 无握手 | `E-RTL-PORTS` |
| `IO-303` | `pma.attr` | `pma_9.cfg_a` | `inputs/PMP/PMP.sv:350` | `O/2` | Generated | `io_pma_9_cfg_a` | 无握手 | `E-RTL-PORTS` |
| `IO-304` | `pma.attr` | `pma_9.cfg_x` | `inputs/PMP/PMP.sv:351` | `O/1` | Generated | `io_pma_9_cfg_x` | 无握手 | `E-RTL-PORTS` |
| `IO-305` | `pma.attr` | `pma_9.cfg_w` | `inputs/PMP/PMP.sv:352` | `O/1` | Generated | `io_pma_9_cfg_w` | 无握手 | `E-RTL-PORTS` |
| `IO-306` | `pma.attr` | `pma_9.cfg_r` | `inputs/PMP/PMP.sv:353` | `O/1` | Generated | `io_pma_9_cfg_r` | 无握手 | `E-RTL-PORTS` |
| `IO-307` | `pma.range` | `pma_9.addr` | `inputs/PMP/PMP.sv:354` | `O/46` | Generated | `io_pma_9_addr` | 无握手 | `E-RTL-PORTS` |
| `IO-308` | `pma.range` | `pma_9.mask` | `inputs/PMP/PMP.sv:355` | `O/48` | Generated | `io_pma_9_mask` | 无握手 | `E-RTL-PORTS` |
| `IO-309` | `pma.attr` | `pma_10.cfg_c` | `inputs/PMP/PMP.sv:356` | `O/1` | Generated | `io_pma_10_cfg_c` | 无握手 | `E-RTL-PORTS` |
| `IO-310` | `pma.attr` | `pma_10.cfg_atomic` | `inputs/PMP/PMP.sv:357` | `O/1` | Generated | `io_pma_10_cfg_atomic` | 无握手 | `E-RTL-PORTS` |
| `IO-311` | `pma.attr` | `pma_10.cfg_a` | `inputs/PMP/PMP.sv:358` | `O/2` | Generated | `io_pma_10_cfg_a` | 无握手 | `E-RTL-PORTS` |
| `IO-312` | `pma.attr` | `pma_10.cfg_x` | `inputs/PMP/PMP.sv:359` | `O/1` | Generated | `io_pma_10_cfg_x` | 无握手 | `E-RTL-PORTS` |
| `IO-313` | `pma.attr` | `pma_10.cfg_w` | `inputs/PMP/PMP.sv:360` | `O/1` | Generated | `io_pma_10_cfg_w` | 无握手 | `E-RTL-PORTS` |
| `IO-314` | `pma.attr` | `pma_10.cfg_r` | `inputs/PMP/PMP.sv:361` | `O/1` | Generated | `io_pma_10_cfg_r` | 无握手 | `E-RTL-PORTS` |
| `IO-315` | `pma.range` | `pma_10.addr` | `inputs/PMP/PMP.sv:362` | `O/46` | Generated | `io_pma_10_addr` | 无握手 | `E-RTL-PORTS` |
| `IO-316` | `pma.range` | `pma_10.mask` | `inputs/PMP/PMP.sv:363` | `O/48` | Generated | `io_pma_10_mask` | 无握手 | `E-RTL-PORTS` |
| `IO-317` | `pma.attr` | `pma_11.cfg_c` | `inputs/PMP/PMP.sv:364` | `O/1` | Generated | `io_pma_11_cfg_c` | 无握手 | `E-RTL-PORTS` |
| `IO-318` | `pma.attr` | `pma_11.cfg_atomic` | `inputs/PMP/PMP.sv:365` | `O/1` | Generated | `io_pma_11_cfg_atomic` | 无握手 | `E-RTL-PORTS` |
| `IO-319` | `pma.attr` | `pma_11.cfg_a` | `inputs/PMP/PMP.sv:366` | `O/2` | Generated | `io_pma_11_cfg_a` | 无握手 | `E-RTL-PORTS` |
| `IO-320` | `pma.attr` | `pma_11.cfg_x` | `inputs/PMP/PMP.sv:367` | `O/1` | Generated | `io_pma_11_cfg_x` | 无握手 | `E-RTL-PORTS` |
| `IO-321` | `pma.attr` | `pma_11.cfg_w` | `inputs/PMP/PMP.sv:368` | `O/1` | Generated | `io_pma_11_cfg_w` | 无握手 | `E-RTL-PORTS` |
| `IO-322` | `pma.attr` | `pma_11.cfg_r` | `inputs/PMP/PMP.sv:369` | `O/1` | Generated | `io_pma_11_cfg_r` | 无握手 | `E-RTL-PORTS` |
| `IO-323` | `pma.range` | `pma_11.addr` | `inputs/PMP/PMP.sv:370` | `O/46` | Generated | `io_pma_11_addr` | 无握手 | `E-RTL-PORTS` |
| `IO-324` | `pma.range` | `pma_11.mask` | `inputs/PMP/PMP.sv:371` | `O/48` | Generated | `io_pma_11_mask` | 无握手 | `E-RTL-PORTS` |
| `IO-325` | `pma.attr` | `pma_12.cfg_c` | `inputs/PMP/PMP.sv:372` | `O/1` | Generated | `io_pma_12_cfg_c` | 无握手 | `E-RTL-PORTS` |
| `IO-326` | `pma.attr` | `pma_12.cfg_atomic` | `inputs/PMP/PMP.sv:373` | `O/1` | Generated | `io_pma_12_cfg_atomic` | 无握手 | `E-RTL-PORTS` |
| `IO-327` | `pma.attr` | `pma_12.cfg_a` | `inputs/PMP/PMP.sv:374` | `O/2` | Generated | `io_pma_12_cfg_a` | 无握手 | `E-RTL-PORTS` |
| `IO-328` | `pma.attr` | `pma_12.cfg_x` | `inputs/PMP/PMP.sv:375` | `O/1` | Generated | `io_pma_12_cfg_x` | 无握手 | `E-RTL-PORTS` |
| `IO-329` | `pma.attr` | `pma_12.cfg_w` | `inputs/PMP/PMP.sv:376` | `O/1` | Generated | `io_pma_12_cfg_w` | 无握手 | `E-RTL-PORTS` |
| `IO-330` | `pma.attr` | `pma_12.cfg_r` | `inputs/PMP/PMP.sv:377` | `O/1` | Generated | `io_pma_12_cfg_r` | 无握手 | `E-RTL-PORTS` |
| `IO-331` | `pma.range` | `pma_12.addr` | `inputs/PMP/PMP.sv:378` | `O/46` | Generated | `io_pma_12_addr` | 无握手 | `E-RTL-PORTS` |
| `IO-332` | `pma.range` | `pma_12.mask` | `inputs/PMP/PMP.sv:379` | `O/48` | Generated | `io_pma_12_mask` | 无握手 | `E-RTL-PORTS` |
| `IO-333` | `pma.attr` | `pma_13.cfg_c` | `inputs/PMP/PMP.sv:380` | `O/1` | Generated | `io_pma_13_cfg_c` | 无握手 | `E-RTL-PORTS` |
| `IO-334` | `pma.attr` | `pma_13.cfg_atomic` | `inputs/PMP/PMP.sv:381` | `O/1` | Generated | `io_pma_13_cfg_atomic` | 无握手 | `E-RTL-PORTS` |
| `IO-335` | `pma.attr` | `pma_13.cfg_a` | `inputs/PMP/PMP.sv:382` | `O/2` | Generated | `io_pma_13_cfg_a` | 无握手 | `E-RTL-PORTS` |
| `IO-336` | `pma.attr` | `pma_13.cfg_x` | `inputs/PMP/PMP.sv:383` | `O/1` | Generated | `io_pma_13_cfg_x` | 无握手 | `E-RTL-PORTS` |
| `IO-337` | `pma.attr` | `pma_13.cfg_w` | `inputs/PMP/PMP.sv:384` | `O/1` | Generated | `io_pma_13_cfg_w` | 无握手 | `E-RTL-PORTS` |
| `IO-338` | `pma.attr` | `pma_13.cfg_r` | `inputs/PMP/PMP.sv:385` | `O/1` | Generated | `io_pma_13_cfg_r` | 无握手 | `E-RTL-PORTS` |
| `IO-339` | `pma.range` | `pma_13.addr` | `inputs/PMP/PMP.sv:386` | `O/46` | Generated | `io_pma_13_addr` | 无握手 | `E-RTL-PORTS` |
| `IO-340` | `pma.range` | `pma_13.mask` | `inputs/PMP/PMP.sv:387` | `O/48` | Generated | `io_pma_13_mask` | 无握手 | `E-RTL-PORTS` |
| `IO-341` | `pma.attr` | `pma_14.cfg_c` | `inputs/PMP/PMP.sv:388` | `O/1` | Generated | `io_pma_14_cfg_c` | 无握手 | `E-RTL-PORTS` |
| `IO-342` | `pma.attr` | `pma_14.cfg_atomic` | `inputs/PMP/PMP.sv:389` | `O/1` | Generated | `io_pma_14_cfg_atomic` | 无握手 | `E-RTL-PORTS` |
| `IO-343` | `pma.attr` | `pma_14.cfg_a` | `inputs/PMP/PMP.sv:390` | `O/2` | Generated | `io_pma_14_cfg_a` | 无握手 | `E-RTL-PORTS` |
| `IO-344` | `pma.attr` | `pma_14.cfg_x` | `inputs/PMP/PMP.sv:391` | `O/1` | Generated | `io_pma_14_cfg_x` | 无握手 | `E-RTL-PORTS` |
| `IO-345` | `pma.attr` | `pma_14.cfg_w` | `inputs/PMP/PMP.sv:392` | `O/1` | Generated | `io_pma_14_cfg_w` | 无握手 | `E-RTL-PORTS` |
| `IO-346` | `pma.attr` | `pma_14.cfg_r` | `inputs/PMP/PMP.sv:393` | `O/1` | Generated | `io_pma_14_cfg_r` | 无握手 | `E-RTL-PORTS` |
| `IO-347` | `pma.range` | `pma_14.addr` | `inputs/PMP/PMP.sv:394` | `O/46` | Generated | `io_pma_14_addr` | 无握手 | `E-RTL-PORTS` |
| `IO-348` | `pma.range` | `pma_14.mask` | `inputs/PMP/PMP.sv:395` | `O/48` | Generated | `io_pma_14_mask` | 无握手 | `E-RTL-PORTS` |
| `IO-349` | `pma.attr` | `pma_15.cfg_c` | `inputs/PMP/PMP.sv:396` | `O/1` | Generated | `io_pma_15_cfg_c` | 无握手 | `E-RTL-PORTS` |
| `IO-350` | `pma.attr` | `pma_15.cfg_atomic` | `inputs/PMP/PMP.sv:397` | `O/1` | Generated | `io_pma_15_cfg_atomic` | 无握手 | `E-RTL-PORTS` |
| `IO-351` | `pma.attr` | `pma_15.cfg_a` | `inputs/PMP/PMP.sv:398` | `O/2` | Generated | `io_pma_15_cfg_a` | 无握手 | `E-RTL-PORTS` |
| `IO-352` | `pma.attr` | `pma_15.cfg_x` | `inputs/PMP/PMP.sv:399` | `O/1` | Generated | `io_pma_15_cfg_x` | 无握手 | `E-RTL-PORTS` |
| `IO-353` | `pma.attr` | `pma_15.cfg_w` | `inputs/PMP/PMP.sv:400` | `O/1` | Generated | `io_pma_15_cfg_w` | 无握手 | `E-RTL-PORTS` |
| `IO-354` | `pma.attr` | `pma_15.cfg_r` | `inputs/PMP/PMP.sv:401` | `O/1` | Generated | `io_pma_15_cfg_r` | 无握手 | `E-RTL-PORTS` |
| `IO-355` | `pma.range` | `pma_15.addr` | `inputs/PMP/PMP.sv:402` | `O/46` | Generated | `io_pma_15_addr` | 无握手 | `E-RTL-PORTS` |
| `IO-356` | `pma.range` | `pma_15.mask` | `inputs/PMP/PMP.sv:403` | `O/48` | Generated | `io_pma_15_mask` | 无握手 | `E-RTL-PORTS` |
| `IO-357` | `pma.attr` | `pma_16.cfg_c` | `inputs/PMP/PMP.sv:404` | `O/1` | Generated | `io_pma_16_cfg_c` | 无握手 | `E-RTL-PORTS` |
| `IO-358` | `pma.attr` | `pma_16.cfg_atomic` | `inputs/PMP/PMP.sv:405` | `O/1` | Generated | `io_pma_16_cfg_atomic` | 无握手 | `E-RTL-PORTS` |
| `IO-359` | `pma.attr` | `pma_16.cfg_a` | `inputs/PMP/PMP.sv:406` | `O/2` | Generated | `io_pma_16_cfg_a` | 无握手 | `E-RTL-PORTS` |
| `IO-360` | `pma.attr` | `pma_16.cfg_x` | `inputs/PMP/PMP.sv:407` | `O/1` | Generated | `io_pma_16_cfg_x` | 无握手 | `E-RTL-PORTS` |
| `IO-361` | `pma.attr` | `pma_16.cfg_w` | `inputs/PMP/PMP.sv:408` | `O/1` | Generated | `io_pma_16_cfg_w` | 无握手 | `E-RTL-PORTS` |
| `IO-362` | `pma.attr` | `pma_16.cfg_r` | `inputs/PMP/PMP.sv:409` | `O/1` | Generated | `io_pma_16_cfg_r` | 无握手 | `E-RTL-PORTS` |
| `IO-363` | `pma.range` | `pma_16.addr` | `inputs/PMP/PMP.sv:410` | `O/46` | Generated | `io_pma_16_addr` | 无握手 | `E-RTL-PORTS` |
| `IO-364` | `pma.range` | `pma_16.mask` | `inputs/PMP/PMP.sv:411` | `O/48` | Generated | `io_pma_16_mask` | 无握手 | `E-RTL-PORTS` |
| `IO-365` | `pma.attr` | `pma_17.cfg_c` | `inputs/PMP/PMP.sv:412` | `O/1` | Generated | `io_pma_17_cfg_c` | 无握手 | `E-RTL-PORTS` |
| `IO-366` | `pma.attr` | `pma_17.cfg_atomic` | `inputs/PMP/PMP.sv:413` | `O/1` | Generated | `io_pma_17_cfg_atomic` | 无握手 | `E-RTL-PORTS` |
| `IO-367` | `pma.attr` | `pma_17.cfg_a` | `inputs/PMP/PMP.sv:414` | `O/2` | Generated | `io_pma_17_cfg_a` | 无握手 | `E-RTL-PORTS` |
| `IO-368` | `pma.attr` | `pma_17.cfg_x` | `inputs/PMP/PMP.sv:415` | `O/1` | Generated | `io_pma_17_cfg_x` | 无握手 | `E-RTL-PORTS` |
| `IO-369` | `pma.attr` | `pma_17.cfg_w` | `inputs/PMP/PMP.sv:416` | `O/1` | Generated | `io_pma_17_cfg_w` | 无握手 | `E-RTL-PORTS` |
| `IO-370` | `pma.attr` | `pma_17.cfg_r` | `inputs/PMP/PMP.sv:417` | `O/1` | Generated | `io_pma_17_cfg_r` | 无握手 | `E-RTL-PORTS` |
| `IO-371` | `pma.range` | `pma_17.addr` | `inputs/PMP/PMP.sv:418` | `O/46` | Generated | `io_pma_17_addr` | 无握手 | `E-RTL-PORTS` |
| `IO-372` | `pma.range` | `pma_17.mask` | `inputs/PMP/PMP.sv:419` | `O/48` | Generated | `io_pma_17_mask` | 无握手 | `E-RTL-PORTS` |
| `IO-373` | `pma.attr` | `pma_18.cfg_c` | `inputs/PMP/PMP.sv:420` | `O/1` | Generated | `io_pma_18_cfg_c` | 无握手 | `E-RTL-PORTS` |
| `IO-374` | `pma.attr` | `pma_18.cfg_atomic` | `inputs/PMP/PMP.sv:421` | `O/1` | Generated | `io_pma_18_cfg_atomic` | 无握手 | `E-RTL-PORTS` |
| `IO-375` | `pma.attr` | `pma_18.cfg_a` | `inputs/PMP/PMP.sv:422` | `O/2` | Generated | `io_pma_18_cfg_a` | 无握手 | `E-RTL-PORTS` |
| `IO-376` | `pma.attr` | `pma_18.cfg_x` | `inputs/PMP/PMP.sv:423` | `O/1` | Generated | `io_pma_18_cfg_x` | 无握手 | `E-RTL-PORTS` |
| `IO-377` | `pma.attr` | `pma_18.cfg_w` | `inputs/PMP/PMP.sv:424` | `O/1` | Generated | `io_pma_18_cfg_w` | 无握手 | `E-RTL-PORTS` |
| `IO-378` | `pma.attr` | `pma_18.cfg_r` | `inputs/PMP/PMP.sv:425` | `O/1` | Generated | `io_pma_18_cfg_r` | 无握手 | `E-RTL-PORTS` |
| `IO-379` | `pma.range` | `pma_18.addr` | `inputs/PMP/PMP.sv:426` | `O/46` | Generated | `io_pma_18_addr` | 无握手 | `E-RTL-PORTS` |
| `IO-380` | `pma.range` | `pma_18.mask` | `inputs/PMP/PMP.sv:427` | `O/48` | Generated | `io_pma_18_mask` | 无握手 | `E-RTL-PORTS` |
| `IO-381` | `pma.attr` | `pma_19.cfg_c` | `inputs/PMP/PMP.sv:428` | `O/1` | Generated | `io_pma_19_cfg_c` | 无握手 | `E-RTL-PORTS` |
| `IO-382` | `pma.attr` | `pma_19.cfg_atomic` | `inputs/PMP/PMP.sv:429` | `O/1` | Generated | `io_pma_19_cfg_atomic` | 无握手 | `E-RTL-PORTS` |
| `IO-383` | `pma.attr` | `pma_19.cfg_a` | `inputs/PMP/PMP.sv:430` | `O/2` | Generated | `io_pma_19_cfg_a` | 无握手 | `E-RTL-PORTS` |
| `IO-384` | `pma.attr` | `pma_19.cfg_x` | `inputs/PMP/PMP.sv:431` | `O/1` | Generated | `io_pma_19_cfg_x` | 无握手 | `E-RTL-PORTS` |
| `IO-385` | `pma.attr` | `pma_19.cfg_w` | `inputs/PMP/PMP.sv:432` | `O/1` | Generated | `io_pma_19_cfg_w` | 无握手 | `E-RTL-PORTS` |
| `IO-386` | `pma.attr` | `pma_19.cfg_r` | `inputs/PMP/PMP.sv:433` | `O/1` | Generated | `io_pma_19_cfg_r` | 无握手 | `E-RTL-PORTS` |
| `IO-387` | `pma.range` | `pma_19.addr` | `inputs/PMP/PMP.sv:434` | `O/46` | Generated | `io_pma_19_addr` | 无握手 | `E-RTL-PORTS` |
| `IO-388` | `pma.range` | `pma_19.mask` | `inputs/PMP/PMP.sv:435` | `O/48` | Generated | `io_pma_19_mask` | 无握手 | `E-RTL-PORTS` |
| `IO-389` | `pma.attr` | `pma_20.cfg_c` | `inputs/PMP/PMP.sv:436` | `O/1` | Generated | `io_pma_20_cfg_c` | 无握手 | `E-RTL-PORTS` |
| `IO-390` | `pma.attr` | `pma_20.cfg_atomic` | `inputs/PMP/PMP.sv:437` | `O/1` | Generated | `io_pma_20_cfg_atomic` | 无握手 | `E-RTL-PORTS` |
| `IO-391` | `pma.attr` | `pma_20.cfg_a` | `inputs/PMP/PMP.sv:438` | `O/2` | Generated | `io_pma_20_cfg_a` | 无握手 | `E-RTL-PORTS` |
| `IO-392` | `pma.attr` | `pma_20.cfg_x` | `inputs/PMP/PMP.sv:439` | `O/1` | Generated | `io_pma_20_cfg_x` | 无握手 | `E-RTL-PORTS` |
| `IO-393` | `pma.attr` | `pma_20.cfg_w` | `inputs/PMP/PMP.sv:440` | `O/1` | Generated | `io_pma_20_cfg_w` | 无握手 | `E-RTL-PORTS` |
| `IO-394` | `pma.attr` | `pma_20.cfg_r` | `inputs/PMP/PMP.sv:441` | `O/1` | Generated | `io_pma_20_cfg_r` | 无握手 | `E-RTL-PORTS` |
| `IO-395` | `pma.range` | `pma_20.addr` | `inputs/PMP/PMP.sv:442` | `O/46` | Generated | `io_pma_20_addr` | 无握手 | `E-RTL-PORTS` |
| `IO-396` | `pma.range` | `pma_20.mask` | `inputs/PMP/PMP.sv:443` | `O/48` | Generated | `io_pma_20_mask` | 无握手 | `E-RTL-PORTS` |
| `IO-397` | `pma.attr` | `pma_21.cfg_c` | `inputs/PMP/PMP.sv:444` | `O/1` | Generated | `io_pma_21_cfg_c` | 无握手 | `E-RTL-PORTS` |
| `IO-398` | `pma.attr` | `pma_21.cfg_atomic` | `inputs/PMP/PMP.sv:445` | `O/1` | Generated | `io_pma_21_cfg_atomic` | 无握手 | `E-RTL-PORTS` |
| `IO-399` | `pma.attr` | `pma_21.cfg_a` | `inputs/PMP/PMP.sv:446` | `O/2` | Generated | `io_pma_21_cfg_a` | 无握手 | `E-RTL-PORTS` |
| `IO-400` | `pma.attr` | `pma_21.cfg_x` | `inputs/PMP/PMP.sv:447` | `O/1` | Generated | `io_pma_21_cfg_x` | 无握手 | `E-RTL-PORTS` |
| `IO-401` | `pma.attr` | `pma_21.cfg_w` | `inputs/PMP/PMP.sv:448` | `O/1` | Generated | `io_pma_21_cfg_w` | 无握手 | `E-RTL-PORTS` |
| `IO-402` | `pma.attr` | `pma_21.cfg_r` | `inputs/PMP/PMP.sv:449` | `O/1` | Generated | `io_pma_21_cfg_r` | 无握手 | `E-RTL-PORTS` |
| `IO-403` | `pma.range` | `pma_21.addr` | `inputs/PMP/PMP.sv:450` | `O/46` | Generated | `io_pma_21_addr` | 无握手 | `E-RTL-PORTS` |
| `IO-404` | `pma.range` | `pma_21.mask` | `inputs/PMP/PMP.sv:451` | `O/48` | Generated | `io_pma_21_mask` | 无握手 | `E-RTL-PORTS` |
| `IO-405` | `pma.attr` | `pma_22.cfg_c` | `inputs/PMP/PMP.sv:452` | `O/1` | Generated | `io_pma_22_cfg_c` | 无握手 | `E-RTL-PORTS` |
| `IO-406` | `pma.attr` | `pma_22.cfg_atomic` | `inputs/PMP/PMP.sv:453` | `O/1` | Generated | `io_pma_22_cfg_atomic` | 无握手 | `E-RTL-PORTS` |
| `IO-407` | `pma.attr` | `pma_22.cfg_a` | `inputs/PMP/PMP.sv:454` | `O/2` | Generated | `io_pma_22_cfg_a` | 无握手 | `E-RTL-PORTS` |
| `IO-408` | `pma.attr` | `pma_22.cfg_x` | `inputs/PMP/PMP.sv:455` | `O/1` | Generated | `io_pma_22_cfg_x` | 无握手 | `E-RTL-PORTS` |
| `IO-409` | `pma.attr` | `pma_22.cfg_w` | `inputs/PMP/PMP.sv:456` | `O/1` | Generated | `io_pma_22_cfg_w` | 无握手 | `E-RTL-PORTS` |
| `IO-410` | `pma.attr` | `pma_22.cfg_r` | `inputs/PMP/PMP.sv:457` | `O/1` | Generated | `io_pma_22_cfg_r` | 无握手 | `E-RTL-PORTS` |
| `IO-411` | `pma.range` | `pma_22.addr` | `inputs/PMP/PMP.sv:458` | `O/46` | Generated | `io_pma_22_addr` | 无握手 | `E-RTL-PORTS` |
| `IO-412` | `pma.range` | `pma_22.mask` | `inputs/PMP/PMP.sv:459` | `O/48` | Generated | `io_pma_22_mask` | 无握手 | `E-RTL-PORTS` |
| `IO-413` | `pma.attr` | `pma_23.cfg_c` | `inputs/PMP/PMP.sv:460` | `O/1` | Generated | `io_pma_23_cfg_c` | 无握手 | `E-RTL-PORTS` |
| `IO-414` | `pma.attr` | `pma_23.cfg_atomic` | `inputs/PMP/PMP.sv:461` | `O/1` | Generated | `io_pma_23_cfg_atomic` | 无握手 | `E-RTL-PORTS` |
| `IO-415` | `pma.attr` | `pma_23.cfg_a` | `inputs/PMP/PMP.sv:462` | `O/2` | Generated | `io_pma_23_cfg_a` | 无握手 | `E-RTL-PORTS` |
| `IO-416` | `pma.attr` | `pma_23.cfg_x` | `inputs/PMP/PMP.sv:463` | `O/1` | Generated | `io_pma_23_cfg_x` | 无握手 | `E-RTL-PORTS` |
| `IO-417` | `pma.attr` | `pma_23.cfg_w` | `inputs/PMP/PMP.sv:464` | `O/1` | Generated | `io_pma_23_cfg_w` | 无握手 | `E-RTL-PORTS` |
| `IO-418` | `pma.attr` | `pma_23.cfg_r` | `inputs/PMP/PMP.sv:465` | `O/1` | Generated | `io_pma_23_cfg_r` | 无握手 | `E-RTL-PORTS` |
| `IO-419` | `pma.range` | `pma_23.addr` | `inputs/PMP/PMP.sv:466` | `O/46` | Generated | `io_pma_23_addr` | 无握手 | `E-RTL-PORTS` |
| `IO-420` | `pma.range` | `pma_23.mask` | `inputs/PMP/PMP.sv:467` | `O/48` | Generated | `io_pma_23_mask` | 无握手 | `E-RTL-PORTS` |
| `IO-421` | `pma.attr` | `pma_24.cfg_c` | `inputs/PMP/PMP.sv:468` | `O/1` | Generated | `io_pma_24_cfg_c` | 无握手 | `E-RTL-PORTS` |
| `IO-422` | `pma.attr` | `pma_24.cfg_atomic` | `inputs/PMP/PMP.sv:469` | `O/1` | Generated | `io_pma_24_cfg_atomic` | 无握手 | `E-RTL-PORTS` |
| `IO-423` | `pma.attr` | `pma_24.cfg_a` | `inputs/PMP/PMP.sv:470` | `O/2` | Generated | `io_pma_24_cfg_a` | 无握手 | `E-RTL-PORTS` |
| `IO-424` | `pma.attr` | `pma_24.cfg_x` | `inputs/PMP/PMP.sv:471` | `O/1` | Generated | `io_pma_24_cfg_x` | 无握手 | `E-RTL-PORTS` |
| `IO-425` | `pma.attr` | `pma_24.cfg_w` | `inputs/PMP/PMP.sv:472` | `O/1` | Generated | `io_pma_24_cfg_w` | 无握手 | `E-RTL-PORTS` |
| `IO-426` | `pma.attr` | `pma_24.cfg_r` | `inputs/PMP/PMP.sv:473` | `O/1` | Generated | `io_pma_24_cfg_r` | 无握手 | `E-RTL-PORTS` |
| `IO-427` | `pma.range` | `pma_24.addr` | `inputs/PMP/PMP.sv:474` | `O/46` | Generated | `io_pma_24_addr` | 无握手 | `E-RTL-PORTS` |
| `IO-428` | `pma.range` | `pma_24.mask` | `inputs/PMP/PMP.sv:475` | `O/48` | Generated | `io_pma_24_mask` | 无握手 | `E-RTL-PORTS` |
| `IO-429` | `pma.attr` | `pma_25.cfg_c` | `inputs/PMP/PMP.sv:476` | `O/1` | Generated | `io_pma_25_cfg_c` | 无握手 | `E-RTL-PORTS` |
| `IO-430` | `pma.attr` | `pma_25.cfg_atomic` | `inputs/PMP/PMP.sv:477` | `O/1` | Generated | `io_pma_25_cfg_atomic` | 无握手 | `E-RTL-PORTS` |
| `IO-431` | `pma.attr` | `pma_25.cfg_a` | `inputs/PMP/PMP.sv:478` | `O/2` | Generated | `io_pma_25_cfg_a` | 无握手 | `E-RTL-PORTS` |
| `IO-432` | `pma.attr` | `pma_25.cfg_x` | `inputs/PMP/PMP.sv:479` | `O/1` | Generated | `io_pma_25_cfg_x` | 无握手 | `E-RTL-PORTS` |
| `IO-433` | `pma.attr` | `pma_25.cfg_w` | `inputs/PMP/PMP.sv:480` | `O/1` | Generated | `io_pma_25_cfg_w` | 无握手 | `E-RTL-PORTS` |
| `IO-434` | `pma.attr` | `pma_25.cfg_r` | `inputs/PMP/PMP.sv:481` | `O/1` | Generated | `io_pma_25_cfg_r` | 无握手 | `E-RTL-PORTS` |
| `IO-435` | `pma.range` | `pma_25.addr` | `inputs/PMP/PMP.sv:482` | `O/46` | Generated | `io_pma_25_addr` | 无握手 | `E-RTL-PORTS` |
| `IO-436` | `pma.range` | `pma_25.mask` | `inputs/PMP/PMP.sv:483` | `O/48` | Generated | `io_pma_25_mask` | 无握手 | `E-RTL-PORTS` |
| `IO-437` | `pma.attr` | `pma_26.cfg_c` | `inputs/PMP/PMP.sv:484` | `O/1` | Generated | `io_pma_26_cfg_c` | 无握手 | `E-RTL-PORTS` |
| `IO-438` | `pma.attr` | `pma_26.cfg_atomic` | `inputs/PMP/PMP.sv:485` | `O/1` | Generated | `io_pma_26_cfg_atomic` | 无握手 | `E-RTL-PORTS` |
| `IO-439` | `pma.attr` | `pma_26.cfg_a` | `inputs/PMP/PMP.sv:486` | `O/2` | Generated | `io_pma_26_cfg_a` | 无握手 | `E-RTL-PORTS` |
| `IO-440` | `pma.attr` | `pma_26.cfg_x` | `inputs/PMP/PMP.sv:487` | `O/1` | Generated | `io_pma_26_cfg_x` | 无握手 | `E-RTL-PORTS` |
| `IO-441` | `pma.attr` | `pma_26.cfg_w` | `inputs/PMP/PMP.sv:488` | `O/1` | Generated | `io_pma_26_cfg_w` | 无握手 | `E-RTL-PORTS` |
| `IO-442` | `pma.attr` | `pma_26.cfg_r` | `inputs/PMP/PMP.sv:489` | `O/1` | Generated | `io_pma_26_cfg_r` | 无握手 | `E-RTL-PORTS` |
| `IO-443` | `pma.range` | `pma_26.addr` | `inputs/PMP/PMP.sv:490` | `O/46` | Generated | `io_pma_26_addr` | 无握手 | `E-RTL-PORTS` |
| `IO-444` | `pma.range` | `pma_26.mask` | `inputs/PMP/PMP.sv:491` | `O/48` | Generated | `io_pma_26_mask` | 无握手 | `E-RTL-PORTS` |
| `IO-445` | `pma.attr` | `pma_27.cfg_c` | `inputs/PMP/PMP.sv:492` | `O/1` | Generated | `io_pma_27_cfg_c` | 无握手 | `E-RTL-PORTS` |
| `IO-446` | `pma.attr` | `pma_27.cfg_atomic` | `inputs/PMP/PMP.sv:493` | `O/1` | Generated | `io_pma_27_cfg_atomic` | 无握手 | `E-RTL-PORTS` |
| `IO-447` | `pma.attr` | `pma_27.cfg_a` | `inputs/PMP/PMP.sv:494` | `O/2` | Generated | `io_pma_27_cfg_a` | 无握手 | `E-RTL-PORTS` |
| `IO-448` | `pma.attr` | `pma_27.cfg_x` | `inputs/PMP/PMP.sv:495` | `O/1` | Generated | `io_pma_27_cfg_x` | 无握手 | `E-RTL-PORTS` |
| `IO-449` | `pma.attr` | `pma_27.cfg_w` | `inputs/PMP/PMP.sv:496` | `O/1` | Generated | `io_pma_27_cfg_w` | 无握手 | `E-RTL-PORTS` |
| `IO-450` | `pma.attr` | `pma_27.cfg_r` | `inputs/PMP/PMP.sv:497` | `O/1` | Generated | `io_pma_27_cfg_r` | 无握手 | `E-RTL-PORTS` |
| `IO-451` | `pma.range` | `pma_27.addr` | `inputs/PMP/PMP.sv:498` | `O/46` | Generated | `io_pma_27_addr` | 无握手 | `E-RTL-PORTS` |
| `IO-452` | `pma.range` | `pma_27.mask` | `inputs/PMP/PMP.sv:499` | `O/48` | Generated | `io_pma_27_mask` | 无握手 | `E-RTL-PORTS` |
| `IO-453` | `pma.attr` | `pma_28.cfg_c` | `inputs/PMP/PMP.sv:500` | `O/1` | Generated | `io_pma_28_cfg_c` | 无握手 | `E-RTL-PORTS` |
| `IO-454` | `pma.attr` | `pma_28.cfg_atomic` | `inputs/PMP/PMP.sv:501` | `O/1` | Generated | `io_pma_28_cfg_atomic` | 无握手 | `E-RTL-PORTS` |
| `IO-455` | `pma.attr` | `pma_28.cfg_a` | `inputs/PMP/PMP.sv:502` | `O/2` | Generated | `io_pma_28_cfg_a` | 无握手 | `E-RTL-PORTS` |
| `IO-456` | `pma.attr` | `pma_28.cfg_x` | `inputs/PMP/PMP.sv:503` | `O/1` | Generated | `io_pma_28_cfg_x` | 无握手 | `E-RTL-PORTS` |
| `IO-457` | `pma.attr` | `pma_28.cfg_w` | `inputs/PMP/PMP.sv:504` | `O/1` | Generated | `io_pma_28_cfg_w` | 无握手 | `E-RTL-PORTS` |
| `IO-458` | `pma.attr` | `pma_28.cfg_r` | `inputs/PMP/PMP.sv:505` | `O/1` | Generated | `io_pma_28_cfg_r` | 无握手 | `E-RTL-PORTS` |
| `IO-459` | `pma.range` | `pma_28.addr` | `inputs/PMP/PMP.sv:506` | `O/46` | Generated | `io_pma_28_addr` | 无握手 | `E-RTL-PORTS` |
| `IO-460` | `pma.range` | `pma_28.mask` | `inputs/PMP/PMP.sv:507` | `O/48` | Generated | `io_pma_28_mask` | 无握手 | `E-RTL-PORTS` |
| `IO-461` | `pma.attr` | `pma_29.cfg_c` | `inputs/PMP/PMP.sv:508` | `O/1` | Generated | `io_pma_29_cfg_c` | 无握手 | `E-RTL-PORTS` |
| `IO-462` | `pma.attr` | `pma_29.cfg_atomic` | `inputs/PMP/PMP.sv:509` | `O/1` | Generated | `io_pma_29_cfg_atomic` | 无握手 | `E-RTL-PORTS` |
| `IO-463` | `pma.attr` | `pma_29.cfg_a` | `inputs/PMP/PMP.sv:510` | `O/2` | Generated | `io_pma_29_cfg_a` | 无握手 | `E-RTL-PORTS` |
| `IO-464` | `pma.attr` | `pma_29.cfg_x` | `inputs/PMP/PMP.sv:511` | `O/1` | Generated | `io_pma_29_cfg_x` | 无握手 | `E-RTL-PORTS` |
| `IO-465` | `pma.attr` | `pma_29.cfg_w` | `inputs/PMP/PMP.sv:512` | `O/1` | Generated | `io_pma_29_cfg_w` | 无握手 | `E-RTL-PORTS` |
| `IO-466` | `pma.attr` | `pma_29.cfg_r` | `inputs/PMP/PMP.sv:513` | `O/1` | Generated | `io_pma_29_cfg_r` | 无握手 | `E-RTL-PORTS` |
| `IO-467` | `pma.range` | `pma_29.addr` | `inputs/PMP/PMP.sv:514` | `O/46` | Generated | `io_pma_29_addr` | 无握手 | `E-RTL-PORTS` |
| `IO-468` | `pma.range` | `pma_29.mask` | `inputs/PMP/PMP.sv:515` | `O/48` | Generated | `io_pma_29_mask` | 无握手 | `E-RTL-PORTS` |
| `IO-469` | `pma.attr` | `pma_30.cfg_c` | `inputs/PMP/PMP.sv:516` | `O/1` | Generated | `io_pma_30_cfg_c` | 无握手 | `E-RTL-PORTS` |
| `IO-470` | `pma.attr` | `pma_30.cfg_atomic` | `inputs/PMP/PMP.sv:517` | `O/1` | Generated | `io_pma_30_cfg_atomic` | 无握手 | `E-RTL-PORTS` |
| `IO-471` | `pma.attr` | `pma_30.cfg_a` | `inputs/PMP/PMP.sv:518` | `O/2` | Generated | `io_pma_30_cfg_a` | 无握手 | `E-RTL-PORTS` |
| `IO-472` | `pma.attr` | `pma_30.cfg_x` | `inputs/PMP/PMP.sv:519` | `O/1` | Generated | `io_pma_30_cfg_x` | 无握手 | `E-RTL-PORTS` |
| `IO-473` | `pma.attr` | `pma_30.cfg_w` | `inputs/PMP/PMP.sv:520` | `O/1` | Generated | `io_pma_30_cfg_w` | 无握手 | `E-RTL-PORTS` |
| `IO-474` | `pma.attr` | `pma_30.cfg_r` | `inputs/PMP/PMP.sv:521` | `O/1` | Generated | `io_pma_30_cfg_r` | 无握手 | `E-RTL-PORTS` |
| `IO-475` | `pma.range` | `pma_30.addr` | `inputs/PMP/PMP.sv:522` | `O/46` | Generated | `io_pma_30_addr` | 无握手 | `E-RTL-PORTS` |
| `IO-476` | `pma.range` | `pma_30.mask` | `inputs/PMP/PMP.sv:523` | `O/48` | Generated | `io_pma_30_mask` | 无握手 | `E-RTL-PORTS` |
| `IO-477` | `pma.attr` | `pma_31.cfg_c` | `inputs/PMP/PMP.sv:524` | `O/1` | Generated | `io_pma_31_cfg_c` | 无握手 | `E-RTL-PORTS` |
| `IO-478` | `pma.attr` | `pma_31.cfg_atomic` | `inputs/PMP/PMP.sv:525` | `O/1` | Generated | `io_pma_31_cfg_atomic` | 无握手 | `E-RTL-PORTS` |
| `IO-479` | `pma.attr` | `pma_31.cfg_a` | `inputs/PMP/PMP.sv:526` | `O/2` | Generated | `io_pma_31_cfg_a` | 无握手 | `E-RTL-PORTS` |
| `IO-480` | `pma.attr` | `pma_31.cfg_x` | `inputs/PMP/PMP.sv:527` | `O/1` | Generated | `io_pma_31_cfg_x` | 无握手 | `E-RTL-PORTS` |
| `IO-481` | `pma.attr` | `pma_31.cfg_w` | `inputs/PMP/PMP.sv:528` | `O/1` | Generated | `io_pma_31_cfg_w` | 无握手 | `E-RTL-PORTS` |
| `IO-482` | `pma.attr` | `pma_31.cfg_r` | `inputs/PMP/PMP.sv:529` | `O/1` | Generated | `io_pma_31_cfg_r` | 无握手 | `E-RTL-PORTS` |
| `IO-483` | `pma.range` | `pma_31.addr` | `inputs/PMP/PMP.sv:530` | `O/46` | Generated | `io_pma_31_addr` | 无握手 | `E-RTL-PORTS` |
| `IO-484` | `pma.range` | `pma_31.mask` | `inputs/PMP/PMP.sv:531` | `O/48` | Generated | `io_pma_31_mask` | 无握手 | `E-RTL-PORTS` |

附录 A 覆盖当前 RTL 全部 485 个端口：5 个输入（clock、reset、写有效/地址/数据）与 480 个输出（32 个 PMP 条目各 7 个，32 个 PMA 条目各 8 个）。所有输入无 ready，所有输出均为寄存器或寄存器的组合位域，不存在输出背压、保持或三态；生产者必须在 valid 拍保持 addr/data 稳定，消费者须在写有效拍之后第 2 个周期采样。逻辑接口名按条目分组，与精确 RTL 端口一一对应。

## 附录 B：参数、编码、状态与复位

### 参数与配置

| 参数 ID | 参数 / 派生常量 | 配置值 | 约束或裁剪 | 证据 |
| --- | --- | --- | --- | --- |
| `PARAM-01` | PMP 条目数 | `32` | 固定，无参数覆盖 | `E-RTL-REG` |
| `PARAM-02` | PMA 条目数 | `32` | 固定，无参数覆盖 | `E-RTL-REG` |
| `PARAM-03` | 配置组宽度 / 条目数 | `64 bit / 8 条目` | 固定编码布局 | `E-RTL-PMPCFG` |
| `PARAM-04` | 地址宽度 / 掩码宽度 | `46 bit / 48 bit` | 固定位宽，低 2 位掩码补 11 | `E-RTL-MASKWIRE` |
| `PARAM-05` | 写生效延迟 | `2 个时钟周期` | 相对写有效拍 | `E-RTL-WDATA` |
| `PARAM-06` | 写选通数量 | `72` | 32 PMP 地址 + 4 PMP 配置组 + 32 PMA 地址 + 4 PMA 配置组 | `E-RTL-WEN` |

### 编码、状态与复位

| 状态/编码 ID | 名称或编码 | 进入条件 | 退出条件 | reset 值 / 复位行为 | 证据 |
| --- | --- | --- | --- | --- | --- |
| `STATE-PMP-CFG` | PMP 配置字节：L[7]、保留[6:5]、A[4:3]、X[2]、W[1]、R[0] | PMP 配置组写且条目未锁 | 再次写或复位 | 全 0 | `E-RTL-PMPCFG` |
| `STATE-PMA-CFG` | PMA 属性字节：L[7]（不输出）、C[6]、atomic[5]、A[4:3]、X[2]、W[1]、R[0] | PMA 配置组写且条目未锁 | 再次写或复位 | 组 0/1 为 0；组 2/3 为固定常量 | `E-RTL-PMACFG` |
| `STATE-A` | 地址匹配模式：0=OFF、1=TOR、2=NA4（写入时改写为 3）、3=NAPOT | 写入配置字节且未锁 | 再次写或复位 | A=0 | `E-RTL-CFGVEC` |
| `STATE-LOCK` | L=1 表示条目锁定 | 写入 L=1 且未锁 | 仅复位 | L=0 | `E-RTL-PMPCFG` |
| `STATE-MASK` | 48 位匹配掩码，低 2 位固定 11 | 地址写或相关配置写 | 再次写或复位 | PMP 全 0；PMA 条目 0-30 为 0xFFF、条目 31 为全 1 | `E-RTL-PMPMASK` |

PMA 复位默认常量（复位期间与释放后未写时直接可观察）：

| 对象 | 复位值 |
| --- | --- |
| PMA 配置组 0 / 1 | `64'h0` / `64'h0` |
| PMA 配置组 2 | `64'h0B0B0B0F0B000000`（条目 16-23 依次为 00、00、00、0B、0F、0B、0B、0B） |
| PMA 配置组 3 | `64'h186F0B080B0B0B0F`（条目 24-31 依次为 0F、0B、0B、0B、08、0B、6F、18） |
| PMA 地址 0-18 | `46'h0` |
| PMA 地址 19-28 | `0x4000000`、`0x8000000`、`0xC004000`、`0xC014000`、`0xE008000`、`0xE008400`、`0xE008800`、`0xE400000`、`0xE400800`、`0xE800000` |
| PMA 地址 29-31 | `0x20000000`、`0x20000000000`、`0x1FFFFFFFFFFF` |
| PMA 掩码 0-30 / 31 | `0xFFF` / `0xFFFFFFFFFFFF` |

## 附录 C：范围、文档控制、证据与版本变更

### 范围与文档控制

| 项目 | 内容 |
| --- | --- |
| 使用模板版本 | v6.0.0 |
| DUT / 顶层模块 | `PMP` |
| Elaborated RTL 顶层 | `PMP` |
| 文档状态 | Draft |
| RTL/source 基线 | `199ca2e9c3bd35dca7fc1bdedb57202f778a02f7cfdd820969f974401e5fcf76`（source.json），rtl sha256 `35177a5266568b7f3a6adf2723fc22b788ba21e078fe8e1abe015552ef3135d5` |
| 适用配置 | `Generic` |
| RTL 生成状态 | `provided`（captured from user-supplied Verilog/SystemVerilog） |
| RTL 证据 | `outputs/evidence/manifest.json`；485 ports；preprocessed sha256 `fdaa417c...` |
| Mermaid 图形源码 | `1` |
| 生成日期 | `2026-12-10` |

| 范围或条件 | 裁定 | 理由 / 证据 |
| --- | --- | --- |
| DUT 边界 | `included：PMP/PMA 配置状态与输出映射` | 无访存判定逻辑，见 P-OUTPUT-VIEW |
| 相关模块源码 | `none` | 单文件 DUT，无 include/helper |
| 未覆盖验证 | `仿真、综合、断言编译、formal、coverage` | `OPEN-VERIF-01` |
| 特性门控 | `not applicable` | 无参数与功能条件编译 |

### 证据与版本变更

| Evidence ID | 类型 | 来源位置 | Commit / 配置 | 支持内容 |
| --- | --- | --- | --- | --- |
| `E-RTL-PORTS` | RTL/ports | `outputs/evidence/PMP.preprocessed.sv:47-531` | `e716c7658/Generic` | 485 端口声明与位宽 |
| `E-RTL-REG` | RTL/storage | `outputs/evidence/PMP.preprocessed.sv:534-742` | `e716c7658/Generic` | 配置组/地址/掩码/选通寄存器声明 |
| `E-RTL-CFGVEC` | RTL/logic | `outputs/evidence/PMP.preprocessed.sv:743-1061` | `e716c7658/Generic` | A 位规范化、TOR 判定与写使能条件 |
| `E-RTL-MASKWIRE` | RTL/logic | `outputs/evidence/PMP.preprocessed.sv:1062-1317` | `e716c7658/Generic` | 掩码基值与地址拼接表达式 |
| `E-RTL-RESET` | RTL/reset | `outputs/evidence/PMP.preprocessed.sv:1318-1527` | `e716c7658/Generic` | 异步复位默认值 |
| `E-RTL-PMPCFG` | RTL/behavior | `outputs/evidence/PMP.preprocessed.sv:1530-1825` | `e716c7658/Generic` | PMP 配置组逐条目更新与锁定 |
| `E-RTL-PMPADDR` | RTL/behavior | `outputs/evidence/PMP.preprocessed.sv:1826-1984` | `e716c7658/Generic` | PMP 地址更新与锁保护 |
| `E-RTL-PMPMASK` | RTL/behavior | `outputs/evidence/PMP.preprocessed.sv:1985-2412` | `e716c7658/Generic` | PMP 掩码刷新条件 |
| `E-RTL-PMACFG` | RTL/behavior | `outputs/evidence/PMP.preprocessed.sv:2415-2636` | `e716c7658/Generic` | PMA 属性组逐条目更新与锁定 |
| `E-RTL-PMAADDR` | RTL/behavior | `outputs/evidence/PMP.preprocessed.sv:2637-2869` | `e716c7658/Generic` | PMA 地址更新与锁保护 |
| `E-RTL-PMAMASK` | RTL/behavior | `outputs/evidence/PMP.preprocessed.sv:2870-3297` | `e716c7658/Generic` | PMA 掩码刷新条件 |
| `E-RTL-WEN` | RTL/logic | `outputs/evidence/PMP.preprocessed.sv:3298-3441` | `e716c7658/Generic` | 72 个 CSR 地址译码选通 |
| `E-RTL-WDATA` | RTL/logic | `outputs/evidence/PMP.preprocessed.sv:3444-3447` | `e716c7658/Generic` | 写数据寄存器捕获 |
| `E-RTL-OUT` | RTL/logic | `outputs/evidence/PMP.preprocessed.sv:3888-4369` | `e716c7658/Generic` | 480 个输出的组合位域赋值 |

| 版本变更 ID | 变更类型 | 本次变更 | 影响范围 | 依据 |
| --- | --- | --- | --- | --- |
| `CHANGE-01` | Initial | 初始文档与端口映射 | 全部章节 | `E-RTL-*` / `OPEN-*` |

## 附录 D：CK 追溯矩阵

### 功能组与 FC

| FC | 所属 FG | 验证目标 | 关联行为 | Testplan 行 |
| --- | --- | --- | --- | --- |
| `FC-CSR-CONTRACT` | `FG-API` | 写有效拍接受、地址译码与 2 周期可见性 | `P-CSR-WRITE-CAPTURE` | 1,2,12 |
| `FC-OUTPUT-MAP` | `FG-API` | 480 输出位域与配置寄存器一致 | `P-OUTPUT-VIEW` | 11 |
| `FC-PMP-CONFIG` | `FG-CORE` | PMP 配置组与地址更新语义 | `P-PMP-CFG-UPDATE`, `P-PMP-ADDR-UPDATE` | 3,4,13 |
| `FC-PMA-CONFIG` | `FG-CORE` | PMA 属性组与地址更新语义 | `P-PMA-CFG-UPDATE`, `P-PMA-ADDR-UPDATE` | 7,8 |
| `FC-RANGE-MASK` | `FG-MASK` | 掩码生成与刷新触发 | `P-PMP-MASK-GEN`, `P-PMA-MASK-GEN` | 5,9 |
| `FC-LOCK‑IMMUTABILITY` | `FG-LOCK` | 锁定后配置与地址不变 | `P-LOCK‑IMMUTABILITY` | 6 |
| `FC-RESET-RECOVERY` | `FG-RECOVERY` | 复位默认表与未落地写丢弃 | `P-RESET-DEFAULTS` | 10 |

### CK 追溯

| CK | FC | 检查目标 | Style | 属性状态 | Test Case | Coverage | 签核状态 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `CK-CSR-ACCEPT` | `FC-CSR-CONTRACT` | 写总线协议假设 | Assume | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-CSR-CAPTURE` | `FC-CSR-CONTRACT` | 写捕获与 2 周期可见性 | Seq | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-PMP-CFG` | `FC-PMP-CONFIG` | PMP 配置字节更新 | Seq | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-PMP-ADDR` | `FC-PMP-CONFIG` | PMP 地址更新与锁 | Seq | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-PMP-MASK` | `FC-RANGE-MASK` | PMP 掩码公式 | Seq | Planned | `CASE-BOUNDARY` | `COV-MASK` | OPEN |
| `CK-PMP-LOCK` | `FC-LOCK‑IMMUTABILITY` | 锁定固化 | Seq | Planned | `CASE-RECOVERY` | `COV-RECOVERY` | OPEN |
| `CK-PMA-CFG` | `FC-PMA-CONFIG` | PMA 属性字节更新 | Seq | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-PMA-ADDR` | `FC-PMA-CONFIG` | PMA 地址更新与锁 | Seq | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-PMA-MASK` | `FC-RANGE-MASK` | PMA 掩码公式 | Seq | Planned | `CASE-BOUNDARY` | `COV-MASK` | OPEN |
| `CK-RESET` | `FC-RESET-RECOVERY` | 复位默认表 | Assert | Planned | `CASE-RECOVERY` | `COV-RECOVERY` | OPEN |
| `CK-OUTPUT-MAP` | `FC-OUTPUT-MAP` | 输出位域一致 | Assert | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-NO-EFFECT` | `FC-CSR-CONTRACT` | 非法地址无副作用 | Seq | Planned | `CASE-NO-EFFECT` | `COV-BOUNDARY` | OPEN |
| `CK-COVER-BOUNDARY` | `FC-PMP-CONFIG` | 边界取值可达 | Cover | Planned | `CASE-BOUNDARY` | `COV-BOUNDARY` | OPEN |

## 附录 E：场景视角 Test Case

### CASE-NORMAL：单条目配置写入与读回

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| CSR 分发网络、DUT、检查器 | 复位已释放，目标条目未锁 | 写 PMP 配置组与地址 CSR，数据稳定 | 2 周期后 `pmp.entry[*]` 与模型一致 | `FC-CSR-CONTRACT`, `FC-PMP-CONFIG`, `FC-OUTPUT-MAP`, `CK-CSR-ACCEPT`, `CK-CSR-CAPTURE`, `CK-PMP-CFG`, `CK-PMP-ADDR`, `CK-OUTPUT-MAP` |

**参与者与前置条件**：生产者提供合法写；检查器在写有效拍与之后第 2 个周期采样输出。

1. 写一个 PMP 配置组，使能一个未锁条目的 R/W/X/A。
2. 写对应 PMP 地址 CSR。
3. 等待 2 个周期并比较 `pmp.entry[i].cfg`、`range.addr`、`range.mask`。

**验收标准**：P-CSR-WRITE-CAPTURE、P-PMP-CFG-UPDATE、P-PMP-ADDR-UPDATE、P-OUTPUT-VIEW 均满足；CK-CSR-CAPTURE 与 CK-OUTPUT-MAP 通过；COV-NORMAL 命中。

### CASE-BOUNDARY：配置取值边界与掩码

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| CSR 分发网络、DUT、检查器 | 条目未锁 | 全 0、全 1 配置组；A=0/1/2/3；W=1/R=0；条目 0 与 31；TOR/NAPOT 地址 | 位域与掩码符合收集到的语义 | `FC-PMP-CONFIG`, `FC-RANGE-MASK`, `CK-PMP-MASK`, `CK-PMA-MASK`, `CK-COVER-BOUNDARY` |

**参与者与前置条件**：先写地址再写配置，覆盖两种掩码刷新触发路径。

1. 对条目 0 与 31 分别写入全 0 与全 1 配置。
2. 写入 A=2，观察 NA4 被改写为 NAPOT。
3. 写入 W=1/R=0，观察 W 输出为 0。
4. 写入 TOR 与 NAPOT 地址，比较掩码。

**验收标准**：P-PMP-CFG-UPDATE、P-PMP-MASK-GEN 的边界描述成立；COV-BOUNDARY 与 COV-MASK 全部分箱在检查通过后命中。

### CASE-RECOVERY：复位默认与锁定固化

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| 复位控制、CSR 分发网络、DUT、检查器 | 已写入任意配置并置 L=1 | 拉高 `control.reset`；释放后再写被锁条目 | 复位期间与释放首拍等于默认表；锁定后写入不改变输出 | `FC-RESET-RECOVERY`, `FC-LOCK‑IMMUTABILITY`, `CK-RESET`, `CK-PMP-LOCK` |

**参与者与前置条件**：复位异步生效；写操作在复位期间被丢弃。

1. 写入一个条目并置 L=1，确认输出更新。
2. 拉高复位，比较全部输出与默认表（PMP 全 0、PMA 按附录 B）。
3. 释放复位，再写同一被锁条目，确认输出保持复位值不变。

**验收标准**：P-RESET-DEFAULTS 与 P-LOCK‑IMMUTABILITY 成立；CK-RESET 与 CK-PMP-LOCK 通过；COV-RECOVERY 命中。

### CASE-NO-EFFECT：未映射地址无副作用

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| CSR 分发网络、DUT、检查器 | 任意已配置状态 | 写未映射的 12 位 CSR 地址 | 全部 480 个输出保持不变 | `FC-CSR-CONTRACT`, `CK-NO-EFFECT` |

**参与者与前置条件**：选择不属于 0x3A0/0x3A2/0x3A4/0x3A6、0x3B0-0x3CF、0x7C0/0x7C2/0x7C4/0x7C6、0x7C8-0x7E7 的地址。

1. 记录写入前全部输出。
2. 写入非法地址并保持 valid。
3. 等待 2 个周期后比较全部输出。

**验收标准**：输出与写入前完全一致；P-CSR-WRITE-CAPTURE 的“非法地址被忽略”描述成立；CK-NO-EFFECT 通过。

<!-- rtl2spec: {"config": "Generic", "date": "2026-12-10", "generation_status": "provided", "module": "PMP", "rtl_sha256": "35177a5266568b7f3a6adf2723fc22b788ba21e078fe8e1abe015552ef3135d5", "source_baseline": "199ca2e9c3bd35dca7fc1bdedb57202f778a02f7cfdd820969f974401e5fcf76", "template_version": "v6.0.0"} -->
