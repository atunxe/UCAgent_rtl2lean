
# TLB_2 设计与功能检测点文档

> 模板结构版本：v6.0.0

## 文档摘要

**模块职责**

TLB_2 是双请求端口的地址翻译旁路缓存（TLB）。每个请求在下一拍得到一个单拍响应，响应携带物理地址、guest 物理地址、PBMT 属性、未命中标志以及 load/store 页错误、访问错误和 guest 页错误。模块内部维护 48 项全相联页表项存储，未命中时向 PTW 发出页表请求，并用 PTW 返回的 PTE 回填或直接旁路。模块同时处理 SFENCE/HFENCE 失效、CSR 配置采样和两级（G-stage）翻译的 GPA 获取。

**输入与生产者**

- `control.clock`、`control.reset`：由时钟与复位控制提供，驱动全部寄存器与存储。
- `requestor0.req`、`requestor1.req`：由两个取指/访存请求端提供，每端口每拍一个 valid-only 请求。
- `config.csr`：由 CSR 提供 satp/vsatp/hgatp、特权与 PMM 配置。
- `flush.sfence`：由 MMU/CSR 提供 SFENCE/HFENCE 失效请求。
- `ptw.resp`：由 PTW 提供单通道 PTE 返回结果。
- `redirect`、`rob.pending`：由 ROB/重定向控制提供，用于 GPA 记账与失效判定。

**输出与消费者**

- `requestor0.resp`、`requestor1.resp`：由原请求端消费，返回翻译地址、未命中与异常。
- `ptw.req0`、`ptw.req1`：由 PTW 消费，请求一级/二级页表项结果。
- `pmp0.port`、`pmp1.port`、`pmp.mode`：由 PMP 消费，携带物理地址、命令与特权模式。
- `perf.counter`：由性能监测消费，输出两路 6 位计数样本。

**关键概念**

- **命中**：48 项存储中至少一项的 s2xlate、ASID/VMID、标签与有效位匹配当前请求，并且该项不在同拍回填排除集合中。
- **旁路**：PTW 返回的 PTE 与当前请求直接匹配时，在写回存储的同一拍直接形成响应，不等待存储更新。
- **目标接受**：`ptw.resp` 有效的拍被模块消费；回填写存储还须满足非 GPA 请求、无 GPA 记账和本拍无 flush/配置变化。
- **两级翻译**：s2xlate 非零表示需要 VS/G-stage 两级翻译；guest 页错误需要额外 GPA 请求与 `gpaddr` 返回。

**关键延迟与容量**

- 典型时延：端口请求到响应固定一个寄存器周期；SFENCE 与 CSR 配置经两级延迟寄存器后作用于存储与请求预处理。
- 吞吐与容量：48 项全相联 TLB，两个请求端口各自每拍可接受一个请求；PTW 请求双通道，PTW 返回为单通道；GPA 记账只有一个在途槽位。

**验证范围**

覆盖命中翻译、PTW 旁路、未命中到 PTW 请求与回填、权限异常、两级 GPA、SFENCE/HFENCE、复位/kill/redirect、PMP 与性能计数。未执行仿真、综合、断言编译、形式化和覆盖率统计，均登记为开放项。

**开放项**

OPEN-SIM-01、OPEN-FORMAL-01、OPEN-COV-01、OPEN-ENV-01、OPEN-GPA-01。详见 Sign-off 与开放项。

## 设计概览

### 职责与边界

TLB_2 负责把请求端给出的虚拟地址翻译为物理地址并在同一响应中报告权限与翻译状态；它不修改页表、不决定重放调度，也不实现 PMP 检查本身，只把地址、命令与模式送给 PMP。DUT 边界包括两个请求端口、PTW 请求/响应通道、CSR 配置、SFENCE/HFENCE、重定向与 ROB pending 输入，以及 PMP、性能计数输出。页表遍历、重放请求的重新发起和 CSR 写入由边界外模块完成。P-REQUEST-ACCEPT、P-TRANSLATE、E-RTL-01、E-RTL-02。

### 事务模型

1. **产生**：请求端在 `requestorN.req` 上给出 `valid`、虚拟地址、完整 VA、命令、hyperinst、prefetch 与 ROB 标记；CSR 与 SFENCE 由各自生产者给出。
2. **接受**：模块没有 ready，请求端口在 `requestorN.req_valid` 为高的每个上升沿被无条件接受并寄存；生产者必须在 valid 有效期间保持 payload 稳定，不能依赖背压。PTW 返回侧在 `ptw.resp_valid` 为高的拍被消费，PTW 必须保证该拍 payload 合法。
3. **处理**：被寄存的请求驱动 48 项存储查找；命中、PTW 旁路、PTW 未命中与权限检查在同一响应拍竞争结果；未命中形成 `ptw.reqN`；G-stage 页错误可形成 GPA 请求。
4. **完成**：`requestorN.resp_valid` 是入口 valid 延迟一拍的结果，同拍给出 `paddr`、`gpaddr`、`fullva`、`pbmt`、`miss` 与异常位；消费者只在 `resp_valid` 为高时采样。
5. **取消与恢复**：`requestorN.req_kill` 只抑制同请求的 `ptw.reqN` 发起，不清除已寄存的响应；`redirect` 用于抑制失效请求的 miss/GPA 记账；SFENCE/HFENCE 使匹配项失效并抑制同拍回填；复位清除存储有效位与在途有效寄存器，但不清除两级延迟寄存器。

### 数据与控制通路

| 逻辑接口 | 生产者 / 消费者 | 方向 | 事务阶段 | 有效与背压约束 |
| --- | --- | --- | --- | --- |
| `control.clock` | 时钟控制 / DUT | 控制 | 全局 | 上升沿采样；所有寄存器同步 |
| `control.reset` | 复位控制 / DUT | 控制 | 复位 | 异步高有效；清除有效状态 |
| `flush.sfence` | MMU/CSR / DUT | 控制 | 取消/恢复 | 经两级延迟后作用；无握手 |
| `config.csr` | CSR / DUT | 控制 | 配置 | 经两级延迟后采样；无握手 |
| `requestor0.req` | 请求端 0 / DUT | 输入 | 产生/接受 | valid-only，无 ready；payload 必须稳定 |
| `requestor1.req` | 请求端 1 / DUT | 输入 | 产生/接受 | valid-only，无 ready；payload 必须稳定 |
| `requestor0.resp` | DUT / 请求端 0 | 输出 | 完成 | 单拍 valid；无 ready，消费者必须采样 |
| `requestor1.resp` | DUT / 请求端 1 | 输出 | 完成 | 单拍 valid；无 ready，消费者必须采样 |
| `redirect` | ROB/重定向 / DUT | 控制 | 取消/恢复 | 与请求 ROB 标记比较；无握手 |
| `rob.pending` | ROB / DUT | 控制 | 取消/恢复 | 与请求 ROB 标记比较；无握手 |
| `ptw.req0` | DUT / PTW | 输出 | 处理 | valid-only；payload 为 VPN 与 s2xlate |
| `ptw.req1` | DUT / PTW | 输出 | 处理 | valid-only；payload 为 VPN 与 s2xlate |
| `ptw.resp` | PTW / DUT | 输入 | 目标接受 | valid-only；单通道，payload 必须稳定 |
| `pmp0.port` | DUT / PMP | 输出 | 完成 | 与响应同拍 valid；地址与命令 |
| `pmp1.port` | DUT / PMP | 输出 | 完成 | 与响应同拍 valid；地址与命令 |
| `pmp.mode` | DUT / PMP | 输出 | 完成 | 组合输出，特权模式 |
| `perf.counter` | DUT / 性能监测 | 输出 | 观测 | 每拍 6 位样本，两级流水延迟 |

正常路径是请求端口寄存、存储/旁路查找、响应输出；控制路径是 CSR 两级延迟后进入请求预处理与存储写门控；错误路径由权限检查产生 pf/af/gpf；取消路径由 SFENCE/HFENCE、kill、redirect 和复位处理。P-REQUEST-ACCEPT、P-TRANSLATE、P-FLUSH、P-RESET。

### 关键资源与冲突

| 资源 | 类型 / 容量 | 写入 / 产生 | 读取 / 消费 | 冲突 / 优先级 | 观测点 |
| --- | --- | --- | --- | --- | --- |
| 页表项存储 | 48 项全相联 | PTW 返回且写门控成立时按替换索引写一项 | 两个请求端口每拍查找 | 同拍写项从查找结果中排除；命中多路取或 | `requestorN.resp` 的 paddr/miss |
| 替换索引状态 | 47 位树形状态 | 每次查找触摸路径后更新 | 回填时选择写入项 | 与写同拍不阻塞查找 | `ptw.resp` 后存储内容 |
| 请求寄存级 | 每端口一组 | 入口 valid 时寄存 | 下一拍形成响应 | 与出口无队列，单拍完成 | `requestorN.resp_valid` |
| GPA 记账槽 | 单个在途记录 | G-stage 需要 GPA 时写入 | PTW getGpa 返回时匹配 | 两端口共享，冲突时按请求选择与重放 | `ptw.reqN.bits_getGpa`、`gpaddr` |
| PTW 返回通道 | 单通道 | PTW 驱动 | 回填或旁路 | 与回填写、GPA 匹配共享 | `ptw.resp_valid` |

### 时序与状态

请求端口到响应端口固定一个寄存器周期：上升沿寄存请求并启动查找，下一拍 `resp_valid` 与结果同时有效。两个端口可每拍各接受一个请求，背靠背请求互不阻塞。存储查找命中在请求寄存后的下一拍可见，同拍回填项被排除。SFENCE 与 CSR 配置分别经 DelayN_3 与 DelayN_5 的两个寄存器级进入存储和请求预处理，因此端口的 flush/CSR 变化在两级之后才生效；复位不覆盖这些延迟寄存器。公开状态只包括响应 valid、miss 与异常位，没有对外暴露的内部状态编码。P-TRANSLATE、E-RTL-02、E-RTL-08。

```mermaid
flowchart LR
    R0[Requestor 0]
    R1[Requestor 1]
    PTW[PTW]
    PMP[PMP]
    CSR[CSR / flush]
    subgraph DUT["DUT: TLB_2"]
        IN[请求寄存与预处理]
        CORE[48 项 TLB 查找 / 旁路]
        CHK[权限与 GPA 检查]
        OUT[响应与 PMP 输出]
        IN --> CORE --> CHK --> OUT
    end
    R0 -->|requestor0.req| IN
    R1 -->|requestor1.req| IN
    OUT -->|requestor0.resp| R0
    OUT -->|requestor1.resp| R1
    CORE -->|ptw.req0 / ptw.req1| PTW
    PTW -->|ptw.resp| CORE
    CSR -.->|config.csr / flush.sfence| CORE
    OUT -->|pmp| PMP
```

## 功能行为

### P-REQUEST-ACCEPT：请求采样与入口接受

请求端口把当前拍请求寄存到内部请求级，供下一拍查找使用；这是入口接受边界，不依赖存储或 PTW 状态。

**激励条件**：`requestorN.req_valid` 为高，且 `requestorN.req` 的 vaddr、fullva、checkfullva、cmd、hyperinst、isPrefetch 与 ROB 标记稳定。

**处理过程**：上升沿把请求字段写入内部寄存，同时把有效标志写入响应 valid 寄存；请求预处理组合计算有效 VA、查询 VPN 与 s2xlate。

**输出与状态结果**：下一拍 `requestorN.resp_valid` 等于本拍入口 valid；内部请求级保存 vaddr/fullva/cmd 等字段，存储查找由保存后的字段驱动。

**时延与顺序**：固定一个寄存器周期；每个端口每拍可接受一个新请求，背靠背请求不互相覆盖。

**边界与恢复**：模块没有 ready，因此不接受背压；入口 valid 为低时下一拍 `resp_valid` 为低。复位清除有效标志；kill 不清除已接受的请求。

**配置裁剪**：请求预处理使用经两级延迟的 CSR 配置；`checkfullva` 决定是否产生预检查 pf/gpf/af 标志。

**证据**：E-RTL-02、E-RTL-09、E-REL-24FF453B0578。完整位置见附录 C。

### P-TRANSLATE：地址翻译与命中响应

被寄存的请求在 48 项全相联存储中查找匹配项，命中时把存储的 PPN 与页内偏移拼成物理地址。

**激励条件**：请求级有效，且 CSR 配置使能对应翻译（satp/vsatp/hgatp 模式为 Sv39/Sv48 或 VS/G-stage 变体），请求的 s2xlate 与存储项一致。

**处理过程**：比较 s2xlate、ASID 或 global 位、多级页表标签与有效位；命中向量在请求寄存后的下一拍有效；多个命中项按位或合并 PPN、PBMT 与权限字段。

**输出与状态结果**：`requestorN.resp_bits_paddr_0` 在翻译使能时等于匹配 PPN 与 `vaddr[11:0]` 拼接，否则等于 `vaddr[47:0]`；同拍输出 PBMT 与命中/未命中信息。命中时 `miss` 为低。

**时延与顺序**：请求到响应的固定一拍；查找结果与响应同拍，不需要额外等待存储读 latency。

**边界与恢复**：同拍正在回填的项不参与查找；空存储返回未命中；复位后所有项无效。SFENCE 可使匹配项失效，后续请求转为未命中。

**配置裁剪**：s2xlate 为 0 表示仅一级翻译；非零表示两级或仅 G-stage，查找条件包含 VMID 与 s2xlate 匹配。

**证据**：E-RTL-03、E-RTL-06、E-REL-6372981511F4、E-REL-2AC5E7936E16。完整位置见附录 C。

### P-BYPASS：PTW 返回旁路

PTW 返回的 PTE 与当前请求直接匹配时，旁路形成响应，无需等待存储写入。

**激励条件**：`ptw.resp_valid` 为高，PTW 返回的 s2xlate、ASID/VMID 或 global、页表级别与标签与当前请求匹配，且请求有效。

**处理过程**：比较 PTW 返回的一级/二级标签与当前请求 VPN；匹配时把 PTW 返回的 PPN、PBMT、权限与 s2xlate 锁存一份旁路结果，下一拍直接参与响应与权限检查。

**输出与状态结果**：`requestorN.resp_bits_paddr_0` 取旁路 PPN 与页内偏移拼接；`hit` 视为命中，不置 miss；权限检查使用旁路权限而不是存储旧值。

**时延与顺序**：PTW 返回拍之后的一个响应拍可见；旁路与同拍回填可同时发生，响应优先使用旁路快照。

**边界与恢复**：PTW 返回不匹配当前请求时不产生旁路；GPA 返回不进入普通旁路；flush 周期的写门控不影响已形成的旁路快照使用。

**配置裁剪**：旁路匹配包含 s2xlate 与页表级别；global 项可忽略 ASID/VMID 匹配。

**证据**：E-RTL-07、E-REL-6372981511F4。完整位置见附录 C。

### P-MISS-PTW：未命中检测与 PTW 请求生成

存储无匹配且翻译使能时，模块在响应中报告 miss，并向 PTW 发起页表请求。

**激励条件**：请求有效、翻译使能、查找与旁路均未命中，且请求未被 kill；若 PTW 返回已在同拍匹配当前请求，则不重复发起。

**处理过程**：使用请求 VPN 与 s2xlate 生成 `ptw.reqN`；G-stage 需要 GPA 时置 `getGpa`；对已由 PTW 返回匹配的请求、need_replay 与不匹配 GPA 记账的请求抑制重复发起。

**输出与状态结果**：`requestorN.resp_bits_miss` 在无预检查故障且未命中时为高；`ptw.reqN_valid` 与 `vpn`、`s2xlate`、`getGpa` 同拍输出。

**时延与顺序**：miss 与响应同拍；PTW 请求在响应拍之后仍可保持，直到 PTW 返回匹配或请求被 kill。

**边界与恢复**：kill 抑制 PTW 请求；预检查 pf/gpf/af 存在时 miss 被屏蔽；prefetch 请求不因 gpf 产生 GPA 请求；同拍 PTW 返回匹配时不再发起。

**配置裁剪**：翻译关闭时不产生 miss 与 PTW 请求；s2xlate 决定 PTW 请求的翻译阶段。

**证据**：E-RTL-04、E-REL-24FF453B0578。完整位置见附录 C。

### P-REFILL：PTW 结果回填与目标接受

PTW 返回的有效 PTE 在满足写门控时写入存储的替换项，完成目标接受。

**激励条件**：`ptw.resp_valid` 为高、返回不是 `getGpa`、当前无 GPA 记账或 GPA 记账与返回匹配，且本拍没有 SFENCE/HFENCE 或 CSR changed 事件。

**处理过程**：用替换索引状态选择写入项；同一拍把一级/二级标签、ASID/VMID、PPN、PBMT、权限、级别与索引位写入该 48 项存储；同拍该项从查找结果中排除。

**输出与状态结果**：存储项更新完成，后续请求可命中；本拍写门控不成立时 PTW 结果不写入，模块保持原存储内容。

**时延与顺序**：PTW 返回拍写入，下一拍起对查找可见；写与查找同拍时查找排除被写项。

**边界与恢复**：SFENCE/HFENCE、satp/vsatp/hgatp changed 或 virt_changed 的拍抑制写；`getGpa` 返回不回填；复位把替换状态与全部有效位清零。

**配置裁剪**：replace 索引来自树形最近使用状态，容量固定 48 项；回填数据宽度由 PTE 字段固定。

**证据**：E-RTL-05、E-REL-2AC5E7936E16、E-REL-6372981511F4。完整位置见附录 C。

### P-PERM：权限检查与异常

对命中或旁路得到的权限位按请求命令产生页错误、访问错误与 guest 页错误。

**激励条件**：请求有效且翻译使能；权限字段来自存储命中项或 PTW 旁路快照。

**处理过程**：按 `cmd` 区分 load、store、instruction；结合特权模式、SUM/MXR、VMXR、页表权限、A/D 位和 s2xlate 计算 pf/af/gpf；非叶 PTE 与 fake PTE 抑制普通页错误并给出 `isForVSnonLeafPTE`。

**输出与状态结果**：`requestorN.resp_bits_excp_0_pf_ld/pf_st`、`af_ld/af_st`、`gpf_ld/gpf_st` 与 `isHyper` 同响应输出；`pbmt_0` 按 s2xlate 选择一级/二级或合并 PBMT。

**时延与顺序**：异常与响应同拍；预检查异常在请求寄存拍锁存，响应拍按命令掩码输出。

**边界与恢复**：预检查 pf/gpf/af 抑制 miss；af 抑制 pf 和 gpf；G-stage 页错误可触发 GPA 获取。复位清除异常寄存。

**配置裁剪**：`translateEnable` 关闭时 PBMT 输出为 0；SUM/MXR/VMXR 与特权模式来自延迟后的 CSR。

**证据**：E-RTL-06、E-REL-0C0BA7364AD6、E-REL-24FF453B0578。完整位置见附录 C。

### P-GPA：两级翻译 GPA 获取与 gpaddr

G-stage 页错误且请求可获取 GPA 时，模块向 PTW 请求 GPA 并在 `gpaddr` 返回 guest 物理地址。

**激励条件**：已命中但存在 gpf，s2xlate 非 2，请求不是 prefetch，且请求的 ROB 标记与 `rob.pending` 匹配或请求为 instruction 类命令。

**处理过程**：记录 VPN 与 s2xlate 到 GPA 槽，向 PTW 发起 `getGpa` 请求；PTW 返回匹配的 GPA 后锁存 guest 页号，与页内偏移拼接；在整个过程中把异常响应延迟一拍。

**输出与状态结果**：`requestorN.resp_bits_gpaddr_0` 在 GPA 可用时由 guest VPN 与偏移组成；`gpf_ld/gpf_st` 与 `isHyper` 同拍给出，`vaNeedExt` 为预检查结果的取反。

**时延与顺序**：GPA 可用时响应相对普通路径多一拍；GPA 槽满或不能获取 GPA 时模块抑制重复 GPA 请求并要求上游重放。

**边界与恢复**：redirect/kill 与 pending 不匹配时取消或重放 GPA 记账；`need_gpa_count` 满时清除记账；复位清除 GPA 槽。

**配置裁剪**：仅两级翻译或 G-stage 使能时 GPA 路径有意义；无 VS 时 `getGpa` 不置位。

**证据**：E-RTL-07、E-RTL-04、E-REL-24FF453B0578。完整位置见附录 C。

### P-FLUSH：SFENCE/HFENCE 失效

SFENCE/HFENCE 请求经两级延迟后清除匹配存储项。

**激励条件**：`flush.sfence_valid` 为高；`rs1`、`rs2`、`hv`、`hg`、`addr`、`id` 选择失效范围。

**处理过程**：SFENCE（非 hv/hg）按全局、ASID、地址或页表级别匹配清除；HFENCE.VV 按 VMID/ASID 清除 VS 项；HFENCE.GV 按 VMID 或全局清除 G-stage 项；`priv_fenceVirt` 与 `mbmc_BME` 参与虚拟化范围判定。

**输出与状态结果**：匹配项的有效位在后续拍被清除，之后的请求不再命中；失效拍同时抑制 PTW 回填。

**时延与顺序**：端口 SFENCE 经两个寄存器级到达存储，因此失效在 2 拍后生效；期间到达的请求仍可使用旧项。

**边界与恢复**：`hg`、`hv` 选择不同失效语义；global 项可被更宽范围清除；复位清除所有项，覆盖 flush 的最终效果。

**配置裁剪**：`priv_fenceVirt` 与 `mbmc` 配置改变失效范围；无对应模式时相应比较不成立。

**证据**：E-RTL-08、E-REL-6372981511F4、E-REL-C83A02980C7F。完整位置见附录 C。

### P-RESET：复位、kill 与 redirect 处理

复位清除有效状态；kill 与 redirect 控制 PTW/GPA 发起与重放，但不伪造响应。

**激励条件**：`control.reset` 为高；或请求拍出现 `requestorN.req_kill`；或 `redirect`/`rob.pending` 与请求 ROB 标记比较。

**处理过程**：异步复位清零响应 valid、请求级有效、GPA 槽与存储有效位；kill 参与 PTW 请求抑制；redirect 用于判定请求是否失效并抑制 miss/GPA 记账。

**输出与状态结果**：复位期间 `resp_valid` 与 `pmp_valid` 为低，存储清空；kill 的请求仍可能返回响应，但其 PTW 请求被抑制；redirect 后的失效请求不再产生新的 GPA 记账。

**时延与顺序**：复位异步生效，释放后第一拍起重新接受请求；kill/redirect 与请求同拍组合判定。

**边界与恢复**：复位不覆盖 SFENCE/CSR 两级延迟寄存器，环境必须在复位后重新驱动这些输入；kill 不清除已寄存响应，消费者必须自行丢弃。

**配置裁剪**：复位行为与配置无关；kill/redirect 仅影响发起与记账，不改变存储内容。

**证据**：E-RTL-09、E-RTL-04、E-REL-28DF45AFF680。完整位置见附录 C。

### P-PMP：PMP 请求输出

PMP 输出与响应同拍给出物理地址、命令与特权模式。

**激励条件**：请求级有效；地址来自命中/旁路或未翻译的虚拟地址。

**处理过程**：把响应 `paddr`、请求 `cmd` 和 `pmpMode` 组合输出到对应端口的 PMP 接口；`pmpMode` 在 prefetch 或非 hyper 请求时取 dmode，否则取 SPVP。

**输出与状态结果**：`pmpN.port_valid` 等于对应 `resp_valid`；`addr` 与 `cmd` 与响应一致；`pmp.mode` 为 2 位特权模式。

**时延与顺序**：与响应同拍，无额外延迟；未命中时仍输出当前可用地址。

**边界与恢复**：复位与响应 valid 同步清除；kill 不抑制 PMP 输出。

**配置裁剪**：hyperinst 与 prefetch 决定 pmpMode 选择；CSR 特权输入来自两级延迟。

**证据**：E-RTL-10、E-RTL-03。完整位置见附录 C。

### P-PERF：性能计数输出

两路 6 位性能计数样本分别统计翻译请求与 PTW 请求。

**激励条件**：每个上升沿。

**处理过程**：第一路统计两个端口 `translateEnable` 与已接受请求的组合，第二路统计两个 `ptw.reqN_valid` 的和；两级寄存后零扩展为 6 位输出。

**输出与状态结果**：`perf.counter` 的两路 6 位值每拍更新，反映对应事件的每拍数量而非累计值。

**时延与顺序**：相对事件有两级流水延迟；计数宽度 6 位，实际使用低 2 位。

**边界与恢复**：复位把计数寄存清零；kill/redirect 通过影响 PTW 请求间接影响第二路。

**配置裁剪**：`translateEnable` 由 CSR 模式决定；无翻译时第一路不计数。

**证据**：E-RTL-11。完整位置见附录 C。

## 验证策略与 Testplan

### 验证策略

用参考模型或记分板比较响应地址、异常与 miss；用断言检查 valid 时序、PTW 请求与回填门控、flush 抑制和复位；用覆盖检查命中、未命中、旁路、两级 GPA 与边界。所有检查当前仅为计划，未编译或运行。P0 关注地址、顺序与死锁；P1 关注异常、GPA、flush 与边界；P2 关注 PMP 与性能计数可观测性。

**优先级原则**

- `P0`：翻译结果错误、响应丢失、PTW 重复请求或存储被错误清除。
- `P1`：权限异常、GPA 记账、flush 范围、复位与边界条件。
- `P2`：PMP 镜像与性能计数的可观测性。

### 验证架构与采样点

| 组件 | 责任 | 输入 / 输出 | 采样点或工件 |
| --- | --- | --- | --- |
| `stimulus` | 产生合法与边界请求、CSR、flush 与 PTW 返回 | `requestorN.req`、`config.csr`、`flush.sfence`、`ptw.resp` | 输入拍 |
| `monitor` | 采集接受、响应、PTW 请求与回填写 | 全部逻辑接口 | `resp_valid`、`ptw.reqN_valid`、`ptw.resp_valid` |
| `checker` | 比较地址、异常、miss 与顺序 | monitor / reference | 记分板与断言日志 |
| `formal harness` | 绑定时钟复位、约束输入稳定性、观察响应 | DUT / assumptions | 未编译 |

### 功能分组

`<FG-API>`

- FC-REQUEST-CONTRACT：请求端口 valid-only 接受与 payload 稳定。

`<FG-CORE>`

- FC-TRANSLATE：命中翻译与 PTW 旁路。
- FC-MISS-PTW：未命中、PTW 请求与回填。
- FC-PERM：权限异常与两级 GPA。
- FC-FLUSH：SFENCE/HFENCE 失效。
- FC-PMP：PMP 输出镜像。
- FC-PERF：性能计数。

`<FG-RECOVERY>`

- FC-RECOVERY：复位、kill 与 redirect。

### Testplan

| 优先级 | FC | CK | Style | 关联行为 | 检查机制 | 激励 / 前置条件 | 可观察结果 | Coverage / 场景 | 关闭标准 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| P0 | `FC-REQUEST-CONTRACT` | `CK-API-INPUT` | Assume | `P-REQUEST-ACCEPT` | Assertion | valid 期间 payload 稳定、无 ready | `requestorN.resp_valid` 下一拍 | `COV-NORMAL` / `CASE-NORMAL` | 断言编译并通过、无未定义输入 |
| P0 | `FC-TRANSLATE` | `CK-EVENT-TRANSLATE` | Seq | `P-TRANSLATE`、`P-BYPASS` | Scoreboard | 预置命中项或 PTW 旁路 | paddr、pbmt、miss | `COV-NORMAL` / `CASE-NORMAL`、`CASE-BYPASS` | 所有比较一致 |
| P0 | `FC-MISS-PTW` | `CK-MISS-PTW` | Assert | `P-MISS-PTW` | Assertion | 空存储或标签不匹配 | `ptw.reqN_valid`、vpn、s2xlate | `COV-MISS` / `CASE-MISS` | 无多余或缺失请求 |
| P1 | `FC-MISS-PTW` | `CK-REFILL` | Assert | `P-REFILL` | Assertion | PTW 返回且无 flush/配置变化 | 写门控与后续命中 | `COV-MISS` / `CASE-MISS` | 写门控与命中一致 |
| P1 | `FC-PERM` | `CK-PERM` | Seq | `P-PERM` | Scoreboard | 构造 pf/af/gpf 权限组合 | 异常位与 isForVSnonLeafPTE | `COV-PERM` / `CASE-PERM` | 异常集合一致 |
| P1 | `FC-PERM` | `CK-GPA` | Seq | `P-GPA` | Scoreboard | 两级 gpf 且 ROB 匹配 | `gpaddr`、gpf、vaNeedExt | `COV-GPA` / `CASE-GPA` | GPA 匹配且无非预期重放 |
| P1 | `FC-FLUSH` | `CK-FLUSH` | Seq | `P-FLUSH` | Assertion + scoreboard | 选择 rs1/rs2/hv/hg 范围 | 后续 miss 与回填抑制 | `COV-FLUSH` / `CASE-FLUSH` | 目标项失效、非目标项保留 |
| P1 | `FC-RECOVERY` | `CK-RESET` | Assert | `P-RESET` | Assertion | 复位、kill、redirect | valid 清除、PTW 抑制 | `COV-RECOVERY` / `CASE-RECOVERY` | 复位与取消行为一致 |
| P2 | `FC-PMP` | `CK-PMP` | Assert | `P-PMP` | Assertion | 任意有效请求 | pmp valid/addr/cmd/mode | `COV-NORMAL` / `CASE-NORMAL` | 与响应同拍一致 |
| P2 | `FC-PERF` | `CK-PERF` | Assert | `P-PERF` | Assertion | 连续请求与 PTW 请求 | `perf.counter` 两路计数 | `COV-NORMAL` / `CASE-NORMAL` | 计数与事件数一致 |
| P2 | `FC-TRANSLATE` | `CK-COVER-BOUNDARY` | Cover | `P-TRANSLATE` | Coverage | 最大 VA、背靠背请求、同拍回填 | 命中与未命中采样 | `COV-BOUNDARY` / `CASE-BOUNDARY` | 边界分箱命中 |

### Coverage Summary

| Coverage ID | 目标行为 | 观察事件 | 重要取值 / 分箱 | 依赖 / 交叉 | 非法 / 忽略条件 | 有效性保护 | 关闭标准 | 状态 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `COV-NORMAL` | 命中翻译与旁路 | `resp_valid` 且检查通过 | s2xlate=0/1/2/3、load/store | 端口 x 翻译模式 | 未知输入不采样 | 记分板通过 | 全部分箱命中 | Planned |
| `COV-MISS` | 未命中、PTW 与回填 | `ptw.reqN_valid` 与 `ptw.resp_valid` | 空存储、标签不匹配、flush 抑制写 | 端口 x 未命中类型 | kill/预检查屏蔽不计 | 断言通过 | 各分箱命中 | Planned |
| `COV-PERM` | 权限异常 | `resp_valid` 且异常位有效 | pf/af/gpf、load/store | 异常类型 x 模式 | 非叶/fake PTE 分开 | 异常比较通过 | 各异常分箱命中 | Planned |
| `COV-GPA` | 两级 GPA | `getGpa` 请求与匹配返回 | ROB 匹配/不匹配、单槽满 | 端口 x s2xlate | redirect 取消不计 | GPA 比较通过 | 分箱命中 | Planned |
| `COV-FLUSH` | SFENCE/HFENCE | 失效拍与后续请求 | rs1/rs2/hv/hg 组合 | 范围 x 项类型 | 非匹配项不采样 | 失效检查通过 | 分箱命中 | Planned |
| `COV-BOUNDARY` | 边界与同拍竞争 | 最大 VA、背靠背、同拍写读 | VA 最大值、连续 valid | 端口 x 边界 | 未知输入不采样 | 检查通过 | 分箱命中 | Planned |
| `COV-RECOVERY` | 复位与取消 | 复位释放、kill、redirect | reset、kill、redirect | 事件 x 在途请求 | 复位中不采样 | 恢复检查通过 | 分箱命中 | Planned |

## 形式化属性契约

### 契约边界与执行条件

| 项目 | 约束或定义 | 依据 / 状态 |
| --- | --- | --- |
| 时钟与复位 | 上升沿同步；`reset` 异步高有效，复位期间无有效响应 | `E-RTL-09` |
| X 态与未知值 | 仅在输入已知且稳定时采样；延迟寄存器无复位，复位后需重新驱动 | `OPEN-ENV-01` |
| 公平性与等待界限 | PTW 与 GPA 请求要求最终响应；单 GPA 槽，未获 GPA 时由上游重放 | `OPEN-GPA-01` |
| Harness 边界 | 绑定 TLB_2 顶层，约束请求 payload 稳定、PTW 返回合法 | `E-RTL-01` |

### 属性实现状态

| CK | 类型 | 契约 | 当前实现 | 属性状态 | 签核状态 |
| --- | --- | --- | --- | --- | --- |
| `CK-API-INPUT` | Assume | valid 期间 payload 稳定、无 ready 依赖 | 未实现 | Planned | OPEN |
| `CK-EVENT-TRANSLATE` | Assert | resp_valid 对应上一拍请求，地址与 miss 正确 | 未实现 | Planned | OPEN |
| `CK-MISS-PTW` | Assert | 未命中且未 kill 时请求 PTW，且不重复 | 未实现 | Planned | OPEN |
| `CK-REFILL` | Assert | 回填仅在门控成立时写入 | 未实现 | Planned | OPEN |
| `CK-PERM` | Assert | 异常集合与命令/权限一致 | 未实现 | Planned | OPEN |
| `CK-GPA` | Assert | GPA 匹配时 gpaddr 正确或要求重放 | 未实现 | Planned | OPEN |
| `CK-FLUSH` | Assert | 失效范围内项不再命中 | 未实现 | Planned | OPEN |
| `CK-RESET` | Assert | 复位清除有效状态且不产生响应 | 未实现 | Planned | OPEN |
| `CK-PMP` | Assert | pmp 输出与响应同拍一致 | 未实现 | Planned | OPEN |
| `CK-COVER-BOUNDARY` | Cover | 边界与同拍竞争可达 | 未实现 | Planned | OPEN |

### Assume

CK-API-INPUT：请求端在 valid 有效期间保持 payload 稳定，且不假设存在 ready 背压；PTW 在 resp_valid 拍提供合法 payload；CSR 与 SFENCE 在复位后、首次使用前被稳定驱动。延迟寄存器不复位这一事实使上述稳定性成为必要环境假设。

### Assert

CK-EVENT-TRANSLATE 检查 `resp_valid` 与上一拍入口 valid 的一一对应及地址拼接；CK-MISS-PTW/ CK-REFILL 检查未命中请求、写门控与同拍查找排除；CK-PERM/CK-GPA 检查异常与 GPA 组合；CK-FLUSH 检查失效范围；CK-RESET 检查复位期间无有效响应；CK-PMP 检查镜像一致性。属性尚未实现或运行。

### Cover

CK-COVER-BOUNDARY：在有效请求且检查通过时到达最大 VA、背靠背 valid 与同拍回填/查找。此处仅定义目标，无覆盖结果。

## Sign-off 与开放项

### 开放项

| ID | 缺口或问题 | 影响 | 关闭动作与所需证据 | 状态 |
| --- | --- | --- | --- | --- |
| `OPEN-SIM-01` | 未运行仿真与回归 | 功能签核 | 搭建测试平台并运行 Testplan 场景，保存日志 | Open |
| `OPEN-FORMAL-01` | 未编译或运行 SVA/formal | Formal / assertion | 实现上述属性并运行证明或模型检查 | Open |
| `OPEN-COV-01` | 未运行覆盖率统计 | Regression / coverage | 运行覆盖并保存数据库 | Open |
| `OPEN-ENV-01` | SFENCE/CSR 两级延迟寄存器无复位，复位后需外部先驱动稳定 | 复位后首批请求与 flush 语义 | 仿真确认复位后输入驱动时序，或补充复位假设测试 | Open |
| `OPEN-GPA-01` | GPA 单槽与 need_replay 依赖上游重放协议，未由仿真确认 | 两级翻译与重放 | 覆盖 GPA 槽满、ROB 不匹配与重放场景 | Open |

### 签核状态

| 项目 | 状态 | 依据 |
| --- | --- | --- |
| I/O mapping | Pass | 附录 A / `E-RTL-01` |
| Testplan | Review | `FC-*` / `CK-*` 追溯 |
| Formal / assertion | Unrun | `OPEN-FORMAL-01` |
| Regression / coverage | Unrun | `OPEN-SIM-01` / `OPEN-COV-01` |
| 当前文档状态 | Draft | `OPEN-SIM-01`、`OPEN-FORMAL-01` |

## 附录 A：I/O 定义与接口约束

| IO-ID | 正文逻辑接口 | 源字段 / 端口分组 | 定义位置 | 方向 / 位宽 | 配置状态 | 精确 RTL I/O | 协议 / 对端 | 证据 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `IO-000` | `control.clock` | 控制 | `inputs/TLB_2/TLB_2.sv:47` | `I/1` | Generated | `clock` | 时钟 | `E-RTL-01` |
| `IO-001` | `control.reset` | 控制 | `inputs/TLB_2/TLB_2.sv:48` | `I/1` | Generated | `reset` | 异步高有效复位 | `E-RTL-01` |
| `IO-002` | `flush.sfence` | Flush | `inputs/TLB_2/TLB_2.sv:49` | `I/1` | Generated | `io_sfence_valid` | SFENCE/HFENCE 请求（来自 MMU/CSR） | `E-RTL-01` |
| `IO-003` | `flush.sfence` | Flush | `inputs/TLB_2/TLB_2.sv:50` | `I/1` | Generated | `io_sfence_bits_rs1` | SFENCE rs1 选择 | `E-RTL-01` |
| `IO-004` | `flush.sfence` | Flush | `inputs/TLB_2/TLB_2.sv:51` | `I/1` | Generated | `io_sfence_bits_rs2` | SFENCE rs2 选择 | `E-RTL-01` |
| `IO-005` | `flush.sfence` | Flush | `inputs/TLB_2/TLB_2.sv:52` | `I/50` | Generated | `io_sfence_bits_addr` | 失效地址 | `E-RTL-01` |
| `IO-006` | `flush.sfence` | Flush | `inputs/TLB_2/TLB_2.sv:53` | `I/16` | Generated | `io_sfence_bits_id` | ASID/VMID 选择 | `E-RTL-01` |
| `IO-007` | `flush.sfence` | Flush | `inputs/TLB_2/TLB_2.sv:54` | `I/1` | Generated | `io_sfence_bits_hv` | HFENCE.VV 标志 | `E-RTL-01` |
| `IO-008` | `flush.sfence` | Flush | `inputs/TLB_2/TLB_2.sv:55` | `I/1` | Generated | `io_sfence_bits_hg` | HFENCE.GV 标志 | `E-RTL-01` |
| `IO-009` | `config.csr` | CSR 配置 | `inputs/TLB_2/TLB_2.sv:56` | `I/4` | Generated | `io_csr_satp_mode` | 来自 CSR 的 satp 模式 | `E-RTL-01` |
| `IO-010` | `config.csr` | CSR 配置 | `inputs/TLB_2/TLB_2.sv:57` | `I/16` | Generated | `io_csr_satp_asid` | satp ASID | `E-RTL-01` |
| `IO-011` | `config.csr` | CSR 配置 | `inputs/TLB_2/TLB_2.sv:58` | `I/1` | Generated | `io_csr_satp_changed` | satp 变化 | `E-RTL-01` |
| `IO-012` | `config.csr` | CSR 配置 | `inputs/TLB_2/TLB_2.sv:59` | `I/4` | Generated | `io_csr_vsatp_mode` | vsatp 模式 | `E-RTL-01` |
| `IO-013` | `config.csr` | CSR 配置 | `inputs/TLB_2/TLB_2.sv:60` | `I/16` | Generated | `io_csr_vsatp_asid` | vsatp ASID | `E-RTL-01` |
| `IO-014` | `config.csr` | CSR 配置 | `inputs/TLB_2/TLB_2.sv:61` | `I/1` | Generated | `io_csr_vsatp_changed` | vsatp 变化 | `E-RTL-01` |
| `IO-015` | `config.csr` | CSR 配置 | `inputs/TLB_2/TLB_2.sv:62` | `I/4` | Generated | `io_csr_hgatp_mode` | hgatp 模式 | `E-RTL-01` |
| `IO-016` | `config.csr` | CSR 配置 | `inputs/TLB_2/TLB_2.sv:63` | `I/16` | Generated | `io_csr_hgatp_vmid` | hgatp VMID | `E-RTL-01` |
| `IO-017` | `config.csr` | CSR 配置 | `inputs/TLB_2/TLB_2.sv:64` | `I/1` | Generated | `io_csr_hgatp_changed` | hgatp 变化 | `E-RTL-01` |
| `IO-018` | `config.csr` | CSR 配置 | `inputs/TLB_2/TLB_2.sv:65` | `I/1` | Generated | `io_csr_mbmc_BME` | MBM C BME | `E-RTL-01` |
| `IO-019` | `config.csr` | CSR 配置 | `inputs/TLB_2/TLB_2.sv:66` | `I/1` | Generated | `io_csr_mbmc_CMODE` | MBM C CMODE | `E-RTL-01` |
| `IO-020` | `config.csr` | CSR 配置 | `inputs/TLB_2/TLB_2.sv:67` | `I/1` | Generated | `io_csr_priv_mxr` | MXR | `E-RTL-01` |
| `IO-021` | `config.csr` | CSR 配置 | `inputs/TLB_2/TLB_2.sv:68` | `I/1` | Generated | `io_csr_priv_sum` | SUM | `E-RTL-01` |
| `IO-022` | `config.csr` | CSR 配置 | `inputs/TLB_2/TLB_2.sv:69` | `I/1` | Generated | `io_csr_priv_vmxr` | VMXR | `E-RTL-01` |
| `IO-023` | `config.csr` | CSR 配置 | `inputs/TLB_2/TLB_2.sv:70` | `I/1` | Generated | `io_csr_priv_vsum` | VSUM | `E-RTL-01` |
| `IO-024` | `config.csr` | CSR 配置 | `inputs/TLB_2/TLB_2.sv:71` | `I/1` | Generated | `io_csr_priv_virt` | 虚拟化状态 | `E-RTL-01` |
| `IO-025` | `config.csr` | CSR 配置 | `inputs/TLB_2/TLB_2.sv:72` | `I/1` | Generated | `io_csr_priv_virt_changed` | 虚拟化状态变化 | `E-RTL-01` |
| `IO-026` | `config.csr` | CSR 配置 | `inputs/TLB_2/TLB_2.sv:73` | `I/1` | Generated | `io_csr_priv_fenceVirt` | 虚拟化 fence 配置 | `E-RTL-01` |
| `IO-027` | `config.csr` | CSR 配置 | `inputs/TLB_2/TLB_2.sv:74` | `I/1` | Generated | `io_csr_priv_spvp` | SPVP | `E-RTL-01` |
| `IO-028` | `config.csr` | CSR 配置 | `inputs/TLB_2/TLB_2.sv:75` | `I/2` | Generated | `io_csr_priv_imode` | 中断特权模式 | `E-RTL-01` |
| `IO-029` | `config.csr` | CSR 配置 | `inputs/TLB_2/TLB_2.sv:76` | `I/2` | Generated | `io_csr_priv_dmode` | 调试/当前特权模式 | `E-RTL-01` |
| `IO-030` | `config.csr` | CSR 配置 | `inputs/TLB_2/TLB_2.sv:77` | `I/2` | Generated | `io_csr_pmm_mseccfg` | PMM mseccfg | `E-RTL-01` |
| `IO-031` | `config.csr` | CSR 配置 | `inputs/TLB_2/TLB_2.sv:78` | `I/2` | Generated | `io_csr_pmm_menvcfg` | PMM menvcfg | `E-RTL-01` |
| `IO-032` | `config.csr` | CSR 配置 | `inputs/TLB_2/TLB_2.sv:79` | `I/2` | Generated | `io_csr_pmm_henvcfg` | PMM henvcfg | `E-RTL-01` |
| `IO-033` | `config.csr` | CSR 配置 | `inputs/TLB_2/TLB_2.sv:80` | `I/2` | Generated | `io_csr_pmm_hstatus` | PMM hstatus | `E-RTL-01` |
| `IO-034` | `config.csr` | CSR 配置 | `inputs/TLB_2/TLB_2.sv:81` | `I/2` | Generated | `io_csr_pmm_senvcfg` | PMM senvcfg | `E-RTL-01` |
| `IO-035` | `requestor0.req` | 请求端口 0 | `inputs/TLB_2/TLB_2.sv:82` | `I/1` | Generated | `io_requestor_0_req_valid` | valid-only 请求，无 ready | `E-RTL-01` |
| `IO-036` | `requestor0.req` | 请求端口 0 | `inputs/TLB_2/TLB_2.sv:83` | `I/50` | Generated | `io_requestor_0_req_bits_vaddr` | 虚拟地址 | `E-RTL-01` |
| `IO-037` | `requestor0.req` | 请求端口 0 | `inputs/TLB_2/TLB_2.sv:84` | `I/64` | Generated | `io_requestor_0_req_bits_fullva` | 完整 VA | `E-RTL-01` |
| `IO-038` | `requestor0.req` | 请求端口 0 | `inputs/TLB_2/TLB_2.sv:85` | `I/1` | Generated | `io_requestor_0_req_bits_checkfullva` | 完整 VA 检查使能 | `E-RTL-01` |
| `IO-039` | `requestor0.req` | 请求端口 0 | `inputs/TLB_2/TLB_2.sv:86` | `I/3` | Generated | `io_requestor_0_req_bits_cmd` | 访问命令 | `E-RTL-01` |
| `IO-040` | `requestor0.req` | 请求端口 0 | `inputs/TLB_2/TLB_2.sv:87` | `I/1` | Generated | `io_requestor_0_req_bits_hyperinst` | hyperinst | `E-RTL-01` |
| `IO-041` | `requestor0.req` | 请求端口 0 | `inputs/TLB_2/TLB_2.sv:88` | `I/1` | Generated | `io_requestor_0_req_bits_isPrefetch` | 预取标志 | `E-RTL-01` |
| `IO-042` | `requestor0.req` | 请求端口 0 | `inputs/TLB_2/TLB_2.sv:89` | `I/1` | Generated | `io_requestor_0_req_bits_debug_robIdx_flag` | ROB 索引 flag | `E-RTL-01` |
| `IO-043` | `requestor0.req` | 请求端口 0 | `inputs/TLB_2/TLB_2.sv:90` | `I/8` | Generated | `io_requestor_0_req_bits_debug_robIdx_value` | ROB 索引值 | `E-RTL-01` |
| `IO-044` | `requestor0.req` | 请求端口 0 | `inputs/TLB_2/TLB_2.sv:91` | `I/1` | Generated | `io_requestor_0_req_bits_debug_robIdx_isFormer` | ROB former 标志 | `E-RTL-01` |
| `IO-045` | `requestor0.req` | 请求端口 0 | `inputs/TLB_2/TLB_2.sv:92` | `I/1` | Generated | `io_requestor_0_req_kill` | 请求取消 | `E-RTL-01` |
| `IO-046` | `requestor0.resp` | 响应端口 0 | `inputs/TLB_2/TLB_2.sv:93` | `O/1` | Generated | `io_requestor_0_resp_valid` | 单拍 valid 响应 | `E-RTL-01` |
| `IO-047` | `requestor0.resp` | 响应端口 0 | `inputs/TLB_2/TLB_2.sv:94` | `O/48` | Generated | `io_requestor_0_resp_bits_paddr_0` | 物理地址 | `E-RTL-01` |
| `IO-048` | `requestor0.resp` | 响应端口 0 | `inputs/TLB_2/TLB_2.sv:95` | `O/64` | Generated | `io_requestor_0_resp_bits_gpaddr_0` | guest 物理地址 | `E-RTL-01` |
| `IO-049` | `requestor0.resp` | 响应端口 0 | `inputs/TLB_2/TLB_2.sv:96` | `O/64` | Generated | `io_requestor_0_resp_bits_fullva` | 有效完整 VA | `E-RTL-01` |
| `IO-050` | `requestor0.resp` | 响应端口 0 | `inputs/TLB_2/TLB_2.sv:97` | `O/2` | Generated | `io_requestor_0_resp_bits_pbmt_0` | PBMT | `E-RTL-01` |
| `IO-051` | `requestor0.resp` | 响应端口 0 | `inputs/TLB_2/TLB_2.sv:98` | `O/1` | Generated | `io_requestor_0_resp_bits_miss` | 未命中 | `E-RTL-01` |
| `IO-052` | `requestor0.resp` | 响应端口 0 | `inputs/TLB_2/TLB_2.sv:99` | `O/1` | Generated | `io_requestor_0_resp_bits_isForVSnonLeafPTE` | 非叶/fake PTE 标志 | `E-RTL-01` |
| `IO-053` | `requestor0.resp` | 响应端口 0 | `inputs/TLB_2/TLB_2.sv:100` | `O/1` | Generated | `io_requestor_0_resp_bits_excp_0_vaNeedExt` | VA 扩展状态 | `E-RTL-01` |
| `IO-054` | `requestor0.resp` | 响应端口 0 | `inputs/TLB_2/TLB_2.sv:101` | `O/1` | Generated | `io_requestor_0_resp_bits_excp_0_isHyper` | hyper 访问标志 | `E-RTL-01` |
| `IO-055` | `requestor0.resp` | 响应端口 0 | `inputs/TLB_2/TLB_2.sv:102` | `O/1` | Generated | `io_requestor_0_resp_bits_excp_0_gpf_ld` | guest 页错误（load） | `E-RTL-01` |
| `IO-056` | `requestor0.resp` | 响应端口 0 | `inputs/TLB_2/TLB_2.sv:103` | `O/1` | Generated | `io_requestor_0_resp_bits_excp_0_gpf_st` | guest 页错误（store） | `E-RTL-01` |
| `IO-057` | `requestor0.resp` | 响应端口 0 | `inputs/TLB_2/TLB_2.sv:104` | `O/1` | Generated | `io_requestor_0_resp_bits_excp_0_pf_ld` | 页错误（load） | `E-RTL-01` |
| `IO-058` | `requestor0.resp` | 响应端口 0 | `inputs/TLB_2/TLB_2.sv:105` | `O/1` | Generated | `io_requestor_0_resp_bits_excp_0_pf_st` | 页错误（store） | `E-RTL-01` |
| `IO-059` | `requestor0.resp` | 响应端口 0 | `inputs/TLB_2/TLB_2.sv:106` | `O/1` | Generated | `io_requestor_0_resp_bits_excp_0_af_ld` | 访问错误（load） | `E-RTL-01` |
| `IO-060` | `requestor0.resp` | 响应端口 0 | `inputs/TLB_2/TLB_2.sv:107` | `O/1` | Generated | `io_requestor_0_resp_bits_excp_0_af_st` | 访问错误（store） | `E-RTL-01` |
| `IO-061` | `requestor1.req` | 请求端口 1 | `inputs/TLB_2/TLB_2.sv:108` | `I/1` | Generated | `io_requestor_1_req_valid` | valid-only 请求，无 ready | `E-RTL-01` |
| `IO-062` | `requestor1.req` | 请求端口 1 | `inputs/TLB_2/TLB_2.sv:109` | `I/50` | Generated | `io_requestor_1_req_bits_vaddr` | 虚拟地址 | `E-RTL-01` |
| `IO-063` | `requestor1.req` | 请求端口 1 | `inputs/TLB_2/TLB_2.sv:110` | `I/64` | Generated | `io_requestor_1_req_bits_fullva` | 完整 VA | `E-RTL-01` |
| `IO-064` | `requestor1.req` | 请求端口 1 | `inputs/TLB_2/TLB_2.sv:111` | `I/1` | Generated | `io_requestor_1_req_bits_checkfullva` | 完整 VA 检查使能 | `E-RTL-01` |
| `IO-065` | `requestor1.req` | 请求端口 1 | `inputs/TLB_2/TLB_2.sv:112` | `I/3` | Generated | `io_requestor_1_req_bits_cmd` | 访问命令 | `E-RTL-01` |
| `IO-066` | `requestor1.req` | 请求端口 1 | `inputs/TLB_2/TLB_2.sv:113` | `I/1` | Generated | `io_requestor_1_req_bits_hyperinst` | hyperinst | `E-RTL-01` |
| `IO-067` | `requestor1.req` | 请求端口 1 | `inputs/TLB_2/TLB_2.sv:114` | `I/1` | Generated | `io_requestor_1_req_bits_isPrefetch` | 预取标志 | `E-RTL-01` |
| `IO-068` | `requestor1.req` | 请求端口 1 | `inputs/TLB_2/TLB_2.sv:115` | `I/1` | Generated | `io_requestor_1_req_bits_debug_robIdx_flag` | ROB 索引 flag | `E-RTL-01` |
| `IO-069` | `requestor1.req` | 请求端口 1 | `inputs/TLB_2/TLB_2.sv:116` | `I/8` | Generated | `io_requestor_1_req_bits_debug_robIdx_value` | ROB 索引值 | `E-RTL-01` |
| `IO-070` | `requestor1.req` | 请求端口 1 | `inputs/TLB_2/TLB_2.sv:117` | `I/1` | Generated | `io_requestor_1_req_bits_debug_robIdx_isFormer` | ROB former 标志 | `E-RTL-01` |
| `IO-071` | `requestor1.req` | 请求端口 1 | `inputs/TLB_2/TLB_2.sv:118` | `I/1` | Generated | `io_requestor_1_req_kill` | 请求取消 | `E-RTL-01` |
| `IO-072` | `requestor1.resp` | 响应端口 1 | `inputs/TLB_2/TLB_2.sv:119` | `O/1` | Generated | `io_requestor_1_resp_valid` | 单拍 valid 响应 | `E-RTL-01` |
| `IO-073` | `requestor1.resp` | 响应端口 1 | `inputs/TLB_2/TLB_2.sv:120` | `O/48` | Generated | `io_requestor_1_resp_bits_paddr_0` | 物理地址 | `E-RTL-01` |
| `IO-074` | `requestor1.resp` | 响应端口 1 | `inputs/TLB_2/TLB_2.sv:121` | `O/64` | Generated | `io_requestor_1_resp_bits_gpaddr_0` | guest 物理地址 | `E-RTL-01` |
| `IO-075` | `requestor1.resp` | 响应端口 1 | `inputs/TLB_2/TLB_2.sv:122` | `O/64` | Generated | `io_requestor_1_resp_bits_fullva` | 有效完整 VA | `E-RTL-01` |
| `IO-076` | `requestor1.resp` | 响应端口 1 | `inputs/TLB_2/TLB_2.sv:123` | `O/2` | Generated | `io_requestor_1_resp_bits_pbmt_0` | PBMT | `E-RTL-01` |
| `IO-077` | `requestor1.resp` | 响应端口 1 | `inputs/TLB_2/TLB_2.sv:124` | `O/1` | Generated | `io_requestor_1_resp_bits_miss` | 未命中 | `E-RTL-01` |
| `IO-078` | `requestor1.resp` | 响应端口 1 | `inputs/TLB_2/TLB_2.sv:125` | `O/1` | Generated | `io_requestor_1_resp_bits_isForVSnonLeafPTE` | 非叶/fake PTE 标志 | `E-RTL-01` |
| `IO-079` | `requestor1.resp` | 响应端口 1 | `inputs/TLB_2/TLB_2.sv:126` | `O/1` | Generated | `io_requestor_1_resp_bits_excp_0_vaNeedExt` | VA 扩展状态 | `E-RTL-01` |
| `IO-080` | `requestor1.resp` | 响应端口 1 | `inputs/TLB_2/TLB_2.sv:127` | `O/1` | Generated | `io_requestor_1_resp_bits_excp_0_isHyper` | hyper 访问标志 | `E-RTL-01` |
| `IO-081` | `requestor1.resp` | 响应端口 1 | `inputs/TLB_2/TLB_2.sv:128` | `O/1` | Generated | `io_requestor_1_resp_bits_excp_0_gpf_ld` | guest 页错误（load） | `E-RTL-01` |
| `IO-082` | `requestor1.resp` | 响应端口 1 | `inputs/TLB_2/TLB_2.sv:129` | `O/1` | Generated | `io_requestor_1_resp_bits_excp_0_gpf_st` | guest 页错误（store） | `E-RTL-01` |
| `IO-083` | `requestor1.resp` | 响应端口 1 | `inputs/TLB_2/TLB_2.sv:130` | `O/1` | Generated | `io_requestor_1_resp_bits_excp_0_pf_ld` | 页错误（load） | `E-RTL-01` |
| `IO-084` | `requestor1.resp` | 响应端口 1 | `inputs/TLB_2/TLB_2.sv:131` | `O/1` | Generated | `io_requestor_1_resp_bits_excp_0_pf_st` | 页错误（store） | `E-RTL-01` |
| `IO-085` | `requestor1.resp` | 响应端口 1 | `inputs/TLB_2/TLB_2.sv:132` | `O/1` | Generated | `io_requestor_1_resp_bits_excp_0_af_ld` | 访问错误（load） | `E-RTL-01` |
| `IO-086` | `requestor1.resp` | 响应端口 1 | `inputs/TLB_2/TLB_2.sv:133` | `O/1` | Generated | `io_requestor_1_resp_bits_excp_0_af_st` | 访问错误（store） | `E-RTL-01` |
| `IO-087` | `redirect` | 重定向 | `inputs/TLB_2/TLB_2.sv:134` | `I/1` | Generated | `io_redirect_valid` | 重定向信息（来自 ROB） | `E-RTL-01` |
| `IO-088` | `redirect` | 重定向 | `inputs/TLB_2/TLB_2.sv:135` | `I/1` | Generated | `io_redirect_bits_level` | 重定向 level | `E-RTL-01` |
| `IO-089` | `redirect` | 重定向 | `inputs/TLB_2/TLB_2.sv:136` | `I/1` | Generated | `io_redirect_bits_robIdx_flag` | 重定向 ROB flag | `E-RTL-01` |
| `IO-090` | `redirect` | 重定向 | `inputs/TLB_2/TLB_2.sv:137` | `I/8` | Generated | `io_redirect_bits_robIdx_value` | 重定向 ROB 值 | `E-RTL-01` |
| `IO-091` | `redirect` | 重定向 | `inputs/TLB_2/TLB_2.sv:138` | `I/1` | Generated | `io_redirect_bits_robIdx_isFormer` | 重定向 former | `E-RTL-01` |
| `IO-092` | `ptw.req0` | PTW 请求 0 | `inputs/TLB_2/TLB_2.sv:139` | `O/1` | Generated | `io_ptw_req_0_valid` | 至 PTW 的页表请求 | `E-RTL-01` |
| `IO-093` | `ptw.req0` | PTW 请求 0 | `inputs/TLB_2/TLB_2.sv:140` | `O/38` | Generated | `io_ptw_req_0_bits_vpn` | VPN | `E-RTL-01` |
| `IO-094` | `ptw.req0` | PTW 请求 0 | `inputs/TLB_2/TLB_2.sv:141` | `O/2` | Generated | `io_ptw_req_0_bits_s2xlate` | 翻译阶段 | `E-RTL-01` |
| `IO-095` | `ptw.req0` | PTW 请求 0 | `inputs/TLB_2/TLB_2.sv:142` | `O/1` | Generated | `io_ptw_req_0_bits_getGpa` | GPA 请求标志 | `E-RTL-01` |
| `IO-096` | `ptw.req1` | PTW 请求 1 | `inputs/TLB_2/TLB_2.sv:143` | `O/1` | Generated | `io_ptw_req_1_valid` | 至 PTW 的页表请求 | `E-RTL-01` |
| `IO-097` | `ptw.req1` | PTW 请求 1 | `inputs/TLB_2/TLB_2.sv:144` | `O/38` | Generated | `io_ptw_req_1_bits_vpn` | VPN | `E-RTL-01` |
| `IO-098` | `ptw.req1` | PTW 请求 1 | `inputs/TLB_2/TLB_2.sv:145` | `O/2` | Generated | `io_ptw_req_1_bits_s2xlate` | 翻译阶段 | `E-RTL-01` |
| `IO-099` | `ptw.req1` | PTW 请求 1 | `inputs/TLB_2/TLB_2.sv:146` | `O/1` | Generated | `io_ptw_req_1_bits_getGpa` | GPA 请求标志 | `E-RTL-01` |
| `IO-100` | `ptw.resp` | PTW 响应 | `inputs/TLB_2/TLB_2.sv:147` | `I/1` | Generated | `io_ptw_resp_valid` | 来自 PTW 的 PTE 结果（单通道） | `E-RTL-01` |
| `IO-101` | `ptw.resp` | PTW 响应 | `inputs/TLB_2/TLB_2.sv:148` | `I/2` | Generated | `io_ptw_resp_bits_s2xlate` | 返回翻译阶段 | `E-RTL-01` |
| `IO-102` | `ptw.resp` | PTW 响应 | `inputs/TLB_2/TLB_2.sv:149` | `I/35` | Generated | `io_ptw_resp_bits_s1_entry_tag` | 一级标签 | `E-RTL-01` |
| `IO-103` | `ptw.resp` | PTW 响应 | `inputs/TLB_2/TLB_2.sv:150` | `I/16` | Generated | `io_ptw_resp_bits_s1_entry_asid` | 一级 ASID | `E-RTL-01` |
| `IO-104` | `ptw.resp` | PTW 响应 | `inputs/TLB_2/TLB_2.sv:151` | `I/14` | Generated | `io_ptw_resp_bits_s1_entry_vmid` | 一级 VMID | `E-RTL-01` |
| `IO-105` | `ptw.resp` | PTW 响应 | `inputs/TLB_2/TLB_2.sv:152` | `I/1` | Generated | `io_ptw_resp_bits_s1_entry_n` | 一级 N 位 | `E-RTL-01` |
| `IO-106` | `ptw.resp` | PTW 响应 | `inputs/TLB_2/TLB_2.sv:153` | `I/2` | Generated | `io_ptw_resp_bits_s1_entry_pbmt` | 一级 PBMT | `E-RTL-01` |
| `IO-107` | `ptw.resp` | PTW 响应 | `inputs/TLB_2/TLB_2.sv:154` | `I/1` | Generated | `io_ptw_resp_bits_s1_entry_perm_d` | 一级 D 权限 | `E-RTL-01` |
| `IO-108` | `ptw.resp` | PTW 响应 | `inputs/TLB_2/TLB_2.sv:155` | `I/1` | Generated | `io_ptw_resp_bits_s1_entry_perm_a` | 一级 A 权限 | `E-RTL-01` |
| `IO-109` | `ptw.resp` | PTW 响应 | `inputs/TLB_2/TLB_2.sv:156` | `I/1` | Generated | `io_ptw_resp_bits_s1_entry_perm_g` | 一级 G 权限 | `E-RTL-01` |
| `IO-110` | `ptw.resp` | PTW 响应 | `inputs/TLB_2/TLB_2.sv:157` | `I/1` | Generated | `io_ptw_resp_bits_s1_entry_perm_u` | 一级 U 权限 | `E-RTL-01` |
| `IO-111` | `ptw.resp` | PTW 响应 | `inputs/TLB_2/TLB_2.sv:158` | `I/1` | Generated | `io_ptw_resp_bits_s1_entry_perm_x` | 一级 X 权限 | `E-RTL-01` |
| `IO-112` | `ptw.resp` | PTW 响应 | `inputs/TLB_2/TLB_2.sv:159` | `I/1` | Generated | `io_ptw_resp_bits_s1_entry_perm_w` | 一级 W 权限 | `E-RTL-01` |
| `IO-113` | `ptw.resp` | PTW 响应 | `inputs/TLB_2/TLB_2.sv:160` | `I/1` | Generated | `io_ptw_resp_bits_s1_entry_perm_r` | 一级 R 权限 | `E-RTL-01` |
| `IO-114` | `ptw.resp` | PTW 响应 | `inputs/TLB_2/TLB_2.sv:161` | `I/2` | Generated | `io_ptw_resp_bits_s1_entry_level` | 一级页表级别 | `E-RTL-01` |
| `IO-115` | `ptw.resp` | PTW 响应 | `inputs/TLB_2/TLB_2.sv:162` | `I/1` | Generated | `io_ptw_resp_bits_s1_entry_v` | 一级 V 位 | `E-RTL-01` |
| `IO-116` | `ptw.resp` | PTW 响应 | `inputs/TLB_2/TLB_2.sv:163` | `I/41` | Generated | `io_ptw_resp_bits_s1_entry_ppn` | 一级 PPN | `E-RTL-01` |
| `IO-117` | `ptw.resp` | PTW 响应 | `inputs/TLB_2/TLB_2.sv:164` | `I/3` | Generated | `io_ptw_resp_bits_s1_addr_low` | 一级地址低位 | `E-RTL-01` |
| `IO-118` | `ptw.resp` | PTW 响应 | `inputs/TLB_2/TLB_2.sv:165` | `I/3` | Generated | `io_ptw_resp_bits_s1_ppn_low_0` | PPN 低位 0 | `E-RTL-01` |
| `IO-119` | `ptw.resp` | PTW 响应 | `inputs/TLB_2/TLB_2.sv:166` | `I/3` | Generated | `io_ptw_resp_bits_s1_ppn_low_1` | PPN 低位 1 | `E-RTL-01` |
| `IO-120` | `ptw.resp` | PTW 响应 | `inputs/TLB_2/TLB_2.sv:167` | `I/3` | Generated | `io_ptw_resp_bits_s1_ppn_low_2` | PPN 低位 2 | `E-RTL-01` |
| `IO-121` | `ptw.resp` | PTW 响应 | `inputs/TLB_2/TLB_2.sv:168` | `I/3` | Generated | `io_ptw_resp_bits_s1_ppn_low_3` | PPN 低位 3 | `E-RTL-01` |
| `IO-122` | `ptw.resp` | PTW 响应 | `inputs/TLB_2/TLB_2.sv:169` | `I/3` | Generated | `io_ptw_resp_bits_s1_ppn_low_4` | PPN 低位 4 | `E-RTL-01` |
| `IO-123` | `ptw.resp` | PTW 响应 | `inputs/TLB_2/TLB_2.sv:170` | `I/3` | Generated | `io_ptw_resp_bits_s1_ppn_low_5` | PPN 低位 5 | `E-RTL-01` |
| `IO-124` | `ptw.resp` | PTW 响应 | `inputs/TLB_2/TLB_2.sv:171` | `I/3` | Generated | `io_ptw_resp_bits_s1_ppn_low_6` | PPN 低位 6 | `E-RTL-01` |
| `IO-125` | `ptw.resp` | PTW 响应 | `inputs/TLB_2/TLB_2.sv:172` | `I/3` | Generated | `io_ptw_resp_bits_s1_ppn_low_7` | PPN 低位 7 | `E-RTL-01` |
| `IO-126` | `ptw.resp` | PTW 响应 | `inputs/TLB_2/TLB_2.sv:173` | `I/1` | Generated | `io_ptw_resp_bits_s1_valididx_0` | valididx 0 | `E-RTL-01` |
| `IO-127` | `ptw.resp` | PTW 响应 | `inputs/TLB_2/TLB_2.sv:174` | `I/1` | Generated | `io_ptw_resp_bits_s1_valididx_1` | valididx 1 | `E-RTL-01` |
| `IO-128` | `ptw.resp` | PTW 响应 | `inputs/TLB_2/TLB_2.sv:175` | `I/1` | Generated | `io_ptw_resp_bits_s1_valididx_2` | valididx 2 | `E-RTL-01` |
| `IO-129` | `ptw.resp` | PTW 响应 | `inputs/TLB_2/TLB_2.sv:176` | `I/1` | Generated | `io_ptw_resp_bits_s1_valididx_3` | valididx 3 | `E-RTL-01` |
| `IO-130` | `ptw.resp` | PTW 响应 | `inputs/TLB_2/TLB_2.sv:177` | `I/1` | Generated | `io_ptw_resp_bits_s1_valididx_4` | valididx 4 | `E-RTL-01` |
| `IO-131` | `ptw.resp` | PTW 响应 | `inputs/TLB_2/TLB_2.sv:178` | `I/1` | Generated | `io_ptw_resp_bits_s1_valididx_5` | valididx 5 | `E-RTL-01` |
| `IO-132` | `ptw.resp` | PTW 响应 | `inputs/TLB_2/TLB_2.sv:179` | `I/1` | Generated | `io_ptw_resp_bits_s1_valididx_6` | valididx 6 | `E-RTL-01` |
| `IO-133` | `ptw.resp` | PTW 响应 | `inputs/TLB_2/TLB_2.sv:180` | `I/1` | Generated | `io_ptw_resp_bits_s1_valididx_7` | valididx 7 | `E-RTL-01` |
| `IO-134` | `ptw.resp` | PTW 响应 | `inputs/TLB_2/TLB_2.sv:181` | `I/1` | Generated | `io_ptw_resp_bits_s1_pteidx_0` | pteidx 0 | `E-RTL-01` |
| `IO-135` | `ptw.resp` | PTW 响应 | `inputs/TLB_2/TLB_2.sv:182` | `I/1` | Generated | `io_ptw_resp_bits_s1_pteidx_1` | pteidx 1 | `E-RTL-01` |
| `IO-136` | `ptw.resp` | PTW 响应 | `inputs/TLB_2/TLB_2.sv:183` | `I/1` | Generated | `io_ptw_resp_bits_s1_pteidx_2` | pteidx 2 | `E-RTL-01` |
| `IO-137` | `ptw.resp` | PTW 响应 | `inputs/TLB_2/TLB_2.sv:184` | `I/1` | Generated | `io_ptw_resp_bits_s1_pteidx_3` | pteidx 3 | `E-RTL-01` |
| `IO-138` | `ptw.resp` | PTW 响应 | `inputs/TLB_2/TLB_2.sv:185` | `I/1` | Generated | `io_ptw_resp_bits_s1_pteidx_4` | pteidx 4 | `E-RTL-01` |
| `IO-139` | `ptw.resp` | PTW 响应 | `inputs/TLB_2/TLB_2.sv:186` | `I/1` | Generated | `io_ptw_resp_bits_s1_pteidx_5` | pteidx 5 | `E-RTL-01` |
| `IO-140` | `ptw.resp` | PTW 响应 | `inputs/TLB_2/TLB_2.sv:187` | `I/1` | Generated | `io_ptw_resp_bits_s1_pteidx_6` | pteidx 6 | `E-RTL-01` |
| `IO-141` | `ptw.resp` | PTW 响应 | `inputs/TLB_2/TLB_2.sv:188` | `I/1` | Generated | `io_ptw_resp_bits_s1_pteidx_7` | pteidx 7 | `E-RTL-01` |
| `IO-142` | `ptw.resp` | PTW 响应 | `inputs/TLB_2/TLB_2.sv:189` | `I/1` | Generated | `io_ptw_resp_bits_s1_pf` | 一级 page fault 位 | `E-RTL-01` |
| `IO-143` | `ptw.resp` | PTW 响应 | `inputs/TLB_2/TLB_2.sv:190` | `I/1` | Generated | `io_ptw_resp_bits_s1_af` | 一级 access fault 位 | `E-RTL-01` |
| `IO-144` | `ptw.resp` | PTW 响应 | `inputs/TLB_2/TLB_2.sv:191` | `I/38` | Generated | `io_ptw_resp_bits_s2_entry_tag` | 二级标签 | `E-RTL-01` |
| `IO-145` | `ptw.resp` | PTW 响应 | `inputs/TLB_2/TLB_2.sv:192` | `I/14` | Generated | `io_ptw_resp_bits_s2_entry_vmid` | 二级 VMID | `E-RTL-01` |
| `IO-146` | `ptw.resp` | PTW 响应 | `inputs/TLB_2/TLB_2.sv:193` | `I/1` | Generated | `io_ptw_resp_bits_s2_entry_n` | 二级 N 位 | `E-RTL-01` |
| `IO-147` | `ptw.resp` | PTW 响应 | `inputs/TLB_2/TLB_2.sv:194` | `I/2` | Generated | `io_ptw_resp_bits_s2_entry_pbmt` | 二级 PBMT | `E-RTL-01` |
| `IO-148` | `ptw.resp` | PTW 响应 | `inputs/TLB_2/TLB_2.sv:195` | `I/38` | Generated | `io_ptw_resp_bits_s2_entry_ppn` | 二级 PPN | `E-RTL-01` |
| `IO-149` | `ptw.resp` | PTW 响应 | `inputs/TLB_2/TLB_2.sv:196` | `I/1` | Generated | `io_ptw_resp_bits_s2_entry_perm_d` | 二级 D 权限 | `E-RTL-01` |
| `IO-150` | `ptw.resp` | PTW 响应 | `inputs/TLB_2/TLB_2.sv:197` | `I/1` | Generated | `io_ptw_resp_bits_s2_entry_perm_a` | 二级 A 权限 | `E-RTL-01` |
| `IO-151` | `ptw.resp` | PTW 响应 | `inputs/TLB_2/TLB_2.sv:198` | `I/1` | Generated | `io_ptw_resp_bits_s2_entry_perm_x` | 二级 X 权限 | `E-RTL-01` |
| `IO-152` | `ptw.resp` | PTW 响应 | `inputs/TLB_2/TLB_2.sv:199` | `I/1` | Generated | `io_ptw_resp_bits_s2_entry_perm_w` | 二级 W 权限 | `E-RTL-01` |
| `IO-153` | `ptw.resp` | PTW 响应 | `inputs/TLB_2/TLB_2.sv:200` | `I/1` | Generated | `io_ptw_resp_bits_s2_entry_perm_r` | 二级 R 权限 | `E-RTL-01` |
| `IO-154` | `ptw.resp` | PTW 响应 | `inputs/TLB_2/TLB_2.sv:201` | `I/2` | Generated | `io_ptw_resp_bits_s2_entry_level` | 二级页表级别 | `E-RTL-01` |
| `IO-155` | `ptw.resp` | PTW 响应 | `inputs/TLB_2/TLB_2.sv:202` | `I/1` | Generated | `io_ptw_resp_bits_s2_gpf` | 二级 guest 页错误 | `E-RTL-01` |
| `IO-156` | `ptw.resp` | PTW 响应 | `inputs/TLB_2/TLB_2.sv:203` | `I/1` | Generated | `io_ptw_resp_bits_s2_gaf` | 二级 guest 访问错误 | `E-RTL-01` |
| `IO-157` | `ptw.resp` | PTW 响应 | `inputs/TLB_2/TLB_2.sv:204` | `I/1` | Generated | `io_ptw_resp_bits_getGpa` | GPA 返回标志 | `E-RTL-01` |
| `IO-158` | `pmp0.port` | PMP 端口 0 | `inputs/TLB_2/TLB_2.sv:205` | `O/1` | Generated | `io_pmp_0_valid` | 至 PMP 的地址/命令 | `E-RTL-01` |
| `IO-159` | `pmp0.port` | PMP 端口 0 | `inputs/TLB_2/TLB_2.sv:206` | `O/48` | Generated | `io_pmp_0_bits_addr` | PMP 地址 | `E-RTL-01` |
| `IO-160` | `pmp0.port` | PMP 端口 0 | `inputs/TLB_2/TLB_2.sv:207` | `O/3` | Generated | `io_pmp_0_bits_cmd` | PMP 命令 | `E-RTL-01` |
| `IO-161` | `pmp1.port` | PMP 端口 1 | `inputs/TLB_2/TLB_2.sv:208` | `O/1` | Generated | `io_pmp_1_valid` | 至 PMP 的地址/命令 | `E-RTL-01` |
| `IO-162` | `pmp1.port` | PMP 端口 1 | `inputs/TLB_2/TLB_2.sv:209` | `O/48` | Generated | `io_pmp_1_bits_addr` | PMP 地址 | `E-RTL-01` |
| `IO-163` | `pmp1.port` | PMP 端口 1 | `inputs/TLB_2/TLB_2.sv:210` | `O/3` | Generated | `io_pmp_1_bits_cmd` | PMP 命令 | `E-RTL-01` |
| `IO-164` | `pmp.mode` | PMP 模式 | `inputs/TLB_2/TLB_2.sv:211` | `O/2` | Generated | `io_pmpMode_0` | 至 PMP 的特权模式 | `E-RTL-01` |
| `IO-165` | `pmp.mode` | PMP 模式 | `inputs/TLB_2/TLB_2.sv:212` | `O/2` | Generated | `io_pmpMode_1` | 至 PMP 的特权模式 | `E-RTL-01` |
| `IO-166` | `rob.pending` | ROB pending | `inputs/TLB_2/TLB_2.sv:213` | `I/1` | Generated | `io_robPendingPtr_flag` | ROB pending 指针 | `E-RTL-01` |
| `IO-167` | `rob.pending` | ROB pending | `inputs/TLB_2/TLB_2.sv:214` | `I/8` | Generated | `io_robPendingPtr_value` | ROB pending 值 | `E-RTL-01` |
| `IO-168` | `rob.pending` | ROB pending | `inputs/TLB_2/TLB_2.sv:215` | `I/1` | Generated | `io_robPendingPtr_isFormer` | ROB pending former | `E-RTL-01` |
| `IO-169` | `perf.counter` | 性能计数 | `inputs/TLB_2/TLB_2.sv:216` | `O/6` | Generated | `io_perf_0_value` | 性能计数样本 | `E-RTL-01` |
| `IO-170` | `perf.counter` | 性能计数 | `inputs/TLB_2/TLB_2.sv:217` | `O/6` | Generated | `io_perf_1_value` | 性能计数样本 | `E-RTL-01` |

附录 A 覆盖 `ports.csv` 的全部 171 个端口：输入 123 个、输出 48 个、inout 0 个。两个请求端口的 `req_valid` 均无对应 ready，接受条件为 valid 高且 payload 稳定；响应为单拍 valid，消费者必须在其有效拍采样，不存在 response backpressure。`ptw.resp` 是单通道返回，两个请求端口共享；`ptw.req0`/`ptw.req1` 为独立请求通道。所有位宽直接来自当前 `ports.csv`，没有省略或合并任何 packed 维度。

## 附录 B：参数、编码、状态与复位

### 参数与配置

| 参数 ID | 参数 / 派生常量 | 配置值 | 约束或裁剪 | 证据 |
| --- | --- | --- | --- | --- |
| `PARAM-01` | TLB 项数 | `48` | TLBFA_2 内固定 48 个有效位与项寄存器，不可覆盖 | `E-REL-6372981511F4` |
| `PARAM-02` | 替换索引宽度 | `6` | wayIdx 选择 0..47，树形状态 47 位 | `E-REL-2AC5E7936E16` |
| `PARAM-03` | 物理地址宽度 | `48` | PPN 36 位与页内偏移 12 位拼接 | `E-RTL-03` |
| `PARAM-04` | PPN 宽度 | `36` | 一级 PPN 41 位经翻译压缩到响应 36 位 | `E-RTL-03` |
| `PARAM-05` | GPA 记数宽度 | `9` | 计数满时清除在途 GPA 记账 | `E-RTL-04` |
| `PARAM-06` | 翻译模式编码 | `4'h8`=Sv39、`4'h9`=Sv48 | satp/vsatp/hgatp 共用该模式值；其他值关闭对应翻译 | `E-REL-24FF453B0578` |
| `PARAM-07` | s2xlate 编码 | `0`=无、`1`=VS、`2`=仅 G-stage、`3`=VS+G-stage | 由 vsatp/hgatp 是否为 0 组合产生 | `E-REL-24FF453B0578` |

### 编码、状态与复位

| 状态/编码 ID | 名称或编码 | 进入条件 | 退出条件 | reset 值 / 复位行为 | 证据 |
| --- | --- | --- | --- | --- | --- |

本模块没有对外暴露的内部状态或协议编码；响应中的 valid、miss、异常位是逐拍输出而非状态编码，故本表不适用，依据 E-RTL-03、E-RTL-09。复位为异步高有效：响应 valid、请求级有效、GPA 记账与 48 项存储有效位清零；替换索引状态清零。SFENCE/CSR 两级延迟寄存器不带复位，见 OPEN-ENV-01。

## 附录 C：范围、文档控制、证据与版本变更

### 范围与文档控制

| 项目 | 内容 |
| --- | --- |
| 使用模板版本 | v6.0.0 |
| DUT / 顶层模块 | `TLB_2` |
| Elaborated RTL 顶层 | `TLB_2` |
| 文档状态 | Draft |
| RTL/source 基线 | `public-e716c7658` / `7fbc3c8532ca631d68130e3f05a116bedd51a8f17f1d7c2f313de8074668d031` |
| 适用配置 | `Generic` |
| RTL 生成状态 | `provided` |
| RTL 证据 | `outputs/evidence/manifest.json`；171 ports；`rtl_sha256=3df8848a...` |
| Mermaid 图形源码 | `1` |
| 生成日期 | `2026-12-09` |

| 范围或条件 | 裁定 | 理由 / 证据 |
| --- | --- | --- |
| DUT 边界 | `included: TLB_2 双端口翻译与 PTW 交互` | `E-RTL-01`、`E-RTL-02` |
| 相关模块源码 | `TlbRequestPrepare_1、TlbAccessCheck、TlbStorageWrapper_2、TLBFA_2、DelayN_3、DelayN_5` | `E-REL-*` |
| 未覆盖验证 | `仿真、综合、回归、断言编译、formal、coverage` | `OPEN-SIM-01`、`OPEN-FORMAL-01`、`OPEN-COV-01` |
| 特性门控 | `not applicable` | 无参数或宏裁剪；配置由运行时 CSR 选择 |

### 证据与版本变更

| Evidence ID | 类型 | 来源位置 | Commit / 配置 | 支持内容 |
| --- | --- | --- | --- | --- |
| `E-RTL-01` | RTL/ports | `outputs/evidence/TLB_2.preprocessed.sv:16203-16375` | `public-e716c7658/Generic` | 171 个端口及方向位宽（预处理视图） |
| `E-RTL-02` | RTL | `outputs/evidence/TLB_2.preprocessed.sv:17609-17621` | `public-e716c7658/Generic` | 请求寄存与入口接受 |
| `E-RTL-03` | RTL | `outputs/evidence/TLB_2.preprocessed.sv:18588-18620` | `public-e716c7658/Generic` | 响应地址、miss 与 fullva 驱动 |
| `E-RTL-04` | RTL | `outputs/evidence/TLB_2.preprocessed.sv:17206-17317` | `public-e716c7658/Generic` | PTW 请求有效条件与去重 |
| `E-RTL-05` | RTL | `outputs/evidence/TLB_2.preprocessed.sv:18331-18335` | `public-e716c7658/Generic` | 回填写门控 |
| `E-RTL-06` | RTL | `outputs/evidence/TLB_2.preprocessed.sv:18740-18806` | `public-e716c7658/Generic` | 权限检查逻辑（预处理视图） |
| `E-RTL-07` | RTL | `outputs/evidence/TLB_2.preprocessed.sv:18590-18612` | `public-e716c7658/Generic` | gpaddr 组合 |
| `E-RTL-08` | RTL | `outputs/evidence/TLB_2.preprocessed.sv:40-135` | `public-e716c7658/Generic` | DelayN_3 两级延迟（预处理视图） |
| `E-RTL-09` | RTL | `outputs/evidence/TLB_2.preprocessed.sv:17842-17863` | `public-e716c7658/Generic` | 复位有效状态 |
| `E-RTL-10` | RTL | `outputs/evidence/TLB_2.preprocessed.sv:18692-18701` | `public-e716c7658/Generic` | PMP 输出与 pmpMode |
| `E-RTL-11` | RTL | `outputs/evidence/TLB_2.preprocessed.sv:17830-17836` | `public-e716c7658/Generic` | 性能计数 |
| `E-REL-24FF453B0578` | Related source | `inputs/TLB_2/TlbRequestPrepare_1.sv:31-100` | `sha256 e97da2c345c7f7461eb46b9809dbb035b926cea5db68abcf69494de9b80e210a` | 翻译模式、effectiveVa 与预检查 |
| `E-REL-0C0BA7364AD6` | Related source | `inputs/TLB_2/TlbAccessCheck.sv:45-101` | `sha256 5e6ab93e45b58508d49be1df43235012f1b9e2dbb352fc1797c6589fcf741dc8` | 权限与 pf/af/gpf |
| `E-REL-2AC5E7936E16` | Related source | `inputs/TLB_2/TlbStorageWrapper_2.sv:482-688` | `sha256 c36d13099ea504830a9113096ec68316efc8f0f31ae6b43d374150e3dba508b2` | 替换索引选择与回填连接 |
| `E-REL-6372981511F4` | Related source | `inputs/TLB_2/TLBFA_2.sv:5333-5482` | `sha256 f3c665568f476266bc234f710f86ab9b7dadf41fee7e843b025650339206ea90` | 48 项存储、命中与失效匹配 |
| `E-REL-C83A02980C7F` | Related source | `inputs/TLB_2/DelayN_3.sv:78-133` | `sha256 8bb75aa83aa3186f514cbefec0b11aef757ae1770789d01661d6b80085e5395d` | SFENCE 两级延迟 |
| `E-REL-28DF45AFF680` | Related source | `inputs/TLB_2/DelayN_5.sv:279-304` | `sha256 6cc4a2285e03cb125e7ea0a50b9cdea707da4a74d20429225311edaf0d393590` | CSR 两级延迟 |

| 版本变更 ID | 变更类型 | 本次变更 | 影响范围 | 依据 |
| --- | --- | --- | --- | --- |
| `CHANGE-01` | Initial | 初始设计文档与质量报告 | 全部章节 | `E-RTL-01`~`E-RTL-11`、`E-REL-*`、`OPEN-*` |

## 附录 D：CK 追溯矩阵

### 功能组与 FC

| FC | 所属 FG | 验证目标 | 关联行为 | Testplan 行 |
| --- | --- | --- | --- | --- |
| `FC-REQUEST-CONTRACT` | `FG-API` | valid-only 接受与 payload 稳定 | `P-REQUEST-ACCEPT` | 1 |
| `FC-TRANSLATE` | `FG-CORE` | 命中翻译、旁路与边界 | `P-TRANSLATE`、`P-BYPASS` | 2,11 |
| `FC-MISS-PTW` | `FG-CORE` | 未命中、PTW 请求与回填 | `P-MISS-PTW`、`P-REFILL` | 3,4 |
| `FC-PERM` | `FG-CORE` | 权限异常与两级 GPA | `P-PERM`、`P-GPA` | 5,6 |
| `FC-FLUSH` | `FG-CORE` | SFENCE/HFENCE 失效 | `P-FLUSH` | 7 |
| `FC-RECOVERY` | `FG-RECOVERY` | 复位、kill 与 redirect | `P-RESET` | 8 |
| `FC-PMP` | `FG-CORE` | PMP 输出镜像 | `P-PMP` | 9 |
| `FC-PERF` | `FG-CORE` | 性能计数一致 | `P-PERF` | 10 |

### CK 追溯

| CK | FC | 检查目标 | Style | 属性状态 | Test Case | Coverage | 签核状态 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `CK-API-INPUT` | `FC-REQUEST-CONTRACT` | valid 与 payload 稳定 | Assume | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-EVENT-TRANSLATE` | `FC-TRANSLATE` | 响应地址、miss 与旁路 | Assert/Seq | Planned | `CASE-NORMAL`、`CASE-BYPASS` | `COV-NORMAL` | OPEN |
| `CK-MISS-PTW` | `FC-MISS-PTW` | 未命中请求且不重复 | Assert | Planned | `CASE-MISS` | `COV-MISS` | OPEN |
| `CK-REFILL` | `FC-MISS-PTW` | 回填门控与后续命中 | Assert | Planned | `CASE-MISS` | `COV-MISS` | OPEN |
| `CK-PERM` | `FC-PERM` | 异常集合 | Assert/Seq | Planned | `CASE-PERM` | `COV-PERM` | OPEN |
| `CK-GPA` | `FC-PERM` | GPA 与重放 | Assert/Seq | Planned | `CASE-GPA` | `COV-GPA` | OPEN |
| `CK-FLUSH` | `FC-FLUSH` | 失效范围 | Assert/Seq | Planned | `CASE-FLUSH` | `COV-FLUSH` | OPEN |
| `CK-RESET` | `FC-RECOVERY` | 复位与取消 | Assert | Planned | `CASE-RECOVERY` | `COV-RECOVERY` | OPEN |
| `CK-PMP` | `FC-PMP` | PMP 镜像 | Assert | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-PERF` | `FC-PERF` | 计数与事件一致 | Assert | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-COVER-BOUNDARY` | `FC-TRANSLATE` | 边界与同拍竞争可达 | Cover | Planned | `CASE-BOUNDARY` | `COV-BOUNDARY` | OPEN |

## 附录 E：场景视角 Test Case

### CASE-NORMAL：命中翻译

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| 请求端 0、DUT、检查器 | 存储含匹配项，CSR 使能翻译 | `requestor0.req` 一个 load | paddr 等于 PPN 拼偏移，miss=0 | `FC-TRANSLATE`, `CK-EVENT-TRANSLATE` |

**参与者与前置条件**：请求端在 valid 拍给出稳定请求；存储已由先前的 PTW 回填或初始状态包含目标项。

1. 施加带稳定 payload 的请求。
2. 下一拍观察 `requestor0.resp_valid` 与 paddr。
3. 比较 paddr 与预期 PPN 拼接。

**验收标准**：paddr、pbmt、miss 与参考值一致；引用 P-TRANSLATE、CK-EVENT-TRANSLATE、COV-NORMAL。

### CASE-BYPASS：PTW 旁路

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| PTW、请求端、DUT、检查器 | 存储未命中，PTW 返回匹配 PTE | `ptw.resp` 与当前请求 VPN 匹配 | 下一拍响应命中且 paddr 正确 | `FC-TRANSLATE`, `CK-EVENT-TRANSLATE` |

**参与者与前置条件**：请求在 PTW 返回前一拍被接受，返回标签与请求匹配。

1. 发起未命中请求。
2. PTW 返回匹配 PTE。
3. 观察旁路响应与 miss。

**验收标准**：响应命中、paddr 使用旁路 PPN；引用 P-BYPASS、CK-EVENT-TRANSLATE、COV-NORMAL。

### CASE-MISS：未命中到回填

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| 请求端、PTW、DUT、检查器 | 空存储，无 flush | 未命中请求后 PTW 返回 PTE | miss 有效、PTW 请求一次、随后命中 | `FC-MISS-PTW`, `CK-MISS-PTW`、`CK-REFILL` |

**参与者与前置条件**：存储为空；PTW 返回同一 VPN 的 PTE；期间无 kill。

1. 发起未命中请求并观察 miss 与 `ptw.reqN`。
2. 给出 PTW 返回。
3. 重复同一请求并观察命中。

**验收标准**：只发出一次 PTW 请求，回填后命中；引用 P-MISS-PTW、P-REFILL、CK-MISS-PTW、CK-REFILL、COV-MISS。

### CASE-PERM：权限异常

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| 请求端、DUT、检查器 | 存储项权限不满足命令 | load 或 store 请求 | 对应 pf/af 位置位 | `FC-PERM`, `CK-PERM` |

**参与者与前置条件**：命中项 V=1 但权限或 A/D 位不满足命令与特权。

1. 发起 load 与 store。
2. 观察异常位与 isForVSnonLeafPTE。

**验收标准**：异常集合与参考一致；引用 P-PERM、CK-PERM、COV-PERM。

### CASE-GPA：两级 GPA

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| 请求端、PTW、DUT、检查器 | 两级翻译，出现 gpf，ROB 匹配 | gpf 请求与 getGpa 返回 | gpaddr 与 gpf 同拍输出 | `FC-PERM`, `CK-GPA` |

**参与者与前置条件**：s2xlate 非 2，请求 ROB 标记匹配 `rob.pending`，PTW 返回匹配 GPA。

1. 发起产生 gpf 的请求。
2. 观察 `ptw.reqN.bits_getGpa`。
3. 给出 GPA 返回并观察 gpaddr。

**验收标准**：gpaddr 与 guest VPN 拼接一致；引用 P-GPA、CK-GPA、COV-GPA。

### CASE-FLUSH：失效范围

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| MMU/CSR、DUT、检查器 | 存储含目标与非目标项 | 选择 rs1/rs2/hv/hg 的 SFENCE | 目标项失效，非目标项保留 | `FC-FLUSH`, `CK-FLUSH` |

**参与者与前置条件**：存储中同时存在匹配与不匹配项；flush 经两级延迟生效。

1. 施加 SFENCE/HFENCE。
2. 等待两级延迟。
3. 对目标与非目标地址各发一次请求。

**验收标准**：目标未命中、非目标命中；引用 P-FLUSH、CK-FLUSH、COV-FLUSH。

### CASE-RECOVERY：复位与取消

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| 复位控制、请求端、DUT、检查器 | 存储有项，存在在途请求 | reset 脉冲、kill、redirect | 复位后 miss；kill 抑制 PTW | `FC-RECOVERY`, `CK-RESET` |

**参与者与前置条件**：复位异步有效；kill/redirect 与请求同拍给出。

1. 施加复位并观察响应 valid 为低。
2. 释放复位后发起请求，观察空存储未命中。
3. 施加 kill/redirect 并观察 PTW 请求抑制。

**验收标准**：复位后无有效响应、存储清空；kill/redirect 行为一致；引用 P-RESET、CK-RESET、COV-RECOVERY。

### CASE-BOUNDARY：边界与同拍竞争

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| 请求端、PTW、DUT、检查器 | 同拍回填与查找、最大 VA、背靠背 valid | 连续请求与最大 VA | 查找排除被写项，地址正确 | `FC-TRANSLATE`, `CK-COVER-BOUNDARY` |

**参与者与前置条件**：PTW 返回与查找同拍；请求 VA 取可表示最大值；valid 连续多拍。

1. 施加背靠背请求。
2. 同拍给出回填。
3. 检查命中结果与排除逻辑。

**验收标准**：不回读到正在写入的旧内容，地址与边界值正确；引用 P-TRANSLATE、CK-COVER-BOUNDARY、COV-BOUNDARY。

<!-- rtl2spec: {"config": "Generic", "date": "2026-12-09", "generation_status": "provided", "module": "TLB_2", "rtl_sha256": "3df8848a0d299aae58f3c22b497f408d17479c7332169b0603d92851d4345997", "source_baseline": "7fbc3c8532ca631d68130e3f05a116bedd51a8f17f1d7c2f313de8074668d031", "template_version": "v6.0.0"} -->


## 审计补表（原文 L377、729）

| CK | 类型 | 契约 |
|---|---|---|
| `CK-PERF` | Assert | 计数与事件一致 |
