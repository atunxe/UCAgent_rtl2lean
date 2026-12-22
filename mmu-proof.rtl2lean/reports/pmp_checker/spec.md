
# PMPChecker 设计与功能检测点文档

> 模板结构版本：v6.0.0

## 文档摘要

**模块职责**

PMPChecker 是纯组合的物理内存保护与内存属性检查器。它把一次请求的物理地址与 32 个 PMP 配置字、32 个 PMA 配置字逐项比较，按最低索引优先选出命中项，再结合特权模式位与锁定位产生 load、store、instruction 三类访问违例指示、MMIO 指示和原子访问许可。模块不含时钟、复位、寄存器、队列或握手，不负责页表遍历、地址翻译或异常注入。

**输入与生产者**

- `check_env.mode`、`check_env.debug`：由特权级控制与调试控制提供，用于选择 M 模式旁路和调试地址窗口行为。
- `pmp.lock`、`pmp.addr_mode`、`pmp.exec`、`pmp.write`、`pmp.read`、`pmp.base`、`pmp.mask`：由 PMP 配置寄存器提供，每个信号族对应 32 份实时配置。
- `pma.cacheable`、`pma.atomic`、`pma.addr_mode`、`pma.exec`、`pma.write`、`pma.read`、`pma.base`、`pma.mask`：由 PMA 配置提供，每个信号族对应 32 份实时配置。
- `request.addr`、`request.cmd`：由访存流水线提供，用于描述被检查的物理地址与操作类别。

**输出与消费者**

- `result.ld_fault`、`result.st_fault`、`result.instr_fault`：由异常或提交控制接收，作为对应操作类别的访问违例指示。
- `result.mmio`、`result.atomic_permit`：由访存属性与原子执行控制接收，分别表示不可缓存区域与原子属性许可。

**关键概念**

- **PMP 命中**：PMP 条目按地址模式产生覆盖判断，NAPOT 用掩码等值比较，TOR 用相邻基址构成半开区间；条目关闭或未覆盖时不命中。
- **PMA 命中**：PMA 条目使用与 PMP 相同的地址模式，但每个条目额外携带可缓存位和原子许可位。
- **最低索引优先**：多个条目同时命中时，选择树按索引从小到大取第一个命中项，后续命中不改变结果。
- **实时配置**：全部模式位与条目字段都是组合输入，没有锁存副本；配置在采样期间改变会立即改变输出。

**关键延迟与容量**

- 典型时延：纯组合路径，零个寄存器周期；输出在输入稳定并经过组合传播后有效。
- 吞吐与容量：没有存储和握手，单个请求的检查结果每周期持续可见；并行比较 32 个 PMP 条目和 32 个 PMA 条目。

**验证范围**

覆盖 PMP/PMA 的 NAPOT 与 TOR 命中、条目关闭、最低索引优先级、PMP 锁定与 M 模式旁路、PMA 无命中默认值、命令类别译码、三类违例组合、MMIO 与原子许可、调试窗口抑制，以及输入变化后输出即时更新的无状态行为。未运行仿真、综合、形式化、回归和覆盖率工具。

**开放项**

`OPEN-INTENT-01`：调试地址窗口的架构意图未在输入中说明；`OPEN-ENV-01`：PMA 全覆盖、配置稳定性与模式编码等环境假设未由输入规范确认；`OPEN-VERIF-01`：未执行任何动态或形式化验证。

## 设计概览

### 职责与边界

DUT 的职责是把地址、特权模式和两组配置字组合成权限与属性结论，边界是当前请求的单次组合检查。它不保存配置，不区分连续请求的历史，不产生总线事务，也不对输出做寄存或反压。模式位、调试位、PMP/PMA 条目和请求都必须由外部生产者提供；DUT 只对给定组合给出结论。见 P-PMP-HIT、P-PMA-HIT、P-PMP-VERDICT、P-PMA-ATTR、P-CMD-CLASS、P-FAULT、P-MMIO、P-ATOMIC，证据 E-RTL-01 至 E-RTL-08。

### 事务模型

1. **产生**：生产者同时给出 `request.addr`、`request.cmd`、`check_env.mode`、`check_env.debug` 以及全部 PMP/PMA 字段，并保持到采样完成。
2. **接受**：模块没有 ready/valid 或入口缓冲；任意输入组合都被组合逻辑连续接受，不存在拒绝、排队或 payload 保持条件。
3. **处理**：先判断是否处于调试地址窗口并据此抑制条目命中，再分别计算 PMP 与 PMA 的逐条命中，按索引选出第一个命中项，最后组合访问权限、属性与命令类别。
4. **完成**：消费者在组合传播稳定后采样 `result.ld_fault`、`result.st_fault`、`result.instr_fault`、`result.mmio` 与 `result.atomic_permit`；没有完成握手或响应缓冲。
5. **取消与恢复**：没有 flush、replay、cancel 或 error 状态，也没有在途事务；输入撤销或被改写时输出立即跟随，DUT 不隔离旧组合。复位义务不适用，因为没有复位端口。

### 数据与控制通路

| 逻辑接口 | 生产者 / 消费者 | 方向 | 事务阶段 | 有效与背压约束 |
| --- | --- | --- | --- | --- |
| `check_env.mode` | 特权级控制 / DUT | 输入 | 实时配置 | 组合有效；采样期间保持稳定，无握手 |
| `check_env.debug` | 调试控制 / DUT | 输入 | 实时配置 | 组合有效；采样期间保持稳定，无握手 |
| `pmp.lock` | PMP 配置 / DUT | 输入 | 实时配置 | 组合有效；全 32 份同时参与检查 |
| `pmp.addr_mode` | PMP 配置 / DUT | 输入 | 实时配置 | 组合有效；每份 2 位编码地址模式 |
| `pmp.exec` | PMP 配置 / DUT | 输入 | 实时配置 | 组合有效；执行权限位 |
| `pmp.write` | PMP 配置 / DUT | 输入 | 实时配置 | 组合有效；写权限位 |
| `pmp.read` | PMP 配置 / DUT | 输入 | 实时配置 | 组合有效；读权限位 |
| `pmp.base` | PMP 配置 / DUT | 输入 | 实时配置 | 组合有效；46 位基址字段，低 12 位按零扩展 |
| `pmp.mask` | PMP 配置 / DUT | 输入 | 实时配置 | 组合有效；48 位 NAPOT 掩码 |
| `pma.cacheable` | PMA 配置 / DUT | 输入 | 实时配置 | 组合有效；全 32 份同时参与检查 |
| `pma.atomic` | PMA 配置 / DUT | 输入 | 实时配置 | 组合有效；原子许可位 |
| `pma.addr_mode` | PMA 配置 / DUT | 输入 | 实时配置 | 组合有效；每份 2 位编码地址模式 |
| `pma.exec` | PMA 配置 / DUT | 输入 | 实时配置 | 组合有效；执行权限位 |
| `pma.write` | PMA 配置 / DUT | 输入 | 实时配置 | 组合有效；写权限位 |
| `pma.read` | PMA 配置 / DUT | 输入 | 实时配置 | 组合有效；读权限位 |
| `pma.base` | PMA 配置 / DUT | 输入 | 实时配置 | 组合有效；46 位基址字段，低 12 位按零扩展 |
| `pma.mask` | PMA 配置 / DUT | 输入 | 实时配置 | 组合有效；48 位 NAPOT 掩码 |
| `request.addr` | 访存流水线 / DUT | 输入 | 产生 / 接受 | 组合有效；采样期间保持稳定，无握手 |
| `request.cmd` | 访存流水线 / DUT | 输入 | 产生 / 接受 | 组合有效；3 位操作编码 |
| `result.ld_fault` | DUT / 异常控制 | 输出 | 完成 | 组合输出；无背压，消费者在稳定后采样 |
| `result.st_fault` | DUT / 异常控制 | 输出 | 完成 | 组合输出；无背压，消费者在稳定后采样 |
| `result.instr_fault` | DUT / 异常控制 | 输出 | 完成 | 组合输出；无背压，消费者在稳定后采样 |
| `result.mmio` | DUT / 访存属性控制 | 输出 | 完成 | 组合输出；无背压，消费者在稳定后采样 |
| `result.atomic_permit` | DUT / 原子执行控制 | 输出 | 完成 | 组合输出；无背压，消费者在稳定后采样 |

正常路径是请求与配置同时进入两组并行匹配网络，命中结果经最低索引选择后形成权限与属性，再与命令类别组合成五个输出。没有错误响应通道或取消路径；输入改变就是唯一的重算来源。

### 关键资源与冲突

| 资源 | 类型 / 容量 | 写入 / 产生 | 读取 / 消费 | 冲突 / 优先级 | 观测点 |
| --- | --- | --- | --- | --- | --- |
| 无存储资源 | `none` | 不适用 | 不适用 | 不适用 | 全部输出直接由当前输入组合决定 |
| PMP 条目比较 | 32 项并行组合 | 每个输入组合实时产生命中 | PMP 权限选择树 | 多命中时最低索引优先 | `result.ld_fault`、`result.st_fault`、`result.instr_fault` |
| PMA 条目比较 | 32 项并行组合 | 每个输入组合实时产生命中 | PMA 属性选择树 | 多命中时最低索引优先 | `result.mmio`、`result.atomic_permit`、三类违例 |

### 时序与状态

整个 DUT 是零寄存器周期的组合网络：`request.addr`、`request.cmd`、模式位与两组配置变化后，经过比较与选择树的传播延迟即可在输出观察新结论；没有时钟边沿、复位释放或状态恢复步骤。消费者必须在组合稳定后采样，不能在驱动变化的同一调度事件中比较。配置是实时输入而非锁存值，因此等待或重复采样期间必须保持稳定，否则输出会随配置抖动。公开编码只有 `request.cmd` 的类别解释，见附录 B；没有内部状态或公开状态机。E-RTL-09、E-RTL-10。

```mermaid
flowchart LR
    CFG[模式与 PMP/PMA 配置]
    REQ[请求地址与命令]
    subgraph DUT["DUT: PMPChecker"]
        WIN[调试窗口判定]
        PMPM[32 项 PMP 匹配]
        PMAM[32 项 PMA 匹配]
        SEL[最低索引选择]
        PERM[权限与属性组合]
        RES[违例/MMIO/原子输出]
        WIN --> PMPM
        WIN --> PMAM
        PMPM --> SEL
        PMAM --> SEL
        SEL --> PERM --> RES
    end
    CFG --> WIN
    CFG --> PMPM
    CFG --> PMAM
    REQ --> WIN
    REQ --> PERM
    RES --> CONS[异常与属性消费者]
```

## 功能行为

### P-PMP-HIT：PMP 条目地址命中

该行为决定 32 个 PMP 条目中哪些覆盖当前请求地址，是后续 PMP 权限选择的输入。

**激励条件**：`request.addr` 为稳定的 48 位物理地址；`pmp.addr_mode`、`pmp.base`、`pmp.mask` 为稳定的实时配置；`check_env.debug` 决定调试窗口内的命中是否被抑制。

**处理过程**：每个 PMP 条目独立比较。地址模式最高位为 1 时按 NAPOT 处理，用掩码取反后比较请求地址与基址的低 12 位补零结果；地址模式等于 2'b01 时按 TOR 处理，条目 0 只要求地址小于条目 0 基址，条目 1 及以上要求地址落在前一条目基址与本条目基址构成的半开区间；地址模式为 2'b00 或 2'b10 时不命中。所有条目命中都与“地址不在调试窗口内或 debug 为 1”相与。

**输出与状态结果**：产生逐条命中以及按索引分组的任意命中信号，供权限选择树使用；不修改任何输入或配置。

**时延与顺序**：纯组合，零周期；命中集合在地址或配置稳定后立即确定。

**边界与恢复**：条目 0 的 TOR 下界视为 0；NAPOT 掩码全 1 时只有基址等值命中；重叠条目全部命中但最终选择由最低索引决定；无命中是合法结果，由权限行为的默认值处理。模块无状态，不存在恢复或取消。

**配置裁剪**：条目数量固定为 32，地址宽度固定为 48 位，无参数或条件编译可裁剪；调试窗口抑制对每个条目同时生效。

**证据**：E-RTL-01、E-RTL-02。完整位置见附录 C。

### P-PMA-HIT：PMA 条目地址命中

该行为决定 32 个 PMA 条目中哪些覆盖当前请求地址，是后续属性选择的输入。

**激励条件**：`request.addr` 稳定；`pma.addr_mode`、`pma.base`、`pma.mask` 稳定；`check_env.debug` 控制调试窗口内的抑制。

**处理过程**：与 PMP 使用相同的 NAPOT/TOR 判定规则，逐条比较。地址模式最高位为 1 时进行掩码等值比较；等于 2'b01 时按 TOR 区间比较，条目 0 只比较上界，条目 1 及以上使用前一条目基址；其他编码不命中。全部条目命中同样与调试窗口条件相与。

**输出与状态结果**：得到逐条命中与分组任意命中，供 PMA 属性选择树使用；没有存储或配置写回。

**时延与顺序**：纯组合，零周期；与 PMP 匹配并行计算。

**边界与恢复**：无命中时全部属性取默认 0，属于设计定义的结果而非错误；重叠条目的选择仍由最低索引优先。无状态，不涉及恢复。

**配置裁剪**：固定 32 个条目和 48 位地址，无参数化裁剪；调试窗口对所有条目统一生效。

**证据**：E-RTL-01、E-RTL-03。完整位置见附录 C。

### P-PMP-VERDICT：PMP 读/写/执行权限判定

该行为把 PMP 命中转换为读、写、执行三类权限结论，并处理锁定与 M 模式旁路。

**激励条件**：PMP 命中集合、`check_env.mode`、`pmp.lock` 与对应的 `pmp.read`、`pmp.write`、`pmp.exec` 稳定。

**处理过程**：按索引从小到大选择第一个命中条目，取该条目的读、写或执行权限位；同一结果再与该条目的忽略条件相或。忽略条件为 `check_env.mode[1]` 为 1 且 `pmp.lock` 为 0，即 M 模式下未锁定的条目被旁路。若没有任何 PMP 条目命中，读、写、执行权限都直接取 `check_env.mode[1]`，也就是 M 模式允许、非 M 模式拒绝。模式低位不参与判定。

**输出与状态结果**：形成内部三类权限结论，分别供 load、store、instruction 违例组合使用；不改变配置或请求。

**时延与顺序**：纯组合，零周期；选择树按固定索引优先级求值。

**边界与恢复**：M 模式中锁定条目仍按权限位裁决，未锁定条目直接放行；非 M 模式忽略条件恒为 0，所有命中条目都正常裁决；无命中时完全由模式位决定。调试窗口内若 debug 为 0，条目命中被抑制，等价于无命中。无状态，不涉及恢复。

**配置裁剪**：锁定行为与 M 模式旁路不可关闭；条目数量固定为 32。

**证据**：E-RTL-02、E-RTL-05。完整位置见附录 C。

### P-PMA-ATTR：PMA 属性选择

该行为从命中的 PMA 条目中选择可缓存、原子、读、写、执行属性，并为无命中定义默认值。

**激励条件**：PMA 命中集合与全部 `pma.cacheable`、`pma.atomic`、`pma.read`、`pma.write`、`pma.exec` 稳定。

**处理过程**：与 PMP 相同的索引优先选择树，取第一个命中条目的属性位。可缓存位、原子许可位以及读、写、执行权限各自独立选择，但共享同一命中优先级。若没有任何 PMA 条目命中，所有属性位取 0。

**输出与状态结果**：得到内部可缓存、原子、读、写、执行结论；可缓存取反后成为 MMIO 指示，原子结论成为原子许可输出，读、写、执行结论进入违例组合。

**时延与顺序**：纯组合，零周期；与 PMP 权限判定并行。

**边界与恢复**：无命中导致不可缓存且所有权限为 0，是定义好的默认行为；重叠条目的属性由最低索引命中项单独决定，不会混合多个条目的位。无状态，不涉及恢复。

**配置裁剪**：32 个条目与各属性位宽度固定，无参数或特性门控。

**证据**：E-RTL-03、E-RTL-04、E-RTL-06。完整位置见附录 C。

### P-CMD-CLASS：请求命令类别译码

该行为把 3 位 `request.cmd` 解释为 load、store、instruction 三类检查条件，并识别原子相关编码。

**激励条件**：`request.cmd` 稳定，取值为 3 位编码。

**处理过程**：低两位为 2'b00 或整个命令为 3'b111 时进入 load 类；低两位为 2'b01 或命令为 3'b101 时进入 store 类；低两位为 2'b10 或命令为 3'b111 时进入 instruction 类。命令 3'b100 属于 load 类并额外检查原子许可；命令 3'b101 属于 store 类并额外检查原子许可与写权限。命令 3'b111 同时出现在 load 类与 instruction 类条件中。

**输出与状态结果**：产生各输出公式所需的类别使能，不直接产生输出，也不改变请求。

**时延与顺序**：纯组合，零周期；类别条件与地址检查并行计算。

**边界与恢复**：同一命令可能落入多个类别，例如 3'b111 同时启用 load 与 instruction 公式；3'b100 与 3'b101 的原子处理由各自的许可位约束。无状态，不涉及恢复。

**配置裁剪**：命令编码解释由固定逻辑实现，没有可配置译码表；未出现的 3 位编码不启用任何类别。

**证据**：E-RTL-10。完整位置见附录 C。

### P-FAULT：访问违例输出组合

该行为把命令类别、PMP 权限、PMA 权限与原子许可组合成三类违例指示。

**激励条件**：`request.cmd`、PMP 三类权限、PMA 读/写/执行权限以及原子许可稳定。

**处理过程**：load 违例在 load 类条件下由 PMP 读拒绝或 PMA 读拒绝产生，命令 3'b100 还要求原子许可为 0 才产生违例；store 违例在 store 类条件下由 PMP 写拒绝产生，命令 3'b101 还要求原子许可为 0 或 PMA 写拒绝，其他 store 命令只要求 PMA 写拒绝；instruction 违例在 instruction 类条件下由 PMP 执行拒绝或 PMA 执行拒绝产生。

**输出与状态结果**：`result.ld_fault`、`result.st_fault`、`result.instr_fault` 在对应类别与拒绝条件同时成立时为 1，否则为 0；其他类别的违例互不影响。

**时延与顺序**：纯组合，零周期；三个输出并行产生，没有先后顺序。

**边界与恢复**：命令不属于某类别时该类别输出恒为 0；PMP 与 PMA 任一拒绝即可置位，不要求两者同时拒绝；命令 3'b111 可同时置位 load 与 instruction 违例。无状态，不涉及恢复。

**配置裁剪**：三类违例的公式固定，无参数或条件编译；没有取消或屏蔽输入。

**证据**：E-RTL-05、E-RTL-06。完整位置见附录 C。

### P-MMIO：MMIO 指示

该行为根据 PMA 可缓存属性产生 MMIO 指示。

**激励条件**：PMA 命中集合与各条目的 `pma.cacheable` 稳定。

**处理过程**：按最低索引选择第一个命中的 PMA 条目，取其可缓存位并取反。若没有任何 PMA 条目命中，可缓存默认值为 0，因此输出为 1。

**输出与状态结果**：`result.mmio` 为 1 表示不可缓存区域，为 0 表示可缓存区域；该输出与访问类别和权限无关。

**时延与顺序**：纯组合，零周期；与违例输出并行。

**边界与恢复**：无 PMA 命中时输出固定为 1；调试窗口抑制命中时同样表现为无命中并输出 1。无状态，不涉及恢复。

**配置裁剪**：可缓存位的解释固定，无参数；每个 PMA 条目都提供该位。

**证据**：E-RTL-07。完整位置见附录 C。

### P-ATOMIC：原子访问许可

该行为产生原子许可输出，并约束原子相关命令的违例判定。

**激励条件**：PMA 命中集合与各条目的 `pma.atomic` 稳定；`request.cmd` 为普通或原子相关编码。

**处理过程**：按最低索引选择第一个命中的 PMA 条目，取其原子许可位；无命中时许可为 0。该许可直接驱动 `result.atomic_permit`，同时作为命令 3'b100 load 违例和命令 3'b101 store 违例的附加条件。

**输出与状态结果**：`result.atomic_permit` 等于所选 PMA 条目的原子许可位；命令 3'b100 在许可为 0 时置位 load 违例，命令 3'b101 在许可为 0 时置位 store 违例。

**时延与顺序**：纯组合，零周期；许可与违例在同一组合路径上求值。

**边界与恢复**：无 PMA 命中时许可为 0，原子命令因此产生违例；普通 load/store 不受原子许可影响。无状态，不涉及恢复。

**配置裁剪**：原子许可位固定存在于全部 32 个 PMA 条目，无可关闭开关。

**证据**：E-RTL-04、E-RTL-08。完整位置见附录 C。

## 验证策略与 Testplan

### 验证策略

由于 DUT 是纯组合判定网络，验证以参考模型逐输入组合比较为主，辅以针对地址边界、条目优先级、模式旁路和调试窗口的定向覆盖。P0 风险集中在违例极性、最低索引优先级和 PMA 默认值，采用参考模型与断言联合检查；P1 覆盖 NAPOT/TOR 边界、无命中和调试窗口；P2 补充命令编码取值与配置抖动后的即时跟随。形式化属性只作为计划项，本次未编译、未证明。

**优先级原则**

- `P0`：违例输出极性错误、优先级错误或无命中默认值错误，会导致错误放行或错误异常。
- `P1`：NAPOT/TOR 边界、M 模式旁路、调试窗口和 MMIO 分类偏差。
- `P2`：命令编码覆盖、配置变化后的组合跟随和可观测性补充。

### 验证架构与采样点

| 组件 | 责任 | 输入 / 输出 | 采样点或工件 |
| --- | --- | --- | --- |
| `stimulus` | 产生合法请求、模式、调试位与两组实时配置 | `request.*`、`check_env.*`、`pmp.*`、`pma.*` | 输入稳定后的组合值 |
| `monitor` | 采集当前输入组合与五个输出 | 全部逻辑接口 | 每个稳定输入组合的采样记录 |
| `checker` | 用独立参考模型比较命中、优先级、权限与属性 | monitor 采样 | 逐组合等值检查与差异报告 |
| `formal harness` | 约束输入稳定性并观察组合输出 | DUT / assumptions | 计划中的属性工件，本次未执行 |

### 功能分组

`<FG-API>`

- FC-INPUT-CONTRACT：请求、模式与配置在采样窗口内稳定且取值合法。

`<FG-CORE>`

- FC-PMP-MATCH：PMP NAPOT/TOR 命中、条目关闭与调试窗口抑制。
- FC-PMA-MATCH：PMA NAPOT/TOR 命中、条目关闭与调试窗口抑制。
- FC-PMP-VERDICT：PMP 最低索引优先级、锁定、M 模式旁路与无命中默认。
- FC-PMA-ATTR：PMA 最低索引优先级、五类属性与无命中默认。
- FC-CMD-DECODE：命令类别译码与重叠类别。
- FC-FAULT：三类违例输出的完整组合条件与极性。
- FC-MMIO：可缓存取反与无命中默认为 MMIO。
- FC-ATOMIC：原子许可选择及其对原子命令的约束。

`<FG-RECOVERY>`

- FC-RECOVERY：无状态、无复位条件下的即时跟随和输入撤销行为。

### Testplan

| 优先级 | FC | CK | Style | 关联行为 | 检查机制 | 激励 / 前置条件 | 可观察结果 | Coverage / 场景 | 关闭标准 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| P0 | `FC-INPUT-CONTRACT` | `CK-API-INPUT` | Assume | `P-PMP-HIT`, `P-PMA-HIT`, `P-FAULT` | Assertion | 所有输入在采样前稳定且不含 X | 全部逻辑接口 | `COV-NORMAL` / `CASE-NORMAL` | 稳定性假设无违例 |
| P0 | `FC-PMP-MATCH` | `CK-PMP-HIT` | Seq | `P-PMP-HIT` | Scoreboard | 构造 NAPOT、TOR、关闭与重叠条目 | 逐条命中与任意命中 | `COV-NORMAL` / `CASE-NORMAL` | 参考模型逐条命中一致 |
| P0 | `FC-PMA-MATCH` | `CK-PMA-HIT` | Seq | `P-PMA-HIT` | Scoreboard | 构造 NAPOT、TOR、关闭与重叠条目 | 逐条命中与任意命中 | `COV-NORMAL` / `CASE-NORMAL` | 参考模型逐条命中一致 |
| P0 | `FC-PMP-VERDICT` | `CK-PMP-VERDICT` | Seq | `P-PMP-VERDICT` | Scoreboard | 组合命中索引、锁定位与模式位 | 三类权限结论 | `COV-NORMAL` / `CASE-NORMAL` | 三类权限逐项一致 |
| P0 | `FC-PMA-ATTR` | `CK-PMA-ATTR` | Seq | `P-PMA-ATTR` | Scoreboard | 组合命中索引与五类属性 | 可缓存、原子、读、写、执行 | `COV-NORMAL` / `CASE-NORMAL` | 五类属性逐项一致 |
| P1 | `FC-CMD-DECODE` | `CK-CMD-CLASS` | Seq | `P-CMD-CLASS` | Scoreboard | 遍历 0 至 7 的命令编码 | 类别使能与重叠类别 | `COV-BOUNDARY` / `CASE-BOUNDARY` | 8 个编码类别判定一致 |
| P0 | `FC-FAULT` | `CK-FAULT` | Seq | `P-FAULT` | Scoreboard | 组合命令类别与许可拒绝 | 三类违例输出 | `COV-NORMAL` / `CASE-NORMAL` | 三类输出逐组合一致 |
| P1 | `FC-MMIO` | `CK-MMIO` | Seq | `P-MMIO` | Scoreboard | 可缓存为 0/1 以及 PMA 无命中 | `result.mmio` | `COV-NORMAL` / `CASE-NORMAL` | 可缓存与无命中结果一致 |
| P0 | `FC-ATOMIC` | `CK-ATOMIC` | Seq | `P-ATOMIC` | Scoreboard | 原子许可为 0/1 且命令为 3'b100/3'b101 | `result.atomic_permit` 与对应违例 | `COV-NORMAL` / `CASE-ATOMIC` | 许可与违例关系一致 |
| P1 | `FC-PMP-MATCH` | `CK-CLINT-WINDOW` | Cover | `P-PMP-HIT`, `P-PMA-HIT` | Coverage + scoreboard | 地址位于调试窗口内外，debug 取 0/1 | 命中抑制与输出变化 | `COV-CLINT` / `CASE-CLINT` | 四种窗口与 debug 组合均命中且结果正确 |
| P1 | `FC-PMP-VERDICT` | `CK-PRIORITY` | Cover | `P-PMP-VERDICT`, `P-PMA-ATTR` | Coverage + scoreboard | 多个条目同时命中同一地址 | 最低索引项属性被选中 | `COV-PRIORITY` / `CASE-PRIORITY` | 至少覆盖 PMP 与 PMA 各一组重叠命中 |
| P1 | `FC-FAULT` | `CK-COVER-BOUNDARY` | Cover | `P-FAULT`, `P-MMIO` | Coverage | 地址等于 TOR 边界、NAPOT 掩码两端、无命中 | 边界违例与 MMIO 结果 | `COV-BOUNDARY` / `CASE-BOUNDARY` | 所有边界分箱在结果正确后命中 |
| P2 | `FC-RECOVERY` | `CK-STATELESS` | Seq | `P-PMP-HIT`, `P-PMA-ATTR` | Scoreboard | 连续改变配置与请求且不插入空闲 | 输出逐次即时跟随 | `COV-NORMAL` / `CASE-RECOVERY` | 连续采样无历史残留 |

### Coverage Summary

| Coverage ID | 目标行为 | 观察事件 | 重要取值 / 分箱 | 依赖 / 交叉 | 非法 / 忽略条件 | 有效性保护 | 关闭标准 | 状态 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `COV-NORMAL` | 正常命中与权限属性判定 | 输入稳定后的五个输出采样 | NAPOT、TOR、关闭、无命中；M/非 M | 模式 x 命中索引 | 输入含 X 或采样时仍在变化 | 参考模型比较通过 | 各分箱至少命中一次且检查通过 | Planned |
| `COV-BOUNDARY` | 地址与编码边界 | 输入稳定后的输出采样 | TOR 上下界、NAPOT 掩码两端、命令 0 至 7 | 边界类型 x 命令类别 | 输入含 X | 参考模型比较通过 | 所有列出的边界均命中 | Planned |
| `COV-PRIORITY` | 多条目重叠命中 | 重叠命中组合的稳定采样 | PMP 低位/高位重叠；PMA 低位/高位重叠 | 重叠索引对 x 模式 | 命中集合为空 | 参考模型比较通过 | PMP 与 PMA 各覆盖一组重叠 | Planned |
| `COV-CLINT` | 调试窗口抑制 | 窗口内/外与 debug 取值的稳定采样 | 窗口内 debug=0/1；窗口外 debug=0/1 | 窗口位置 x debug | 输入含 X | 参考模型比较通过 | 四种组合均命中且输出正确 | Planned |

## 形式化属性契约

### 契约边界与执行条件

| 项目 | 约束或定义 | 依据 / 状态 |
| --- | --- | --- |
| 时钟与复位 | DUT 没有时钟或复位端口，属性只约束组合等值关系 | `E-RTL-10` |
| X 态与未知值 | 采样与属性前提要求全部输入为已知 0/1 | `OPEN-VERIF-01` |
| 公平性与等待界限 | 不适用：没有仲裁、握手或等待 | `E-RTL-10` |
| Harness 边界 | 绑定顶层，假设输入稳定，观察五个输出 | `E-RTL-09` |

### 属性实现状态

| CK | 类型 | 契约 | 当前实现 | 属性状态 | 签核状态 |
| --- | --- | --- | --- | --- | --- |
| `CK-API-INPUT` | Assume | 采样时输入稳定且不含 X | 未实现 | Planned | OPEN |
| `CK-PMP-HIT` | Assert | 逐条 PMP 命中与参考模型一致 | 未实现 | Planned | OPEN |
| `CK-PMA-HIT` | Assert | 逐条 PMA 命中与参考模型一致 | 未实现 | Planned | OPEN |
| `CK-PMP-VERDICT` | Assert | 最低索引 PMP 权限与锁定旁路正确 | 未实现 | Planned | OPEN |
| `CK-PMA-ATTR` | Assert | 最低索引 PMA 属性与无命中默认正确 | 未实现 | Planned | OPEN |
| `CK-CMD-CLASS` | Assert | 命令类别译码与参考模型一致 | 未实现 | Planned | OPEN |
| `CK-FAULT` | Assert | 三类违例公式与极性正确 | 未实现 | Planned | OPEN |
| `CK-MMIO` | Assert | MMIO 等于所选可缓存位取反 | 未实现 | Planned | OPEN |
| `CK-ATOMIC` | Assert | 原子许可与原子命令违例关系正确 | 未实现 | Planned | OPEN |
| `CK-CLINT-WINDOW` | Cover | 窗口内外与 debug 组合可达 | 未实现 | Planned | OPEN |
| `CK-PRIORITY` | Cover | 重叠命中组合可达 | 未实现 | Planned | OPEN |
| `CK-COVER-BOUNDARY` | Cover | 地址与编码边界可达 | 未实现 | Planned | OPEN |
| `CK-STATELESS` | Assert | 输出不依赖历史输入 | 未实现 | Planned | OPEN |

### Assume

`CK-API-INPUT`：所有输入在采样窗口内保持稳定且为已知 0/1；配置满足 PMA 覆盖合法地址、PMP 条目互不矛盾等环境假设（OPEN-ENV-01）。不对 DUT 输出作任何假设。

### Assert

`CK-FAULT`：在命令类别与两组许可已知时，三类违例严格等于 P-FAULT 描述的拒绝条件组合，且互不串扰。`CK-STATELESS`：对任意两次采样，若当前输入完全相同，则五个输出相同，与之前输入历史无关。`CK-PMP-VERDICT`、`CK-PMA-ATTR`、`CK-MMIO`、`CK-ATOMIC` 分别检查最低索引选择与默认值。以上属性均未实现或运行。

### Cover

`CK-CLINT-WINDOW`：在地址位于调试窗口内且 debug 为 0、窗口内且 debug 为 1、窗口外且 debug 为 0、窗口外且 debug 为 1 时分别采样有效输入组合；不要求完成握手。`CK-PRIORITY`：PMP 与 PMA 各至少一组两个条目同时命中。`CK-COVER-BOUNDARY`：TOR 上下界、NAPOT 掩码两端和全部命令编码可达。尚无覆盖结果。

## Sign-off 与开放项

### 开放项

| ID | 缺口或问题 | 影响 | 关闭动作与所需证据 | 状态 |
| --- | --- | --- | --- | --- |
| `OPEN-INTENT-01` | 地址窗口 0x38020000 至 0x38020FFF 的架构目的未在输入说明中给出；RTL 仅在 debug 为 1 时允许窗口内条目正常命中 | 行为解释与验证预期 | 提供架构说明或上游规范，确认窗口用途与 debug 语义 | Open |
| `OPEN-ENV-01` | PMA 必须覆盖全部合法物理地址、模式编码与配置稳定性等环境前提未由输入规范确认 | 违例与 MMIO 预期 | 提供 MMU/PMA 规格或集成约束，明确覆盖性与模式编码 | Open |
| `OPEN-VERIF-01` | 未运行仿真、综合、回归、断言编译、形式化或覆盖率工具 | Formal / assertion、Regression / coverage | 编译并运行参考模型、断言与覆盖，保存工件 | Open |

### 签核状态

| 项目 | 状态 | 依据 |
| --- | --- | --- |
| I/O mapping | Pass | `E-RTL-PORTS`、附录 A |
| Testplan | Review | `FC-*` 与 `CK-*` 追溯 |
| Formal / assertion | Unrun | `OPEN-VERIF-01` |
| Regression / coverage | Unrun | `OPEN-VERIF-01` |
| 当前文档状态 | Draft | `OPEN-VERIF-01` |

## 附录 A：I/O 定义与接口约束

| IO-ID | 正文逻辑接口 | 源字段 / 端口分组 | 定义位置 | 方向 / 位宽 | 配置状态 | 精确 RTL I/O | 协议 / 对端 | 证据 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `IO-000` | `check_env.mode` | `check_env` | `inputs/PMPChecker/PMPChecker.sv:3` | `I/2` | Generated | `io_check_env_mode` | 模式配置，无握手 | `E-RTL-PORTS` |
| `IO-001` | `check_env.debug` | `check_env` | `inputs/PMPChecker/PMPChecker.sv:4` | `I/1` | Generated | `io_check_env_debug` | 调试配置，无握手 | `E-RTL-PORTS` |
| `IO-002` | `pmp.lock` | `pmp[0]` | `inputs/PMPChecker/PMPChecker.sv:5` | `I/1` | Generated | `io_check_env_pmp_0_cfg_l` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-003` | `pmp.addr_mode` | `pmp[0]` | `inputs/PMPChecker/PMPChecker.sv:6` | `I/2` | Generated | `io_check_env_pmp_0_cfg_a` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-004` | `pmp.exec` | `pmp[0]` | `inputs/PMPChecker/PMPChecker.sv:7` | `I/1` | Generated | `io_check_env_pmp_0_cfg_x` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-005` | `pmp.write` | `pmp[0]` | `inputs/PMPChecker/PMPChecker.sv:8` | `I/1` | Generated | `io_check_env_pmp_0_cfg_w` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-006` | `pmp.read` | `pmp[0]` | `inputs/PMPChecker/PMPChecker.sv:9` | `I/1` | Generated | `io_check_env_pmp_0_cfg_r` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-007` | `pmp.base` | `pmp[0]` | `inputs/PMPChecker/PMPChecker.sv:10` | `I/46` | Generated | `io_check_env_pmp_0_addr` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-008` | `pmp.mask` | `pmp[0]` | `inputs/PMPChecker/PMPChecker.sv:11` | `I/48` | Generated | `io_check_env_pmp_0_mask` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-009` | `pmp.lock` | `pmp[1]` | `inputs/PMPChecker/PMPChecker.sv:12` | `I/1` | Generated | `io_check_env_pmp_1_cfg_l` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-010` | `pmp.addr_mode` | `pmp[1]` | `inputs/PMPChecker/PMPChecker.sv:13` | `I/2` | Generated | `io_check_env_pmp_1_cfg_a` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-011` | `pmp.exec` | `pmp[1]` | `inputs/PMPChecker/PMPChecker.sv:14` | `I/1` | Generated | `io_check_env_pmp_1_cfg_x` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-012` | `pmp.write` | `pmp[1]` | `inputs/PMPChecker/PMPChecker.sv:15` | `I/1` | Generated | `io_check_env_pmp_1_cfg_w` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-013` | `pmp.read` | `pmp[1]` | `inputs/PMPChecker/PMPChecker.sv:16` | `I/1` | Generated | `io_check_env_pmp_1_cfg_r` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-014` | `pmp.base` | `pmp[1]` | `inputs/PMPChecker/PMPChecker.sv:17` | `I/46` | Generated | `io_check_env_pmp_1_addr` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-015` | `pmp.mask` | `pmp[1]` | `inputs/PMPChecker/PMPChecker.sv:18` | `I/48` | Generated | `io_check_env_pmp_1_mask` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-016` | `pmp.lock` | `pmp[2]` | `inputs/PMPChecker/PMPChecker.sv:19` | `I/1` | Generated | `io_check_env_pmp_2_cfg_l` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-017` | `pmp.addr_mode` | `pmp[2]` | `inputs/PMPChecker/PMPChecker.sv:20` | `I/2` | Generated | `io_check_env_pmp_2_cfg_a` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-018` | `pmp.exec` | `pmp[2]` | `inputs/PMPChecker/PMPChecker.sv:21` | `I/1` | Generated | `io_check_env_pmp_2_cfg_x` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-019` | `pmp.write` | `pmp[2]` | `inputs/PMPChecker/PMPChecker.sv:22` | `I/1` | Generated | `io_check_env_pmp_2_cfg_w` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-020` | `pmp.read` | `pmp[2]` | `inputs/PMPChecker/PMPChecker.sv:23` | `I/1` | Generated | `io_check_env_pmp_2_cfg_r` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-021` | `pmp.base` | `pmp[2]` | `inputs/PMPChecker/PMPChecker.sv:24` | `I/46` | Generated | `io_check_env_pmp_2_addr` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-022` | `pmp.mask` | `pmp[2]` | `inputs/PMPChecker/PMPChecker.sv:25` | `I/48` | Generated | `io_check_env_pmp_2_mask` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-023` | `pmp.lock` | `pmp[3]` | `inputs/PMPChecker/PMPChecker.sv:26` | `I/1` | Generated | `io_check_env_pmp_3_cfg_l` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-024` | `pmp.addr_mode` | `pmp[3]` | `inputs/PMPChecker/PMPChecker.sv:27` | `I/2` | Generated | `io_check_env_pmp_3_cfg_a` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-025` | `pmp.exec` | `pmp[3]` | `inputs/PMPChecker/PMPChecker.sv:28` | `I/1` | Generated | `io_check_env_pmp_3_cfg_x` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-026` | `pmp.write` | `pmp[3]` | `inputs/PMPChecker/PMPChecker.sv:29` | `I/1` | Generated | `io_check_env_pmp_3_cfg_w` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-027` | `pmp.read` | `pmp[3]` | `inputs/PMPChecker/PMPChecker.sv:30` | `I/1` | Generated | `io_check_env_pmp_3_cfg_r` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-028` | `pmp.base` | `pmp[3]` | `inputs/PMPChecker/PMPChecker.sv:31` | `I/46` | Generated | `io_check_env_pmp_3_addr` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-029` | `pmp.mask` | `pmp[3]` | `inputs/PMPChecker/PMPChecker.sv:32` | `I/48` | Generated | `io_check_env_pmp_3_mask` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-030` | `pmp.lock` | `pmp[4]` | `inputs/PMPChecker/PMPChecker.sv:33` | `I/1` | Generated | `io_check_env_pmp_4_cfg_l` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-031` | `pmp.addr_mode` | `pmp[4]` | `inputs/PMPChecker/PMPChecker.sv:34` | `I/2` | Generated | `io_check_env_pmp_4_cfg_a` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-032` | `pmp.exec` | `pmp[4]` | `inputs/PMPChecker/PMPChecker.sv:35` | `I/1` | Generated | `io_check_env_pmp_4_cfg_x` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-033` | `pmp.write` | `pmp[4]` | `inputs/PMPChecker/PMPChecker.sv:36` | `I/1` | Generated | `io_check_env_pmp_4_cfg_w` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-034` | `pmp.read` | `pmp[4]` | `inputs/PMPChecker/PMPChecker.sv:37` | `I/1` | Generated | `io_check_env_pmp_4_cfg_r` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-035` | `pmp.base` | `pmp[4]` | `inputs/PMPChecker/PMPChecker.sv:38` | `I/46` | Generated | `io_check_env_pmp_4_addr` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-036` | `pmp.mask` | `pmp[4]` | `inputs/PMPChecker/PMPChecker.sv:39` | `I/48` | Generated | `io_check_env_pmp_4_mask` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-037` | `pmp.lock` | `pmp[5]` | `inputs/PMPChecker/PMPChecker.sv:40` | `I/1` | Generated | `io_check_env_pmp_5_cfg_l` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-038` | `pmp.addr_mode` | `pmp[5]` | `inputs/PMPChecker/PMPChecker.sv:41` | `I/2` | Generated | `io_check_env_pmp_5_cfg_a` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-039` | `pmp.exec` | `pmp[5]` | `inputs/PMPChecker/PMPChecker.sv:42` | `I/1` | Generated | `io_check_env_pmp_5_cfg_x` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-040` | `pmp.write` | `pmp[5]` | `inputs/PMPChecker/PMPChecker.sv:43` | `I/1` | Generated | `io_check_env_pmp_5_cfg_w` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-041` | `pmp.read` | `pmp[5]` | `inputs/PMPChecker/PMPChecker.sv:44` | `I/1` | Generated | `io_check_env_pmp_5_cfg_r` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-042` | `pmp.base` | `pmp[5]` | `inputs/PMPChecker/PMPChecker.sv:45` | `I/46` | Generated | `io_check_env_pmp_5_addr` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-043` | `pmp.mask` | `pmp[5]` | `inputs/PMPChecker/PMPChecker.sv:46` | `I/48` | Generated | `io_check_env_pmp_5_mask` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-044` | `pmp.lock` | `pmp[6]` | `inputs/PMPChecker/PMPChecker.sv:47` | `I/1` | Generated | `io_check_env_pmp_6_cfg_l` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-045` | `pmp.addr_mode` | `pmp[6]` | `inputs/PMPChecker/PMPChecker.sv:48` | `I/2` | Generated | `io_check_env_pmp_6_cfg_a` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-046` | `pmp.exec` | `pmp[6]` | `inputs/PMPChecker/PMPChecker.sv:49` | `I/1` | Generated | `io_check_env_pmp_6_cfg_x` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-047` | `pmp.write` | `pmp[6]` | `inputs/PMPChecker/PMPChecker.sv:50` | `I/1` | Generated | `io_check_env_pmp_6_cfg_w` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-048` | `pmp.read` | `pmp[6]` | `inputs/PMPChecker/PMPChecker.sv:51` | `I/1` | Generated | `io_check_env_pmp_6_cfg_r` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-049` | `pmp.base` | `pmp[6]` | `inputs/PMPChecker/PMPChecker.sv:52` | `I/46` | Generated | `io_check_env_pmp_6_addr` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-050` | `pmp.mask` | `pmp[6]` | `inputs/PMPChecker/PMPChecker.sv:53` | `I/48` | Generated | `io_check_env_pmp_6_mask` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-051` | `pmp.lock` | `pmp[7]` | `inputs/PMPChecker/PMPChecker.sv:54` | `I/1` | Generated | `io_check_env_pmp_7_cfg_l` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-052` | `pmp.addr_mode` | `pmp[7]` | `inputs/PMPChecker/PMPChecker.sv:55` | `I/2` | Generated | `io_check_env_pmp_7_cfg_a` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-053` | `pmp.exec` | `pmp[7]` | `inputs/PMPChecker/PMPChecker.sv:56` | `I/1` | Generated | `io_check_env_pmp_7_cfg_x` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-054` | `pmp.write` | `pmp[7]` | `inputs/PMPChecker/PMPChecker.sv:57` | `I/1` | Generated | `io_check_env_pmp_7_cfg_w` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-055` | `pmp.read` | `pmp[7]` | `inputs/PMPChecker/PMPChecker.sv:58` | `I/1` | Generated | `io_check_env_pmp_7_cfg_r` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-056` | `pmp.base` | `pmp[7]` | `inputs/PMPChecker/PMPChecker.sv:59` | `I/46` | Generated | `io_check_env_pmp_7_addr` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-057` | `pmp.mask` | `pmp[7]` | `inputs/PMPChecker/PMPChecker.sv:60` | `I/48` | Generated | `io_check_env_pmp_7_mask` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-058` | `pmp.lock` | `pmp[8]` | `inputs/PMPChecker/PMPChecker.sv:61` | `I/1` | Generated | `io_check_env_pmp_8_cfg_l` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-059` | `pmp.addr_mode` | `pmp[8]` | `inputs/PMPChecker/PMPChecker.sv:62` | `I/2` | Generated | `io_check_env_pmp_8_cfg_a` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-060` | `pmp.exec` | `pmp[8]` | `inputs/PMPChecker/PMPChecker.sv:63` | `I/1` | Generated | `io_check_env_pmp_8_cfg_x` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-061` | `pmp.write` | `pmp[8]` | `inputs/PMPChecker/PMPChecker.sv:64` | `I/1` | Generated | `io_check_env_pmp_8_cfg_w` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-062` | `pmp.read` | `pmp[8]` | `inputs/PMPChecker/PMPChecker.sv:65` | `I/1` | Generated | `io_check_env_pmp_8_cfg_r` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-063` | `pmp.base` | `pmp[8]` | `inputs/PMPChecker/PMPChecker.sv:66` | `I/46` | Generated | `io_check_env_pmp_8_addr` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-064` | `pmp.mask` | `pmp[8]` | `inputs/PMPChecker/PMPChecker.sv:67` | `I/48` | Generated | `io_check_env_pmp_8_mask` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-065` | `pmp.lock` | `pmp[9]` | `inputs/PMPChecker/PMPChecker.sv:68` | `I/1` | Generated | `io_check_env_pmp_9_cfg_l` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-066` | `pmp.addr_mode` | `pmp[9]` | `inputs/PMPChecker/PMPChecker.sv:69` | `I/2` | Generated | `io_check_env_pmp_9_cfg_a` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-067` | `pmp.exec` | `pmp[9]` | `inputs/PMPChecker/PMPChecker.sv:70` | `I/1` | Generated | `io_check_env_pmp_9_cfg_x` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-068` | `pmp.write` | `pmp[9]` | `inputs/PMPChecker/PMPChecker.sv:71` | `I/1` | Generated | `io_check_env_pmp_9_cfg_w` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-069` | `pmp.read` | `pmp[9]` | `inputs/PMPChecker/PMPChecker.sv:72` | `I/1` | Generated | `io_check_env_pmp_9_cfg_r` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-070` | `pmp.base` | `pmp[9]` | `inputs/PMPChecker/PMPChecker.sv:73` | `I/46` | Generated | `io_check_env_pmp_9_addr` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-071` | `pmp.mask` | `pmp[9]` | `inputs/PMPChecker/PMPChecker.sv:74` | `I/48` | Generated | `io_check_env_pmp_9_mask` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-072` | `pmp.lock` | `pmp[10]` | `inputs/PMPChecker/PMPChecker.sv:75` | `I/1` | Generated | `io_check_env_pmp_10_cfg_l` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-073` | `pmp.addr_mode` | `pmp[10]` | `inputs/PMPChecker/PMPChecker.sv:76` | `I/2` | Generated | `io_check_env_pmp_10_cfg_a` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-074` | `pmp.exec` | `pmp[10]` | `inputs/PMPChecker/PMPChecker.sv:77` | `I/1` | Generated | `io_check_env_pmp_10_cfg_x` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-075` | `pmp.write` | `pmp[10]` | `inputs/PMPChecker/PMPChecker.sv:78` | `I/1` | Generated | `io_check_env_pmp_10_cfg_w` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-076` | `pmp.read` | `pmp[10]` | `inputs/PMPChecker/PMPChecker.sv:79` | `I/1` | Generated | `io_check_env_pmp_10_cfg_r` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-077` | `pmp.base` | `pmp[10]` | `inputs/PMPChecker/PMPChecker.sv:80` | `I/46` | Generated | `io_check_env_pmp_10_addr` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-078` | `pmp.mask` | `pmp[10]` | `inputs/PMPChecker/PMPChecker.sv:81` | `I/48` | Generated | `io_check_env_pmp_10_mask` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-079` | `pmp.lock` | `pmp[11]` | `inputs/PMPChecker/PMPChecker.sv:82` | `I/1` | Generated | `io_check_env_pmp_11_cfg_l` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-080` | `pmp.addr_mode` | `pmp[11]` | `inputs/PMPChecker/PMPChecker.sv:83` | `I/2` | Generated | `io_check_env_pmp_11_cfg_a` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-081` | `pmp.exec` | `pmp[11]` | `inputs/PMPChecker/PMPChecker.sv:84` | `I/1` | Generated | `io_check_env_pmp_11_cfg_x` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-082` | `pmp.write` | `pmp[11]` | `inputs/PMPChecker/PMPChecker.sv:85` | `I/1` | Generated | `io_check_env_pmp_11_cfg_w` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-083` | `pmp.read` | `pmp[11]` | `inputs/PMPChecker/PMPChecker.sv:86` | `I/1` | Generated | `io_check_env_pmp_11_cfg_r` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-084` | `pmp.base` | `pmp[11]` | `inputs/PMPChecker/PMPChecker.sv:87` | `I/46` | Generated | `io_check_env_pmp_11_addr` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-085` | `pmp.mask` | `pmp[11]` | `inputs/PMPChecker/PMPChecker.sv:88` | `I/48` | Generated | `io_check_env_pmp_11_mask` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-086` | `pmp.lock` | `pmp[12]` | `inputs/PMPChecker/PMPChecker.sv:89` | `I/1` | Generated | `io_check_env_pmp_12_cfg_l` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-087` | `pmp.addr_mode` | `pmp[12]` | `inputs/PMPChecker/PMPChecker.sv:90` | `I/2` | Generated | `io_check_env_pmp_12_cfg_a` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-088` | `pmp.exec` | `pmp[12]` | `inputs/PMPChecker/PMPChecker.sv:91` | `I/1` | Generated | `io_check_env_pmp_12_cfg_x` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-089` | `pmp.write` | `pmp[12]` | `inputs/PMPChecker/PMPChecker.sv:92` | `I/1` | Generated | `io_check_env_pmp_12_cfg_w` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-090` | `pmp.read` | `pmp[12]` | `inputs/PMPChecker/PMPChecker.sv:93` | `I/1` | Generated | `io_check_env_pmp_12_cfg_r` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-091` | `pmp.base` | `pmp[12]` | `inputs/PMPChecker/PMPChecker.sv:94` | `I/46` | Generated | `io_check_env_pmp_12_addr` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-092` | `pmp.mask` | `pmp[12]` | `inputs/PMPChecker/PMPChecker.sv:95` | `I/48` | Generated | `io_check_env_pmp_12_mask` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-093` | `pmp.lock` | `pmp[13]` | `inputs/PMPChecker/PMPChecker.sv:96` | `I/1` | Generated | `io_check_env_pmp_13_cfg_l` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-094` | `pmp.addr_mode` | `pmp[13]` | `inputs/PMPChecker/PMPChecker.sv:97` | `I/2` | Generated | `io_check_env_pmp_13_cfg_a` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-095` | `pmp.exec` | `pmp[13]` | `inputs/PMPChecker/PMPChecker.sv:98` | `I/1` | Generated | `io_check_env_pmp_13_cfg_x` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-096` | `pmp.write` | `pmp[13]` | `inputs/PMPChecker/PMPChecker.sv:99` | `I/1` | Generated | `io_check_env_pmp_13_cfg_w` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-097` | `pmp.read` | `pmp[13]` | `inputs/PMPChecker/PMPChecker.sv:100` | `I/1` | Generated | `io_check_env_pmp_13_cfg_r` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-098` | `pmp.base` | `pmp[13]` | `inputs/PMPChecker/PMPChecker.sv:101` | `I/46` | Generated | `io_check_env_pmp_13_addr` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-099` | `pmp.mask` | `pmp[13]` | `inputs/PMPChecker/PMPChecker.sv:102` | `I/48` | Generated | `io_check_env_pmp_13_mask` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-100` | `pmp.lock` | `pmp[14]` | `inputs/PMPChecker/PMPChecker.sv:103` | `I/1` | Generated | `io_check_env_pmp_14_cfg_l` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-101` | `pmp.addr_mode` | `pmp[14]` | `inputs/PMPChecker/PMPChecker.sv:104` | `I/2` | Generated | `io_check_env_pmp_14_cfg_a` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-102` | `pmp.exec` | `pmp[14]` | `inputs/PMPChecker/PMPChecker.sv:105` | `I/1` | Generated | `io_check_env_pmp_14_cfg_x` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-103` | `pmp.write` | `pmp[14]` | `inputs/PMPChecker/PMPChecker.sv:106` | `I/1` | Generated | `io_check_env_pmp_14_cfg_w` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-104` | `pmp.read` | `pmp[14]` | `inputs/PMPChecker/PMPChecker.sv:107` | `I/1` | Generated | `io_check_env_pmp_14_cfg_r` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-105` | `pmp.base` | `pmp[14]` | `inputs/PMPChecker/PMPChecker.sv:108` | `I/46` | Generated | `io_check_env_pmp_14_addr` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-106` | `pmp.mask` | `pmp[14]` | `inputs/PMPChecker/PMPChecker.sv:109` | `I/48` | Generated | `io_check_env_pmp_14_mask` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-107` | `pmp.lock` | `pmp[15]` | `inputs/PMPChecker/PMPChecker.sv:110` | `I/1` | Generated | `io_check_env_pmp_15_cfg_l` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-108` | `pmp.addr_mode` | `pmp[15]` | `inputs/PMPChecker/PMPChecker.sv:111` | `I/2` | Generated | `io_check_env_pmp_15_cfg_a` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-109` | `pmp.exec` | `pmp[15]` | `inputs/PMPChecker/PMPChecker.sv:112` | `I/1` | Generated | `io_check_env_pmp_15_cfg_x` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-110` | `pmp.write` | `pmp[15]` | `inputs/PMPChecker/PMPChecker.sv:113` | `I/1` | Generated | `io_check_env_pmp_15_cfg_w` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-111` | `pmp.read` | `pmp[15]` | `inputs/PMPChecker/PMPChecker.sv:114` | `I/1` | Generated | `io_check_env_pmp_15_cfg_r` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-112` | `pmp.base` | `pmp[15]` | `inputs/PMPChecker/PMPChecker.sv:115` | `I/46` | Generated | `io_check_env_pmp_15_addr` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-113` | `pmp.mask` | `pmp[15]` | `inputs/PMPChecker/PMPChecker.sv:116` | `I/48` | Generated | `io_check_env_pmp_15_mask` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-114` | `pmp.lock` | `pmp[16]` | `inputs/PMPChecker/PMPChecker.sv:117` | `I/1` | Generated | `io_check_env_pmp_16_cfg_l` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-115` | `pmp.addr_mode` | `pmp[16]` | `inputs/PMPChecker/PMPChecker.sv:118` | `I/2` | Generated | `io_check_env_pmp_16_cfg_a` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-116` | `pmp.exec` | `pmp[16]` | `inputs/PMPChecker/PMPChecker.sv:119` | `I/1` | Generated | `io_check_env_pmp_16_cfg_x` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-117` | `pmp.write` | `pmp[16]` | `inputs/PMPChecker/PMPChecker.sv:120` | `I/1` | Generated | `io_check_env_pmp_16_cfg_w` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-118` | `pmp.read` | `pmp[16]` | `inputs/PMPChecker/PMPChecker.sv:121` | `I/1` | Generated | `io_check_env_pmp_16_cfg_r` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-119` | `pmp.base` | `pmp[16]` | `inputs/PMPChecker/PMPChecker.sv:122` | `I/46` | Generated | `io_check_env_pmp_16_addr` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-120` | `pmp.mask` | `pmp[16]` | `inputs/PMPChecker/PMPChecker.sv:123` | `I/48` | Generated | `io_check_env_pmp_16_mask` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-121` | `pmp.lock` | `pmp[17]` | `inputs/PMPChecker/PMPChecker.sv:124` | `I/1` | Generated | `io_check_env_pmp_17_cfg_l` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-122` | `pmp.addr_mode` | `pmp[17]` | `inputs/PMPChecker/PMPChecker.sv:125` | `I/2` | Generated | `io_check_env_pmp_17_cfg_a` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-123` | `pmp.exec` | `pmp[17]` | `inputs/PMPChecker/PMPChecker.sv:126` | `I/1` | Generated | `io_check_env_pmp_17_cfg_x` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-124` | `pmp.write` | `pmp[17]` | `inputs/PMPChecker/PMPChecker.sv:127` | `I/1` | Generated | `io_check_env_pmp_17_cfg_w` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-125` | `pmp.read` | `pmp[17]` | `inputs/PMPChecker/PMPChecker.sv:128` | `I/1` | Generated | `io_check_env_pmp_17_cfg_r` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-126` | `pmp.base` | `pmp[17]` | `inputs/PMPChecker/PMPChecker.sv:129` | `I/46` | Generated | `io_check_env_pmp_17_addr` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-127` | `pmp.mask` | `pmp[17]` | `inputs/PMPChecker/PMPChecker.sv:130` | `I/48` | Generated | `io_check_env_pmp_17_mask` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-128` | `pmp.lock` | `pmp[18]` | `inputs/PMPChecker/PMPChecker.sv:131` | `I/1` | Generated | `io_check_env_pmp_18_cfg_l` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-129` | `pmp.addr_mode` | `pmp[18]` | `inputs/PMPChecker/PMPChecker.sv:132` | `I/2` | Generated | `io_check_env_pmp_18_cfg_a` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-130` | `pmp.exec` | `pmp[18]` | `inputs/PMPChecker/PMPChecker.sv:133` | `I/1` | Generated | `io_check_env_pmp_18_cfg_x` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-131` | `pmp.write` | `pmp[18]` | `inputs/PMPChecker/PMPChecker.sv:134` | `I/1` | Generated | `io_check_env_pmp_18_cfg_w` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-132` | `pmp.read` | `pmp[18]` | `inputs/PMPChecker/PMPChecker.sv:135` | `I/1` | Generated | `io_check_env_pmp_18_cfg_r` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-133` | `pmp.base` | `pmp[18]` | `inputs/PMPChecker/PMPChecker.sv:136` | `I/46` | Generated | `io_check_env_pmp_18_addr` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-134` | `pmp.mask` | `pmp[18]` | `inputs/PMPChecker/PMPChecker.sv:137` | `I/48` | Generated | `io_check_env_pmp_18_mask` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-135` | `pmp.lock` | `pmp[19]` | `inputs/PMPChecker/PMPChecker.sv:138` | `I/1` | Generated | `io_check_env_pmp_19_cfg_l` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-136` | `pmp.addr_mode` | `pmp[19]` | `inputs/PMPChecker/PMPChecker.sv:139` | `I/2` | Generated | `io_check_env_pmp_19_cfg_a` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-137` | `pmp.exec` | `pmp[19]` | `inputs/PMPChecker/PMPChecker.sv:140` | `I/1` | Generated | `io_check_env_pmp_19_cfg_x` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-138` | `pmp.write` | `pmp[19]` | `inputs/PMPChecker/PMPChecker.sv:141` | `I/1` | Generated | `io_check_env_pmp_19_cfg_w` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-139` | `pmp.read` | `pmp[19]` | `inputs/PMPChecker/PMPChecker.sv:142` | `I/1` | Generated | `io_check_env_pmp_19_cfg_r` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-140` | `pmp.base` | `pmp[19]` | `inputs/PMPChecker/PMPChecker.sv:143` | `I/46` | Generated | `io_check_env_pmp_19_addr` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-141` | `pmp.mask` | `pmp[19]` | `inputs/PMPChecker/PMPChecker.sv:144` | `I/48` | Generated | `io_check_env_pmp_19_mask` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-142` | `pmp.lock` | `pmp[20]` | `inputs/PMPChecker/PMPChecker.sv:145` | `I/1` | Generated | `io_check_env_pmp_20_cfg_l` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-143` | `pmp.addr_mode` | `pmp[20]` | `inputs/PMPChecker/PMPChecker.sv:146` | `I/2` | Generated | `io_check_env_pmp_20_cfg_a` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-144` | `pmp.exec` | `pmp[20]` | `inputs/PMPChecker/PMPChecker.sv:147` | `I/1` | Generated | `io_check_env_pmp_20_cfg_x` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-145` | `pmp.write` | `pmp[20]` | `inputs/PMPChecker/PMPChecker.sv:148` | `I/1` | Generated | `io_check_env_pmp_20_cfg_w` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-146` | `pmp.read` | `pmp[20]` | `inputs/PMPChecker/PMPChecker.sv:149` | `I/1` | Generated | `io_check_env_pmp_20_cfg_r` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-147` | `pmp.base` | `pmp[20]` | `inputs/PMPChecker/PMPChecker.sv:150` | `I/46` | Generated | `io_check_env_pmp_20_addr` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-148` | `pmp.mask` | `pmp[20]` | `inputs/PMPChecker/PMPChecker.sv:151` | `I/48` | Generated | `io_check_env_pmp_20_mask` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-149` | `pmp.lock` | `pmp[21]` | `inputs/PMPChecker/PMPChecker.sv:152` | `I/1` | Generated | `io_check_env_pmp_21_cfg_l` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-150` | `pmp.addr_mode` | `pmp[21]` | `inputs/PMPChecker/PMPChecker.sv:153` | `I/2` | Generated | `io_check_env_pmp_21_cfg_a` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-151` | `pmp.exec` | `pmp[21]` | `inputs/PMPChecker/PMPChecker.sv:154` | `I/1` | Generated | `io_check_env_pmp_21_cfg_x` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-152` | `pmp.write` | `pmp[21]` | `inputs/PMPChecker/PMPChecker.sv:155` | `I/1` | Generated | `io_check_env_pmp_21_cfg_w` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-153` | `pmp.read` | `pmp[21]` | `inputs/PMPChecker/PMPChecker.sv:156` | `I/1` | Generated | `io_check_env_pmp_21_cfg_r` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-154` | `pmp.base` | `pmp[21]` | `inputs/PMPChecker/PMPChecker.sv:157` | `I/46` | Generated | `io_check_env_pmp_21_addr` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-155` | `pmp.mask` | `pmp[21]` | `inputs/PMPChecker/PMPChecker.sv:158` | `I/48` | Generated | `io_check_env_pmp_21_mask` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-156` | `pmp.lock` | `pmp[22]` | `inputs/PMPChecker/PMPChecker.sv:159` | `I/1` | Generated | `io_check_env_pmp_22_cfg_l` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-157` | `pmp.addr_mode` | `pmp[22]` | `inputs/PMPChecker/PMPChecker.sv:160` | `I/2` | Generated | `io_check_env_pmp_22_cfg_a` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-158` | `pmp.exec` | `pmp[22]` | `inputs/PMPChecker/PMPChecker.sv:161` | `I/1` | Generated | `io_check_env_pmp_22_cfg_x` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-159` | `pmp.write` | `pmp[22]` | `inputs/PMPChecker/PMPChecker.sv:162` | `I/1` | Generated | `io_check_env_pmp_22_cfg_w` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-160` | `pmp.read` | `pmp[22]` | `inputs/PMPChecker/PMPChecker.sv:163` | `I/1` | Generated | `io_check_env_pmp_22_cfg_r` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-161` | `pmp.base` | `pmp[22]` | `inputs/PMPChecker/PMPChecker.sv:164` | `I/46` | Generated | `io_check_env_pmp_22_addr` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-162` | `pmp.mask` | `pmp[22]` | `inputs/PMPChecker/PMPChecker.sv:165` | `I/48` | Generated | `io_check_env_pmp_22_mask` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-163` | `pmp.lock` | `pmp[23]` | `inputs/PMPChecker/PMPChecker.sv:166` | `I/1` | Generated | `io_check_env_pmp_23_cfg_l` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-164` | `pmp.addr_mode` | `pmp[23]` | `inputs/PMPChecker/PMPChecker.sv:167` | `I/2` | Generated | `io_check_env_pmp_23_cfg_a` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-165` | `pmp.exec` | `pmp[23]` | `inputs/PMPChecker/PMPChecker.sv:168` | `I/1` | Generated | `io_check_env_pmp_23_cfg_x` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-166` | `pmp.write` | `pmp[23]` | `inputs/PMPChecker/PMPChecker.sv:169` | `I/1` | Generated | `io_check_env_pmp_23_cfg_w` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-167` | `pmp.read` | `pmp[23]` | `inputs/PMPChecker/PMPChecker.sv:170` | `I/1` | Generated | `io_check_env_pmp_23_cfg_r` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-168` | `pmp.base` | `pmp[23]` | `inputs/PMPChecker/PMPChecker.sv:171` | `I/46` | Generated | `io_check_env_pmp_23_addr` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-169` | `pmp.mask` | `pmp[23]` | `inputs/PMPChecker/PMPChecker.sv:172` | `I/48` | Generated | `io_check_env_pmp_23_mask` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-170` | `pmp.lock` | `pmp[24]` | `inputs/PMPChecker/PMPChecker.sv:173` | `I/1` | Generated | `io_check_env_pmp_24_cfg_l` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-171` | `pmp.addr_mode` | `pmp[24]` | `inputs/PMPChecker/PMPChecker.sv:174` | `I/2` | Generated | `io_check_env_pmp_24_cfg_a` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-172` | `pmp.exec` | `pmp[24]` | `inputs/PMPChecker/PMPChecker.sv:175` | `I/1` | Generated | `io_check_env_pmp_24_cfg_x` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-173` | `pmp.write` | `pmp[24]` | `inputs/PMPChecker/PMPChecker.sv:176` | `I/1` | Generated | `io_check_env_pmp_24_cfg_w` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-174` | `pmp.read` | `pmp[24]` | `inputs/PMPChecker/PMPChecker.sv:177` | `I/1` | Generated | `io_check_env_pmp_24_cfg_r` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-175` | `pmp.base` | `pmp[24]` | `inputs/PMPChecker/PMPChecker.sv:178` | `I/46` | Generated | `io_check_env_pmp_24_addr` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-176` | `pmp.mask` | `pmp[24]` | `inputs/PMPChecker/PMPChecker.sv:179` | `I/48` | Generated | `io_check_env_pmp_24_mask` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-177` | `pmp.lock` | `pmp[25]` | `inputs/PMPChecker/PMPChecker.sv:180` | `I/1` | Generated | `io_check_env_pmp_25_cfg_l` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-178` | `pmp.addr_mode` | `pmp[25]` | `inputs/PMPChecker/PMPChecker.sv:181` | `I/2` | Generated | `io_check_env_pmp_25_cfg_a` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-179` | `pmp.exec` | `pmp[25]` | `inputs/PMPChecker/PMPChecker.sv:182` | `I/1` | Generated | `io_check_env_pmp_25_cfg_x` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-180` | `pmp.write` | `pmp[25]` | `inputs/PMPChecker/PMPChecker.sv:183` | `I/1` | Generated | `io_check_env_pmp_25_cfg_w` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-181` | `pmp.read` | `pmp[25]` | `inputs/PMPChecker/PMPChecker.sv:184` | `I/1` | Generated | `io_check_env_pmp_25_cfg_r` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-182` | `pmp.base` | `pmp[25]` | `inputs/PMPChecker/PMPChecker.sv:185` | `I/46` | Generated | `io_check_env_pmp_25_addr` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-183` | `pmp.mask` | `pmp[25]` | `inputs/PMPChecker/PMPChecker.sv:186` | `I/48` | Generated | `io_check_env_pmp_25_mask` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-184` | `pmp.lock` | `pmp[26]` | `inputs/PMPChecker/PMPChecker.sv:187` | `I/1` | Generated | `io_check_env_pmp_26_cfg_l` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-185` | `pmp.addr_mode` | `pmp[26]` | `inputs/PMPChecker/PMPChecker.sv:188` | `I/2` | Generated | `io_check_env_pmp_26_cfg_a` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-186` | `pmp.exec` | `pmp[26]` | `inputs/PMPChecker/PMPChecker.sv:189` | `I/1` | Generated | `io_check_env_pmp_26_cfg_x` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-187` | `pmp.write` | `pmp[26]` | `inputs/PMPChecker/PMPChecker.sv:190` | `I/1` | Generated | `io_check_env_pmp_26_cfg_w` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-188` | `pmp.read` | `pmp[26]` | `inputs/PMPChecker/PMPChecker.sv:191` | `I/1` | Generated | `io_check_env_pmp_26_cfg_r` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-189` | `pmp.base` | `pmp[26]` | `inputs/PMPChecker/PMPChecker.sv:192` | `I/46` | Generated | `io_check_env_pmp_26_addr` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-190` | `pmp.mask` | `pmp[26]` | `inputs/PMPChecker/PMPChecker.sv:193` | `I/48` | Generated | `io_check_env_pmp_26_mask` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-191` | `pmp.lock` | `pmp[27]` | `inputs/PMPChecker/PMPChecker.sv:194` | `I/1` | Generated | `io_check_env_pmp_27_cfg_l` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-192` | `pmp.addr_mode` | `pmp[27]` | `inputs/PMPChecker/PMPChecker.sv:195` | `I/2` | Generated | `io_check_env_pmp_27_cfg_a` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-193` | `pmp.exec` | `pmp[27]` | `inputs/PMPChecker/PMPChecker.sv:196` | `I/1` | Generated | `io_check_env_pmp_27_cfg_x` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-194` | `pmp.write` | `pmp[27]` | `inputs/PMPChecker/PMPChecker.sv:197` | `I/1` | Generated | `io_check_env_pmp_27_cfg_w` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-195` | `pmp.read` | `pmp[27]` | `inputs/PMPChecker/PMPChecker.sv:198` | `I/1` | Generated | `io_check_env_pmp_27_cfg_r` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-196` | `pmp.base` | `pmp[27]` | `inputs/PMPChecker/PMPChecker.sv:199` | `I/46` | Generated | `io_check_env_pmp_27_addr` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-197` | `pmp.mask` | `pmp[27]` | `inputs/PMPChecker/PMPChecker.sv:200` | `I/48` | Generated | `io_check_env_pmp_27_mask` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-198` | `pmp.lock` | `pmp[28]` | `inputs/PMPChecker/PMPChecker.sv:201` | `I/1` | Generated | `io_check_env_pmp_28_cfg_l` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-199` | `pmp.addr_mode` | `pmp[28]` | `inputs/PMPChecker/PMPChecker.sv:202` | `I/2` | Generated | `io_check_env_pmp_28_cfg_a` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-200` | `pmp.exec` | `pmp[28]` | `inputs/PMPChecker/PMPChecker.sv:203` | `I/1` | Generated | `io_check_env_pmp_28_cfg_x` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-201` | `pmp.write` | `pmp[28]` | `inputs/PMPChecker/PMPChecker.sv:204` | `I/1` | Generated | `io_check_env_pmp_28_cfg_w` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-202` | `pmp.read` | `pmp[28]` | `inputs/PMPChecker/PMPChecker.sv:205` | `I/1` | Generated | `io_check_env_pmp_28_cfg_r` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-203` | `pmp.base` | `pmp[28]` | `inputs/PMPChecker/PMPChecker.sv:206` | `I/46` | Generated | `io_check_env_pmp_28_addr` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-204` | `pmp.mask` | `pmp[28]` | `inputs/PMPChecker/PMPChecker.sv:207` | `I/48` | Generated | `io_check_env_pmp_28_mask` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-205` | `pmp.lock` | `pmp[29]` | `inputs/PMPChecker/PMPChecker.sv:208` | `I/1` | Generated | `io_check_env_pmp_29_cfg_l` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-206` | `pmp.addr_mode` | `pmp[29]` | `inputs/PMPChecker/PMPChecker.sv:209` | `I/2` | Generated | `io_check_env_pmp_29_cfg_a` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-207` | `pmp.exec` | `pmp[29]` | `inputs/PMPChecker/PMPChecker.sv:210` | `I/1` | Generated | `io_check_env_pmp_29_cfg_x` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-208` | `pmp.write` | `pmp[29]` | `inputs/PMPChecker/PMPChecker.sv:211` | `I/1` | Generated | `io_check_env_pmp_29_cfg_w` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-209` | `pmp.read` | `pmp[29]` | `inputs/PMPChecker/PMPChecker.sv:212` | `I/1` | Generated | `io_check_env_pmp_29_cfg_r` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-210` | `pmp.base` | `pmp[29]` | `inputs/PMPChecker/PMPChecker.sv:213` | `I/46` | Generated | `io_check_env_pmp_29_addr` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-211` | `pmp.mask` | `pmp[29]` | `inputs/PMPChecker/PMPChecker.sv:214` | `I/48` | Generated | `io_check_env_pmp_29_mask` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-212` | `pmp.lock` | `pmp[30]` | `inputs/PMPChecker/PMPChecker.sv:215` | `I/1` | Generated | `io_check_env_pmp_30_cfg_l` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-213` | `pmp.addr_mode` | `pmp[30]` | `inputs/PMPChecker/PMPChecker.sv:216` | `I/2` | Generated | `io_check_env_pmp_30_cfg_a` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-214` | `pmp.exec` | `pmp[30]` | `inputs/PMPChecker/PMPChecker.sv:217` | `I/1` | Generated | `io_check_env_pmp_30_cfg_x` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-215` | `pmp.write` | `pmp[30]` | `inputs/PMPChecker/PMPChecker.sv:218` | `I/1` | Generated | `io_check_env_pmp_30_cfg_w` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-216` | `pmp.read` | `pmp[30]` | `inputs/PMPChecker/PMPChecker.sv:219` | `I/1` | Generated | `io_check_env_pmp_30_cfg_r` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-217` | `pmp.base` | `pmp[30]` | `inputs/PMPChecker/PMPChecker.sv:220` | `I/46` | Generated | `io_check_env_pmp_30_addr` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-218` | `pmp.mask` | `pmp[30]` | `inputs/PMPChecker/PMPChecker.sv:221` | `I/48` | Generated | `io_check_env_pmp_30_mask` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-219` | `pmp.lock` | `pmp[31]` | `inputs/PMPChecker/PMPChecker.sv:222` | `I/1` | Generated | `io_check_env_pmp_31_cfg_l` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-220` | `pmp.addr_mode` | `pmp[31]` | `inputs/PMPChecker/PMPChecker.sv:223` | `I/2` | Generated | `io_check_env_pmp_31_cfg_a` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-221` | `pmp.exec` | `pmp[31]` | `inputs/PMPChecker/PMPChecker.sv:224` | `I/1` | Generated | `io_check_env_pmp_31_cfg_x` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-222` | `pmp.write` | `pmp[31]` | `inputs/PMPChecker/PMPChecker.sv:225` | `I/1` | Generated | `io_check_env_pmp_31_cfg_w` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-223` | `pmp.read` | `pmp[31]` | `inputs/PMPChecker/PMPChecker.sv:226` | `I/1` | Generated | `io_check_env_pmp_31_cfg_r` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-224` | `pmp.base` | `pmp[31]` | `inputs/PMPChecker/PMPChecker.sv:227` | `I/46` | Generated | `io_check_env_pmp_31_addr` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-225` | `pmp.mask` | `pmp[31]` | `inputs/PMPChecker/PMPChecker.sv:228` | `I/48` | Generated | `io_check_env_pmp_31_mask` | PMP 配置，无握手 | `E-RTL-PORTS` |
| `IO-226` | `pma.cacheable` | `pma[0]` | `inputs/PMPChecker/PMPChecker.sv:229` | `I/1` | Generated | `io_check_env_pma_0_cfg_c` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-227` | `pma.atomic` | `pma[0]` | `inputs/PMPChecker/PMPChecker.sv:230` | `I/1` | Generated | `io_check_env_pma_0_cfg_atomic` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-228` | `pma.addr_mode` | `pma[0]` | `inputs/PMPChecker/PMPChecker.sv:231` | `I/2` | Generated | `io_check_env_pma_0_cfg_a` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-229` | `pma.exec` | `pma[0]` | `inputs/PMPChecker/PMPChecker.sv:232` | `I/1` | Generated | `io_check_env_pma_0_cfg_x` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-230` | `pma.write` | `pma[0]` | `inputs/PMPChecker/PMPChecker.sv:233` | `I/1` | Generated | `io_check_env_pma_0_cfg_w` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-231` | `pma.read` | `pma[0]` | `inputs/PMPChecker/PMPChecker.sv:234` | `I/1` | Generated | `io_check_env_pma_0_cfg_r` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-232` | `pma.base` | `pma[0]` | `inputs/PMPChecker/PMPChecker.sv:235` | `I/46` | Generated | `io_check_env_pma_0_addr` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-233` | `pma.mask` | `pma[0]` | `inputs/PMPChecker/PMPChecker.sv:236` | `I/48` | Generated | `io_check_env_pma_0_mask` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-234` | `pma.cacheable` | `pma[1]` | `inputs/PMPChecker/PMPChecker.sv:237` | `I/1` | Generated | `io_check_env_pma_1_cfg_c` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-235` | `pma.atomic` | `pma[1]` | `inputs/PMPChecker/PMPChecker.sv:238` | `I/1` | Generated | `io_check_env_pma_1_cfg_atomic` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-236` | `pma.addr_mode` | `pma[1]` | `inputs/PMPChecker/PMPChecker.sv:239` | `I/2` | Generated | `io_check_env_pma_1_cfg_a` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-237` | `pma.exec` | `pma[1]` | `inputs/PMPChecker/PMPChecker.sv:240` | `I/1` | Generated | `io_check_env_pma_1_cfg_x` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-238` | `pma.write` | `pma[1]` | `inputs/PMPChecker/PMPChecker.sv:241` | `I/1` | Generated | `io_check_env_pma_1_cfg_w` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-239` | `pma.read` | `pma[1]` | `inputs/PMPChecker/PMPChecker.sv:242` | `I/1` | Generated | `io_check_env_pma_1_cfg_r` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-240` | `pma.base` | `pma[1]` | `inputs/PMPChecker/PMPChecker.sv:243` | `I/46` | Generated | `io_check_env_pma_1_addr` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-241` | `pma.mask` | `pma[1]` | `inputs/PMPChecker/PMPChecker.sv:244` | `I/48` | Generated | `io_check_env_pma_1_mask` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-242` | `pma.cacheable` | `pma[2]` | `inputs/PMPChecker/PMPChecker.sv:245` | `I/1` | Generated | `io_check_env_pma_2_cfg_c` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-243` | `pma.atomic` | `pma[2]` | `inputs/PMPChecker/PMPChecker.sv:246` | `I/1` | Generated | `io_check_env_pma_2_cfg_atomic` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-244` | `pma.addr_mode` | `pma[2]` | `inputs/PMPChecker/PMPChecker.sv:247` | `I/2` | Generated | `io_check_env_pma_2_cfg_a` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-245` | `pma.exec` | `pma[2]` | `inputs/PMPChecker/PMPChecker.sv:248` | `I/1` | Generated | `io_check_env_pma_2_cfg_x` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-246` | `pma.write` | `pma[2]` | `inputs/PMPChecker/PMPChecker.sv:249` | `I/1` | Generated | `io_check_env_pma_2_cfg_w` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-247` | `pma.read` | `pma[2]` | `inputs/PMPChecker/PMPChecker.sv:250` | `I/1` | Generated | `io_check_env_pma_2_cfg_r` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-248` | `pma.base` | `pma[2]` | `inputs/PMPChecker/PMPChecker.sv:251` | `I/46` | Generated | `io_check_env_pma_2_addr` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-249` | `pma.mask` | `pma[2]` | `inputs/PMPChecker/PMPChecker.sv:252` | `I/48` | Generated | `io_check_env_pma_2_mask` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-250` | `pma.cacheable` | `pma[3]` | `inputs/PMPChecker/PMPChecker.sv:253` | `I/1` | Generated | `io_check_env_pma_3_cfg_c` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-251` | `pma.atomic` | `pma[3]` | `inputs/PMPChecker/PMPChecker.sv:254` | `I/1` | Generated | `io_check_env_pma_3_cfg_atomic` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-252` | `pma.addr_mode` | `pma[3]` | `inputs/PMPChecker/PMPChecker.sv:255` | `I/2` | Generated | `io_check_env_pma_3_cfg_a` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-253` | `pma.exec` | `pma[3]` | `inputs/PMPChecker/PMPChecker.sv:256` | `I/1` | Generated | `io_check_env_pma_3_cfg_x` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-254` | `pma.write` | `pma[3]` | `inputs/PMPChecker/PMPChecker.sv:257` | `I/1` | Generated | `io_check_env_pma_3_cfg_w` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-255` | `pma.read` | `pma[3]` | `inputs/PMPChecker/PMPChecker.sv:258` | `I/1` | Generated | `io_check_env_pma_3_cfg_r` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-256` | `pma.base` | `pma[3]` | `inputs/PMPChecker/PMPChecker.sv:259` | `I/46` | Generated | `io_check_env_pma_3_addr` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-257` | `pma.mask` | `pma[3]` | `inputs/PMPChecker/PMPChecker.sv:260` | `I/48` | Generated | `io_check_env_pma_3_mask` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-258` | `pma.cacheable` | `pma[4]` | `inputs/PMPChecker/PMPChecker.sv:261` | `I/1` | Generated | `io_check_env_pma_4_cfg_c` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-259` | `pma.atomic` | `pma[4]` | `inputs/PMPChecker/PMPChecker.sv:262` | `I/1` | Generated | `io_check_env_pma_4_cfg_atomic` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-260` | `pma.addr_mode` | `pma[4]` | `inputs/PMPChecker/PMPChecker.sv:263` | `I/2` | Generated | `io_check_env_pma_4_cfg_a` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-261` | `pma.exec` | `pma[4]` | `inputs/PMPChecker/PMPChecker.sv:264` | `I/1` | Generated | `io_check_env_pma_4_cfg_x` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-262` | `pma.write` | `pma[4]` | `inputs/PMPChecker/PMPChecker.sv:265` | `I/1` | Generated | `io_check_env_pma_4_cfg_w` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-263` | `pma.read` | `pma[4]` | `inputs/PMPChecker/PMPChecker.sv:266` | `I/1` | Generated | `io_check_env_pma_4_cfg_r` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-264` | `pma.base` | `pma[4]` | `inputs/PMPChecker/PMPChecker.sv:267` | `I/46` | Generated | `io_check_env_pma_4_addr` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-265` | `pma.mask` | `pma[4]` | `inputs/PMPChecker/PMPChecker.sv:268` | `I/48` | Generated | `io_check_env_pma_4_mask` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-266` | `pma.cacheable` | `pma[5]` | `inputs/PMPChecker/PMPChecker.sv:269` | `I/1` | Generated | `io_check_env_pma_5_cfg_c` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-267` | `pma.atomic` | `pma[5]` | `inputs/PMPChecker/PMPChecker.sv:270` | `I/1` | Generated | `io_check_env_pma_5_cfg_atomic` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-268` | `pma.addr_mode` | `pma[5]` | `inputs/PMPChecker/PMPChecker.sv:271` | `I/2` | Generated | `io_check_env_pma_5_cfg_a` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-269` | `pma.exec` | `pma[5]` | `inputs/PMPChecker/PMPChecker.sv:272` | `I/1` | Generated | `io_check_env_pma_5_cfg_x` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-270` | `pma.write` | `pma[5]` | `inputs/PMPChecker/PMPChecker.sv:273` | `I/1` | Generated | `io_check_env_pma_5_cfg_w` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-271` | `pma.read` | `pma[5]` | `inputs/PMPChecker/PMPChecker.sv:274` | `I/1` | Generated | `io_check_env_pma_5_cfg_r` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-272` | `pma.base` | `pma[5]` | `inputs/PMPChecker/PMPChecker.sv:275` | `I/46` | Generated | `io_check_env_pma_5_addr` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-273` | `pma.mask` | `pma[5]` | `inputs/PMPChecker/PMPChecker.sv:276` | `I/48` | Generated | `io_check_env_pma_5_mask` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-274` | `pma.cacheable` | `pma[6]` | `inputs/PMPChecker/PMPChecker.sv:277` | `I/1` | Generated | `io_check_env_pma_6_cfg_c` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-275` | `pma.atomic` | `pma[6]` | `inputs/PMPChecker/PMPChecker.sv:278` | `I/1` | Generated | `io_check_env_pma_6_cfg_atomic` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-276` | `pma.addr_mode` | `pma[6]` | `inputs/PMPChecker/PMPChecker.sv:279` | `I/2` | Generated | `io_check_env_pma_6_cfg_a` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-277` | `pma.exec` | `pma[6]` | `inputs/PMPChecker/PMPChecker.sv:280` | `I/1` | Generated | `io_check_env_pma_6_cfg_x` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-278` | `pma.write` | `pma[6]` | `inputs/PMPChecker/PMPChecker.sv:281` | `I/1` | Generated | `io_check_env_pma_6_cfg_w` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-279` | `pma.read` | `pma[6]` | `inputs/PMPChecker/PMPChecker.sv:282` | `I/1` | Generated | `io_check_env_pma_6_cfg_r` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-280` | `pma.base` | `pma[6]` | `inputs/PMPChecker/PMPChecker.sv:283` | `I/46` | Generated | `io_check_env_pma_6_addr` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-281` | `pma.mask` | `pma[6]` | `inputs/PMPChecker/PMPChecker.sv:284` | `I/48` | Generated | `io_check_env_pma_6_mask` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-282` | `pma.cacheable` | `pma[7]` | `inputs/PMPChecker/PMPChecker.sv:285` | `I/1` | Generated | `io_check_env_pma_7_cfg_c` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-283` | `pma.atomic` | `pma[7]` | `inputs/PMPChecker/PMPChecker.sv:286` | `I/1` | Generated | `io_check_env_pma_7_cfg_atomic` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-284` | `pma.addr_mode` | `pma[7]` | `inputs/PMPChecker/PMPChecker.sv:287` | `I/2` | Generated | `io_check_env_pma_7_cfg_a` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-285` | `pma.exec` | `pma[7]` | `inputs/PMPChecker/PMPChecker.sv:288` | `I/1` | Generated | `io_check_env_pma_7_cfg_x` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-286` | `pma.write` | `pma[7]` | `inputs/PMPChecker/PMPChecker.sv:289` | `I/1` | Generated | `io_check_env_pma_7_cfg_w` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-287` | `pma.read` | `pma[7]` | `inputs/PMPChecker/PMPChecker.sv:290` | `I/1` | Generated | `io_check_env_pma_7_cfg_r` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-288` | `pma.base` | `pma[7]` | `inputs/PMPChecker/PMPChecker.sv:291` | `I/46` | Generated | `io_check_env_pma_7_addr` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-289` | `pma.mask` | `pma[7]` | `inputs/PMPChecker/PMPChecker.sv:292` | `I/48` | Generated | `io_check_env_pma_7_mask` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-290` | `pma.cacheable` | `pma[8]` | `inputs/PMPChecker/PMPChecker.sv:293` | `I/1` | Generated | `io_check_env_pma_8_cfg_c` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-291` | `pma.atomic` | `pma[8]` | `inputs/PMPChecker/PMPChecker.sv:294` | `I/1` | Generated | `io_check_env_pma_8_cfg_atomic` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-292` | `pma.addr_mode` | `pma[8]` | `inputs/PMPChecker/PMPChecker.sv:295` | `I/2` | Generated | `io_check_env_pma_8_cfg_a` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-293` | `pma.exec` | `pma[8]` | `inputs/PMPChecker/PMPChecker.sv:296` | `I/1` | Generated | `io_check_env_pma_8_cfg_x` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-294` | `pma.write` | `pma[8]` | `inputs/PMPChecker/PMPChecker.sv:297` | `I/1` | Generated | `io_check_env_pma_8_cfg_w` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-295` | `pma.read` | `pma[8]` | `inputs/PMPChecker/PMPChecker.sv:298` | `I/1` | Generated | `io_check_env_pma_8_cfg_r` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-296` | `pma.base` | `pma[8]` | `inputs/PMPChecker/PMPChecker.sv:299` | `I/46` | Generated | `io_check_env_pma_8_addr` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-297` | `pma.mask` | `pma[8]` | `inputs/PMPChecker/PMPChecker.sv:300` | `I/48` | Generated | `io_check_env_pma_8_mask` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-298` | `pma.cacheable` | `pma[9]` | `inputs/PMPChecker/PMPChecker.sv:301` | `I/1` | Generated | `io_check_env_pma_9_cfg_c` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-299` | `pma.atomic` | `pma[9]` | `inputs/PMPChecker/PMPChecker.sv:302` | `I/1` | Generated | `io_check_env_pma_9_cfg_atomic` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-300` | `pma.addr_mode` | `pma[9]` | `inputs/PMPChecker/PMPChecker.sv:303` | `I/2` | Generated | `io_check_env_pma_9_cfg_a` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-301` | `pma.exec` | `pma[9]` | `inputs/PMPChecker/PMPChecker.sv:304` | `I/1` | Generated | `io_check_env_pma_9_cfg_x` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-302` | `pma.write` | `pma[9]` | `inputs/PMPChecker/PMPChecker.sv:305` | `I/1` | Generated | `io_check_env_pma_9_cfg_w` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-303` | `pma.read` | `pma[9]` | `inputs/PMPChecker/PMPChecker.sv:306` | `I/1` | Generated | `io_check_env_pma_9_cfg_r` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-304` | `pma.base` | `pma[9]` | `inputs/PMPChecker/PMPChecker.sv:307` | `I/46` | Generated | `io_check_env_pma_9_addr` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-305` | `pma.mask` | `pma[9]` | `inputs/PMPChecker/PMPChecker.sv:308` | `I/48` | Generated | `io_check_env_pma_9_mask` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-306` | `pma.cacheable` | `pma[10]` | `inputs/PMPChecker/PMPChecker.sv:309` | `I/1` | Generated | `io_check_env_pma_10_cfg_c` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-307` | `pma.atomic` | `pma[10]` | `inputs/PMPChecker/PMPChecker.sv:310` | `I/1` | Generated | `io_check_env_pma_10_cfg_atomic` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-308` | `pma.addr_mode` | `pma[10]` | `inputs/PMPChecker/PMPChecker.sv:311` | `I/2` | Generated | `io_check_env_pma_10_cfg_a` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-309` | `pma.exec` | `pma[10]` | `inputs/PMPChecker/PMPChecker.sv:312` | `I/1` | Generated | `io_check_env_pma_10_cfg_x` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-310` | `pma.write` | `pma[10]` | `inputs/PMPChecker/PMPChecker.sv:313` | `I/1` | Generated | `io_check_env_pma_10_cfg_w` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-311` | `pma.read` | `pma[10]` | `inputs/PMPChecker/PMPChecker.sv:314` | `I/1` | Generated | `io_check_env_pma_10_cfg_r` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-312` | `pma.base` | `pma[10]` | `inputs/PMPChecker/PMPChecker.sv:315` | `I/46` | Generated | `io_check_env_pma_10_addr` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-313` | `pma.mask` | `pma[10]` | `inputs/PMPChecker/PMPChecker.sv:316` | `I/48` | Generated | `io_check_env_pma_10_mask` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-314` | `pma.cacheable` | `pma[11]` | `inputs/PMPChecker/PMPChecker.sv:317` | `I/1` | Generated | `io_check_env_pma_11_cfg_c` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-315` | `pma.atomic` | `pma[11]` | `inputs/PMPChecker/PMPChecker.sv:318` | `I/1` | Generated | `io_check_env_pma_11_cfg_atomic` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-316` | `pma.addr_mode` | `pma[11]` | `inputs/PMPChecker/PMPChecker.sv:319` | `I/2` | Generated | `io_check_env_pma_11_cfg_a` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-317` | `pma.exec` | `pma[11]` | `inputs/PMPChecker/PMPChecker.sv:320` | `I/1` | Generated | `io_check_env_pma_11_cfg_x` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-318` | `pma.write` | `pma[11]` | `inputs/PMPChecker/PMPChecker.sv:321` | `I/1` | Generated | `io_check_env_pma_11_cfg_w` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-319` | `pma.read` | `pma[11]` | `inputs/PMPChecker/PMPChecker.sv:322` | `I/1` | Generated | `io_check_env_pma_11_cfg_r` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-320` | `pma.base` | `pma[11]` | `inputs/PMPChecker/PMPChecker.sv:323` | `I/46` | Generated | `io_check_env_pma_11_addr` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-321` | `pma.mask` | `pma[11]` | `inputs/PMPChecker/PMPChecker.sv:324` | `I/48` | Generated | `io_check_env_pma_11_mask` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-322` | `pma.cacheable` | `pma[12]` | `inputs/PMPChecker/PMPChecker.sv:325` | `I/1` | Generated | `io_check_env_pma_12_cfg_c` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-323` | `pma.atomic` | `pma[12]` | `inputs/PMPChecker/PMPChecker.sv:326` | `I/1` | Generated | `io_check_env_pma_12_cfg_atomic` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-324` | `pma.addr_mode` | `pma[12]` | `inputs/PMPChecker/PMPChecker.sv:327` | `I/2` | Generated | `io_check_env_pma_12_cfg_a` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-325` | `pma.exec` | `pma[12]` | `inputs/PMPChecker/PMPChecker.sv:328` | `I/1` | Generated | `io_check_env_pma_12_cfg_x` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-326` | `pma.write` | `pma[12]` | `inputs/PMPChecker/PMPChecker.sv:329` | `I/1` | Generated | `io_check_env_pma_12_cfg_w` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-327` | `pma.read` | `pma[12]` | `inputs/PMPChecker/PMPChecker.sv:330` | `I/1` | Generated | `io_check_env_pma_12_cfg_r` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-328` | `pma.base` | `pma[12]` | `inputs/PMPChecker/PMPChecker.sv:331` | `I/46` | Generated | `io_check_env_pma_12_addr` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-329` | `pma.mask` | `pma[12]` | `inputs/PMPChecker/PMPChecker.sv:332` | `I/48` | Generated | `io_check_env_pma_12_mask` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-330` | `pma.cacheable` | `pma[13]` | `inputs/PMPChecker/PMPChecker.sv:333` | `I/1` | Generated | `io_check_env_pma_13_cfg_c` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-331` | `pma.atomic` | `pma[13]` | `inputs/PMPChecker/PMPChecker.sv:334` | `I/1` | Generated | `io_check_env_pma_13_cfg_atomic` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-332` | `pma.addr_mode` | `pma[13]` | `inputs/PMPChecker/PMPChecker.sv:335` | `I/2` | Generated | `io_check_env_pma_13_cfg_a` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-333` | `pma.exec` | `pma[13]` | `inputs/PMPChecker/PMPChecker.sv:336` | `I/1` | Generated | `io_check_env_pma_13_cfg_x` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-334` | `pma.write` | `pma[13]` | `inputs/PMPChecker/PMPChecker.sv:337` | `I/1` | Generated | `io_check_env_pma_13_cfg_w` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-335` | `pma.read` | `pma[13]` | `inputs/PMPChecker/PMPChecker.sv:338` | `I/1` | Generated | `io_check_env_pma_13_cfg_r` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-336` | `pma.base` | `pma[13]` | `inputs/PMPChecker/PMPChecker.sv:339` | `I/46` | Generated | `io_check_env_pma_13_addr` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-337` | `pma.mask` | `pma[13]` | `inputs/PMPChecker/PMPChecker.sv:340` | `I/48` | Generated | `io_check_env_pma_13_mask` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-338` | `pma.cacheable` | `pma[14]` | `inputs/PMPChecker/PMPChecker.sv:341` | `I/1` | Generated | `io_check_env_pma_14_cfg_c` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-339` | `pma.atomic` | `pma[14]` | `inputs/PMPChecker/PMPChecker.sv:342` | `I/1` | Generated | `io_check_env_pma_14_cfg_atomic` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-340` | `pma.addr_mode` | `pma[14]` | `inputs/PMPChecker/PMPChecker.sv:343` | `I/2` | Generated | `io_check_env_pma_14_cfg_a` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-341` | `pma.exec` | `pma[14]` | `inputs/PMPChecker/PMPChecker.sv:344` | `I/1` | Generated | `io_check_env_pma_14_cfg_x` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-342` | `pma.write` | `pma[14]` | `inputs/PMPChecker/PMPChecker.sv:345` | `I/1` | Generated | `io_check_env_pma_14_cfg_w` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-343` | `pma.read` | `pma[14]` | `inputs/PMPChecker/PMPChecker.sv:346` | `I/1` | Generated | `io_check_env_pma_14_cfg_r` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-344` | `pma.base` | `pma[14]` | `inputs/PMPChecker/PMPChecker.sv:347` | `I/46` | Generated | `io_check_env_pma_14_addr` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-345` | `pma.mask` | `pma[14]` | `inputs/PMPChecker/PMPChecker.sv:348` | `I/48` | Generated | `io_check_env_pma_14_mask` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-346` | `pma.cacheable` | `pma[15]` | `inputs/PMPChecker/PMPChecker.sv:349` | `I/1` | Generated | `io_check_env_pma_15_cfg_c` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-347` | `pma.atomic` | `pma[15]` | `inputs/PMPChecker/PMPChecker.sv:350` | `I/1` | Generated | `io_check_env_pma_15_cfg_atomic` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-348` | `pma.addr_mode` | `pma[15]` | `inputs/PMPChecker/PMPChecker.sv:351` | `I/2` | Generated | `io_check_env_pma_15_cfg_a` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-349` | `pma.exec` | `pma[15]` | `inputs/PMPChecker/PMPChecker.sv:352` | `I/1` | Generated | `io_check_env_pma_15_cfg_x` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-350` | `pma.write` | `pma[15]` | `inputs/PMPChecker/PMPChecker.sv:353` | `I/1` | Generated | `io_check_env_pma_15_cfg_w` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-351` | `pma.read` | `pma[15]` | `inputs/PMPChecker/PMPChecker.sv:354` | `I/1` | Generated | `io_check_env_pma_15_cfg_r` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-352` | `pma.base` | `pma[15]` | `inputs/PMPChecker/PMPChecker.sv:355` | `I/46` | Generated | `io_check_env_pma_15_addr` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-353` | `pma.mask` | `pma[15]` | `inputs/PMPChecker/PMPChecker.sv:356` | `I/48` | Generated | `io_check_env_pma_15_mask` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-354` | `pma.cacheable` | `pma[16]` | `inputs/PMPChecker/PMPChecker.sv:357` | `I/1` | Generated | `io_check_env_pma_16_cfg_c` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-355` | `pma.atomic` | `pma[16]` | `inputs/PMPChecker/PMPChecker.sv:358` | `I/1` | Generated | `io_check_env_pma_16_cfg_atomic` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-356` | `pma.addr_mode` | `pma[16]` | `inputs/PMPChecker/PMPChecker.sv:359` | `I/2` | Generated | `io_check_env_pma_16_cfg_a` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-357` | `pma.exec` | `pma[16]` | `inputs/PMPChecker/PMPChecker.sv:360` | `I/1` | Generated | `io_check_env_pma_16_cfg_x` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-358` | `pma.write` | `pma[16]` | `inputs/PMPChecker/PMPChecker.sv:361` | `I/1` | Generated | `io_check_env_pma_16_cfg_w` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-359` | `pma.read` | `pma[16]` | `inputs/PMPChecker/PMPChecker.sv:362` | `I/1` | Generated | `io_check_env_pma_16_cfg_r` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-360` | `pma.base` | `pma[16]` | `inputs/PMPChecker/PMPChecker.sv:363` | `I/46` | Generated | `io_check_env_pma_16_addr` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-361` | `pma.mask` | `pma[16]` | `inputs/PMPChecker/PMPChecker.sv:364` | `I/48` | Generated | `io_check_env_pma_16_mask` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-362` | `pma.cacheable` | `pma[17]` | `inputs/PMPChecker/PMPChecker.sv:365` | `I/1` | Generated | `io_check_env_pma_17_cfg_c` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-363` | `pma.atomic` | `pma[17]` | `inputs/PMPChecker/PMPChecker.sv:366` | `I/1` | Generated | `io_check_env_pma_17_cfg_atomic` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-364` | `pma.addr_mode` | `pma[17]` | `inputs/PMPChecker/PMPChecker.sv:367` | `I/2` | Generated | `io_check_env_pma_17_cfg_a` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-365` | `pma.exec` | `pma[17]` | `inputs/PMPChecker/PMPChecker.sv:368` | `I/1` | Generated | `io_check_env_pma_17_cfg_x` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-366` | `pma.write` | `pma[17]` | `inputs/PMPChecker/PMPChecker.sv:369` | `I/1` | Generated | `io_check_env_pma_17_cfg_w` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-367` | `pma.read` | `pma[17]` | `inputs/PMPChecker/PMPChecker.sv:370` | `I/1` | Generated | `io_check_env_pma_17_cfg_r` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-368` | `pma.base` | `pma[17]` | `inputs/PMPChecker/PMPChecker.sv:371` | `I/46` | Generated | `io_check_env_pma_17_addr` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-369` | `pma.mask` | `pma[17]` | `inputs/PMPChecker/PMPChecker.sv:372` | `I/48` | Generated | `io_check_env_pma_17_mask` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-370` | `pma.cacheable` | `pma[18]` | `inputs/PMPChecker/PMPChecker.sv:373` | `I/1` | Generated | `io_check_env_pma_18_cfg_c` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-371` | `pma.atomic` | `pma[18]` | `inputs/PMPChecker/PMPChecker.sv:374` | `I/1` | Generated | `io_check_env_pma_18_cfg_atomic` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-372` | `pma.addr_mode` | `pma[18]` | `inputs/PMPChecker/PMPChecker.sv:375` | `I/2` | Generated | `io_check_env_pma_18_cfg_a` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-373` | `pma.exec` | `pma[18]` | `inputs/PMPChecker/PMPChecker.sv:376` | `I/1` | Generated | `io_check_env_pma_18_cfg_x` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-374` | `pma.write` | `pma[18]` | `inputs/PMPChecker/PMPChecker.sv:377` | `I/1` | Generated | `io_check_env_pma_18_cfg_w` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-375` | `pma.read` | `pma[18]` | `inputs/PMPChecker/PMPChecker.sv:378` | `I/1` | Generated | `io_check_env_pma_18_cfg_r` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-376` | `pma.base` | `pma[18]` | `inputs/PMPChecker/PMPChecker.sv:379` | `I/46` | Generated | `io_check_env_pma_18_addr` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-377` | `pma.mask` | `pma[18]` | `inputs/PMPChecker/PMPChecker.sv:380` | `I/48` | Generated | `io_check_env_pma_18_mask` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-378` | `pma.cacheable` | `pma[19]` | `inputs/PMPChecker/PMPChecker.sv:381` | `I/1` | Generated | `io_check_env_pma_19_cfg_c` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-379` | `pma.atomic` | `pma[19]` | `inputs/PMPChecker/PMPChecker.sv:382` | `I/1` | Generated | `io_check_env_pma_19_cfg_atomic` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-380` | `pma.addr_mode` | `pma[19]` | `inputs/PMPChecker/PMPChecker.sv:383` | `I/2` | Generated | `io_check_env_pma_19_cfg_a` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-381` | `pma.exec` | `pma[19]` | `inputs/PMPChecker/PMPChecker.sv:384` | `I/1` | Generated | `io_check_env_pma_19_cfg_x` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-382` | `pma.write` | `pma[19]` | `inputs/PMPChecker/PMPChecker.sv:385` | `I/1` | Generated | `io_check_env_pma_19_cfg_w` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-383` | `pma.read` | `pma[19]` | `inputs/PMPChecker/PMPChecker.sv:386` | `I/1` | Generated | `io_check_env_pma_19_cfg_r` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-384` | `pma.base` | `pma[19]` | `inputs/PMPChecker/PMPChecker.sv:387` | `I/46` | Generated | `io_check_env_pma_19_addr` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-385` | `pma.mask` | `pma[19]` | `inputs/PMPChecker/PMPChecker.sv:388` | `I/48` | Generated | `io_check_env_pma_19_mask` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-386` | `pma.cacheable` | `pma[20]` | `inputs/PMPChecker/PMPChecker.sv:389` | `I/1` | Generated | `io_check_env_pma_20_cfg_c` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-387` | `pma.atomic` | `pma[20]` | `inputs/PMPChecker/PMPChecker.sv:390` | `I/1` | Generated | `io_check_env_pma_20_cfg_atomic` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-388` | `pma.addr_mode` | `pma[20]` | `inputs/PMPChecker/PMPChecker.sv:391` | `I/2` | Generated | `io_check_env_pma_20_cfg_a` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-389` | `pma.exec` | `pma[20]` | `inputs/PMPChecker/PMPChecker.sv:392` | `I/1` | Generated | `io_check_env_pma_20_cfg_x` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-390` | `pma.write` | `pma[20]` | `inputs/PMPChecker/PMPChecker.sv:393` | `I/1` | Generated | `io_check_env_pma_20_cfg_w` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-391` | `pma.read` | `pma[20]` | `inputs/PMPChecker/PMPChecker.sv:394` | `I/1` | Generated | `io_check_env_pma_20_cfg_r` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-392` | `pma.base` | `pma[20]` | `inputs/PMPChecker/PMPChecker.sv:395` | `I/46` | Generated | `io_check_env_pma_20_addr` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-393` | `pma.mask` | `pma[20]` | `inputs/PMPChecker/PMPChecker.sv:396` | `I/48` | Generated | `io_check_env_pma_20_mask` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-394` | `pma.cacheable` | `pma[21]` | `inputs/PMPChecker/PMPChecker.sv:397` | `I/1` | Generated | `io_check_env_pma_21_cfg_c` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-395` | `pma.atomic` | `pma[21]` | `inputs/PMPChecker/PMPChecker.sv:398` | `I/1` | Generated | `io_check_env_pma_21_cfg_atomic` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-396` | `pma.addr_mode` | `pma[21]` | `inputs/PMPChecker/PMPChecker.sv:399` | `I/2` | Generated | `io_check_env_pma_21_cfg_a` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-397` | `pma.exec` | `pma[21]` | `inputs/PMPChecker/PMPChecker.sv:400` | `I/1` | Generated | `io_check_env_pma_21_cfg_x` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-398` | `pma.write` | `pma[21]` | `inputs/PMPChecker/PMPChecker.sv:401` | `I/1` | Generated | `io_check_env_pma_21_cfg_w` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-399` | `pma.read` | `pma[21]` | `inputs/PMPChecker/PMPChecker.sv:402` | `I/1` | Generated | `io_check_env_pma_21_cfg_r` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-400` | `pma.base` | `pma[21]` | `inputs/PMPChecker/PMPChecker.sv:403` | `I/46` | Generated | `io_check_env_pma_21_addr` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-401` | `pma.mask` | `pma[21]` | `inputs/PMPChecker/PMPChecker.sv:404` | `I/48` | Generated | `io_check_env_pma_21_mask` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-402` | `pma.cacheable` | `pma[22]` | `inputs/PMPChecker/PMPChecker.sv:405` | `I/1` | Generated | `io_check_env_pma_22_cfg_c` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-403` | `pma.atomic` | `pma[22]` | `inputs/PMPChecker/PMPChecker.sv:406` | `I/1` | Generated | `io_check_env_pma_22_cfg_atomic` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-404` | `pma.addr_mode` | `pma[22]` | `inputs/PMPChecker/PMPChecker.sv:407` | `I/2` | Generated | `io_check_env_pma_22_cfg_a` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-405` | `pma.exec` | `pma[22]` | `inputs/PMPChecker/PMPChecker.sv:408` | `I/1` | Generated | `io_check_env_pma_22_cfg_x` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-406` | `pma.write` | `pma[22]` | `inputs/PMPChecker/PMPChecker.sv:409` | `I/1` | Generated | `io_check_env_pma_22_cfg_w` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-407` | `pma.read` | `pma[22]` | `inputs/PMPChecker/PMPChecker.sv:410` | `I/1` | Generated | `io_check_env_pma_22_cfg_r` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-408` | `pma.base` | `pma[22]` | `inputs/PMPChecker/PMPChecker.sv:411` | `I/46` | Generated | `io_check_env_pma_22_addr` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-409` | `pma.mask` | `pma[22]` | `inputs/PMPChecker/PMPChecker.sv:412` | `I/48` | Generated | `io_check_env_pma_22_mask` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-410` | `pma.cacheable` | `pma[23]` | `inputs/PMPChecker/PMPChecker.sv:413` | `I/1` | Generated | `io_check_env_pma_23_cfg_c` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-411` | `pma.atomic` | `pma[23]` | `inputs/PMPChecker/PMPChecker.sv:414` | `I/1` | Generated | `io_check_env_pma_23_cfg_atomic` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-412` | `pma.addr_mode` | `pma[23]` | `inputs/PMPChecker/PMPChecker.sv:415` | `I/2` | Generated | `io_check_env_pma_23_cfg_a` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-413` | `pma.exec` | `pma[23]` | `inputs/PMPChecker/PMPChecker.sv:416` | `I/1` | Generated | `io_check_env_pma_23_cfg_x` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-414` | `pma.write` | `pma[23]` | `inputs/PMPChecker/PMPChecker.sv:417` | `I/1` | Generated | `io_check_env_pma_23_cfg_w` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-415` | `pma.read` | `pma[23]` | `inputs/PMPChecker/PMPChecker.sv:418` | `I/1` | Generated | `io_check_env_pma_23_cfg_r` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-416` | `pma.base` | `pma[23]` | `inputs/PMPChecker/PMPChecker.sv:419` | `I/46` | Generated | `io_check_env_pma_23_addr` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-417` | `pma.mask` | `pma[23]` | `inputs/PMPChecker/PMPChecker.sv:420` | `I/48` | Generated | `io_check_env_pma_23_mask` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-418` | `pma.cacheable` | `pma[24]` | `inputs/PMPChecker/PMPChecker.sv:421` | `I/1` | Generated | `io_check_env_pma_24_cfg_c` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-419` | `pma.atomic` | `pma[24]` | `inputs/PMPChecker/PMPChecker.sv:422` | `I/1` | Generated | `io_check_env_pma_24_cfg_atomic` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-420` | `pma.addr_mode` | `pma[24]` | `inputs/PMPChecker/PMPChecker.sv:423` | `I/2` | Generated | `io_check_env_pma_24_cfg_a` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-421` | `pma.exec` | `pma[24]` | `inputs/PMPChecker/PMPChecker.sv:424` | `I/1` | Generated | `io_check_env_pma_24_cfg_x` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-422` | `pma.write` | `pma[24]` | `inputs/PMPChecker/PMPChecker.sv:425` | `I/1` | Generated | `io_check_env_pma_24_cfg_w` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-423` | `pma.read` | `pma[24]` | `inputs/PMPChecker/PMPChecker.sv:426` | `I/1` | Generated | `io_check_env_pma_24_cfg_r` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-424` | `pma.base` | `pma[24]` | `inputs/PMPChecker/PMPChecker.sv:427` | `I/46` | Generated | `io_check_env_pma_24_addr` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-425` | `pma.mask` | `pma[24]` | `inputs/PMPChecker/PMPChecker.sv:428` | `I/48` | Generated | `io_check_env_pma_24_mask` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-426` | `pma.cacheable` | `pma[25]` | `inputs/PMPChecker/PMPChecker.sv:429` | `I/1` | Generated | `io_check_env_pma_25_cfg_c` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-427` | `pma.atomic` | `pma[25]` | `inputs/PMPChecker/PMPChecker.sv:430` | `I/1` | Generated | `io_check_env_pma_25_cfg_atomic` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-428` | `pma.addr_mode` | `pma[25]` | `inputs/PMPChecker/PMPChecker.sv:431` | `I/2` | Generated | `io_check_env_pma_25_cfg_a` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-429` | `pma.exec` | `pma[25]` | `inputs/PMPChecker/PMPChecker.sv:432` | `I/1` | Generated | `io_check_env_pma_25_cfg_x` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-430` | `pma.write` | `pma[25]` | `inputs/PMPChecker/PMPChecker.sv:433` | `I/1` | Generated | `io_check_env_pma_25_cfg_w` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-431` | `pma.read` | `pma[25]` | `inputs/PMPChecker/PMPChecker.sv:434` | `I/1` | Generated | `io_check_env_pma_25_cfg_r` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-432` | `pma.base` | `pma[25]` | `inputs/PMPChecker/PMPChecker.sv:435` | `I/46` | Generated | `io_check_env_pma_25_addr` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-433` | `pma.mask` | `pma[25]` | `inputs/PMPChecker/PMPChecker.sv:436` | `I/48` | Generated | `io_check_env_pma_25_mask` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-434` | `pma.cacheable` | `pma[26]` | `inputs/PMPChecker/PMPChecker.sv:437` | `I/1` | Generated | `io_check_env_pma_26_cfg_c` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-435` | `pma.atomic` | `pma[26]` | `inputs/PMPChecker/PMPChecker.sv:438` | `I/1` | Generated | `io_check_env_pma_26_cfg_atomic` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-436` | `pma.addr_mode` | `pma[26]` | `inputs/PMPChecker/PMPChecker.sv:439` | `I/2` | Generated | `io_check_env_pma_26_cfg_a` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-437` | `pma.exec` | `pma[26]` | `inputs/PMPChecker/PMPChecker.sv:440` | `I/1` | Generated | `io_check_env_pma_26_cfg_x` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-438` | `pma.write` | `pma[26]` | `inputs/PMPChecker/PMPChecker.sv:441` | `I/1` | Generated | `io_check_env_pma_26_cfg_w` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-439` | `pma.read` | `pma[26]` | `inputs/PMPChecker/PMPChecker.sv:442` | `I/1` | Generated | `io_check_env_pma_26_cfg_r` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-440` | `pma.base` | `pma[26]` | `inputs/PMPChecker/PMPChecker.sv:443` | `I/46` | Generated | `io_check_env_pma_26_addr` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-441` | `pma.mask` | `pma[26]` | `inputs/PMPChecker/PMPChecker.sv:444` | `I/48` | Generated | `io_check_env_pma_26_mask` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-442` | `pma.cacheable` | `pma[27]` | `inputs/PMPChecker/PMPChecker.sv:445` | `I/1` | Generated | `io_check_env_pma_27_cfg_c` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-443` | `pma.atomic` | `pma[27]` | `inputs/PMPChecker/PMPChecker.sv:446` | `I/1` | Generated | `io_check_env_pma_27_cfg_atomic` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-444` | `pma.addr_mode` | `pma[27]` | `inputs/PMPChecker/PMPChecker.sv:447` | `I/2` | Generated | `io_check_env_pma_27_cfg_a` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-445` | `pma.exec` | `pma[27]` | `inputs/PMPChecker/PMPChecker.sv:448` | `I/1` | Generated | `io_check_env_pma_27_cfg_x` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-446` | `pma.write` | `pma[27]` | `inputs/PMPChecker/PMPChecker.sv:449` | `I/1` | Generated | `io_check_env_pma_27_cfg_w` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-447` | `pma.read` | `pma[27]` | `inputs/PMPChecker/PMPChecker.sv:450` | `I/1` | Generated | `io_check_env_pma_27_cfg_r` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-448` | `pma.base` | `pma[27]` | `inputs/PMPChecker/PMPChecker.sv:451` | `I/46` | Generated | `io_check_env_pma_27_addr` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-449` | `pma.mask` | `pma[27]` | `inputs/PMPChecker/PMPChecker.sv:452` | `I/48` | Generated | `io_check_env_pma_27_mask` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-450` | `pma.cacheable` | `pma[28]` | `inputs/PMPChecker/PMPChecker.sv:453` | `I/1` | Generated | `io_check_env_pma_28_cfg_c` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-451` | `pma.atomic` | `pma[28]` | `inputs/PMPChecker/PMPChecker.sv:454` | `I/1` | Generated | `io_check_env_pma_28_cfg_atomic` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-452` | `pma.addr_mode` | `pma[28]` | `inputs/PMPChecker/PMPChecker.sv:455` | `I/2` | Generated | `io_check_env_pma_28_cfg_a` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-453` | `pma.exec` | `pma[28]` | `inputs/PMPChecker/PMPChecker.sv:456` | `I/1` | Generated | `io_check_env_pma_28_cfg_x` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-454` | `pma.write` | `pma[28]` | `inputs/PMPChecker/PMPChecker.sv:457` | `I/1` | Generated | `io_check_env_pma_28_cfg_w` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-455` | `pma.read` | `pma[28]` | `inputs/PMPChecker/PMPChecker.sv:458` | `I/1` | Generated | `io_check_env_pma_28_cfg_r` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-456` | `pma.base` | `pma[28]` | `inputs/PMPChecker/PMPChecker.sv:459` | `I/46` | Generated | `io_check_env_pma_28_addr` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-457` | `pma.mask` | `pma[28]` | `inputs/PMPChecker/PMPChecker.sv:460` | `I/48` | Generated | `io_check_env_pma_28_mask` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-458` | `pma.cacheable` | `pma[29]` | `inputs/PMPChecker/PMPChecker.sv:461` | `I/1` | Generated | `io_check_env_pma_29_cfg_c` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-459` | `pma.atomic` | `pma[29]` | `inputs/PMPChecker/PMPChecker.sv:462` | `I/1` | Generated | `io_check_env_pma_29_cfg_atomic` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-460` | `pma.addr_mode` | `pma[29]` | `inputs/PMPChecker/PMPChecker.sv:463` | `I/2` | Generated | `io_check_env_pma_29_cfg_a` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-461` | `pma.exec` | `pma[29]` | `inputs/PMPChecker/PMPChecker.sv:464` | `I/1` | Generated | `io_check_env_pma_29_cfg_x` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-462` | `pma.write` | `pma[29]` | `inputs/PMPChecker/PMPChecker.sv:465` | `I/1` | Generated | `io_check_env_pma_29_cfg_w` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-463` | `pma.read` | `pma[29]` | `inputs/PMPChecker/PMPChecker.sv:466` | `I/1` | Generated | `io_check_env_pma_29_cfg_r` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-464` | `pma.base` | `pma[29]` | `inputs/PMPChecker/PMPChecker.sv:467` | `I/46` | Generated | `io_check_env_pma_29_addr` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-465` | `pma.mask` | `pma[29]` | `inputs/PMPChecker/PMPChecker.sv:468` | `I/48` | Generated | `io_check_env_pma_29_mask` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-466` | `pma.cacheable` | `pma[30]` | `inputs/PMPChecker/PMPChecker.sv:469` | `I/1` | Generated | `io_check_env_pma_30_cfg_c` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-467` | `pma.atomic` | `pma[30]` | `inputs/PMPChecker/PMPChecker.sv:470` | `I/1` | Generated | `io_check_env_pma_30_cfg_atomic` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-468` | `pma.addr_mode` | `pma[30]` | `inputs/PMPChecker/PMPChecker.sv:471` | `I/2` | Generated | `io_check_env_pma_30_cfg_a` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-469` | `pma.exec` | `pma[30]` | `inputs/PMPChecker/PMPChecker.sv:472` | `I/1` | Generated | `io_check_env_pma_30_cfg_x` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-470` | `pma.write` | `pma[30]` | `inputs/PMPChecker/PMPChecker.sv:473` | `I/1` | Generated | `io_check_env_pma_30_cfg_w` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-471` | `pma.read` | `pma[30]` | `inputs/PMPChecker/PMPChecker.sv:474` | `I/1` | Generated | `io_check_env_pma_30_cfg_r` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-472` | `pma.base` | `pma[30]` | `inputs/PMPChecker/PMPChecker.sv:475` | `I/46` | Generated | `io_check_env_pma_30_addr` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-473` | `pma.mask` | `pma[30]` | `inputs/PMPChecker/PMPChecker.sv:476` | `I/48` | Generated | `io_check_env_pma_30_mask` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-474` | `pma.cacheable` | `pma[31]` | `inputs/PMPChecker/PMPChecker.sv:477` | `I/1` | Generated | `io_check_env_pma_31_cfg_c` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-475` | `pma.atomic` | `pma[31]` | `inputs/PMPChecker/PMPChecker.sv:478` | `I/1` | Generated | `io_check_env_pma_31_cfg_atomic` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-476` | `pma.addr_mode` | `pma[31]` | `inputs/PMPChecker/PMPChecker.sv:479` | `I/2` | Generated | `io_check_env_pma_31_cfg_a` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-477` | `pma.exec` | `pma[31]` | `inputs/PMPChecker/PMPChecker.sv:480` | `I/1` | Generated | `io_check_env_pma_31_cfg_x` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-478` | `pma.write` | `pma[31]` | `inputs/PMPChecker/PMPChecker.sv:481` | `I/1` | Generated | `io_check_env_pma_31_cfg_w` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-479` | `pma.read` | `pma[31]` | `inputs/PMPChecker/PMPChecker.sv:482` | `I/1` | Generated | `io_check_env_pma_31_cfg_r` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-480` | `pma.base` | `pma[31]` | `inputs/PMPChecker/PMPChecker.sv:483` | `I/46` | Generated | `io_check_env_pma_31_addr` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-481` | `pma.mask` | `pma[31]` | `inputs/PMPChecker/PMPChecker.sv:484` | `I/48` | Generated | `io_check_env_pma_31_mask` | PMA 配置，无握手 | `E-RTL-PORTS` |
| `IO-482` | `request.addr` | `request` | `inputs/PMPChecker/PMPChecker.sv:485` | `I/48` | Generated | `io_req_bits_addr` | 访存请求，无握手 | `E-RTL-PORTS` |
| `IO-483` | `request.cmd` | `request` | `inputs/PMPChecker/PMPChecker.sv:486` | `I/3` | Generated | `io_req_bits_cmd` | 访存请求，无握手 | `E-RTL-PORTS` |
| `IO-484` | `result.ld_fault` | `result` | `inputs/PMPChecker/PMPChecker.sv:487` | `O/1` | Generated | `io_resp_ld` | 组合结果，无背压 | `E-RTL-PORTS` |
| `IO-485` | `result.st_fault` | `result` | `inputs/PMPChecker/PMPChecker.sv:488` | `O/1` | Generated | `io_resp_st` | 组合结果，无背压 | `E-RTL-PORTS` |
| `IO-486` | `result.instr_fault` | `result` | `inputs/PMPChecker/PMPChecker.sv:489` | `O/1` | Generated | `io_resp_instr` | 组合结果，无背压 | `E-RTL-PORTS` |
| `IO-487` | `result.mmio` | `result` | `inputs/PMPChecker/PMPChecker.sv:490` | `O/1` | Generated | `io_resp_mmio` | 组合结果，无背压 | `E-RTL-PORTS` |
| `IO-488` | `result.atomic_permit` | `result` | `inputs/PMPChecker/PMPChecker.sv:491` | `O/1` | Generated | `io_resp_atomic` | 组合结果，无背压 | `E-RTL-PORTS` |

端口表覆盖当前 RTL 的全部 489 个端口（484 个输入、5 个输出、无 inout），没有时钟、复位、中断或额外的状态接口。PMP 与 PMA 的 32 份配置均以独立扁平端口提供，`pmp.addr_mode` 与 `pma.addr_mode` 均为 2 位，基址 46 位、掩码 48 位，请求地址 48 位。所有接口都是同一次组合求值的输入或输出，没有 ready/valid 接受条件、backpressure 或 payload 保持要求。

## 附录 B：参数、编码、状态与复位

### 参数与配置

| 参数 ID | 参数 / 派生常量 | 配置值 | 约束或裁剪 | 证据 |
| --- | --- | --- | --- | --- |
| `PARAM-01` | PMP 条目数量 | `32` | 固定实现，不可参数化裁剪 | `E-RTL-02` |
| `PARAM-02` | PMA 条目数量 | `32` | 固定实现，不可参数化裁剪 | `E-RTL-03` |
| `PARAM-03` | 请求物理地址宽度 | `48` | 固定端口宽度 | `E-RTL-PORTS` |
| `PARAM-04` | PMP/PMA 基址字段宽度 | `46` | 低 12 位在比较时补零 | `E-RTL-PORTS` |
| `PARAM-05` | NAPOT 掩码宽度 | `48` | 与请求地址同宽 | `E-RTL-PORTS` |

### 编码、状态与复位

| 状态/编码 ID | 名称或编码 | 进入条件 | 退出条件 | reset 值 / 复位行为 | 证据 |
| --- | --- | --- | --- | --- | --- |
| `STATE-01` | load 类命令：`cmd[1:0]=2'b00` 或 `cmd=3'b111` | 当前 `request.cmd` 满足条件 | 命令改变或请求撤销 | 无复位端口；输入改变即时生效 | `E-RTL-10` |
| `STATE-02` | store 类命令：`cmd[1:0]=2'b01` 或 `cmd=3'b101` | 当前 `request.cmd` 满足条件 | 命令改变或请求撤销 | 无复位端口；输入改变即时生效 | `E-RTL-10` |
| `STATE-03` | instruction 类命令：`cmd[1:0]=2'b10` 或 `cmd=3'b111` | 当前 `request.cmd` 满足条件 | 命令改变或请求撤销 | 无复位端口；输入改变即时生效 | `E-RTL-10` |
| `STATE-04` | 原子 load：`cmd=3'b100` | 命令为 3'b100 | 命令改变或请求撤销 | 无复位端口；输入改变即时生效 | `E-RTL-10` |
| `STATE-05` | 原子 store：`cmd=3'b101` | 命令为 3'b101 | 命令改变或请求撤销 | 无复位端口；输入改变即时生效 | `E-RTL-10` |
| `STATE-06` | 地址模式：`cfg_a[1]=1` NAPOT，`cfg_a=2'b01` TOR，其他不命中 | 当前条目字段满足编码 | 配置改变即时生效 | 无复位端口；无内部锁存 | `E-RTL-02` |

本表只记录外部请求编码和配置编码的可观察解释；DUT 没有内部控制状态、时钟或复位端口，因此不存在复位值、状态转换或恢复序列。

## 附录 C：范围、文档控制、证据与版本变更

### 范围与文档控制

| 项目 | 内容 |
| --- | --- |
| 使用模板版本 | v6.0.0 |
| DUT / 顶层模块 | `PMPChecker` |
| Elaborated RTL 顶层 | `PMPChecker` |
| 文档状态 | Draft |
| RTL/source 基线 | `cf3c88bdc51e60e5f1cce5dcccf516b1b328c256aa96263624a16b6d0226279d` |
| 适用配置 | `Generic` |
| RTL 生成状态 | `provided` |
| RTL 证据 | `outputs/evidence/manifest.json`；`489 ports`；`pyslang 9.1.0` |
| Mermaid 图形源码 | `1` |
| 生成日期 | `2026-12-10` |

| 范围或条件 | 裁定 | 理由 / 证据 |
| --- | --- | --- |
| DUT 边界 | `included` | 顶层 `PMPChecker` 的全部组合判定路径，`E-RTL-10` |
| 相关模块源码（支撑正文的） | `none` | 唯一输入文件即顶层 `PMPChecker.sv`，无独立依赖文件可登记 |
| 未覆盖验证 | `仿真、综合、回归、断言编译、formal、coverage` | `OPEN-VERIF-01` |
| 特性门控 | `not applicable` | 无参数、宏或条件编译，`E-RTL-10` |

### 证据与版本变更

| Evidence ID | 类型 | 来源位置 | Commit / 配置 | 支持内容 |
| --- | --- | --- | --- | --- |
| `E-RTL-01` | RTL | `outputs/evidence/PMPChecker.sv:494-503` | `Generic` | 调试地址窗口边界与命中抑制条件 |
| `E-RTL-02` | RTL | `outputs/evidence/PMPChecker.sv:504-829` | `Generic` | PMP NAPOT/TOR 命中、锁定忽略、最低索引命中树 |
| `E-RTL-03` | RTL | `outputs/evidence/PMPChecker.sv:830-1131` | `Generic` | PMA NAPOT/TOR 命中与最低索引命中树 |
| `E-RTL-04` | RTL | `outputs/evidence/PMPChecker.sv:1132-1259` | `Generic` | PMA 原子、写属性选择树 |
| `E-RTL-05` | RTL | `outputs/evidence/PMPChecker.sv:1260-1462` | `Generic` | load/store 违例组合、PMP 读写权限选择、PMA 读权限选择、原子命令附加条件 |
| `E-RTL-06` | RTL | `outputs/evidence/PMPChecker.sv:1463-1593` | `Generic` | instruction 违例组合与 PMA 执行权限选择 |
| `E-RTL-07` | RTL | `outputs/evidence/PMPChecker.sv:1594-1657` | `Generic` | 可缓存属性选择与 MMIO 取反输出 |
| `E-RTL-08` | RTL | `outputs/evidence/PMPChecker.sv:1658` | `Generic` | 原子许可输出直连 |
| `E-RTL-09` | RTL/ports | `outputs/evidence/ports.csv:1-490` | `Generic` | 489 个端口的方向、位宽与声明位置 |
| `E-RTL-10` | RTL | `outputs/evidence/PMPChecker.sv:1-1660` | `Generic` | 模块边界、无时钟/复位/存储、命令编码与全部连续赋值 |
| `E-RTL-PORTS` | RTL/ports | `outputs/evidence/ports.csv:1-490` | `Generic` | 端口骨架与逐端口映射来源 |

| 版本变更 ID | 变更类型 | 本次变更 | 影响范围 | 依据 |
| --- | --- | --- | --- | --- |
| `CHANGE-01` | Initial | 初始中文设计文档、端口映射、Testplan 与开放项 | 全部章节 | `E-RTL-01` 至 `E-RTL-10`、`OPEN-INTENT-01`、`OPEN-ENV-01`、`OPEN-VERIF-01` |

## 附录 D：CK 追溯矩阵

### 功能组与 FC

| FC | 所属 FG | 验证目标 | 关联行为 | Testplan 行 |
| --- | --- | --- | --- | --- |
| `FC-INPUT-CONTRACT` | `FG-API` | 采样时输入稳定且合法 | `P-PMP-HIT`, `P-PMA-HIT`, `P-FAULT` | 1 |
| `FC-PMP-MATCH` | `FG-CORE` | PMP 命中集合正确 | `P-PMP-HIT`, `P-PMA-HIT` | 2,10 |
| `FC-PMA-MATCH` | `FG-CORE` | PMA 命中集合正确 | `P-PMA-HIT` | 3 |
| `FC-PMP-VERDICT` | `FG-CORE` | PMP 权限与优先级正确 | `P-PMP-VERDICT`, `P-PMA-ATTR` | 4,11 |
| `FC-PMA-ATTR` | `FG-CORE` | PMA 属性与默认值正确 | `P-PMA-ATTR` | 5 |
| `FC-CMD-DECODE` | `FG-CORE` | 命令类别译码正确 | `P-CMD-CLASS` | 6 |
| `FC-FAULT` | `FG-CORE` | 三类违例组合正确 | `P-FAULT`, `P-MMIO` | 7,12 |
| `FC-MMIO` | `FG-CORE` | MMIO 指示正确 | `P-MMIO` | 8 |
| `FC-ATOMIC` | `FG-CORE` | 原子许可与约束正确 | `P-ATOMIC` | 9 |
| `FC-RECOVERY` | `FG-RECOVERY` | 无状态即时跟随 | `P-PMP-HIT`, `P-PMA-ATTR` | 13 |

### CK 追溯

| CK | FC | 检查目标 | Style | 属性状态 | Test Case | Coverage | 签核状态 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `CK-API-INPUT` | `FC-INPUT-CONTRACT` | 输入稳定且无 X | Assume | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-PMP-HIT` | `FC-PMP-MATCH` | PMP 逐条命中 | Assert/Seq | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-PMA-HIT` | `FC-PMA-MATCH` | PMA 逐条命中 | Assert/Seq | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-PMP-VERDICT` | `FC-PMP-VERDICT` | PMP 权限与最低索引 | Assert/Seq | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-PMA-ATTR` | `FC-PMA-ATTR` | PMA 属性与默认值 | Assert/Seq | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-CMD-CLASS` | `FC-CMD-DECODE` | 命令类别译码 | Assert/Seq | Planned | `CASE-BOUNDARY` | `COV-BOUNDARY` | OPEN |
| `CK-FAULT` | `FC-FAULT` | 三类违例组合 | Assert/Seq | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-MMIO` | `FC-MMIO` | MMIO 取反关系 | Assert/Seq | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-ATOMIC` | `FC-ATOMIC` | 原子许可与命令约束 | Assert/Seq | Planned | `CASE-ATOMIC` | `COV-NORMAL` | OPEN |
| `CK-CLINT-WINDOW` | `FC-PMP-MATCH` | 调试窗口抑制 | Cover | Planned | `CASE-CLINT` | `COV-CLINT` | OPEN |
| `CK-PRIORITY` | `FC-PMP-VERDICT` | 重叠命中优先级 | Cover | Planned | `CASE-PRIORITY` | `COV-PRIORITY` | OPEN |
| `CK-COVER-BOUNDARY` | `FC-FAULT` | 地址与编码边界 | Cover | Planned | `CASE-BOUNDARY` | `COV-BOUNDARY` | OPEN |
| `CK-STATELESS` | `FC-RECOVERY` | 输出不依赖历史 | Assert/Seq | Planned | `CASE-RECOVERY` | `COV-NORMAL` | OPEN |

## 附录 E：场景视角 Test Case

### CASE-NORMAL：PMP 与 PMA 正常命中

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| 配置生产者、DUT、异常消费者 | 条目 0 为 NAPOT 覆盖请求地址，PMP 读允许，PMA 可缓存且读允许 | `request.cmd` 为 load 类，地址命中条目 0 | 三类违例为 0，`result.mmio` 为 0 | `FC-FAULT`, `CK-FAULT` |

**参与者与前置条件**：配置生产者提供已初始化的 PMP/PMA 条目，异常消费者在组合稳定后采样。

1. 驱动请求地址落在条目 0 的 NAPOT 区域，命令为 load 类。
2. 设置 PMP 读允许、PMA 读允许且可缓存为 1。
3. 等待组合传播稳定，采样五个输出。

**验收标准**：`result.ld_fault`、`result.st_fault`、`result.instr_fault` 均为 0，`result.mmio` 为 0；引用 P-FAULT、P-MMIO、CK-FAULT、COV-NORMAL。

### CASE-BOUNDARY：地址与命令边界

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| 配置生产者、DUT、异常消费者 | TOR 条目基址相邻，NAPOT 掩码处于两端取值，PMA 无命中 | `request.cmd` 遍历 0 至 7，地址取区间上下界 | 边界处按半开区间裁决，无 PMA 命中时违例且 MMIO 为 1 | `FC-FAULT`, `CK-COVER-BOUNDARY` |

**参与者与前置条件**：配置多条 TOR 条目形成相邻区间，另设一个 NAPOT 条目；准备无 PMA 命中的地址。

1. 对 TOR 上界与下界分别采样，确认上界不命中、下界命中。
2. 遍历命令 0 至 7，记录类别使能与违例结果。
3. 驱动无 PMA 命中地址，确认违例与 MMIO 默认值。

**验收标准**：所有边界与无命中结果与参考模型一致；引用 P-PMP-HIT、P-CMD-CLASS、P-MMIO、CK-COVER-BOUNDARY、COV-BOUNDARY。

### CASE-PRIORITY：重叠命中最低索引优先

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| 配置生产者、DUT、异常消费者 | 条目 0 与条目 1 同时覆盖同一地址且权限不同；PMA 也构造重叠 | 请求地址位于重叠区域，模式为非 M | PMP 与 PMA 均选择条目 0 的属性 | `FC-PMP-VERDICT`, `CK-PRIORITY` |

**参与者与前置条件**：条目 0 允许访问，条目 1 拒绝访问，两个 PMA 条目属性相反。

1. 设置重叠的 PMP 与 PMA 条目，保证两个条目命中同一地址。
2. 驱动请求并采样输出。
3. 交换两个条目的属性，再次采样确认仍取条目 0。

**验收标准**：结果始终等于索引较小条目的属性；引用 P-PMP-VERDICT、P-PMA-ATTR、CK-PRIORITY、COV-PRIORITY。

### CASE-CLINT：调试窗口抑制

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| 配置生产者、调试控制、DUT、异常消费者 | 存在覆盖窗口地址的 PMP/PMA 条目 | 地址位于 0x38020000 至 0x38020FFF 内外，`check_env.debug` 取 0/1 | 窗口内 debug=0 时条目命中被抑制；其余组合正常命中 | `FC-PMP-MATCH`, `CK-CLINT-WINDOW` |

**参与者与前置条件**：配置覆盖窗口内外的条目，分别在窗口内、窗口外驱动相同权限的请求。

1. 地址取窗口内，debug 为 0，采样命中与输出。
2. 地址取窗口内，debug 为 1，采样命中与输出。
3. 地址取窗口外，debug 取 0 与 1，重复采样。

**验收标准**：四种组合结果与参考模型一致，窗口内 debug=0 表现为无命中；引用 P-PMP-HIT、P-PMA-HIT、CK-CLINT-WINDOW、COV-CLINT。

### CASE-ATOMIC：原子许可与原子命令

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| 配置生产者、DUT、异常消费者 | PMA 命中条目的原子许可可配置，写权限可配置 | `request.cmd=3'b100` 或 `3'b101`，许可取 0/1 | 许可为 0 时原子命令违例，许可为 1 时按读写权限裁决 | `FC-ATOMIC`, `CK-ATOMIC` |

**参与者与前置条件**：为请求地址配置一个 PMA 命中条目，分别设置原子许可 0 和 1。

1. 命令 3'b100，许可 0，确认 `result.ld_fault` 为 1。
2. 命令 3'b100，许可 1 且读允许，确认 `result.ld_fault` 为 0。
3. 命令 3'b101，许可 0，确认 `result.st_fault` 为 1；许可 1 且写允许时确认为 0。

**验收标准**：原子许可输出与违例关系符合 P-ATOMIC；引用 CK-ATOMIC、COV-NORMAL。

### CASE-RECOVERY：无状态即时跟随

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| 配置生产者、DUT、检查器 | 无时钟、无复位，模块无存储 | 连续改变请求地址与配置且不插入空闲 | 每次输入稳定后输出立即反映当前组合 | `FC-RECOVERY`, `CK-STATELESS` |

**参与者与前置条件**：该模块没有恢复资源；本场景只验证输出不依赖历史输入。

1. 驱动第一组输入并采样五个输出。
2. 不插入空闲，立即改为第二组输入并采样。
3. 逐项比较两次采样各自与当前输入的关系。

**验收标准**：两次采样均只由当前输入决定，没有历史残留；引用 P-PMP-HIT、P-PMA-ATTR、CK-STATELESS、COV-NORMAL。

<!-- rtl2spec: {"config": "Generic", "date": "2026-12-10", "generation_status": "provided", "module": "PMPChecker", "rtl_sha256": "3dc22116d1294c2abb48279a102c36b06c710f603446457bf940493cb4bdff11", "source_baseline": "cf3c88bdc51e60e5f1cce5dcccf516b1b328c256aa96263624a16b6d0226279d", "template_version": "v6.0.0"} -->
