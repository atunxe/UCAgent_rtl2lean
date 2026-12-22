
# TLB 设计与功能检测点文档

> 模板结构版本：v6.0.0

## 文档摘要

**模块职责**

本模块是香山处理器前端使用的指令页表缓存（page iTLB）。它接收取指请求的虚拟地址与完整虚拟地址，按当前 satp/vsatp/hgatp 与特权模式计算两阶段地址翻译配置，查询 48 项全相联页表项存储，完成权限与故障判定，未命中时向 PTW 发出页表遍历请求，并在收到 PTW 响应时旁路或回填存储，最后输出物理地址、客户物理地址、访存类型与指令异常。TLB 不负责页表遍历本身，也不产生请求重放信号。

**输入与生产者**

- `req`：由前端取指单元提供，用于给出待翻译的虚拟地址与完整虚拟地址。
- `csr`：由 CSR 模块提供，用于给出 satp/vsatp/hgatp、ASID/VMID、特权等级与地址翻译控制位。
- `sfence`：由 CSR 与流水线控制提供，用于触发地址翻译缓存失效。
- `flush`：由流水线控制提供，用于取消尚未完成的取指请求。
- `ptw.resp`：由 PTW 提供，用于返回页表项与第二阶段翻译结果。
- `ptw.req.ready`：由 PTW 提供，仅用于性能计数，不参与请求有效性的反压。
- `ctrl.clock`、`ctrl.reset`：由系统控制提供。

**输出与消费者**

- `resp`：由前端取指单元接收，用于获得物理地址、客户物理地址、PBMT、未命中指示与指令异常。
- `ptw.req`：由 PTW 接收，用于发起一级/二级页表遍历或获取客户物理地址。
- `perf`：由性能计数器接收，用于统计翻译请求与 PTW 请求事件。

**关键概念**

- **全相联存储**：48 个表项统一比较，没有组索引，命中向量按表项并行生成。
- **两阶段翻译编码 s2xlate**：0 表示不翻译，1 表示仅第一阶段，2 表示仅第二阶段，3 表示两阶段同时生效。
- **旁路**：PTW 响应在到达当拍直接与当前请求比对，其结果在下一拍用于响应，与回填并行。
- **gpf/gpa**：客户页故障与客户物理地址；发生 gpf 后 TLB 会为同一虚拟页再发一次取客户物理地址的 PTW 请求。

**关键延迟与容量**

- 典型时延：从请求相接到 `resp` 结果可见固定 1 拍；`sfence` 与 CSR 先经 2 级寄存器延迟再进入存储失效与写回判断；性能脉冲同样延迟 2 拍。
- 吞吐与容量：每拍接受 1 个取指请求、发出至多 1 个 PTW 请求；存储为 48 项全相联、单写端口，替换索引由 47 位树形 PLRU 维护。

**验证范围**

本次覆盖请求接受与冲销、翻译配置生成、规范化预故障、存储命中判定、权限与异常判定、未命中 PTW 请求、PTW 响应旁路、回填与替换、gpf 客户物理地址流程、响应汇聚以及 sfence/hfence 失效路径。未执行仿真、综合、形式化与覆盖率统计。

**开放项**

OPEN-API-01（无 resp_valid 与 req_ready，1 拍关联为接口假设）、OPEN-PTW-02（PTW 请求不受 ready 反压）、OPEN-PTW-03（PTW 响应无标签，依赖环境匹配）、OPEN-REFILL-01（PLRU 与回填组合未穷尽证明）、OPEN-GPA-01（gpa 低位与假 PTE 组合未穷尽证明）、OPEN-SFENCE-01（失效集合与规范一致性未证明）、OPEN-CONFIG-01（PMM 等输入未使用）、OPEN-ENV-04（CSR/sfence 2 拍延迟窗口内的稳定性假设）、OPEN-VERIFY-01（未运行任何动态或形式化验证）。

## 设计概览

### 职责与边界

TLB 的职责是把取指虚拟地址翻译为物理地址，并在命中时给出权限判定结果与访存类型；未命中时产生 PTW 请求，PTW 响应回来后既可旁路给当前请求，也写入页表项存储。DUT 边界包含请求锁存、翻译配置生成、48 项存储及其失效、权限与异常判定、gpf 客户物理地址获取、响应汇聚和性能脉冲；不包含页表遍历、TLB 重放控制、取指重定向和 CSR 寄存器本体。正文使用逻辑接口名，实现位置见 P-* 与附录 C。E-RTL-01、E-RTL-02。

### 事务模型

1. **产生**：请求方在 `req` 上给出 `valid` 与虚拟地址/完整虚拟地址；`resp` 侧没有 `valid`，PTW 侧有独立请求通道。
2. **接受**：无 `req.ready`。在每个时钟上升沿，只要 `req.valid` 为 1 且 `flush` 为 0，请求即被接受，地址被锁存且内部请求有效位在下一拍置 1；若同拍 `flush` 有效，则该请求不产生响应。`resp` 通道无 `ready`，结果在接受的下一拍直接呈现，请求方必须按固定 1 拍时延消费。
3. **处理**：地址先经翻译配置生成（`s2xlate`、`translateEnable`）与规范化预故障检查，再查询 48 项存储；同时用到达的 PTW 响应做旁路比对。命中且权限检查通过则给出物理地址与 PBMT；未命中或需要客户物理地址则产生 PTW 请求。
4. **完成**：请求方在 `resp` 上观察 `paddr`、`gpaddr`、`pbmt`、`miss`、`isForVSnonLeafPTE` 与三个 `excp_0_*_instr`；PTW 侧通过 `ptw.req.valid` 与 payload 观察请求，通过 `ptw.resp.valid` 返回结果且无返回 ready。
5. **取消与恢复**：`flush` 在接受的同一拍取消该请求（内部有效位不置 1），并清空待获取客户物理地址的状态与虚拟页记录；`sfence` 系列在 2 拍后失效存储中相应表项；CSR 变更脉冲只抑制同拍/随后 2 拍的 PTW 响应回填，不主动失效表项；`reset` 清空存储有效位、请求有效位、客户物理地址状态与旁路有效标记。

### 数据与控制通路

| 逻辑接口 | 生产者 / 消费者 | 方向 | 事务阶段 | 有效与背压约束 |
| --- | --- | --- | --- | --- |
| `ctrl.clock` | 系统控制 / DUT | 控制 | 处理、完成 | 单时钟上升沿；无握手 |
| `ctrl.reset` | 系统控制 / DUT | 控制 | 取消/恢复 | 异步高有效；复位期间不采样响应 |
| `req` | 前端取指单元 / DUT | 输入 | 产生、接受 | 无 ready；`valid` 与 payload 在采样沿保持稳定；`flush` 同拍可取消 |
| `resp` | DUT / 前端取指单元 | 输出 | 完成 | 无 valid/ready；结果固定在接受后 1 拍有效，请求方按拍消费 |
| `ptw.req` | DUT / PTW | 输出 | 处理 | 无 ready 反压；`valid` 不等待 `ptw.req.ready`，PTW 必须每拍可接收 |
| `ptw.resp` | PTW / DUT | 输入 | 处理 | 无 ready；`valid` 到达即视为接受并立即参与旁路与回填判断 |
| `sfence` | CSR 与流水线控制 / DUT | 控制 | 取消/恢复 | 先延迟 2 拍；`hv`/`hg` 选择 guest 失效类，`rs1/rs2` 选择范围 |
| `csr` | CSR 模块 / DUT | 控制 | 处理、配置 | 模式/ASID/VMID 为实时输入，内部使用前统一延迟 2 拍 |
| `flush` | 流水线控制 / DUT | 控制 | 取消/恢复 | 与 `req.valid` 同拍时取消该请求；不失效存储表项 |
| `perf` | DUT / 性能计数器 | 输出 | 完成 | 无握手；每个输出为 2 拍延迟的单比特事件零扩展 |

正常数据路径为 `req` → 翻译配置与预故障 → 48 项存储查询/PTW 响应旁路 → 权限判定 → `resp`；控制路径为 `csr`/`sfence` 经延迟后驱动查询配置、失效与回填抑制；错误路径为规范化预故障（pf/gpf/af）与命中后的权限故障（pf/gpf/af），二者都通过 `resp.excp_0_*_instr` 输出；被取消事务由 `flush` 在请求有效位处截断，不进入 PTW 请求。

### 关键资源与冲突

| 资源 | 类型 / 容量 | 写入 / 产生 | 读取 / 消费 | 冲突 / 优先级 | 观测点 |
| --- | --- | --- | --- | --- | --- |
| 页表项存储 | `entry` / 48 项全相联 | `ptw.resp.valid` 且非取 gpa、无待获取 gpa、非失效/CSR 变更拍 | 每拍 `req` 查询 | 单写端口；同拍查询通过 refill mask 屏蔽被写表项；替换由 PLRU 决定 | `resp.miss`、`ptw.resp` 后下一次查询命中 |
| 替换状态 | `PLRU` / 47 位树形 | 命中表项或回填表项的 touch 信息 | 回填时选择被替换表项 | 每拍最多一次更新，回填优先确定 wayIdx | 下一次回填写入的 way |
| 旁路结果 | `register` / 1 组 | `ptw.resp.valid` 当拍与当前查询匹配 | 下一拍权限判定与地址选择 | 命中时优先于存储读出；仅有效 1 拍 | `resp` 在 PTW 响应后 1 拍的结果 |
| 客户物理地址状态 | `register` / 1 组（vpn、s2xlate、计数 9 位） | 命中发生 gpf 且需要 gpa 时 | 匹配的取 gpa 响应到达时 | `flush`、计数饱和、旁路取得 gpa 时清除 | `resp.gpaddr` |
| CSR/sfence 延迟 | `register` / 2 级 | 每拍采样输入 | 翻译配置、失效、回填抑制 | 固定 2 拍，不随事件暂停 | 失效后查询结果、回填是否发生 |
| 性能脉冲 | `register` / 2 级单比特 | 翻译接受与 PTW 请求握手 | 性能计数器 | 固定 2 拍延迟 | `perf` |

### 时序与状态

请求在时钟上升沿被接受并锁存地址，下一拍以锁存地址查询存储结果、旁路结果与权限判定共同驱动 `resp`；因此从 `req.valid` 采样到对应 `resp` 结果固定为 1 拍，`resp` 无有效位，需由请求方按此关系采样。`ptw.req.valid` 在请求被接受后的下一拍给出，且不等待 `ptw.req.ready`；`ptw.resp` 在到达当拍即参与旁路寄存器和回填写使能。`sfence` 与 `csr` 经 2 级寄存器后生效，`perf` 两个输出也是 2 拍延迟的单比特事件。复位为异步高有效，复位期间存储有效位、请求有效位、客户物理地址状态与旁路有效标记清零，`resp` 与 `ptw.req.valid` 无独立复位值，其组合结果由已清零的状态推导。无公开状态机；对外公开的编码只有 `s2xlate`、satp/vsatp/hgatp 模式值与异常指示，见附录 B。E-RTL-03、E-RTL-09、E-REL-1C1AF6EE1B17、E-REL-4E5330010BDA。

```mermaid
flowchart LR
    P[前端取指单元]
    PTW[PTW]
    CSR[CSR 与流水线控制]
    subgraph DUT["DUT: TLB"]
        IN[请求锁存与预故障]
        CFG[翻译配置]
        FA[48 项全相联存储]
        CHK[权限与异常判定]
        OUT[响应汇聚]
        IN --> CFG --> FA --> CHK --> OUT
    end
    P -->|req| IN
    OUT -->|resp| P
    FA -->|ptw.req| PTW
    PTW -->|ptw.resp| FA
    CSR -.->|csr / sfence / flush| CFG
```

## 功能行为

### P-REQ-ACCEPT：请求锁存与冲销

该行为定义取指请求进入 TLB 的接受边界和同拍取消关系。请求地址与完整虚拟地址在输入有效时锁存，内部请求有效位由输入有效与冲销共同决定。

**激励条件**：`req.valid` 为 1；`req.vaddr` 与 `req.fullva` 在采样沿稳定；`flush` 可为 0 或 1。

**处理过程**：在每个时钟上升沿，只要 `req.valid` 为 1，就锁存 `vaddr`、规范化后的完整虚拟地址与当前虚拟化标志；同一沿上内部请求有效位取 `req.valid` 且非 `flush` 的值，因此 `flush` 与 `req.valid` 同拍时接受被取消。

**输出与状态结果**：锁存的地址在下一拍参与存储查询、旁路比较、响应地址选择与异常判定；内部请求有效位决定 `ptw.req.valid` 是否可能成立。存储表项不受 `flush` 影响。

**时延与顺序**：地址锁存与有效位置位在同一沿完成，效果在下一拍可见；连续请求按拍流水，后一请求覆盖前一请求的锁存地址，因此 `resp` 只在接受后一拍对应本次请求。

**边界与恢复**：`flush` 与 `req.valid` 同拍优先取消；`reset` 异步清内部请求有效位与客户物理地址状态，锁存地址本身不复位但不会产生有效请求；`flush` 不失效存储表项，旧表项仍可服务后续请求。

**配置裁剪**：无参数或条件编译；虚拟化标志直接来自延迟后的 CSR 输入，不随请求锁存来源变化。

**证据**：E-RTL-03、E-RTL-09。完整位置见附录 C。

### P-REQ-PREPARE：翻译配置与规范化预故障

该行为把 CSR 模式与请求地址合成为两阶段翻译配置，并在进入存储查询前给出非规范地址的预故障。

**激励条件**：`req.valid` 为 1；`csr.satp_mode`、`csr.vsatp_mode`、`csr.hgatp_mode`、`csr.priv_virt`、`csr.priv_imode` 为延迟 2 拍后的稳定值；`req.fullva` 与 `req.vaddr` 稳定。

**处理过程**：当虚拟化关闭时 `s2xlate` 为 0，翻译使能取决于 satp 是否为 Sv39/Sv48 且特权不是 M；当虚拟化开启时，按 vsatp 与 hgatp 是否非零组合出 0/1/2/3 四种编码，翻译使能在任一阶段有效且特权不是 M 时成立。同时按模式位宽检查 `fullva` 的高位是否符号扩展一致：第一阶段检查 39/48 位规范，第二阶段检查 Sv39x4/Sv48x4 的高位范围；没有翻译使能但地址高位非零时给出访问故障。

**输出与状态结果**：`s2xlate` 与 `translateEnable` 驱动存储查询匹配、权限判定和物理地址选择；预故障 `pf`、`gpf`、`af` 在下一拍寄存为指令异常输出，并使同拍 `miss` 被屏蔽。

**时延与顺序**：组合生成、寄存 1 拍后与响应同拍呈现；预故障优先于存储命中结果，`REG` 置位时物理地址仍按请求地址给出，客户物理地址改为完整虚拟地址。

**边界与恢复**：模式为 Sv39/Sv48/Sv39x4/Sv48x4 之外的值不会使对应翻译使能成立；`fullva` 恰在高位边界内时不报预故障；`flush` 不撤销已寄存的单拍预故障输出，复位清空预故障寄存。

**配置裁剪**：无参数覆盖；`csr.priv_spvp`、`csr.priv_dmode` 与全部 `csr.pmm_*` 输入未参与本行为，功能上未使用。

**证据**：E-RTL-02、E-RTL-13、E-REL-C1088C62DA65。完整位置见附录 C。

### P-PAGE-LOOKUP：48 项全相联命中判定

该行为定义页表项存储的查询与命中。存储没有组索引，每个表项都与请求虚拟页号比较，命中向量在请求有效沿寄存。

**激励条件**：存储查询输入 `valid` 为请求有效位，查询虚拟页号由当前请求组合生成；表项内容由历史回填或复位决定；查询的 `s2xlate` 与存储表项的 `s2xlate` 必须相等。

**处理过程**：每个表项并行比较阶段编码、ASID 或 VMID（第二阶段仅比较 VMID，第一阶段按是否有虚拟化选择 vsatp 或 satp 的 ASID，全局页跳过 ASID 比较）、多级页号与页内有效位；比较时按表项 level 与 n 位对页号字段做相应掩码，4 KiB 页还要比较虚拟页号低 3 位对应的有效索引。命中向量在查询有效沿更新，并被同拍回填掩码清除被写表项。

**输出与状态结果**：命中信号为命中向量按位或；命中表项的物理页号、PBMT、两级权限位、假 PTE 与阶段编码在多路选择后供权限判定和响应使用。未命中时保存的表项数据不改变。

**时延与顺序**：比较组合完成，命中向量寄存 1 拍，因此与锁存请求同拍对齐；每拍只服务一个请求；回填与查询同拍时，被写表项不参与本拍命中。

**边界与恢复**：存储为空或全部表项阶段编码不匹配时命中为 0；复位清空 48 个有效位；`sfence` 只清有效位，不回写数据字段；无替换副作用。

**配置裁剪**：容量 48 项、无参数化组相联配置；表项字段宽度固定，第二阶段页号与有效位按源码常量截取。

**证据**：E-REL-8E8EF3947D78、E-RTL-11、E-RTL-12。完整位置见附录 C。

### P-ACCESS-CHECK：权限与指令异常判定

该行为对命中结果或旁路结果做权限检查，输出指令取指的页故障、客户页故障与访问故障，并给出 PBMT 与“面向 VS 非叶子 PTE”指示。

**激励条件**：`translateEnable` 与 `s2xlate` 为请求配置；权限输入来自命中表项或旁路寄存器（旁路有效时优先）；该模块固定以指令取指命令、非 HLVX、非虚拟化访客身份工作。

**处理过程**：第一阶段有效时按特权、SUM/MXR 与 U 位判断读/执行权限及 A/D 更新需求；第二阶段有效时按第二阶段读/执行权限与 A/D 判断客户页故障；假 PTE 与非叶子 PTE 不产生页故障而是通过“面向 VS 非叶子 PTE”指示；访问故障在任一阶段权限位不一致时给出。

**输出与状态结果**：`excp_0_pf_instr`、`excp_0_gpf_instr`、`excp_0_af_instr` 在下一拍随响应输出；`pbmt` 在翻译使能时按阶段选择第一阶段或第二阶段 PBMT，否则为 0；`isForVSnonLeafPTE` 为假 PTE 或非叶子 PTE 的组合。

**时延与顺序**：判定组合完成，与寄存后的请求和命中结果同拍对齐；预故障寄存有效时异常输出改由预故障寄存驱动，权限组合结果不输出。

**边界与恢复**：权限全 0 的非叶子 PTE 不报页故障；假 PTE 只置非叶子指示；`flush` 不改变已寄存的异常输出；复位清空异常寄存。

**配置裁剪**：命令、HLVX、访客身份在顶层连接为常量，因此只有指令路径被实例化使用；SUM/MXR/虚拟化 SUM/MXR 来自 CSR 输入。

**证据**：E-REL-C31331F09B41、E-RTL-04、E-RTL-14。完整位置见附录 C。

### P-MISS-PTW-REQ：未命中与 PTW 请求

该行为在存储未命中或需要客户物理地址时产生 PTW 请求，并抑制对同一页的重复请求。

**激励条件**：内部请求有效位为 1；存储与旁路均未命中且翻译使能，或命中但出现客户页故障且需要客户物理地址；当前 PTW 响应或上一拍 PTW 响应不能已覆盖该请求；不存在为其他虚拟页等待客户物理地址的状态。

**处理过程**：请求有效位、未命中、PTW 响应去重条件与客户物理地址状态共同组成 PTW 请求有效；请求虚拟页号取锁存虚拟地址的 49:12 位，阶段编码由锁存虚拟化标志与当前 CSR 重新生成，取客户物理地址位等于本拍命中产生的客户页故障。

**输出与状态结果**：`ptw.req.valid` 与 `vpn`、`s2xlate`、`getGpa` 直接输出；同一请求在未命中期间可能重复发出，直到 PTW 响应到达或状态改变；`ptw.req.ready` 不参与有效性。

**时延与顺序**：请求在接受的下一拍给出；`ready` 仅用于性能计数，因此有效性与时序不受 PTW 反压影响；`resp.miss` 与 PTW 请求同拍可见。

**边界与恢复**：预故障拍 `miss` 被屏蔽且不发 PTW 请求；`flush` 清内部请求有效位与客户物理地址状态，立即停止新的 PTW 请求；`reset` 同样清零。

**配置裁剪**：无参数；`getGpa` 由客户页故障组合决定，顶层没有独立配置位。

**证据**：E-RTL-05、E-RTL-07。完整位置见附录 C。

### P-PTW-RESP-BYPASS：PTW 响应旁路

该行为把到达的 PTW 响应与当拍请求比较，匹配时寄存一份结果供下一拍响应使用，从而避免等待回填后重新查询。

**激励条件**：`ptw.resp.valid` 为 1，响应携带阶段编码、两级页表项字段与故障位；当拍存在请求查询，其虚拟页号与阶段编码参与比较。

**处理过程**：响应到达时无条件锁存页号、PBMT、权限、阶段编码、层级、叶子与假 PTE 信息；同时按阶段编码分别比较 ASID/VMID、层级掩码后的页号、页内有效位与全局位，并比较阶段编码是否一致，得到旁路命中标记。旁路命中标记只保持 1 拍。

**输出与状态结果**：下一拍权限判定与地址选择在旁路命中时使用锁存结果而不是存储读出；旁路未命中时仍完成回填，当前请求按存储结果或未命中处理。旁路数据不写入存储。

**时延与顺序**：锁存与命中判定在响应到达沿完成，结果在下一拍与锁存的同一请求对齐；若响应晚于请求到达，则与下一个请求比较，因此接口要求响应对应当前可比对的请求。

**边界与恢复**：`ptw.resp.valid` 为 0 时旁路命中标记清零，上一拍结果不再使用；`flush` 不清旁路寄存器，但内部请求有效位为 0 时结果不驱动有效响应；复位清旁路有效标记。

**配置裁剪**：无参数；比较使用源码固定的字段宽度与层级编码。

**证据**：E-RTL-06、E-RTL-10。完整位置见附录 C。

### P-REFILL-REPLACE：回填与替换

该行为把 PTW 响应写入 48 项存储，并按 PLRU 选择被替换表项；写使能受失效与 CSR 变更抑制。

**激励条件**：`ptw.resp.valid` 为 1；响应不是取客户物理地址请求的返回；不存在待获取客户物理地址状态；`sfence` 有效沿、satp/vsatp/hgatp 变更或虚拟化变更均未在延迟后的同拍出现。

**处理过程**：写使能成立时，按 PLRU 当前指向的表项写入组合后的页号、ASID/VMID、层级、PPN、PBMT、两级权限、有效索引与阶段编码；写入表项的有效位与该表项被回填掩码选中；替换索引由上一拍查询命中或本次回填的 touch 信息更新，形成 47 位树形 PLRU 状态。被写表项在本拍查询中被掩码屏蔽。

**输出与状态结果**：回填后该表项可服务后续命中；替换状态按写入表项更新；回填不产生额外响应或完成信号。失效或 CSR 变更拍响应只旁路不写入，可能丢失一次回填机会。

**时延与顺序**：写与失效、查询在同一沿判定，回填掩码只影响同拍；写端口每拍最多一项；替换选择在写使能成立时有效。

**边界与恢复**：存储满时按 PLRU 覆盖，不检查重复页；`sfence` 与回填同拍时回填被抑制；`reset` 清空全部有效位与替换状态；`flush` 不影响回填。

**配置裁剪**：容量与 PLRU 结构固定，无参数覆盖；`mbmc_BME`/`mbmc_CMODE` 只参与失效范围判定，不改变回填数据格式。

**证据**：E-RTL-08、E-REL-DE59042430AD、E-REL-8E8EF3947D78。完整位置见附录 C。

### P-GPF-GPA：客户页故障与客户物理地址

该行为在命中产生客户页故障时，为同一虚拟页发起取客户物理地址的 PTW 请求，并把返回结果组合成 64 位客户物理地址。

**激励条件**：请求命中且权限判定产生客户页故障；阶段编码不是仅第二阶段；不存在已匹配的取 gpa 响应；内部请求有效位为 1。

**处理过程**：需要客户物理地址时记录虚拟页号与阶段编码，并置待获取标志；取 gpa 响应到达且页号/阶段匹配时，用第一阶段 PPN 或第二阶段页号按层级组合出客户虚拟页号，再拼接页内低位；若第一阶段 PTE 为假 PTE 或非叶子，则低位按层级补零；计数在每次取 gpa 响应时递增，达到上限或 `flush`、旁路已取得 gpa 时清除待获取状态。

**输出与状态结果**：`resp.gpaddr` 在预故障拍取完整虚拟地址的低 51 位；仅第二阶段时取零扩展虚拟地址；两阶段时取组合后的客户页号加页内低位。待获取状态不影响存储命中，但会改变后续 PTW 请求的抑制条件。

**时延与顺序**：客户页故障在接受的下一拍输出；取 gpa 请求与首个 PTW 请求可相邻发出；客户物理地址在取 gpa 响应后的下一拍由旁路或寄存结果驱动。

**边界与恢复**：计数饱和时停止继续等待并清除页号记录，此后同一请求不再抑制新的 PTW 请求；`flush` 与 `reset` 清待获取标志、页号、阶段与计数；已发出的 PTW 请求无法撤回。

**配置裁剪**：无参数；Sv39/Sv48 与 Sv39x4/Sv48x4 的低位组合由模式输入实时选择，没有独立裁剪位。

**证据**：E-RTL-04、E-RTL-07。完整位置见附录 C。

### P-RESP-STEER：响应汇聚

该行为把锁存请求、存储或旁路结果、权限检查结果合成为对外响应。

**激励条件**：内部请求有效位为 1 的下一拍，或存在预故障寄存；存储命中、旁路命中或两者皆无；权限检查完成。

**处理过程**：翻译使能时物理地址由 36 位页号结果与虚拟地址低 12 位拼接，否则直接取虚拟地址低 48 位；未命中信号在无预故障时取存储未命中与客户页故障条件的组合；非叶子指示在无预故障时直通权限检查结果；PBMT 由权限检查输出。

**输出与状态结果**：`paddr`、`miss`、`isForVSnonLeafPTE`、`pbmt`、三个指令异常与 `gpaddr` 在同一拍输出；`resp` 无有效位，无背压，结果不保持。

**时延与顺序**：所有输出为组合结果，依赖上一拍锁存状态与当拍 PTW 响应旁路；因此对外固定 1 拍时延；同拍 PTW 响应可改变结果。

**边界与恢复**：预故障寄存有效时 `miss` 与 `isForVSnonLeafPTE` 强制为 0，异常与客户物理地址按预故障处理；`flush` 后无有效请求但组合输出仍随最后锁存地址变化，请求方不得在未发出请求时消费；复位清内部状态但不清锁存地址。

**配置裁剪**：无参数；是否翻译完全由 `translateEnable` 决定，没有旁路开关。

**证据**：E-RTL-07。完整位置见附录 C。

### P-SFENCE-FLUSH：地址翻译缓存失效

该行为按 sfence/hfence 类型清除存储表项有效位，并区分宿主与虚拟化场景的失效集合。

**激励条件**：延迟 2 拍后的 `sfence.valid` 为 1；`hv`、`hg` 选择 hfencev/hfenceg 或宿主 sfence；`rs1`、`rs2` 选择按地址、按 ASID/VMID 或全部；`fenceVirt` 与 `mbmc_BME`/`mbmc_CMODE` 参与宿主失效范围扩展；表项自身携带 ASID、VMID、全局位、层级与页号。

**处理过程**：宿主 sfence 在 rs1 或 fenceVirt 或 BME 非 CMODE 时按“全部/按 ASID”清除第一阶段表项（fenceVirt 时扩展到第二阶段表项），否则按地址加 ASID 或全局位精确比较；hfenceg 清除第二阶段表项，rs2 选择全部第二阶段表项或按 VMID 清除；hfencev 清除第二阶段非全局表项，rs2 选择按 VMID 或按 VMID 加 ASID 加地址清除。所有清除只改有效位。

**输出与状态结果**：被清除表项此后不参与命中；未清除表项保留；失效不产生响应或完成信号；同拍回填被抑制。

**时延与顺序**：失效输入经 2 级寄存器后生效，因此从 `sfence.valid` 采样到表项失效为 2 拍；失效与查询同拍时，被清除表项在本拍命中向量中如何处理取决于寄存时序，不保证同拍屏蔽。

**边界与恢复**：`hv` 与 `hg` 同时为 1 时宿主 sfence 条件不成立；`reset` 清空全部有效位，效果强于任何失效组合；`csr` 变更不失效表项，只依赖 ASID/VMID 标签使旧表项不再匹配。

**配置裁剪**：失效语义固定；`mbmc_CMODE` 只改变 BME 触发的宿主失效范围；没有关闭失效的配置位。

**证据**：E-REL-8E8EF3947D78。完整位置见附录 C。

## 验证策略与 Testplan

### 验证策略

以参考模型（页表项内容、翻译配置与权限规则）驱动 scoreboard 比对命中、响应地址与异常；对接口契约使用 assume/assert，对失效与回填使用序列检查，对模式与边界使用覆盖。P0 覆盖接受/取消、命中与未命中、异常与 PTW 握手，P1 覆盖旁路、回填/失效与 gpf 流程，P2 覆盖可观测边界与模式组合。所有检查项当前均为计划状态，未编译、未运行。

**优先级原则**

- `P0`：请求接受与取消、命中/未命中判定、指令异常、PTW 请求与响应关联错误会导致取指错误或死锁。
- `P1`：旁路与回填一致性、失效集合、客户物理地址组合、替换边界。
- `P2`：模式/编码覆盖与等待、边界分箱的可观测性。

### 验证架构与采样点

| 组件 | 责任 | 输入 / 输出 | 采样点或工件 |
| --- | --- | --- | --- |
| `stimulus` | 产生合法取指请求、CSR/sfence 序列与 PTW 响应 | `req`、`csr`、`sfence`、`flush`、`ptw.resp` | 每个采样沿的输入值 |
| `monitor` | 采集请求接受、响应、PTW 请求与失效事件 | `req`、`resp`、`ptw.req`、`ptw.resp`、`sfence` | 事务记录与事件时间戳 |
| `checker` | 与参考页表模型比较命中、地址、异常与 PBMT | monitor / reference | 逐事务比对报告 |
| `formal harness` | 绑定时钟复位、约束输入稳定性、观察响应与请求 | DUT / assumptions | 属性编译与证明工件（未运行） |

### 功能分组

`<FG-API>`

- FC-INPUT-CONTRACT：请求、PTW 响应与 ready 的接口假设和稳定性约束。

`<FG-CORE>`

- FC-LOOKUP：翻译配置、预故障、存储命中与响应地址。
- FC-FAULT：权限判定与指令异常。
- FC-PTW：PTW 请求、响应旁路与去重。
- FC-REFILL：回填、替换、失效与客户物理地址。

`<FG-RECOVERY>`

- FC-RECOVERY：flush、sfence、CSR 变更与复位后的状态隔离。

### Testplan

| 优先级 | FC | CK | Style | 关联行为 | 检查机制 | 激励 / 前置条件 | 可观察结果 | Coverage / 场景 | 关闭标准 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| P0 | `FC-INPUT-CONTRACT` | `CK-API-INPUT` | Assume | `P-REQ-ACCEPT` | Assertion | `req.valid` 为 1 时 payload 与 `flush` 稳定到采样沿 | `req`/`flush`/`resp` | `COV-NORMAL` / `CASE-NORMAL` | 输入稳定性假设在全部采样沿成立 |
| P0 | `FC-INPUT-CONTRACT` | `CK-API-PTW` | Assume | `P-MISS-PTW-REQ` | Assertion | `ptw.req.valid` 为 1 时 PTW 可在下一拍接受；`ptw.resp` 对应当前请求 | `ptw.req`/`ptw.resp` | `COV-BOUNDARY` / `CASE-BOUNDARY` | 假设无未接受请求且响应可匹配 |
| P0 | `FC-LOOKUP` | `CK-LOOKUP-HIT` | Seq | `P-PAGE-LOOKUP` | Scoreboard | 预置已知表项后发起命中与未命中请求 | `resp.paddr`、`resp.miss` | `COV-NORMAL` / `CASE-NORMAL` | 命中/未命中与参考模型一致 |
| P0 | `FC-FAULT` | `CK-FAULT` | Seq | `P-ACCESS-CHECK` | Scoreboard | 构造 U/S 权限、SUM/MXR、假 PTE 与非叶子 PTE | `resp.excp_0_*_instr`、`resp.isForVSnonLeafPTE` | `COV-NORMAL` / `CASE-NORMAL` | 异常位与参考规则逐项一致 |
| P0 | `FC-LOOKUP` | `CK-PREFAULT` | Seq | `P-REQ-PREPARE` | Scoreboard | 各模式下的非规范 `fullva` 与合法边界值 | `resp.excp_0_*_instr`、`resp.miss` | `COV-CONFIG` / `CASE-BOUNDARY` | 预故障分类与抑制关系一致 |
| P0 | `FC-LOOKUP` | `CK-RESP-STEER` | Seq | `P-RESP-STEER` | Scoreboard | 命中、未命中、预故障与仅第二阶段组合 | `resp.paddr`、`resp.gpaddr`、`resp.pbmt` | `COV-NORMAL` / `CASE-NORMAL` | 地址与 PBMT 与模型一致 |
| P1 | `FC-PTW` | `CK-PTW-BYPASS` | Seq | `P-PTW-RESP-BYPASS` | Scoreboard | 同一请求先未命中，再在下一拍返回 PTW 响应 | 下一拍 `resp` 与回填后查询结果 | `COV-NORMAL` / `CASE-NORMAL` | 旁路结果与回填后查询结果一致 |
| P1 | `FC-REFILL` | `CK-REFILL-SFENCE` | Seq | `P-REFILL-REPLACE`、`P-SFENCE-FLUSH` | Assertion + scoreboard | 多次回填后触发各类 sfence/hfence，并在同拍回填 | 后续命中与未命中、表项有效位 | `COV-RECOVERY` / `CASE-RECOVERY` | 失效集合与回填抑制符合源码条件 |
| P1 | `FC-REFILL` | `CK-GPA` | Seq | `P-GPF-GPA` | Scoreboard | 两阶段命中产生 gpf，随后返回取 gpa 响应 | `resp.gpaddr`、`ptw.req.getGpa` | `COV-NORMAL` / `CASE-NORMAL` | 客户物理地址与参考组合一致 |
| P1 | `FC-RECOVERY` | `CK-RECOVERY` | Seq | `P-REQ-ACCEPT`、`P-SFENCE-FLUSH`、`P-REFILL-REPLACE` | Assertion + scoreboard | `flush` 与请求同拍、失效与回填同拍、复位中断在途请求 | 后续 `resp` 与 `ptw.req.valid`、表项有效位 | `COV-RECOVERY` / `CASE-RECOVERY` | 取消与复位隔离无残留响应 |
| P2 | `FC-PTW` | `CK-COVER-BOUNDARY` | Cover | `P-MISS-PTW-REQ`、`P-PAGE-LOOKUP` | Coverage | 存储全有效、连续未命中、PTW 响应延迟 1/2/多拍、`flush` 同拍 | 等待条件与握手结果 | `COV-BOUNDARY` / `CASE-BOUNDARY` | 各分箱在检查通过后命中 |
| P2 | `FC-LOOKUP` | `CK-COVER-CONFIG` | Cover | `P-REQ-PREPARE`、`P-GPF-GPA` | Coverage | s2xlate 0/1/2/3、Sv39/Sv48、Sv39x4/Sv48x4 组合 | 模式编码与结果 | `COV-CONFIG` / `CASE-BOUNDARY` | 四种阶段编码与四种模式均命中 |

### Coverage Summary

| Coverage ID | 目标行为 | 观察事件 | 重要取值 / 分箱 | 依赖 / 交叉 | 非法 / 忽略条件 | 有效性保护 | 关闭标准 | 状态 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `COV-NORMAL` | 正常命中、异常与旁路事务 | 请求接受后 1 拍的有效响应 | 命中、未命中、pf、gpf、af、旁路命中 | 阶段编码 × 异常类型 | `flush` 同拍取消、预故障拍 | scoreboard 通过 | 每种结果至少一次且检查通过 | Planned |
| `COV-BOUNDARY` | 资源与等待边界 | 有效等待条件与 PTW 握手 | 存储全有效、连续未命中、响应延迟、`flush` 同拍 | 等待类型 × 在途请求数 | 无请求时的组合输出不采样 | 等待事件定义明确 | 各等待分箱命中且无非法完成要求 | Planned |
| `COV-RECOVERY` | 失效、回填抑制与复位 | `sfence` 后查询、回填同拍、复位后首请求 | host/hfencev/hfenceg、rs1/rs2、CMODE | 失效类型 × 是否同拍回填 | 复位期间不采样响应 | 恢复检查通过 | 各失效类型与复位路径均命中 | Planned |
| `COV-CONFIG` | 模式与阶段编码组合 | 请求接受时的模式与结果 | s2xlate 0/1/2/3、Sv39/Sv48、Sv39x4/Sv48x4 | 模式 × 阶段编码 | 未实现的 PMM 输入不采样 | 结果与模型一致 | 编码与模式交叉全部命中 | Planned |

## 形式化属性契约

### 契约边界与执行条件

| 项目 | 约束或定义 | 依据 / 状态 |
| --- | --- | --- |
| 时钟与复位 | 单时钟上升沿；`reset` 异步高有效，释放后首拍不假设历史事务 | `E-RTL-03`、`E-RTL-09` |
| X 态与未知值 | 仅对已知输入与已寄存状态断言；存储未初始化前不检查命中 | `OPEN-VERIFY-01` |
| 公平性与等待界限 | PTW 响应不设最大延迟；客户物理地址计数上限 511 作为有界等待 | `E-RTL-04` |
| Harness 边界 | 绑定 `req`/`resp`/`ptw.req`/`ptw.resp`/`csr`/`sfence`/`flush`，假设 PTW 每拍可接收 | `OPEN-PTW-02`、`OPEN-API-01` |

### 属性实现状态

| CK | 类型 | 契约 | 当前实现 | 属性状态 | 签核状态 |
| --- | --- | --- | --- | --- | --- |
| `CK-API-INPUT` | Assume | 采样沿输入稳定且 `flush` 与请求同步 | 未实现 | Planned | OPEN |
| `CK-API-PTW` | Assume | PTW 可即时接收请求且响应可匹配 | 未实现 | Planned | OPEN |
| `CK-LOOKUP-HIT` | Assert | 命中向量唯一且与参考表项一致 | 未实现 | Planned | OPEN |
| `CK-FAULT` | Assert | 异常分类只在对应有效阶段置位 | 未实现 | Planned | OPEN |
| `CK-PREFAULT` | Assert | 预故障拍 `miss` 为 0 且异常优先 | 未实现 | Planned | OPEN |
| `CK-RESP-STEER` | Assert | `paddr` 与 `miss` 的驱动条件与锁存请求一致 | 未实现 | Planned | OPEN |
| `CK-PTW-BYPASS` | Assert | 旁路结果只在响应到达后 1 拍使用 | 未实现 | Planned | OPEN |
| `CK-REFILL-SFENCE` | Assert | 失效拍不发生回填且失效表项不再命中 | 未实现 | Planned | OPEN |
| `CK-GPA` | Assert | 客户物理地址只在待获取标志匹配时有效 | 未实现 | Planned | OPEN |
| `CK-RECOVERY` | Assert | `flush`/`reset` 后无对应响应或 PTW 请求 | 未实现 | Planned | OPEN |
| `CK-COVER-BOUNDARY` | Cover | 等待与边界分箱可达 | 未实现 | Planned | OPEN |
| `CK-COVER-CONFIG` | Cover | 模式与阶段编码交叉可达 | 未实现 | Planned | OPEN |

### Assume

`CK-API-INPUT` 假设：`req.valid` 为 1 时其 payload 与同拍 `flush` 保持到采样沿；`flush` 与请求同拍表示取消。`CK-API-PTW` 假设：PTW 每拍都能接收 `ptw.req.valid`（RTL 不使用 `ready` 反压），且每个 `ptw.resp.valid` 对应的响应能与当时可比对的请求匹配；这两个假设在 `OPEN-API-01`、`OPEN-PTW-02`、`OPEN-PTW-03` 中登记为环境前提。

### Assert

`CK-LOOKUP-HIT` 断言：请求被接受后 1 拍，命中信号与参考模型中阶段编码、ASID/VMID、页号与有效索引全部匹配的表项存在性一致。`CK-FAULT` 断言：`excp_0_pf_instr`/`gpf`/`af` 只在对应阶段有效时置位，假 PTE 与非叶子 PTE 只置 `isForVSnonLeafPTE`。`CK-PREFAULT` 断言：预故障寄存有效时 `miss=0` 且异常输出取预故障寄存。`CK-RESP-STEER` 断言：`translateEnable=0` 时 `paddr` 等于虚拟地址低 48 位，翻译时等于页号结果拼接低 12 位。`CK-PTW-BYPASS` 断言：旁路命中只在 `ptw.resp.valid` 后 1 拍有效，且该拍读出的地址与回填后查询一致。`CK-REFILL-SFENCE` 断言：失效或 CSR 变更拍不发生存储写入，失效后的表项不再产生命中。`CK-GPA` 断言：`gpaddr` 的两阶段组合只在待获取标志匹配的响应后改变。`CK-RECOVERY` 断言：`flush` 同拍接受的请求不产生 PTW 请求，复位后无残留命中。属性均未实现、未编译。

### Cover

`CK-COVER-BOUNDARY` 在有效请求后的响应拍采样命中/未命中与等待条件：覆盖存储全有效、连续未命中、PTW 响应延迟与 `flush` 同拍；等待分箱按其有效等待条件采样，不要求不存在的完成握手。`CK-COVER-CONFIG` 在请求接受拍采样 `csr` 模式与阶段编码，覆盖 s2xlate 0/1/2/3 与 Sv39/Sv48、Sv39x4/Sv48x4 的组合。尚无覆盖结果。

## Sign-off 与开放项

### 开放项

| ID | 缺口或问题 | 影响 | 关闭动作与所需证据 | 状态 |
| --- | --- | --- | --- | --- |
| `OPEN-API-01` | `resp` 无 `valid`、`req` 无 `ready`，1 拍时延与 payload 保持依赖请求方约定 | I/O、行为 | 在接口文档或验证环境中固定采样规则并检查 | Open |
| `OPEN-PTW-02` | `ptw.req.valid` 不等待 `ptw.req.ready`，`ready` 只用于性能计数 | 行为、验证 | 确认 PTW 恒可接收，或在 harness 中约束并证明无丢失 | Open |
| `OPEN-PTW-03` | `ptw.resp` 无请求标签，旁路按当拍请求比较 | 行为 | 确认 PTW 响应与请求的一一对应并加入匹配检查 | Open |
| `OPEN-REFILL-01` | 48 项 PLRU、回填掩码与失效同拍行为未穷尽证明 | 行为、验证 | 用序列检查覆盖替换与同拍失效/回填组合 | Open |
| `OPEN-GPA-01` | 客户物理地址低位、假 PTE/非叶子低位补零与计数饱和未穷尽证明 | 行为、验证 | 针对层级与假 PTE 构造定向用例并比对参考模型 | Open |
| `OPEN-SFENCE-01` | sfence/hfence/BME/CMODE 失效集合与 RISC-V 规范一致性未证明 | 行为 | 对照规范逐类构造失效用例并检查命中 | Open |
| `OPEN-CONFIG-01` | `csr.priv_spvp`、`csr.priv_dmode`、`csr.pmm_*` 输入未参与逻辑 | I/O、行为 | 确认是否为未实现特性或有意裁剪并记录 | Open |
| `OPEN-ENV-04` | CSR 与 sfence 经 2 拍延迟，窗口内输入稳定性与回填抑制未验证 | 行为、验证 | 约束 CSR 变更间隔或在 harness 中覆盖窗口竞争 | Open |
| `OPEN-VERIFY-01` | 未运行仿真、综合、回归、断言编译、formal 与覆盖率 | 全部验证 | 运行相应工具并保存工件 | Open |

### 签核状态

| 项目 | 状态 | 依据 |
| --- | --- | --- |
| I/O mapping | Pass | 附录 A、`E-RTL-01` |
| Testplan | Review | `FC-*`/`CK-*` 追溯、`OPEN-REFILL-01` |
| Formal / assertion | Unrun | `OPEN-VERIFY-01` |
| Regression / coverage | Unrun | `OPEN-VERIFY-01` |
| 当前文档状态 | Draft | `OPEN-VERIFY-01` |

## 附录 A：I/O 定义与接口约束

| IO-ID | 正文逻辑接口 | 源字段 / 端口分组 | 定义位置 | 方向 / 位宽 | 配置状态 | 精确 RTL I/O | 协议 / 对端 | 证据 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `IO-000` | `ctrl.clock` | `clock` | `inputs/TLB/TLB.sv:47` | `I/1` | Generated | `clock` | 时钟，上升沿采样 | `E-RTL-01` |
| `IO-001` | `ctrl.reset` | `reset` | `inputs/TLB/TLB.sv:48` | `I/1` | Generated | `reset` | 异步复位，高有效 | `E-RTL-01` |
| `IO-002` | `sfence` | `io_sfence_valid` | `inputs/TLB/TLB.sv:49` | `I/1` | Generated | `io_sfence_valid` | 失效请求有效，先延迟 2 拍 | `E-RTL-01` |
| `IO-003` | `sfence` | `io_sfence_bits_rs1` | `inputs/TLB/TLB.sv:50` | `I/1` | Generated | `io_sfence_bits_rs1` | 扩展失效范围选择 | `E-RTL-01` |
| `IO-004` | `sfence` | `io_sfence_bits_rs2` | `inputs/TLB/TLB.sv:51` | `I/1` | Generated | `io_sfence_bits_rs2` | 全量/按地址选择 | `E-RTL-01` |
| `IO-005` | `sfence` | `io_sfence_bits_addr` | `inputs/TLB/TLB.sv:52` | `I/50` | Generated | `io_sfence_bits_addr` | 失效虚拟地址 | `E-RTL-01` |
| `IO-006` | `sfence` | `io_sfence_bits_id` | `inputs/TLB/TLB.sv:53` | `I/16` | Generated | `io_sfence_bits_id` | ASID/VMID 标识 | `E-RTL-01` |
| `IO-007` | `sfence` | `io_sfence_bits_hv` | `inputs/TLB/TLB.sv:54` | `I/1` | Generated | `io_sfence_bits_hv` | hfencev 选择 | `E-RTL-01` |
| `IO-008` | `sfence` | `io_sfence_bits_hg` | `inputs/TLB/TLB.sv:55` | `I/1` | Generated | `io_sfence_bits_hg` | hfenceg 选择 | `E-RTL-01` |
| `IO-009` | `csr` | `io_csr_satp_*` | `inputs/TLB/TLB.sv:56` | `I/4` | Generated | `io_csr_satp_mode` | 第一阶段翻译模式 | `E-RTL-01` |
| `IO-010` | `csr` | `io_csr_satp_*` | `inputs/TLB/TLB.sv:57` | `I/16` | Generated | `io_csr_satp_asid` | 第一阶段 ASID | `E-RTL-01` |
| `IO-011` | `csr` | `io_csr_satp_*` | `inputs/TLB/TLB.sv:58` | `I/1` | Generated | `io_csr_satp_changed` | 变更脉冲，抑制回填 | `E-RTL-01` |
| `IO-012` | `csr` | `io_csr_vsatp_*` | `inputs/TLB/TLB.sv:59` | `I/4` | Generated | `io_csr_vsatp_mode` | 虚拟化第一阶段模式 | `E-RTL-01` |
| `IO-013` | `csr` | `io_csr_vsatp_*` | `inputs/TLB/TLB.sv:60` | `I/16` | Generated | `io_csr_vsatp_asid` | 虚拟化 ASID | `E-RTL-01` |
| `IO-014` | `csr` | `io_csr_vsatp_*` | `inputs/TLB/TLB.sv:61` | `I/1` | Generated | `io_csr_vsatp_changed` | 变更脉冲，抑制回填 | `E-RTL-01` |
| `IO-015` | `csr` | `io_csr_hgatp_*` | `inputs/TLB/TLB.sv:62` | `I/4` | Generated | `io_csr_hgatp_mode` | 第二阶段翻译模式 | `E-RTL-01` |
| `IO-016` | `csr` | `io_csr_hgatp_*` | `inputs/TLB/TLB.sv:63` | `I/16` | Generated | `io_csr_hgatp_vmid` | 第二阶段 VMID | `E-RTL-01` |
| `IO-017` | `csr` | `io_csr_hgatp_*` | `inputs/TLB/TLB.sv:64` | `I/1` | Generated | `io_csr_hgatp_changed` | 变更脉冲，抑制回填 | `E-RTL-01` |
| `IO-018` | `csr` | `io_csr_mbmc_*` | `inputs/TLB/TLB.sv:65` | `I/1` | Generated | `io_csr_mbmc_BME` | 失效范围扩展 | `E-RTL-01` |
| `IO-019` | `csr` | `io_csr_mbmc_*` | `inputs/TLB/TLB.sv:66` | `I/1` | Generated | `io_csr_mbmc_CMODE` | 失效范围扩展 | `E-RTL-01` |
| `IO-020` | `csr` | `io_csr_priv_*` | `inputs/TLB/TLB.sv:67` | `I/1` | Generated | `io_csr_priv_mxr` | 可执行读许可 | `E-RTL-01` |
| `IO-021` | `csr` | `io_csr_priv_*` | `inputs/TLB/TLB.sv:68` | `I/1` | Generated | `io_csr_priv_sum` | 用户页访问许可 | `E-RTL-01` |
| `IO-022` | `csr` | `io_csr_priv_*` | `inputs/TLB/TLB.sv:69` | `I/1` | Generated | `io_csr_priv_vmxr` | 虚拟化 MXR | `E-RTL-01` |
| `IO-023` | `csr` | `io_csr_priv_*` | `inputs/TLB/TLB.sv:70` | `I/1` | Generated | `io_csr_priv_vsum` | 虚拟化 SUM | `E-RTL-01` |
| `IO-024` | `csr` | `io_csr_priv_*` | `inputs/TLB/TLB.sv:71` | `I/1` | Generated | `io_csr_priv_virt` | 虚拟化模式指示 | `E-RTL-01` |
| `IO-025` | `csr` | `io_csr_priv_*` | `inputs/TLB/TLB.sv:72` | `I/1` | Generated | `io_csr_priv_virt_changed` | 变更脉冲，抑制回填 | `E-RTL-01` |
| `IO-026` | `csr` | `io_csr_priv_*` | `inputs/TLB/TLB.sv:73` | `I/1` | Generated | `io_csr_priv_fenceVirt` | 失效范围扩展 | `E-RTL-01` |
| `IO-027` | `csr` | `io_csr_priv_*` | `inputs/TLB/TLB.sv:74` | `I/1` | Generated | `io_csr_priv_spvp` | 未使用 | `E-RTL-01`、`OPEN-CONFIG-01` |
| `IO-028` | `csr` | `io_csr_priv_*` | `inputs/TLB/TLB.sv:75` | `I/2` | Generated | `io_csr_priv_imode` | 指令访问特权级 | `E-RTL-01` |
| `IO-029` | `csr` | `io_csr_priv_*` | `inputs/TLB/TLB.sv:76` | `I/2` | Generated | `io_csr_priv_dmode` | 未使用 | `E-RTL-01`、`OPEN-CONFIG-01` |
| `IO-030` | `csr` | `io_csr_pmm_*` | `inputs/TLB/TLB.sv:77` | `I/2` | Generated | `io_csr_pmm_mseccfg` | 未使用 | `E-RTL-01`、`OPEN-CONFIG-01` |
| `IO-031` | `csr` | `io_csr_pmm_*` | `inputs/TLB/TLB.sv:78` | `I/2` | Generated | `io_csr_pmm_menvcfg` | 未使用 | `E-RTL-01`、`OPEN-CONFIG-01` |
| `IO-032` | `csr` | `io_csr_pmm_*` | `inputs/TLB/TLB.sv:79` | `I/2` | Generated | `io_csr_pmm_henvcfg` | 未使用 | `E-RTL-01`、`OPEN-CONFIG-01` |
| `IO-033` | `csr` | `io_csr_pmm_*` | `inputs/TLB/TLB.sv:80` | `I/2` | Generated | `io_csr_pmm_hstatus` | 未使用 | `E-RTL-01`、`OPEN-CONFIG-01` |
| `IO-034` | `csr` | `io_csr_pmm_*` | `inputs/TLB/TLB.sv:81` | `I/2` | Generated | `io_csr_pmm_senvcfg` | 未使用 | `E-RTL-01`、`OPEN-CONFIG-01` |
| `IO-035` | `req` | `io_requestor_0_req_*` | `inputs/TLB/TLB.sv:82` | `I/1` | Generated | `io_requestor_0_req_valid` | 取指请求有效，无 ready | `E-RTL-01` |
| `IO-036` | `req` | `io_requestor_0_req_*` | `inputs/TLB/TLB.sv:83` | `I/50` | Generated | `io_requestor_0_req_bits_vaddr` | 50 位虚拟地址 | `E-RTL-01` |
| `IO-037` | `req` | `io_requestor_0_req_*` | `inputs/TLB/TLB.sv:84` | `I/64` | Generated | `io_requestor_0_req_bits_fullva` | 完整虚拟地址 | `E-RTL-01` |
| `IO-038` | `resp` | `io_requestor_0_resp_*` | `inputs/TLB/TLB.sv:85` | `O/48` | Generated | `io_requestor_0_resp_bits_paddr_0` | 物理地址，无 valid | `E-RTL-01` |
| `IO-039` | `resp` | `io_requestor_0_resp_*` | `inputs/TLB/TLB.sv:86` | `O/64` | Generated | `io_requestor_0_resp_bits_gpaddr_0` | 客户物理地址 | `E-RTL-01` |
| `IO-040` | `resp` | `io_requestor_0_resp_*` | `inputs/TLB/TLB.sv:87` | `O/2` | Generated | `io_requestor_0_resp_bits_pbmt_0` | PBMT 访存类型 | `E-RTL-01` |
| `IO-041` | `resp` | `io_requestor_0_resp_*` | `inputs/TLB/TLB.sv:88` | `O/1` | Generated | `io_requestor_0_resp_bits_miss` | 未命中指示 | `E-RTL-01` |
| `IO-042` | `resp` | `io_requestor_0_resp_*` | `inputs/TLB/TLB.sv:89` | `O/1` | Generated | `io_requestor_0_resp_bits_isForVSnonLeafPTE` | 假/非叶子 PTE 指示 | `E-RTL-01` |
| `IO-043` | `resp` | `io_requestor_0_resp_*` | `inputs/TLB/TLB.sv:90` | `O/1` | Generated | `io_requestor_0_resp_bits_excp_0_gpf_instr` | 指令客户页故障 | `E-RTL-01` |
| `IO-044` | `resp` | `io_requestor_0_resp_*` | `inputs/TLB/TLB.sv:91` | `O/1` | Generated | `io_requestor_0_resp_bits_excp_0_pf_instr` | 指令页故障 | `E-RTL-01` |
| `IO-045` | `resp` | `io_requestor_0_resp_*` | `inputs/TLB/TLB.sv:92` | `O/1` | Generated | `io_requestor_0_resp_bits_excp_0_af_instr` | 指令访问故障 | `E-RTL-01` |
| `IO-046` | `flush` | `io_flushPipe_0` | `inputs/TLB/TLB.sv:93` | `I/1` | Generated | `io_flushPipe_0` | 同拍取消请求 | `E-RTL-01` |
| `IO-047` | `ptw.req` | `io_ptw_req_0_*` | `inputs/TLB/TLB.sv:94` | `I/1` | Generated | `io_ptw_req_0_ready` | 仅性能计数，无反压 | `E-RTL-01`、`OPEN-PTW-02` |
| `IO-048` | `ptw.req` | `io_ptw_req_0_*` | `inputs/TLB/TLB.sv:95` | `O/1` | Generated | `io_ptw_req_0_valid` | PTW 请求有效 | `E-RTL-01` |
| `IO-049` | `ptw.req` | `io_ptw_req_0_*` | `inputs/TLB/TLB.sv:96` | `O/38` | Generated | `io_ptw_req_0_bits_vpn` | 请求虚拟页号 | `E-RTL-01` |
| `IO-050` | `ptw.req` | `io_ptw_req_0_*` | `inputs/TLB/TLB.sv:97` | `O/2` | Generated | `io_ptw_req_0_bits_s2xlate` | 阶段编码 | `E-RTL-01` |
| `IO-051` | `ptw.req` | `io_ptw_req_0_*` | `inputs/TLB/TLB.sv:98` | `O/1` | Generated | `io_ptw_req_0_bits_getGpa` | 取客户物理地址请求 | `E-RTL-01` |
| `IO-052` | `ptw.resp` | `io_ptw_resp_valid` | `inputs/TLB/TLB.sv:99` | `I/1` | Generated | `io_ptw_resp_valid` | 响应有效，无 ready | `E-RTL-01` |
| `IO-053` | `ptw.resp` | `io_ptw_resp_bits_s2xlate` | `inputs/TLB/TLB.sv:100` | `I/2` | Generated | `io_ptw_resp_bits_s2xlate` | 响应阶段编码 | `E-RTL-01` |
| `IO-054` | `ptw.resp` | `io_ptw_resp_bits_s1_entry_*` | `inputs/TLB/TLB.sv:101` | `I/35` | Generated | `io_ptw_resp_bits_s1_entry_tag` | 第一阶段页号标签 | `E-RTL-01` |
| `IO-055` | `ptw.resp` | `io_ptw_resp_bits_s1_entry_*` | `inputs/TLB/TLB.sv:102` | `I/16` | Generated | `io_ptw_resp_bits_s1_entry_asid` | 第一阶段 ASID | `E-RTL-01` |
| `IO-056` | `ptw.resp` | `io_ptw_resp_bits_s1_entry_*` | `inputs/TLB/TLB.sv:103` | `I/14` | Generated | `io_ptw_resp_bits_s1_entry_vmid` | 第一阶段 VMID | `E-RTL-01` |
| `IO-057` | `ptw.resp` | `io_ptw_resp_bits_s1_entry_*` | `inputs/TLB/TLB.sv:104` | `I/1` | Generated | `io_ptw_resp_bits_s1_entry_n` | 非叶子标志 | `E-RTL-01` |
| `IO-058` | `ptw.resp` | `io_ptw_resp_bits_s1_entry_*` | `inputs/TLB/TLB.sv:105` | `I/2` | Generated | `io_ptw_resp_bits_s1_entry_pbmt` | 第一阶段 PBMT | `E-RTL-01` |
| `IO-059` | `ptw.resp` | `io_ptw_resp_bits_s1_entry_*` | `inputs/TLB/TLB.sv:106` | `I/1` | Generated | `io_ptw_resp_bits_s1_entry_perm_d` | 脏位 | `E-RTL-01` |
| `IO-060` | `ptw.resp` | `io_ptw_resp_bits_s1_entry_*` | `inputs/TLB/TLB.sv:107` | `I/1` | Generated | `io_ptw_resp_bits_s1_entry_perm_a` | 访问位 | `E-RTL-01` |
| `IO-061` | `ptw.resp` | `io_ptw_resp_bits_s1_entry_*` | `inputs/TLB/TLB.sv:108` | `I/1` | Generated | `io_ptw_resp_bits_s1_entry_perm_g` | 全局位 | `E-RTL-01` |
| `IO-062` | `ptw.resp` | `io_ptw_resp_bits_s1_entry_*` | `inputs/TLB/TLB.sv:109` | `I/1` | Generated | `io_ptw_resp_bits_s1_entry_perm_u` | 用户位 | `E-RTL-01` |
| `IO-063` | `ptw.resp` | `io_ptw_resp_bits_s1_entry_*` | `inputs/TLB/TLB.sv:110` | `I/1` | Generated | `io_ptw_resp_bits_s1_entry_perm_x` | 执行位 | `E-RTL-01` |
| `IO-064` | `ptw.resp` | `io_ptw_resp_bits_s1_entry_*` | `inputs/TLB/TLB.sv:111` | `I/1` | Generated | `io_ptw_resp_bits_s1_entry_perm_w` | 写位 | `E-RTL-01` |
| `IO-065` | `ptw.resp` | `io_ptw_resp_bits_s1_entry_*` | `inputs/TLB/TLB.sv:112` | `I/1` | Generated | `io_ptw_resp_bits_s1_entry_perm_r` | 读位 | `E-RTL-01` |
| `IO-066` | `ptw.resp` | `io_ptw_resp_bits_s1_entry_*` | `inputs/TLB/TLB.sv:113` | `I/2` | Generated | `io_ptw_resp_bits_s1_entry_level` | 页表层级 | `E-RTL-01` |
| `IO-067` | `ptw.resp` | `io_ptw_resp_bits_s1_entry_*` | `inputs/TLB/TLB.sv:114` | `I/1` | Generated | `io_ptw_resp_bits_s1_entry_v` | 有效位 | `E-RTL-01` |
| `IO-068` | `ptw.resp` | `io_ptw_resp_bits_s1_entry_*` | `inputs/TLB/TLB.sv:115` | `I/41` | Generated | `io_ptw_resp_bits_s1_entry_ppn` | 物理页号 | `E-RTL-01` |
| `IO-069` | `ptw.resp` | `io_ptw_resp_bits_s1_*` | `inputs/TLB/TLB.sv:116` | `I/3` | Generated | `io_ptw_resp_bits_s1_addr_low` | 地址低位 | `E-RTL-01` |
| `IO-070` | `ptw.resp` | `io_ptw_resp_bits_s1_*` | `inputs/TLB/TLB.sv:117` | `I/3` | Generated | `io_ptw_resp_bits_s1_ppn_low_0` | 页内 PPN 低位 | `E-RTL-01` |
| `IO-071` | `ptw.resp` | `io_ptw_resp_bits_s1_*` | `inputs/TLB/TLB.sv:118` | `I/3` | Generated | `io_ptw_resp_bits_s1_ppn_low_1` | 页内 PPN 低位 | `E-RTL-01` |
| `IO-072` | `ptw.resp` | `io_ptw_resp_bits_s1_*` | `inputs/TLB/TLB.sv:119` | `I/3` | Generated | `io_ptw_resp_bits_s1_ppn_low_2` | 页内 PPN 低位 | `E-RTL-01` |
| `IO-073` | `ptw.resp` | `io_ptw_resp_bits_s1_*` | `inputs/TLB/TLB.sv:120` | `I/3` | Generated | `io_ptw_resp_bits_s1_ppn_low_3` | 页内 PPN 低位 | `E-RTL-01` |
| `IO-074` | `ptw.resp` | `io_ptw_resp_bits_s1_*` | `inputs/TLB/TLB.sv:121` | `I/3` | Generated | `io_ptw_resp_bits_s1_ppn_low_4` | 页内 PPN 低位 | `E-RTL-01` |
| `IO-075` | `ptw.resp` | `io_ptw_resp_bits_s1_*` | `inputs/TLB/TLB.sv:122` | `I/3` | Generated | `io_ptw_resp_bits_s1_ppn_low_5` | 页内 PPN 低位 | `E-RTL-01` |
| `IO-076` | `ptw.resp` | `io_ptw_resp_bits_s1_*` | `inputs/TLB/TLB.sv:123` | `I/3` | Generated | `io_ptw_resp_bits_s1_ppn_low_6` | 页内 PPN 低位 | `E-RTL-01` |
| `IO-077` | `ptw.resp` | `io_ptw_resp_bits_s1_*` | `inputs/TLB/TLB.sv:124` | `I/3` | Generated | `io_ptw_resp_bits_s1_ppn_low_7` | 页内 PPN 低位 | `E-RTL-01` |
| `IO-078` | `ptw.resp` | `io_ptw_resp_bits_s1_*` | `inputs/TLB/TLB.sv:125` | `I/1` | Generated | `io_ptw_resp_bits_s1_valididx_0` | 页内有效索引 | `E-RTL-01` |
| `IO-079` | `ptw.resp` | `io_ptw_resp_bits_s1_*` | `inputs/TLB/TLB.sv:126` | `I/1` | Generated | `io_ptw_resp_bits_s1_valididx_1` | 页内有效索引 | `E-RTL-01` |
| `IO-080` | `ptw.resp` | `io_ptw_resp_bits_s1_*` | `inputs/TLB/TLB.sv:127` | `I/1` | Generated | `io_ptw_resp_bits_s1_valididx_2` | 页内有效索引 | `E-RTL-01` |
| `IO-081` | `ptw.resp` | `io_ptw_resp_bits_s1_*` | `inputs/TLB/TLB.sv:128` | `I/1` | Generated | `io_ptw_resp_bits_s1_valididx_3` | 页内有效索引 | `E-RTL-01` |
| `IO-082` | `ptw.resp` | `io_ptw_resp_bits_s1_*` | `inputs/TLB/TLB.sv:129` | `I/1` | Generated | `io_ptw_resp_bits_s1_valididx_4` | 页内有效索引 | `E-RTL-01` |
| `IO-083` | `ptw.resp` | `io_ptw_resp_bits_s1_*` | `inputs/TLB/TLB.sv:130` | `I/1` | Generated | `io_ptw_resp_bits_s1_valididx_5` | 页内有效索引 | `E-RTL-01` |
| `IO-084` | `ptw.resp` | `io_ptw_resp_bits_s1_*` | `inputs/TLB/TLB.sv:131` | `I/1` | Generated | `io_ptw_resp_bits_s1_valididx_6` | 页内有效索引 | `E-RTL-01` |
| `IO-085` | `ptw.resp` | `io_ptw_resp_bits_s1_*` | `inputs/TLB/TLB.sv:132` | `I/1` | Generated | `io_ptw_resp_bits_s1_valididx_7` | 页内有效索引 | `E-RTL-01` |
| `IO-086` | `ptw.resp` | `io_ptw_resp_bits_s1_*` | `inputs/TLB/TLB.sv:133` | `I/1` | Generated | `io_ptw_resp_bits_s1_pteidx_0` | PTE 索引 | `E-RTL-01` |
| `IO-087` | `ptw.resp` | `io_ptw_resp_bits_s1_*` | `inputs/TLB/TLB.sv:134` | `I/1` | Generated | `io_ptw_resp_bits_s1_pteidx_1` | PTE 索引 | `E-RTL-01` |
| `IO-088` | `ptw.resp` | `io_ptw_resp_bits_s1_*` | `inputs/TLB/TLB.sv:135` | `I/1` | Generated | `io_ptw_resp_bits_s1_pteidx_2` | PTE 索引 | `E-RTL-01` |
| `IO-089` | `ptw.resp` | `io_ptw_resp_bits_s1_*` | `inputs/TLB/TLB.sv:136` | `I/1` | Generated | `io_ptw_resp_bits_s1_pteidx_3` | PTE 索引 | `E-RTL-01` |
| `IO-090` | `ptw.resp` | `io_ptw_resp_bits_s1_*` | `inputs/TLB/TLB.sv:137` | `I/1` | Generated | `io_ptw_resp_bits_s1_pteidx_4` | PTE 索引 | `E-RTL-01` |
| `IO-091` | `ptw.resp` | `io_ptw_resp_bits_s1_*` | `inputs/TLB/TLB.sv:138` | `I/1` | Generated | `io_ptw_resp_bits_s1_pteidx_5` | PTE 索引 | `E-RTL-01` |
| `IO-092` | `ptw.resp` | `io_ptw_resp_bits_s1_*` | `inputs/TLB/TLB.sv:139` | `I/1` | Generated | `io_ptw_resp_bits_s1_pteidx_6` | PTE 索引 | `E-RTL-01` |
| `IO-093` | `ptw.resp` | `io_ptw_resp_bits_s1_*` | `inputs/TLB/TLB.sv:140` | `I/1` | Generated | `io_ptw_resp_bits_s1_pteidx_7` | PTE 索引 | `E-RTL-01` |
| `IO-094` | `ptw.resp` | `io_ptw_resp_bits_s1_*` | `inputs/TLB/TLB.sv:141` | `I/1` | Generated | `io_ptw_resp_bits_s1_pf` | 第一阶段页故障 | `E-RTL-01` |
| `IO-095` | `ptw.resp` | `io_ptw_resp_bits_s1_*` | `inputs/TLB/TLB.sv:142` | `I/1` | Generated | `io_ptw_resp_bits_s1_af` | 第一阶段访问故障 | `E-RTL-01` |
| `IO-096` | `ptw.resp` | `io_ptw_resp_bits_s2_entry_*` | `inputs/TLB/TLB.sv:143` | `I/38` | Generated | `io_ptw_resp_bits_s2_entry_tag` | 第二阶段页号标签 | `E-RTL-01` |
| `IO-097` | `ptw.resp` | `io_ptw_resp_bits_s2_entry_*` | `inputs/TLB/TLB.sv:144` | `I/14` | Generated | `io_ptw_resp_bits_s2_entry_vmid` | 第二阶段 VMID | `E-RTL-01` |
| `IO-098` | `ptw.resp` | `io_ptw_resp_bits_s2_entry_*` | `inputs/TLB/TLB.sv:145` | `I/1` | Generated | `io_ptw_resp_bits_s2_entry_n` | 非叶子标志 | `E-RTL-01` |
| `IO-099` | `ptw.resp` | `io_ptw_resp_bits_s2_entry_*` | `inputs/TLB/TLB.sv:146` | `I/2` | Generated | `io_ptw_resp_bits_s2_entry_pbmt` | 第二阶段 PBMT | `E-RTL-01` |
| `IO-100` | `ptw.resp` | `io_ptw_resp_bits_s2_entry_*` | `inputs/TLB/TLB.sv:147` | `I/38` | Generated | `io_ptw_resp_bits_s2_entry_ppn` | 第二阶段物理页号 | `E-RTL-01` |
| `IO-101` | `ptw.resp` | `io_ptw_resp_bits_s2_entry_*` | `inputs/TLB/TLB.sv:148` | `I/1` | Generated | `io_ptw_resp_bits_s2_entry_perm_d` | 第二阶段脏位 | `E-RTL-01` |
| `IO-102` | `ptw.resp` | `io_ptw_resp_bits_s2_entry_*` | `inputs/TLB/TLB.sv:149` | `I/1` | Generated | `io_ptw_resp_bits_s2_entry_perm_a` | 第二阶段访问位 | `E-RTL-01` |
| `IO-103` | `ptw.resp` | `io_ptw_resp_bits_s2_entry_*` | `inputs/TLB/TLB.sv:150` | `I/1` | Generated | `io_ptw_resp_bits_s2_entry_perm_x` | 第二阶段执行位 | `E-RTL-01` |
| `IO-104` | `ptw.resp` | `io_ptw_resp_bits_s2_entry_*` | `inputs/TLB/TLB.sv:151` | `I/1` | Generated | `io_ptw_resp_bits_s2_entry_perm_w` | 第二阶段写位 | `E-RTL-01` |
| `IO-105` | `ptw.resp` | `io_ptw_resp_bits_s2_entry_*` | `inputs/TLB/TLB.sv:152` | `I/1` | Generated | `io_ptw_resp_bits_s2_entry_perm_r` | 第二阶段读位 | `E-RTL-01` |
| `IO-106` | `ptw.resp` | `io_ptw_resp_bits_s2_entry_*` | `inputs/TLB/TLB.sv:153` | `I/2` | Generated | `io_ptw_resp_bits_s2_entry_level` | 第二阶段页表层级 | `E-RTL-01` |
| `IO-107` | `ptw.resp` | `io_ptw_resp_bits_s2_*` | `inputs/TLB/TLB.sv:154` | `I/1` | Generated | `io_ptw_resp_bits_s2_gpf` | 第二阶段客户页故障 | `E-RTL-01` |
| `IO-108` | `ptw.resp` | `io_ptw_resp_bits_s2_*` | `inputs/TLB/TLB.sv:155` | `I/1` | Generated | `io_ptw_resp_bits_s2_gaf` | 第二阶段客户访问故障 | `E-RTL-01` |
| `IO-109` | `ptw.resp` | `io_ptw_resp_bits_getGpa` | `inputs/TLB/TLB.sv:156` | `I/1` | Generated | `io_ptw_resp_bits_getGpa` | 响应为取 gpa 结果 | `E-RTL-01` |
| `IO-110` | `perf` | `io_perf_0_*` | `inputs/TLB/TLB.sv:157` | `O/6` | Generated | `io_perf_0_value` | 2 拍延迟事件计数位 | `E-RTL-01` |
| `IO-111` | `perf` | `io_perf_1_*` | `inputs/TLB/TLB.sv:158` | `O/6` | Generated | `io_perf_1_value` | 2 拍延迟 PTW 请求计数位 | `E-RTL-01` |

端口表覆盖 `ports.csv` 的 112 个端口：98 个输入、14 个输出、无 inout 与 unpacked 数组。每个精确端口只出现一次，`clock`/`reset` 归入 `ctrl` 逻辑组，请求与响应的 payload 不单独命名握手信号；`resp` 与 `ptw.resp` 没有 ready，`ptw.req.valid` 不以 `ptw.req.ready` 为条件，相关约束登记在 `OPEN-API-01`、`OPEN-PTW-02`、`OPEN-PTW-03`。

## 附录 B：参数、编码、状态与复位

### 参数与配置

| 参数 ID | 参数 / 派生常量 | 配置值 | 约束或裁剪 | 证据 |
| --- | --- | --- | --- | --- |
| `PARAM-01` | 存储容量 | `48` | 固定全相联项数，不是可覆盖参数 | `E-REL-8E8EF3947D78` |
| `PARAM-02` | 物理页号结果宽度 | `36` | 物理地址由该结果与 12 位页内偏移拼接 | `E-RTL-07` |
| `PARAM-03` | 虚拟页号宽度 | `38` | 请求与响应均使用 50 位虚拟地址的 49:12 位 | `E-RTL-07` |
| `PARAM-04` | 客户物理地址待获取计数上限 | `511` | 9 位计数饱和后清除页号记录 | `E-RTL-09` |
| `PARAM-05` | 编译配置 | `Generic`（rtl2spec.json） | 无 defines、include_dirs、parameters 覆盖 | `E-RTL-01` |

### 编码、状态与复位

| 状态/编码 ID | 名称或编码 | 进入条件 | 退出条件 | reset 值 / 复位行为 | 证据 |
| --- | --- | --- | --- | --- | --- |
| `STATE-01` | `s2xlate = 2'b00` | 虚拟化关闭，两阶段均不翻译 | 虚拟化开启或请求结束 | 无独立复位值，由 CSR 实时生成 | `E-RTL-02` |
| `STATE-02` | `s2xlate = 2'b01` | 虚拟化开启，仅第一阶段有效 | 请求结束 | 无独立复位值 | `E-RTL-02` |
| `STATE-03` | `s2xlate = 2'b10` | 虚拟化开启且 vsatp 阶段关闭，仅第二阶段有效 | 请求结束 | 无独立复位值 | `E-RTL-02` |
| `STATE-04` | `s2xlate = 2'b11` | 虚拟化开启且两阶段同时有效 | 请求结束 | 无独立复位值 | `E-RTL-02` |
| `STATE-05` | satp/vsatp 模式 `4'h8`/`4'h9` | 分别为 Sv39/Sv48 | 模式值改变 | 无独立复位值 | `E-REL-C1088C62DA65` |
| `STATE-06` | hgatp 模式 `4'h8`/`4'h9` | 分别为 Sv39x4/Sv48x4 | 模式值改变 | 无独立复位值 | `E-REL-C1088C62DA65` |
| `STATE-07` | `resp.miss`/`excp_0_*_instr` | 未命中或预故障/权限故障的接受后 1 拍 | 下一拍重新按当前请求计算 | 内部有效位与异常寄存复位为 0 | `E-RTL-03`、`E-RTL-07` |

公开协议编码只包含阶段编码、satp/vsatp/hgatp 模式值与响应指示；内部请求有效位、待获取客户物理地址状态与替换状态不是外部协议，未在此表展开。复位为异步高有效，存储 48 个有效位、请求有效位、待获取状态、旁路有效标记与异常寄存均清零；`resp` 与 `ptw.req` 无独立复位值。

## 附录 C：范围、文档控制、证据与版本变更

### 范围与文档控制

| 项目 | 内容 |
| --- | --- |
| 使用模板版本 | v6.0.0 |
| DUT / 顶层模块 | `TLB` |
| Elaborated RTL 顶层 | `TLB` |
| 文档状态 | Draft |
| RTL/source 基线 | `46664d4f0ed9e855db65f7e12095a22a46a12afee041a9424f32c9491d748cd2`（XiangShan `e716c765824900ff78816b92ac827fd4aa2cab35`） |
| 适用配置 | `Generic` |
| RTL 生成状态 | `provided` |
| RTL 证据 | `outputs/evidence/manifest.json`；sha256 `21be7e2d...`；112 ports |
| Mermaid 图形源码 | `1` |
| 生成日期 | `2026-12-10` |

| 范围或条件 | 裁定 | 理由 / 证据 |
| --- | --- | --- |
| DUT 边界 | `included` | 请求锁存、48 项存储、失效、权限判定、PTW 请求/响应、响应与性能输出 |
| 相关模块源码（支撑正文的） | `TlbRequestPrepare.sv`、`TlbAccessCheck.sv`、`TlbStorageWrapper.sv`、`TLBFA.sv`、`DelayN_3.sv`、`DelayN_5.sv` | `E-REL-*` 六条记录 |
| 未覆盖验证 | `仿真、综合、回归、断言编译、formal、coverage` | `OPEN-VERIFY-01` |
| 特性门控 | `not applicable` | 无 defines/parameters；PMM 等输入未使用见 `OPEN-CONFIG-01` |

### 证据与版本变更

| Evidence ID | 类型 | 来源位置 | Commit / 配置 | 支持内容 |
| --- | --- | --- | --- | --- |
| `E-RTL-01` | RTL/ports | `outputs/evidence/TLB.sv:46-159` | `e716c7658/Generic` | 顶层 112 端口及方向位宽 |
| `E-RTL-02` | RTL | `outputs/evidence/TLB.sv:237-253` | `e716c7658/Generic` | s2xlate 与 translateEnable 生成 |
| `E-RTL-03` | RTL | `outputs/evidence/TLB.sv:648-653`、`outputs/evidence/TLB.sv:834`、`outputs/evidence/TLB.preprocessed.sv:1090-1092`、`outputs/evidence/TLB.preprocessed.sv:1273-1276` | `e716c7658/Generic` | 请求锁存与有效位接受条件 |
| `E-RTL-04` | RTL | `outputs/evidence/TLB.sv:314-322`、`outputs/evidence/TLB.sv:394-397` | `e716c7658/Generic` | 命中/未命中与客户页故障需要 gpa |
| `E-RTL-05` | RTL | `outputs/evidence/TLB.sv:490-596`、`outputs/evidence/TLB.preprocessed.sv:1733-1736` | `e716c7658/Generic` | PTW 请求有效与去重条件 |
| `E-RTL-06` | RTL | `outputs/evidence/TLB.sv:602-817`、`outputs/evidence/TLB.preprocessed.sv:1110-1118` | `e716c7658/Generic` | PTW 响应旁路命中与数据选择 |
| `E-RTL-07` | RTL | `outputs/evidence/TLB.sv:1253-1297`、`outputs/evidence/TLB.preprocessed.sv:1724-1736` | `e716c7658/Generic` | 响应地址、miss、异常、PTW 与 perf 输出 |
| `E-RTL-08` | RTL | `outputs/evidence/TLB.sv:1094-1154` | `e716c7658/Generic` | 回填写使能与写数据连接 |
| `E-RTL-09` | RTL | `outputs/evidence/TLB.sv:818-861` | `e716c7658/Generic` | 请求/客户物理地址状态与复位值 |
| `E-RTL-10` | RTL | `outputs/evidence/TLB.sv:858`、`outputs/evidence/TLB.preprocessed.sv:1290-1300` | `e716c7658/Generic` | 旁路命中标记单拍有效 |
| `E-RTL-11` | RTL | `outputs/evidence/TLB.preprocessed.sv:12370-12395` | `e716c7658/Generic` | 命中向量按查询沿寄存与重填屏蔽 |
| `E-RTL-12` | RTL | `outputs/evidence/TLB.preprocessed.sv:14955-14970` | `e716c7658/Generic` | 命中信号为命中向量按位或 |
| `E-RTL-13` | RTL | `outputs/evidence/TLB.preprocessed.sv:15630-15645` | `e716c7658/Generic` | 有效地址、查询页号、阶段编码与预故障 |
| `E-RTL-14` | RTL | `outputs/evidence/TLB.preprocessed.sv:15580-15596` | `e716c7658/Generic` | 权限异常、非叶子指示与 PBMT 输出 |
| `E-REL-C1088C62DA65` | Related source | `inputs/TLB/TlbRequestPrepare.sv:1-56` | `sha256:9959c8bb8da8bcee3d82c4d6005b603e6c71d0a76d7301da0da2829893d94129` | 有效地址、阶段编码与预故障 |
| `E-REL-C31331F09B41` | Related source | `inputs/TLB/TlbAccessCheck.sv:1-103` | `sha256:5e6ab93e45b58508d49be1df43235012f1b9e2dbb352fc1797c6589fcf741dc8` | 页故障/客户页故障/访问故障与 PBMT |
| `E-REL-DE59042430AD` | Related source | `inputs/TLB/TlbStorageWrapper.sv:1-486` | `sha256:02451f8115376df2419bc8031825461bf9227fde7e100e279cacc50a034177b0` | 47 位 PLRU 替换索引与 TLBFA 例化 |
| `E-REL-8E8EF3947D78` | Related source | `inputs/TLB/TLBFA.sv:1-13754` | `sha256:7dc97554c848fd1e3653eabb3f7215985d99d6e4137e34b02877a5f83c47a311` | 48 项存储、sfence 失效、回填掩码、命中向量与输出多路选择 |
| `E-REL-1C1AF6EE1B17` | Related source | `inputs/TLB/DelayN_3.sv:1-135` | `sha256:8bb75aa83aa3186f514cbefec0b11aef757ae1770789d01661d6b80085e5395d` | sfence 的 2 级延迟 |
| `E-REL-4E5330010BDA` | Related source | `inputs/TLB/DelayN_5.sv:1-225` | `sha256:6cc4a2285e03cb125e7ea0a50b9cdea707da4a74d20429225311edaf0d393590` | CSR 输入的 2 级延迟 |

| 版本变更 ID | 变更类型 | 本次变更 | 影响范围 | 依据 |
| --- | --- | --- | --- | --- |
| `CHANGE-01` | Initial | 初始设计文档与质量报告 | 全部章节 | `E-RTL-01` 至 `E-RTL-14`、`E-REL-*`、`OPEN-*` |

## 附录 D：CK 追溯矩阵

### 功能组与 FC

| FC | 所属 FG | 验证目标 | 关联行为 | Testplan 行 |
| --- | --- | --- | --- | --- |
| `FC-INPUT-CONTRACT` | `FG-API` | 请求、响应与 PTW 的接受边界和稳定性 | `P-REQ-ACCEPT`、`P-MISS-PTW-REQ` | 1-2 |
| `FC-LOOKUP` | `FG-CORE` | 翻译配置、命中与响应地址 | `P-REQ-PREPARE`、`P-PAGE-LOOKUP`、`P-RESP-STEER`、`P-GPF-GPA` | 3,5-6,12 |
| `FC-FAULT` | `FG-CORE` | 权限与指令异常分类 | `P-ACCESS-CHECK` | 4 |
| `FC-PTW` | `FG-CORE` | PTW 请求、旁路与去重 | `P-MISS-PTW-REQ`、`P-PTW-RESP-BYPASS`、`P-PAGE-LOOKUP` | 7,11 |
| `FC-REFILL` | `FG-CORE` | 回填、替换、失效与客户物理地址 | `P-REFILL-REPLACE`、`P-SFENCE-FLUSH`、`P-GPF-GPA` | 8-9 |
| `FC-RECOVERY` | `FG-RECOVERY` | flush、失效、CSR 变更与复位隔离 | `P-REQ-ACCEPT`、`P-SFENCE-FLUSH`、`P-REFILL-REPLACE` | 10 |

### CK 追溯

| CK | FC | 检查目标 | Style | 属性状态 | Test Case | Coverage | 签核状态 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `CK-API-INPUT` | `FC-INPUT-CONTRACT` | 输入与 flush 稳定 | Assume | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-API-PTW` | `FC-INPUT-CONTRACT` | PTW 可接收且响应可匹配 | Assume | Planned | `CASE-BOUNDARY` | `COV-BOUNDARY` | OPEN |
| `CK-LOOKUP-HIT` | `FC-LOOKUP` | 命中与参考表项一致 | Seq | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-FAULT` | `FC-FAULT` | 异常分类与假/非叶子指示 | Seq | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-PREFAULT` | `FC-LOOKUP` | 预故障分类与 miss 抑制 | Seq | Planned | `CASE-BOUNDARY` | `COV-CONFIG` | OPEN |
| `CK-RESP-STEER` | `FC-LOOKUP` | 地址与 PBMT 汇聚 | Seq | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-PTW-BYPASS` | `FC-PTW` | 旁路与回填结果一致 | Seq | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-REFILL-SFENCE` | `FC-REFILL` | 失效集合与回填抑制 | Seq | Planned | `CASE-RECOVERY` | `COV-RECOVERY` | OPEN |
| `CK-GPA` | `FC-REFILL` | 客户物理地址组合 | Seq | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-RECOVERY` | `FC-RECOVERY` | 取消与复位隔离 | Seq | Planned | `CASE-RECOVERY` | `COV-RECOVERY` | OPEN |
| `CK-COVER-BOUNDARY` | `FC-PTW` | 等待与边界分箱 | Cover | Planned | `CASE-BOUNDARY` | `COV-BOUNDARY` | OPEN |
| `CK-COVER-CONFIG` | `FC-LOOKUP` | 模式与阶段编码交叉 | Cover | Planned | `CASE-BOUNDARY` | `COV-CONFIG` | OPEN |

## 附录 E：场景视角 Test Case

### CASE-NORMAL：命中与 PTW 回填

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| 前端取指单元、DUT、PTW、checker | 存储已含目标表项；CSR 模式稳定 | `req` 命中请求，随后另一请求的 PTW 响应 | `resp.paddr`、`resp.miss`、回填后命中 | `FC-LOOKUP`, `FC-PTW`, `CK-LOOKUP-HIT`, `CK-PTW-BYPASS` |

**参与者与前置条件**：参考模型已知页表项内容；先预置一条同 ASID/阶段的表项，再对另一虚拟页发起未命中请求。

1. 发起命中请求，等待 1 拍观察 `resp`。
2. 发起未命中请求，确认 `resp.miss` 与 `ptw.req.valid` 同拍成立。
3. 返回 PTW 响应，观察下一拍 `resp` 与再次查询的命中结果。

**验收标准**：命中地址与参考模型一致；旁路结果与回填后查询一致；引用 P-PAGE-LOOKUP、P-PTW-RESP-BYPASS、CK-LOOKUP-HIT、CK-PTW-BYPASS、COV-NORMAL。

### CASE-BOUNDARY：等待与资源边界

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| 前端取指单元、DUT、PTW | 存储全有效；PTW 响应延迟可变；`flush` 可与请求同拍 | 连续未命中请求、延迟响应、同拍 `flush` | 等待期间 `ptw.req.valid` 保持、旁路未命中时无错误地址、取消请求无响应 | `FC-PTW`, `FC-INPUT-CONTRACT`, `CK-COVER-BOUNDARY`, `CK-API-PTW` |

**参与者与前置条件**：填满 48 项存储；构造 1 拍、2 拍与多拍 PTW 响应延迟；在 `req.valid` 同拍拉高 `flush`。

1. 连续发起未命中请求并保持 PTW 不响应，观察有效等待条件。
2. 分别以不同延迟返回响应，观察旁路是否只在响应后 1 拍生效。
3. 在请求同拍施加 `flush`，观察下一拍无对应 `resp` 与 `ptw.req.valid`。

**验收标准**：等待分箱按有效等待条件命中；`flush` 同拍请求被取消；引用 P-MISS-PTW-REQ、P-REQ-ACCEPT、CK-COVER-BOUNDARY、COV-BOUNDARY。

### CASE-RECOVERY：失效、回填抑制与复位

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| CSR/流水线控制、DUT、PTW | 存储含多个 ASID/VMID 表项；存在在途 PTW 请求 | 各类 `sfence`、与回填同拍的失效、`reset` | 失效表项不再命中；失效拍不回填；复位后首请求按空存储处理 | `FC-REFILL`, `FC-RECOVERY`, `CK-REFILL-SFENCE`, `CK-RECOVERY` |

**参与者与前置条件**：分别构造宿主 sfence、hfencev、hfenceg 与 rs1/rs2 组合；在 PTW 响应同拍给出失效；在请求后立即复位。

1. 发出失效，2 拍后查询被失效页与未失效页。
2. 在 PTW 响应同拍发出失效，检查存储未被写入。
3. 复位后发起新请求，检查命中与 PTW 请求均无残留。

**验收标准**：失效集合符合源码条件；失效拍无回填；复位后无残留响应；引用 P-SFENCE-FLUSH、P-REFILL-REPLACE、CK-REFILL-SFENCE、CK-RECOVERY、COV-RECOVERY。

<!-- rtl2spec: {"config": "Generic", "date": "2026-12-10", "generation_status": "provided", "module": "TLB", "rtl_sha256": "4b70ad50e7faa0c81bbf48b61ff0eb593cd1301ae6893d7efaeac50e7ce6a4aa", "source_baseline": "46664d4f0ed9e855db65f7e12095a22a46a12afee041a9424f32c9491d748cd2", "template_version": "v6.0.0"} -->
