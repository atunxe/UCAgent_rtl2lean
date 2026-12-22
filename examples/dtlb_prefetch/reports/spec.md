
# TLB_3 设计与功能检测点文档

> 模板结构版本：v6.0.0

## 文档摘要

**模块职责**

TLB_3 是 3 路数据 TLB（DTLB）翻译与权限检查模块。它接收 3 个 requestor 的 50 位虚拟地址（仅 load/预取语义），使用 48 项全相联 TLB 存储和 PTW 响应旁路产生 48 位物理地址、物理内存类型（pbmt）、miss 标志以及 gpf/pf/af 异常，并向 PTW 发出 3 路页表遍历请求、向 PMP 输出 3 路物理地址观察口。TLB_3 不执行页表遍历、不更新 CSR、不处理取指或存储翻译。

**输入与生产者**

- `control.clock`、`control.reset`：由测试/SoC 控制提供，用于时序采样和异步复位。
- `sfence.*`：由流水线提交级提供，用于失效 TLB 项；TLB 内使用两级延迟副本。
- `csr.*`：由 CSR 提供 satp/vsatp/hgatp、权限与内存类型配置；TLB 使用两级延迟副本。
- `req[i].*`：由第 i 个 requestor 提供虚拟地址、预取标志和请求有效。
- `redirect.*`、`rob.pending.*`：由流水线重定向和 ROB 提供，用于 GPA 重填请求的重放与清除判定。
- `ptw.resp.*`：由 PTW 提供单拍翻译响应，作为 TLB 回填与旁路来源。

**输出与消费者**

- `resp[i].*`：由第 i 个 requestor 消费，单拍有效，携带物理地址、pbmt、miss 和 load 异常。
- `ptw.req[i].*`：由 PTW 消费，发出 vpn、s2xlate 和 getGpa 请求。
- `pmp[i].*`、`pmp[i].mode`：由 PMP 消费，观察响应周期的物理地址与特权模式。

**关键概念**

- **48 项全相联 TLB**：`E-REL-108C6FA92EFF` 包装的 `TLBFA_3` 提供 48 个表项（`v_0`…`v_47`），按 tag、ASID、VMID、s2xlate、level、n 和全局位匹配。
- **PTW 响应旁路**：`E-RTL-BYPASS` 中的 `readResult_bypass_hitFast` 在 PTW 返回当拍与请求比较，命中则以返回项代替数组读结果，并在下一拍通过 `readResult_bypass_result_hit_last_REG` 继续有效。
- **GPA 重填（need_gpa）**：当命中项需要 G 阶段地址转换且请求不是预取时，模块记录 `need_gpa` 状态并发出 `getGpa` PTW 请求，等待匹配响应后重填。
- **两级延迟配置副本**：`csr.*` 经 `E-REL-BBE8745045CA` 的两级寄存器后使用；`sfence.*` 经 `E-REL-B5D3B9438FC6` 的两级寄存器后送达 TLB 存储。
- **48 位物理地址**：翻译使能时由命中 PPN 与虚拟地址低 12 位拼接，否则直接透传虚拟地址低 48 位。

**关键延迟与容量**

- 典型时延：`req[i].valid` 被采样后，`resp[i].valid` 在下一时钟周期有效；物理地址在该响应周期组合产生。PTW 往返时延由外部决定、可变。
- 吞吐与容量：每个 requestor 每周期最多接受一个请求，3 个 requestor 各自有一个在途请求寄存器；TLB 容量 48 项；PTW 响应端口每周期最多一个响应，3 个 PTW 请求端口相互独立。

**验证范围**

覆盖入口接受与单拍响应、命中/未命中与物理地址、PTW 请求发起与响应旁路/回填、权限异常与 pbmt、sfence/hfence 失效、redirect/ROB 指针下的 GPA 重放、PMP 观察口和复位恢复。未运行仿真、综合、SVA、formal 或 coverage，相关结论保持 Unrun/Open。

**开放项**

`OPEN-CSR-01`（配置副本与请求流水的精确周期对齐未由仿真确认）、`OPEN-SFENCE-01`（sfence/hfence 全部参数组合的失效集合未穷举成表）、`OPEN-REDIRECT-01`（redirect、ROB 指针与 PTW 响应同拍竞争的重放/清除未穷举）、`OPEN-VERIF-01`（未运行动态与形式化验证）。

## 设计概览

### 职责与边界

TLB_3 位于访存流水线与 PTW/PMP 之间，负责把 3 路 requestor 的虚拟地址翻译为物理地址，并给出每次 load 访问的权限结果。边界内包含 48 项全相联存储、PTW 响应旁路、GPA 重填跟踪、sfence/hfence 失效和访问权限检查；边界外负责页表遍历、CSR 值生成、sfence 事务产生、ROB 状态维护和 PMP 规则判定。当前配置固定为 load 语义：`TlbAccessCheck` 的 `cmd` 为 0、`ifetch` 为 0、`hlvx` 为 0，`TlbRequestPrepare_1` 的 `hyperinst` 与 `checkfullva` 为 0，因此存储/取指异常和 fullVA 预检查异常不出现在输出中。P-REQ-ACCEPT、P-LOOKUP、P-ACCESS-CHECK、E-RTL-TOP、E-RTL-ACCESS。

### 事务模型

1. **产生**：requestor 置 `req[i].valid` 并给出 `vaddr`、`isPrefetch`，同时 CSR 提供延迟配置副本。
2. **接受**：TLB 在每个上升沿无条件采样有效请求，锁存虚拟地址、预取标志和当拍延迟副本中的 `virt`；接口没有 ready，接受不受下游占用影响。`valid` 为低的周期不更新请求寄存器。
3. **处理**：响应周期内并行完成 TLB 数组读、PTW 旁路比较、物理地址拼接、权限检查和 PMP 观察；未命中且未被旁路满足时产生 PTW 请求，PTW 返回时再完成旁路或回填。
4. **完成**：`resp[i].valid` 单拍有效，携带 `paddr`、`pbmt`、`miss` 与 `gpf/pf/af`；消费者必须在有效拍采样，TLB 不保持到被消费。
5. **取消与恢复**：`reset` 清除在途有效和 GPA 跟踪状态；`redirect` 在下一拍抑制新的 miss/PTW 判定并参与清除或重放 GPA 请求；`sfence`/CSR changed 使相关表项失效并阻止同拍回填。已锁存的单拍响应不被撤回。E-RTL-CAPTURE、E-RTL-REDIRECT、E-RTL-SFENCE。

### 数据与控制通路

| 逻辑接口 | 生产者 / 消费者 | 方向 | 事务阶段 | 有效与背压约束 |
| --- | --- | --- | --- | --- |
| `control.clock` | 测试/SoC 控制 / DUT | 控制 | 采样 | 上升沿采样；无背压 |
| `control.reset` | 测试/SoC 控制 / DUT | 控制 | 取消/恢复 | 异步高有效；复位期间清空有效与跟踪状态 |
| `sfence.*` | 流水线提交级 / DUT | 控制 | 失效 | 有效后两级延迟生效；参数需保持至被采样 |
| `csr.*` | CSR / DUT | 控制 | 配置 | 两级延迟副本；变更事件参与阻止回填 |
| `req[0..2].*` | requestor / DUT | 输入 | 产生/接受 | valid 无 ready；每拍可接受一个；无 payload 保持义务 |
| `resp[0..2].*` | DUT / requestor | 输出 | 完成 | 单拍 valid；无 ready；消费者当拍采样 |
| `redirect.*` | 流水线 / DUT | 控制 | 取消/恢复 | 随拍有效；抑制紧随其后的 miss/PTW 判定 |
| `rob.pending.*` | ROB / DUT | 控制 | 取消/恢复 | 提供 pending 指针用于 GPA 重放/清除比较 |
| `ptw.req[0..2].*` | DUT / PTW | 输出 | 产生 | valid 无 ready；vpn/s2xlate/getGpa 随请求有效 |
| `ptw.resp.*` | PTW / DUT | 输入 | 处理/完成 | 单拍 valid；无 ready；同一响应可匹配多个 requestor |
| `pmp[0..2].*` | DUT / PMP | 输出 | 完成 | 镜像响应周期的物理地址；valid 无 ready |
| `pmp[0..2].mode` | DUT / PMP | 输出 | 完成 | 特权模式；随响应有效 |

正常路径为 `req[i]`→TLB 数组/旁路→`resp[i]`；未命中路径为 `req[i]`→`ptw.req[i]`→`ptw.resp`→旁路/回填；恢复路径为 `sfence`/`csr changed` 使表项失效，`redirect`/`rob.pending` 处理 GPA 重填。错误路径为权限检查产生 `gpf/pf/af`。P-LOOKUP、P-PTW、P-SFENCE、P-REDIRECT、P-ACCESS-CHECK。

### 关键资源与冲突

| 资源 | 类型 / 容量 | 写入 / 产生 | 读取 / 消费 | 冲突 / 优先级 | 观测点 |
| --- | --- | --- | --- | --- | --- |
| 全相联 TLB 表项 | `entry` / 48 项 | PTW 响应且非 getGpa、无 need_gpa、无失效/配置变更时回填 | 每拍 3 路并发读比较 | 失效与回填同拍时回填被阻止；旁路优先于数组读 | `resp[i].paddr`、`miss`、E-RTL-FA-HITOUT |
| 每 requestor 请求寄存器 | `entry` / 3 组 | `req[i].valid` 采样 | 响应周期使用 | 新请求覆盖旧值；旧响应不被撤回 | `resp[i].valid`、E-RTL-CAPTURE |
| PTW 响应旁路快照 | `entry` / 3 组 | `ptw.resp.valid` 时锁存 PPN/权限/pbmt | 下一拍命中判定与权限检查 | 与数组命中并存时旁路 PPN 优先 | `resp[i].paddr`、E-RTL-BYPASS |
| GPA 重填跟踪 | `state` / 单组 + 9 位计数 | 命中项需要 G 阶段转换且非预取 | PTW 响应匹配、redirect/ROB 清除 | 计数饱和后强制清除；预取不参与 | `ptw.req[i].getGpa`、E-RTL-GPA |
| 回填索引状态 | `state` / 47 位 | 每次 TLB 访问更新 | 选择回填表项 | 复位清零；失效不改变选择历史 | 回填目标项 |

### 时序与状态

`req[i].valid` 在周期 t 被采样后，`resp[i].valid` 在 t+1 有效；`paddr`、`pbmt`、`miss`、`gpf/pf/af` 在 t+1 组合产生。命中时 `paddr` 为 `{PPN, vaddr[11:0]}`；翻译未使能时为 `vaddr[47:0]`。PTW 请求在未命中且未被返回响应满足时发出，返回后可在同拍经旁路满足、在下一拍经锁存旁路满足，或在不被失效/配置变更阻止时写入数组。`sfence.*` 和 `csr.*` 均经两级寄存器后使用，因此外部事件到表项可见之间至少有两个时钟沿。`reset` 异步清空请求有效、GPA 跟踪、旁路命中锁存和 TLB 表项有效位，复位释放后所有翻译从未命中开始。无公开协议状态机；公开编码为 `csr.*.mode` 与 `ptw.*.s2xlate`。E-RTL-CAPTURE、E-RTL-HIT、E-RTL-RESET、E-REL-B5D3B9438FC6、E-REL-BBE8745045CA。

```mermaid
flowchart LR
    RQ["requestor x3"]
    CSR["CSR config"]
    SF["sfence / hfence"]
    RED["redirect / ROB"]
    PTW["PTW"]
    PMP["PMP"]
    subgraph DUT["TLB_3"]
        CAP["请求采样与响应有效"]
        ARR["48 项全相联 TLB"]
        BYP["PTW 响应旁路"]
        CHK["权限与异常检查"]
        GPA["GPA 重填跟踪"]
        CAP --> ARR
        CAP --> CHK
        BYP --> ARR
        BYP --> CHK
        GPA --> BYP
    end
    RQ -->|req[i]| CAP
    CAP -->|resp[i]| RQ
    CSR --> CAP
    SF --> ARR
    RED --> GPA
    ARR --> PTW
    PTW -->|ptw.req| PTW
    PTW -->|ptw.resp| BYP
    CHK -->|resp[i]| RQ
    CAP -->|pmp[i]| PMP
```

## 功能行为

### P-REQ-ACCEPT：请求入口接受与单拍响应

TLB 对 3 个 requestor 分别执行相同的入口采样，是后续查找、检查与 PTW 的起点。

**激励条件**：`req[i].valid` 为高，`req[i].vaddr` 与 `req[i].isPrefetch` 在上升沿有效；`csr.*` 的延迟副本提供 `virt`。

**处理过程**：上升沿采样 `vaddr`、`isPrefetch`，并从延迟配置副本锁存 `virt`；`resp[i].valid` 等于上一拍 `req[i].valid`。接口没有 ready/valid 握手，也不因下游忙而拒绝。

**输出与状态结果**：接受后一拍 `resp[i].valid` 为高，并携带该请求对应的物理地址、pbmt、miss 与异常；`valid` 为低的周期响应有效为低，请求寄存器保持不变。

**时延与顺序**：固定 1 个时钟周期从入口有效到响应有效；连续周期可连续接受，每个 requestor 各自保持顺序，3 个 requestor 之间无顺序约束。

**边界与恢复**：`reset` 异步清除响应有效；`redirect` 不撤回已锁存的响应，只在响应周期影响 miss/PTW 判定；没有取消或背压状态。

**配置裁剪**：3 路请求结构相同，仅 requestor 编号不同；当前不使用 ready，故不存在 payload 保持或反压分支。

**证据**：E-RTL-CAPTURE、E-RTL-RESET、E-RTL-TOP、E-REL-BBE8745045CA。完整位置见附录 C。

### P-LOOKUP：TLB 命中、旁路与物理地址生成

该行为把请求与 48 项全相联存储或 PTW 旁路结果结合，产生命中标志、物理地址与未命中判定。

**激励条件**：响应周期存在已采样请求；数组读结果或 `readResult_bypass_result_hit_last_REG` 有效；`accessInfo` 由 `virt` 与延迟配置计算。

**处理过程**：表项按 s2xlate、ASID/VMID、tag、level、n、全局位匹配；旁路寄存器由前一拍 PTW 返回产生。命中为数组命中或旁路命中；翻译使能时物理地址取旁路 PPN（若旁路命中）否则数组 PPN，与 `vaddr[11:0]` 拼接；翻译未使能时直接输出 `vaddr[47:0]`。

**输出与状态结果**：`resp[i].valid` 拍给出 `paddr`、`miss` 与权限检查所需的命中项字段；数组与旁路同时命中时旁路优先。

**时延与顺序**：查找在响应周期组合完成，无额外寄存器；每个 requestor 独立查找，互不阻塞。

**边界与恢复**：`sfence` 使匹配表项失效后，同一地址由命中变为未命中；全局位为 1 的表项在按 ASID/VMID 失效时保留；`reset` 后 48 项均无效。

**配置裁剪**：翻译使能与 `satp.mode`/`vsatp.mode`/`hgatp.mode` 及 `dmode` 有关；非 Sv39/Sv48 或非 2 级扩展模式时 `translateEnable` 为低，直接透传地址。

**证据**：E-RTL-HIT、E-RTL-HIT1、E-RTL-HIT2、E-RTL-OUT、E-RTL-BYPASS、E-RTL-ACCESSINFO、E-RTL-FA-HIT、E-RTL-FA-HITOUT、E-REL-108C6FA92EFF、E-REL-6065BABEB03A。完整位置见附录 C。

### P-PTW：未命中请求、响应旁路与回填

该行为覆盖未命中到 PTW 的请求发起，以及 PTW 返回后的旁路满足、数组回填和 GPA 重填跟踪。

**激励条件**：`req[i].valid` 对应的查询未命中，且未被同拍或上一拍 PTW 返回满足；或命中项需要 G 阶段转换且请求非预取从而需要 `getGpa`。

**处理过程**：置 `ptw.req[i].valid`，输出 `vpn=vaddr[49:12]`、`s2xlate` 和 `getGpa=hasGpf`。`ptw.resp.valid` 时按 s2xlate、level、n 组合出 PPN/GVPN/GPPN，锁存旁路寄存器，并计算 `hitFast` 与 `already_back` 匹配。非 `getGpa`、无 `need_gpa`、且无 sfence/CSR 变更时把响应字段写入 TLB；需要 GPA 时进入 `need_gpa` 跟踪，等待匹配响应。

**输出与状态结果**：符合条件的 `ptw.req[i]` 有效；旁路命中锁存使下一拍 `resp[i]` 使用 PTW 结果；回填增加有效表项；`need_gpa` 与 9 位计数记录未决 GPA 请求。

**时延与顺序**：PTW 往返可变；返回当拍可经组合旁路满足请求并抑制重复请求，返回后一拍经锁存旁路继续满足。3 个 PTW 请求相互独立，共享一个响应端口。

**边界与恢复**：`sfence`/`csr changed` 与回填同拍时回填被阻止；`redirect` 抑制并清除相关请求；`need_gpa` 计数饱和时强制清除；预取请求不建立 `need_gpa`。同拍响应可同时服务多个 requestor。

**配置裁剪**：`s2xlate` 为 0 表示仅 S1、2 表示仅 S2、3 表示 S1+S2；`getGpa` 只在需要 G 阶段地址时置位。

**证据**：E-RTL-PTWREQ、E-RTL-RESP-LATCH、E-RTL-GPA、E-REL-6065BABEB03A。完整位置见附录 C。

### P-ACCESS-CHECK：权限检查、异常与 PBMT

该行为根据命中项权限和特权配置产生 load 的 gpf/pf/af 与物理内存类型。

**激励条件**：响应周期存在命中项或旁路项；`dmode`、`sum`、`mxr`/`vmxr` 等延迟配置有效；翻译使能状态确定检查是否生效。

**处理过程**：`TlbAccessCheck` 以 load 语义（`cmd=0`、`ifetch=0`、`hlvx=0`）比较 U/S 模式、SUM/MXR、读写执行权限和 A/D 位，区分 S1 与 S2 权限，产生 pf、gpf、af；同拍选择 pbmt（S2 优先，否则 S1）。

**输出与状态结果**：`resp[i].excp_0_gpf_ld`、`pf_ld`、`af_ld` 与 `resp[i].pbmt_0` 在响应周期给出；未使能翻译时 pbmt 为 0。

**时延与顺序**：权限检查组合完成，与查找同拍；异常之间按检查优先级产生。

**边界与恢复**：fullVA 预检查被配置为关闭，`preFault` 恒为 0；全局项与非全局项在权限上按 RTL 处理；`reset` 不产生异常，下个请求重新检查。

**配置裁剪**：存储/取指异常输出未连接；`hlvx`、`hyperinst`、`isHyper` 固定为 0；仅 load 检查生效。

**证据**：E-RTL-ACCESS、E-RTL-OUT、E-REL-E3D4DF7F4F85、E-REL-C311470C3E07。完整位置见附录 C。

### P-SFENCE：SFENCE 与 HFENCE 失效

该行为把流水线的 sfence 事务转换为 TLB 表项失效，决定后续查找是否命中。

**激励条件**：`sfence.valid` 为高，`rs1`、`rs2`、`addr`、`id`、`hv`、`hg` 有效；事务经两级延迟后到达 TLB 存储。

**处理过程**：`hv`/`hg` 选择 hfencev/hfenceg，否则为普通 sfence；`rs1` 选择按地址匹配，`rs2` 选择按 ASID/VMID 过滤，二者均未选择时按阶段整体失效；全局项在按 ASID/VMID 失效时保留；`fenceVirt`、`mbmc.BME`、`mbmc.CMODE` 参与普通 sfence 的失效范围选择。

**输出与状态结果**：被选中表项的有效位在下一次查找前清除，后续同地址请求表现为未命中并重新请求 PTW；同拍回填被阻止。

**时延与顺序**：外部 `sfence.valid` 到表项失效至少经过 2 个时钟沿；失效与该拍回填冲突时回填优先被抑制。

**边界与恢复**：三类失效可同拍出现时由 RTL 的优先级选择；`reset` 清空全部有效位；无效 sfence 不改变状态。

**配置裁剪**：普通 sfence、hfencev、hfenceg 三条路径均存在；具体参数组合到失效集合的完整真值表未逐项展开。

**证据**：E-RTL-SFENCE、E-RTL-SFENCE2、E-REL-B5D3B9438FC6、E-REL-6065BABEB03A，OPEN-SFENCE-01。完整位置见附录 C。

### P-REDIRECT：重定向与 GPA 重放

该行为在流水线重定向或 ROB 指针变化时，抑制过期未命中判定并清除或重放 GPA 重填请求。

**激励条件**：`redirect.valid` 与 robIdx 字段、`rob.pending.*` 有效，且模块持有 `need_gpa` 跟踪或刚发出相关请求。

**处理过程**：重定向后的下一拍通过 `readResult_lastCycleRedirect` 抑制新的 miss 与 PTW 请求；`need_gpa` 的 robIdx 与 ROB pending 指针比较决定重放或清除，`need_clear_need_gpa` 与计数饱和也参与清除；需要重放时同一 vpn 重新置 `ptw.req` 有效。

**输出与状态结果**：过期 GPA 请求可被清除或重发，`ptw.req[i].valid` 与 `getGpa` 反映当前状态；已锁存的单拍响应不被撤回。

**时延与顺序**：重定向抑制作用于下一拍；重放请求在判定后的有效周期发出。

**边界与恢复**：重定向与 PTW 响应同拍时按 RTL 的优先级处理；计数饱和提供兜底清除；`reset` 直接清除全部跟踪状态。

**配置裁剪**：预取请求不建立 GPA 跟踪，因此不进入重放路径；`s2xlate=2` 的请求不设置 GPA 请求。

**证据**：E-RTL-REDIRECT、E-RTL-GPA、E-RTL-GPA2、E-RTL-PTWREQ，OPEN-REDIRECT-01。完整位置见附录 C。

### P-PMP：PMP 物理地址观察口

该行为把响应周期的物理地址和特权模式送给 PMP，供外部访问控制使用。

**激励条件**：`resp[i].valid` 为高，响应周期的 `paddr` 与延迟 `dmode` 有效。

**处理过程**：`pmp[i].valid` 镜像 `resp[i].valid`；`pmp[i].addr` 等于 `resp[i].paddr`；`pmp[i].mode` 等于延迟配置中的 `dmode`。

**输出与状态结果**：每个 requestor 各有一组 valid/addr 和独立的 mode 输出；即使该次访问最终未命中或产生异常，PMP 观察口仍随响应有效给出地址。

**时延与顺序**：与响应同拍组合输出，无额外延迟；无排队或背压。

**边界与恢复**：`reset` 期间响应有效为低，PMP valid 随之为低；没有独立的取消路径。

**配置裁剪**：PMP 模式只来自 `dmode`，不由 satp/vsatp 模式决定；当前固定 3 个观察口。

**证据**：E-RTL-PMP、E-RTL-OUT、E-REL-BBE8745045CA。完整位置见附录 C。

## 验证策略与 Testplan

### 验证策略

以 scoreboard 对照参考翻译结果检查命中/未命中和物理地址；以断言检查 valid 时序、miss 与 PTW 请求的因果关系；以定向场景覆盖权限异常、sfence 失效、redirect 重放、PMP 观察口和复位。PTW 等待使用“已发出请求但尚未被匹配响应满足”的有效等待条件采样，不要求不存在的完成握手。当前未运行仿真、formal 或 coverage，所有状态为 Planned/Unrun/Open。

**优先级原则**

- `P0`：单拍响应契约、命中/未命中与地址正确性、PTW 请求/旁路、权限异常、重定向与复位。
- `P1`：pbmt、sfence 变体、PMP 模式。
- `P2`：等待与配置空间覆盖。

### 验证架构与采样点

| 组件 | 责任 | 输入 / 输出 | 采样点或工件 |
| --- | --- | --- | --- |
| `stimulus` | 产生合法请求、sfence、CSR 与 PTW 响应 | `req[i]`、`sfence.*`、`csr.*`、`ptw.resp.*` | 驱动有效拍 |
| `monitor` | 采集接受、响应、PTW 请求与失效事件 | `resp[i]`、`ptw.req[i]`、`sfence.*` | 事务记录 |
| `checker` | 比较物理地址、miss、异常与 pbmt | monitor 与参考模型 | scoreboard 结果 |
| `formal harness` | 定义时钟、复位、输入假设与观察输出 | DUT 边界 | 未实现 |

### 功能分组

`<FG-API>`

- FC-REQ-CONTRACT：请求 valid、地址与预取标志的入口契约。
- FC-RESP-CONTRACT：响应 valid 单拍语义与 payload 有效条件。

`<FG-CORE>`

- FC-LOOKUP：命中/未命中、旁路与物理地址生成。
- FC-PTW：PTW 请求、响应旁路、数组回填与 GPA 重填。
- FC-ACCESS：load 权限异常与 pbmt。
- FC-PMP：物理地址与模式观察口。

`<FG-RECOVERY>`

- FC-SFENCE：sfence/hfence 失效与回填抑制。
- FC-REDIRECT：重定向与 GPA 重放/清除。
- FC-RESET：异步复位恢复。

### Testplan

| 优先级 | FC | CK | Style | 关联行为 | 检查机制 | 激励 / 前置条件 | 可观察结果 | Coverage / 场景 | 关闭标准 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| P0 | `FC-REQ-CONTRACT` | `CK-REQ-ACCEPT` | Assume | `P-REQ-ACCEPT` | Assertion | `req[i].valid` 与地址在上升沿有效 | `resp[i].valid` 在下一拍有效 | `COV-REQ` / `CASE-REQ` | 入口采样与响应时序检查通过 |
| P0 | `FC-RESP-CONTRACT` | `CK-RESP-VALID` | Seq | `P-REQ-ACCEPT` | Scoreboard | 连续与间隔请求 | 每拍响应有效且 payload 对应 | `COV-REQ` / `CASE-REQ` | 响应单拍且不重复检查通过 |
| P0 | `FC-LOOKUP` | `CK-LOOKUP-PADDR` | Seq | `P-LOOKUP` | Scoreboard | 已填充与未填充地址、命中/未命中 | `paddr` 等于参考拼接或透传 | `COV-HITMISS` / `CASE-HIT` | 地址检查全部通过 |
| P0 | `FC-LOOKUP` | `CK-MISS-DECIDE` | Seq | `P-LOOKUP` | Scoreboard | 未命中且未被旁路满足 | `miss` 与 PTW 请求一致 | `COV-HITMISS` / `CASE-MISS` | miss 判定检查通过 |
| P0 | `FC-PTW` | `CK-PTW-REQ` | Seq | `P-PTW` | Assertion | 未命中后保持请求 | `ptw.req[i]` 的 vpn/s2xlate/getGpa 正确 | `COV-PTW` / `CASE-MISS` | PTW 请求字段检查通过 |
| P0 | `FC-PTW` | `CK-PTW-BYPASS-REFILL` | Seq | `P-PTW` | Scoreboard | PTW 返回命中与回填条件 | 旁路命中或被阻止的回填 | `COV-PTW` / `CASE-BYPASS` | 旁路/回填结果检查通过 |
| P0 | `FC-ACCESS` | `CK-ACCESS-FAULT` | Seq | `P-ACCESS-CHECK` | Scoreboard | 权限不足、AF、全局项组合 | `gpf/pf/af` 与参考一致 | `COV-FAULT` / `CASE-FAULT` | 异常组合检查通过 |
| P1 | `FC-ACCESS` | `CK-PBMT` | Seq | `P-ACCESS-CHECK` | Scoreboard | S1/S2 pbmt 不同取值 | `pbmt_0` 与参考一致 | `COV-FAULT` / `CASE-FAULT` | pbmt 检查通过 |
| P1 | `FC-SFENCE` | `CK-SFENCE` | Seq | `P-SFENCE` | Assertion + scoreboard | sfence/hfencev/hfenceg 与 rs1/rs2 组合 | 目标项失效、全局项保留 | `COV-SFENCE` / `CASE-SFENCE` | 失效集合检查通过 |
| P0 | `FC-REDIRECT` | `CK-REDIRECT` | Seq | `P-REDIRECT` | Assertion + scoreboard | 重定向/ROB 指针与 GPA 请求 | 过期请求清除或重放 | `COV-REDIRECT` / `CASE-REDIRECT` | 重放/清除检查通过 |
| P0 | `FC-RESET` | `CK-RESET` | Seq | `P-REQ-ACCEPT` | Scoreboard | 空闲与在途时拉高 reset | 响应有效清零、表项失效 | `COV-RESET` / `CASE-RESET` | 复位后首请求检查通过 |
| P1 | `FC-PMP` | `CK-PMP` | Seq | `P-PMP` | Scoreboard | 正常命中与异常响应 | `pmp[i]` 地址与模式镜像 | `COV-PMP` / `CASE-PMP` | PMP 观察口检查通过 |
| P2 | `FC-PTW` | `CK-COVER-WAIT` | Cover | `P-PTW` | Coverage | 已发出 PTW 请求且未被返回满足 | 等待条件命中 | `COV-WAIT` / `CASE-MISS` | 等待分箱命中 |
| P2 | `FC-ACCESS` | `CK-COVER-CONFIG` | Cover | `P-ACCESS-CHECK` | Coverage | translateEnable 与 s2xlate 各取值 | 配置分箱命中 | `COV-CONFIG` / `CASE-CONFIG` | 配置分箱命中 |

### Coverage Summary

| Coverage ID | 目标行为 | 观察事件 | 重要取值 / 分箱 | 依赖 / 交叉 | 非法 / 忽略条件 | 有效性保护 | 关闭标准 | 状态 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `COV-REQ` | 入口接受与响应 | 响应有效拍 | 连续、间隔、三 requestor | requestor 编号 | reset 期间不采样 | 响应检查通过 | 各 requestor 均命中 | Planned |
| `COV-HITMISS` | 命中与未命中 | 响应有效拍 | hit、miss、旁路命中 | 地址与配置 | reset 期间不采样 | 地址检查通过 | 三类均命中 | Planned |
| `COV-PTW` | PTW 请求与返回 | `ptw.req` 成功发出；返回匹配 | s2xlate 0/1/2/3、getGpa | 旁路/回填 | 无合法返回不采样 | 请求字段检查通过 | 各类型均命中 | Planned |
| `COV-FAULT` | 权限异常与 pbmt | 响应有效拍 | gpf、pf、af、pbmt 取值 | 权限组合 | reset 期间不采样 | 异常检查通过 | 各异常与 pbmt 命中 | Planned |
| `COV-SFENCE` | 失效 | sfence 有效且被采样 | sfence/hfencev/hfenceg、rs1/rs2 | 地址/ASID/VMID | 无有效事务不采样 | 失效检查通过 | 各变体命中 | Planned |
| `COV-REDIRECT` | 重定向恢复 | redirect 有效拍 | 重放、清除、无操作 | GPA 跟踪状态 | reset 期间不采样 | 重放检查通过 | 三类均命中 | Planned |
| `COV-RESET` | 复位恢复 | reset 上升与释放后首请求 | 空闲复位、在途复位 | 请求历史 | 无 | 复位检查通过 | 两种情形均命中 | Planned |
| `COV-PMP` | PMP 观察 | 响应有效拍 | valid/addr/mode | requestor 编号 | reset 期间不采样 | PMP 检查通过 | 三路均命中 | Planned |
| `COV-WAIT` | PTW 等待 | `req_out_v` 且 miss 且 `ptw.req.valid` 且无匹配返回 | 等待 1 拍、等待多拍 | s2xlate、getGpa | 已有匹配返回不采样 | 等待条件成立 | 两类等待均命中 | Planned |
| `COV-CONFIG` | 配置空间 | 响应有效且检查使能 | translateEnable=0/1、s2xlate=0/1/2/3 | dmode、virt | reset 期间不采样 | 配置检查通过 | 各配置命中 | Planned |

## 形式化属性契约

### 契约边界与执行条件

| 项目 | 约束或定义 | 依据 / 状态 |
| --- | --- | --- |
| 时钟与复位 | `clock` 上升沿采样；`reset` 异步高有效，释放后首拍不假设历史 | E-RTL-RESET |
| X 态与未知值 | 仅对已知有效输入与已知 PTW 响应检查；未知值不采样 | OPEN-VERIF-01 |
| 公平性与等待界限 | 3 个 requestor 之间无仲裁；PTW 等待无最大周期假设 | OPEN-VERIF-01 |
| Harness 边界 | 绑定 `TLB_3` 顶层端口，观察 `resp[i]`、`ptw.req[i]`、`pmp[i]` | E-RTL-TOP |

### 属性实现状态

| CK | 类型 | 契约 | 当前实现 | 属性状态 | 签核状态 |
| --- | --- | --- | --- | --- | --- |
| `CK-REQ-ACCEPT` | Assume | 入口有效与地址稳定 | 未实现 | Planned | OPEN |
| `CK-RESP-VALID` | Assert | 响应有效等于上一拍请求有效 | 未实现 | Planned | OPEN |
| `CK-LOOKUP-PADDR` | Assert | 翻译使能时 paddr 为 PPN 与低 12 位拼接 | 未实现 | Planned | OPEN |
| `CK-MISS-DECIDE` | Assert | miss 与命中/翻译使能/异常条件一致 | 未实现 | Planned | OPEN |
| `CK-PTW-REQ` | Assert | 未命中未被满足时发出字段正确的请求 | 未实现 | Planned | OPEN |
| `CK-PTW-BYPASS-REFILL` | Assert | 旁路命中抑制重复请求，回填受失效阻止 | 未实现 | Planned | OPEN |
| `CK-ACCESS-FAULT` | Assert | 异常输出与权限参考一致 | 未实现 | Planned | OPEN |
| `CK-PBMT` | Assert | pbmt 按 S2 优先、否则 S1 选择 | 未实现 | Planned | OPEN |
| `CK-SFENCE` | Assert | 失效后匹配项不再命中，全局项保留 | 未实现 | Planned | OPEN |
| `CK-REDIRECT` | Assert | 重定向后过期 GPA 请求被清除或重放 | 未实现 | Planned | OPEN |
| `CK-RESET` | Assert | 复位后响应有效与表项有效清零 | 未实现 | Planned | OPEN |
| `CK-PMP` | Assert | pmp 观察口镜像响应地址与 dmode | 未实现 | Planned | OPEN |
| `CK-COVER-WAIT` | Cover | PTW 等待条件可达 | 未实现 | Planned | OPEN |
| `CK-COVER-CONFIG` | Cover | 翻译使能与 s2xlate 配置可达 | 未实现 | Planned | OPEN |

### Assume

`CK-REQ-ACCEPT`：`req[i].valid` 有效时地址与预取标志稳定；消费者在 `resp[i].valid` 拍采样。`csr.*` 与 `sfence.*` 由外部按协议保持，不得在未确认的两级延迟窗口内改变同一配置。PTW 响应是合法、单拍且与请求匹配的翻译结果。未运行形式化工具，以上仅为契约假设。

### Assert

`CK-RESP-VALID` 检查响应有效与入口有效的 1 拍关系；`CK-LOOKUP-PADDR` 检查物理地址拼接/透传；`CK-MISS-DECIDE` 检查 miss 的组成；`CK-PTW-REQ` 与 `CK-PTW-BYPASS-REFILL` 检查请求字段、旁路抑制和失效阻止回填；`CK-ACCESS-FAULT`、`CK-PBMT` 检查权限与内存类型；`CK-SFENCE`、`CK-REDIRECT`、`CK-RESET`、`CK-PMP` 检查恢复与观察口。属性尚未实现或运行。

### Cover

`CK-COVER-WAIT` 在“未命中已发出 PTW 请求且尚无匹配返回”的等待条件采样，不要求完成握手；`CK-COVER-CONFIG` 在响应有效拍按 translateEnable 与 s2xlate 分箱。当前仅定义目标，无覆盖结果。

## Sign-off 与开放项

### 开放项

| ID | 缺口或问题 | 影响 | 关闭动作与所需证据 | 状态 |
| --- | --- | --- | --- | --- |
| `OPEN-CSR-01` | 两级延迟配置副本与请求/响应流水的精确周期对齐未由仿真确认 | 行为与验证 | 建立时序检查或仿真波形，确认每拍使用的配置快照 | Open |
| `OPEN-SFENCE-01` | sfence/hfence 全部 rs1/rs2/fenceVirt/BME/CMODE 组合到失效集合未穷举成表 | 行为与验证 | 补全失效真值表并用定向测试验证 | Open |
| `OPEN-REDIRECT-01` | redirect、ROB 指针与 PTW 响应同拍竞争时的重放/清除顺序未穷举 | 行为与验证 | 增加同拍竞争场景并核对 RTL 优先级 | Open |
| `OPEN-VERIF-01` | 未运行仿真、综合、回归、SVA、formal 与 coverage | 验证 | 运行相应工具并保存工件 | Open |

### 签核状态

| 项目 | 状态 | 依据 |
| --- | --- | --- |
| I/O mapping | Pass | 附录 A / `E-RTL-PORTS` |
| Testplan | Review | `FC-REQ-CONTRACT`…`FC-RESET` 追溯 |
| Formal / assertion | Unrun | `OPEN-VERIF-01` |
| Regression / coverage | Unrun | `OPEN-VERIF-01` |
| 当前文档状态 | Draft | `OPEN-VERIF-01` |

## 附录 A：I/O 定义与接口约束

| IO-ID | 正文逻辑接口 | 源字段 / 端口分组 | 定义位置 | 方向 / 位宽 | 配置状态 | 精确 RTL I/O | 协议 / 对端 | 证据 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `IO-000` | `control.clock` | 控制 | `inputs/TLB_3/TLB_3.sv:47` | `I/1` | Generated | `clock` | 时钟；上升沿采样 | `E-RTL-PORTS` |
| `IO-001` | `control.reset` | 控制 | `inputs/TLB_3/TLB_3.sv:48` | `I/1` | Generated | `reset` | 异步高有效复位 | `E-RTL-PORTS` |
| `IO-002` | `sfence.*` | 失效 | `inputs/TLB_3/TLB_3.sv:49` | `I/1` | Generated | `io_sfence_valid` | 流水线提交级 sfence 事务 | `E-RTL-PORTS` |
| `IO-003` | `sfence.*` | 失效 | `inputs/TLB_3/TLB_3.sv:50` | `I/1` | Generated | `io_sfence_bits_rs1` | 地址选择位 | `E-RTL-PORTS` |
| `IO-004` | `sfence.*` | 失效 | `inputs/TLB_3/TLB_3.sv:51` | `I/1` | Generated | `io_sfence_bits_rs2` | ASID/VMID 选择位 | `E-RTL-PORTS` |
| `IO-005` | `sfence.*` | 失效 | `inputs/TLB_3/TLB_3.sv:52` | `I/50` | Generated | `io_sfence_bits_addr` | 失效地址 | `E-RTL-PORTS` |
| `IO-006` | `sfence.*` | 失效 | `inputs/TLB_3/TLB_3.sv:53` | `I/16` | Generated | `io_sfence_bits_id` | ASID/VMID | `E-RTL-PORTS` |
| `IO-007` | `sfence.*` | 失效 | `inputs/TLB_3/TLB_3.sv:54` | `I/1` | Generated | `io_sfence_bits_hv` | hfencev 选择 | `E-RTL-PORTS` |
| `IO-008` | `sfence.*` | 失效 | `inputs/TLB_3/TLB_3.sv:55` | `I/1` | Generated | `io_sfence_bits_hg` | hfenceg 选择 | `E-RTL-PORTS` |
| `IO-009` | `csr.*` | CSR | `inputs/TLB_3/TLB_3.sv:56` | `I/4` | Generated | `io_csr_satp_mode` | 2 级延迟配置 | `E-RTL-PORTS` |
| `IO-010` | `csr.*` | CSR | `inputs/TLB_3/TLB_3.sv:57` | `I/16` | Generated | `io_csr_satp_asid` | 2 级延迟配置 | `E-RTL-PORTS` |
| `IO-011` | `csr.*` | CSR | `inputs/TLB_3/TLB_3.sv:58` | `I/1` | Generated | `io_csr_satp_changed` | 变更事件，阻止回填 | `E-RTL-PORTS` |
| `IO-012` | `csr.*` | CSR | `inputs/TLB_3/TLB_3.sv:59` | `I/4` | Generated | `io_csr_vsatp_mode` | 2 级延迟配置 | `E-RTL-PORTS` |
| `IO-013` | `csr.*` | CSR | `inputs/TLB_3/TLB_3.sv:60` | `I/16` | Generated | `io_csr_vsatp_asid` | 2 级延迟配置 | `E-RTL-PORTS` |
| `IO-014` | `csr.*` | CSR | `inputs/TLB_3/TLB_3.sv:61` | `I/1` | Generated | `io_csr_vsatp_changed` | 变更事件，阻止回填 | `E-RTL-PORTS` |
| `IO-015` | `csr.*` | CSR | `inputs/TLB_3/TLB_3.sv:62` | `I/4` | Generated | `io_csr_hgatp_mode` | 2 级延迟配置 | `E-RTL-PORTS` |
| `IO-016` | `csr.*` | CSR | `inputs/TLB_3/TLB_3.sv:63` | `I/16` | Generated | `io_csr_hgatp_vmid` | 2 级延迟配置 | `E-RTL-PORTS` |
| `IO-017` | `csr.*` | CSR | `inputs/TLB_3/TLB_3.sv:64` | `I/1` | Generated | `io_csr_hgatp_changed` | 变更事件，阻止回填 | `E-RTL-PORTS` |
| `IO-018` | `csr.*` | CSR | `inputs/TLB_3/TLB_3.sv:65` | `I/1` | Generated | `io_csr_mbmc_BME` | 失效范围配置 | `E-RTL-PORTS` |
| `IO-019` | `csr.*` | CSR | `inputs/TLB_3/TLB_3.sv:66` | `I/1` | Generated | `io_csr_mbmc_CMODE` | 失效范围配置 | `E-RTL-PORTS` |
| `IO-020` | `csr.*` | CSR | `inputs/TLB_3/TLB_3.sv:67` | `I/1` | Generated | `io_csr_priv_mxr` | 权限配置 | `E-RTL-PORTS` |
| `IO-021` | `csr.*` | CSR | `inputs/TLB_3/TLB_3.sv:68` | `I/1` | Generated | `io_csr_priv_sum` | 权限配置 | `E-RTL-PORTS` |
| `IO-022` | `csr.*` | CSR | `inputs/TLB_3/TLB_3.sv:69` | `I/1` | Generated | `io_csr_priv_vmxr` | 权限配置 | `E-RTL-PORTS` |
| `IO-023` | `csr.*` | CSR | `inputs/TLB_3/TLB_3.sv:70` | `I/1` | Generated | `io_csr_priv_vsum` | 权限配置 | `E-RTL-PORTS` |
| `IO-024` | `csr.*` | CSR | `inputs/TLB_3/TLB_3.sv:71` | `I/1` | Generated | `io_csr_priv_virt` | 虚拟模式，请求时锁存 | `E-RTL-PORTS` |
| `IO-025` | `csr.*` | CSR | `inputs/TLB_3/TLB_3.sv:72` | `I/1` | Generated | `io_csr_priv_virt_changed` | 变更事件，阻止回填 | `E-RTL-PORTS` |
| `IO-026` | `csr.*` | CSR | `inputs/TLB_3/TLB_3.sv:73` | `I/1` | Generated | `io_csr_priv_fenceVirt` | 失效范围配置 | `E-RTL-PORTS` |
| `IO-027` | `csr.*` | CSR | `inputs/TLB_3/TLB_3.sv:74` | `I/1` | Generated | `io_csr_priv_spvp` | 特权配置 | `E-RTL-PORTS` |
| `IO-028` | `csr.*` | CSR | `inputs/TLB_3/TLB_3.sv:75` | `I/2` | Generated | `io_csr_priv_imode` | 特权配置 | `E-RTL-PORTS` |
| `IO-029` | `csr.*` | CSR | `inputs/TLB_3/TLB_3.sv:76` | `I/2` | Generated | `io_csr_priv_dmode` | 检查模式与 PMP 模式 | `E-RTL-PORTS` |
| `IO-030` | `csr.*` | CSR | `inputs/TLB_3/TLB_3.sv:77` | `I/2` | Generated | `io_csr_pmm_mseccfg` | 权限配置 | `E-RTL-PORTS` |
| `IO-031` | `csr.*` | CSR | `inputs/TLB_3/TLB_3.sv:78` | `I/2` | Generated | `io_csr_pmm_menvcfg` | 权限配置 | `E-RTL-PORTS` |
| `IO-032` | `csr.*` | CSR | `inputs/TLB_3/TLB_3.sv:79` | `I/2` | Generated | `io_csr_pmm_henvcfg` | 权限配置 | `E-RTL-PORTS` |
| `IO-033` | `csr.*` | CSR | `inputs/TLB_3/TLB_3.sv:80` | `I/2` | Generated | `io_csr_pmm_hstatus` | 权限配置 | `E-RTL-PORTS` |
| `IO-034` | `csr.*` | CSR | `inputs/TLB_3/TLB_3.sv:81` | `I/2` | Generated | `io_csr_pmm_senvcfg` | 权限配置 | `E-RTL-PORTS` |
| `IO-035` | `req[0..2].*` | 请求 0 | `inputs/TLB_3/TLB_3.sv:82` | `I/1` | Generated | `io_requestor_0_req_valid` | requestor 0 请求有效 | `E-RTL-PORTS` |
| `IO-036` | `req[0..2].*` | 请求 0 | `inputs/TLB_3/TLB_3.sv:83` | `I/50` | Generated | `io_requestor_0_req_bits_vaddr` | 50 位虚拟地址 | `E-RTL-PORTS` |
| `IO-037` | `req[0..2].*` | 请求 0 | `inputs/TLB_3/TLB_3.sv:84` | `I/1` | Generated | `io_requestor_0_req_bits_isPrefetch` | 预取标志 | `E-RTL-PORTS` |
| `IO-038` | `resp[0..2].*` | 响应 0 | `inputs/TLB_3/TLB_3.sv:85` | `O/1` | Generated | `io_requestor_0_resp_valid` | 单拍响应有效 | `E-RTL-PORTS` |
| `IO-039` | `resp[0..2].*` | 响应 0 | `inputs/TLB_3/TLB_3.sv:86` | `O/48` | Generated | `io_requestor_0_resp_bits_paddr_0` | 48 位物理地址 | `E-RTL-PORTS` |
| `IO-040` | `resp[0..2].*` | 响应 0 | `inputs/TLB_3/TLB_3.sv:87` | `O/2` | Generated | `io_requestor_0_resp_bits_pbmt_0` | 物理内存类型 | `E-RTL-PORTS` |
| `IO-041` | `resp[0..2].*` | 响应 0 | `inputs/TLB_3/TLB_3.sv:88` | `O/1` | Generated | `io_requestor_0_resp_bits_miss` | 未命中指示 | `E-RTL-PORTS` |
| `IO-042` | `resp[0..2].*` | 响应 0 | `inputs/TLB_3/TLB_3.sv:89` | `O/1` | Generated | `io_requestor_0_resp_bits_excp_0_gpf_ld` | 客户页错误 | `E-RTL-PORTS` |
| `IO-043` | `resp[0..2].*` | 响应 0 | `inputs/TLB_3/TLB_3.sv:90` | `O/1` | Generated | `io_requestor_0_resp_bits_excp_0_pf_ld` | 页错误 | `E-RTL-PORTS` |
| `IO-044` | `resp[0..2].*` | 响应 0 | `inputs/TLB_3/TLB_3.sv:91` | `O/1` | Generated | `io_requestor_0_resp_bits_excp_0_af_ld` | 访问错误 | `E-RTL-PORTS` |
| `IO-045` | `req[0..2].*` | 请求 1 | `inputs/TLB_3/TLB_3.sv:92` | `I/1` | Generated | `io_requestor_1_req_valid` | requestor 1 请求有效 | `E-RTL-PORTS` |
| `IO-046` | `req[0..2].*` | 请求 1 | `inputs/TLB_3/TLB_3.sv:93` | `I/50` | Generated | `io_requestor_1_req_bits_vaddr` | 50 位虚拟地址 | `E-RTL-PORTS` |
| `IO-047` | `req[0..2].*` | 请求 1 | `inputs/TLB_3/TLB_3.sv:94` | `I/1` | Generated | `io_requestor_1_req_bits_isPrefetch` | 预取标志 | `E-RTL-PORTS` |
| `IO-048` | `resp[0..2].*` | 响应 1 | `inputs/TLB_3/TLB_3.sv:95` | `O/1` | Generated | `io_requestor_1_resp_valid` | 单拍响应有效 | `E-RTL-PORTS` |
| `IO-049` | `resp[0..2].*` | 响应 1 | `inputs/TLB_3/TLB_3.sv:96` | `O/48` | Generated | `io_requestor_1_resp_bits_paddr_0` | 48 位物理地址 | `E-RTL-PORTS` |
| `IO-050` | `resp[0..2].*` | 响应 1 | `inputs/TLB_3/TLB_3.sv:97` | `O/2` | Generated | `io_requestor_1_resp_bits_pbmt_0` | 物理内存类型 | `E-RTL-PORTS` |
| `IO-051` | `resp[0..2].*` | 响应 1 | `inputs/TLB_3/TLB_3.sv:98` | `O/1` | Generated | `io_requestor_1_resp_bits_miss` | 未命中指示 | `E-RTL-PORTS` |
| `IO-052` | `resp[0..2].*` | 响应 1 | `inputs/TLB_3/TLB_3.sv:99` | `O/1` | Generated | `io_requestor_1_resp_bits_excp_0_gpf_ld` | 客户页错误 | `E-RTL-PORTS` |
| `IO-053` | `resp[0..2].*` | 响应 1 | `inputs/TLB_3/TLB_3.sv:100` | `O/1` | Generated | `io_requestor_1_resp_bits_excp_0_pf_ld` | 页错误 | `E-RTL-PORTS` |
| `IO-054` | `resp[0..2].*` | 响应 1 | `inputs/TLB_3/TLB_3.sv:101` | `O/1` | Generated | `io_requestor_1_resp_bits_excp_0_af_ld` | 访问错误 | `E-RTL-PORTS` |
| `IO-055` | `req[0..2].*` | 请求 2 | `inputs/TLB_3/TLB_3.sv:102` | `I/1` | Generated | `io_requestor_2_req_valid` | requestor 2 请求有效 | `E-RTL-PORTS` |
| `IO-056` | `req[0..2].*` | 请求 2 | `inputs/TLB_3/TLB_3.sv:103` | `I/50` | Generated | `io_requestor_2_req_bits_vaddr` | 50 位虚拟地址 | `E-RTL-PORTS` |
| `IO-057` | `req[0..2].*` | 请求 2 | `inputs/TLB_3/TLB_3.sv:104` | `I/1` | Generated | `io_requestor_2_req_bits_isPrefetch` | 预取标志 | `E-RTL-PORTS` |
| `IO-058` | `resp[0..2].*` | 响应 2 | `inputs/TLB_3/TLB_3.sv:105` | `O/1` | Generated | `io_requestor_2_resp_valid` | 单拍响应有效 | `E-RTL-PORTS` |
| `IO-059` | `resp[0..2].*` | 响应 2 | `inputs/TLB_3/TLB_3.sv:106` | `O/48` | Generated | `io_requestor_2_resp_bits_paddr_0` | 48 位物理地址 | `E-RTL-PORTS` |
| `IO-060` | `resp[0..2].*` | 响应 2 | `inputs/TLB_3/TLB_3.sv:107` | `O/2` | Generated | `io_requestor_2_resp_bits_pbmt_0` | 物理内存类型 | `E-RTL-PORTS` |
| `IO-061` | `resp[0..2].*` | 响应 2 | `inputs/TLB_3/TLB_3.sv:108` | `O/1` | Generated | `io_requestor_2_resp_bits_miss` | 未命中指示 | `E-RTL-PORTS` |
| `IO-062` | `resp[0..2].*` | 响应 2 | `inputs/TLB_3/TLB_3.sv:109` | `O/1` | Generated | `io_requestor_2_resp_bits_excp_0_gpf_ld` | 客户页错误 | `E-RTL-PORTS` |
| `IO-063` | `resp[0..2].*` | 响应 2 | `inputs/TLB_3/TLB_3.sv:110` | `O/1` | Generated | `io_requestor_2_resp_bits_excp_0_pf_ld` | 页错误 | `E-RTL-PORTS` |
| `IO-064` | `resp[0..2].*` | 响应 2 | `inputs/TLB_3/TLB_3.sv:111` | `O/1` | Generated | `io_requestor_2_resp_bits_excp_0_af_ld` | 访问错误 | `E-RTL-PORTS` |
| `IO-065` | `redirect.*` | 重定向 | `inputs/TLB_3/TLB_3.sv:112` | `I/1` | Generated | `io_redirect_valid` | 重定向有效 | `E-RTL-PORTS` |
| `IO-066` | `redirect.*` | 重定向 | `inputs/TLB_3/TLB_3.sv:113` | `I/1` | Generated | `io_redirect_bits_level` | 重定向层级 | `E-RTL-PORTS` |
| `IO-067` | `redirect.*` | 重定向 | `inputs/TLB_3/TLB_3.sv:114` | `I/1` | Generated | `io_redirect_bits_robIdx_flag` | ROB 索引回绕位 | `E-RTL-PORTS` |
| `IO-068` | `redirect.*` | 重定向 | `inputs/TLB_3/TLB_3.sv:115` | `I/8` | Generated | `io_redirect_bits_robIdx_value` | ROB 索引值 | `E-RTL-PORTS` |
| `IO-069` | `redirect.*` | 重定向 | `inputs/TLB_3/TLB_3.sv:116` | `I/1` | Generated | `io_redirect_bits_robIdx_isFormer` | ROB 索引前段位 | `E-RTL-PORTS` |
| `IO-070` | `ptw.req[0..2].*` | PTW 请求 0 | `inputs/TLB_3/TLB_3.sv:117` | `O/1` | Generated | `io_ptw_req_0_valid` | PTW 请求有效 | `E-RTL-PORTS` |
| `IO-071` | `ptw.req[0..2].*` | PTW 请求 0 | `inputs/TLB_3/TLB_3.sv:118` | `O/38` | Generated | `io_ptw_req_0_bits_vpn` | 38 位 VPN | `E-RTL-PORTS` |
| `IO-072` | `ptw.req[0..2].*` | PTW 请求 0 | `inputs/TLB_3/TLB_3.sv:119` | `O/2` | Generated | `io_ptw_req_0_bits_s2xlate` | 翻译阶段编码 | `E-RTL-PORTS` |
| `IO-073` | `ptw.req[0..2].*` | PTW 请求 0 | `inputs/TLB_3/TLB_3.sv:120` | `O/1` | Generated | `io_ptw_req_0_bits_getGpa` | 请求 G 阶段地址 | `E-RTL-PORTS` |
| `IO-074` | `ptw.req[0..2].*` | PTW 请求 1 | `inputs/TLB_3/TLB_3.sv:121` | `O/1` | Generated | `io_ptw_req_1_valid` | PTW 请求有效 | `E-RTL-PORTS` |
| `IO-075` | `ptw.req[0..2].*` | PTW 请求 1 | `inputs/TLB_3/TLB_3.sv:122` | `O/38` | Generated | `io_ptw_req_1_bits_vpn` | 38 位 VPN | `E-RTL-PORTS` |
| `IO-076` | `ptw.req[0..2].*` | PTW 请求 1 | `inputs/TLB_3/TLB_3.sv:123` | `O/2` | Generated | `io_ptw_req_1_bits_s2xlate` | 翻译阶段编码 | `E-RTL-PORTS` |
| `IO-077` | `ptw.req[0..2].*` | PTW 请求 1 | `inputs/TLB_3/TLB_3.sv:124` | `O/1` | Generated | `io_ptw_req_1_bits_getGpa` | 请求 G 阶段地址 | `E-RTL-PORTS` |
| `IO-078` | `ptw.req[0..2].*` | PTW 请求 2 | `inputs/TLB_3/TLB_3.sv:125` | `O/1` | Generated | `io_ptw_req_2_valid` | PTW 请求有效 | `E-RTL-PORTS` |
| `IO-079` | `ptw.req[0..2].*` | PTW 请求 2 | `inputs/TLB_3/TLB_3.sv:126` | `O/38` | Generated | `io_ptw_req_2_bits_vpn` | 38 位 VPN | `E-RTL-PORTS` |
| `IO-080` | `ptw.req[0..2].*` | PTW 请求 2 | `inputs/TLB_3/TLB_3.sv:127` | `O/2` | Generated | `io_ptw_req_2_bits_s2xlate` | 翻译阶段编码 | `E-RTL-PORTS` |
| `IO-081` | `ptw.req[0..2].*` | PTW 请求 2 | `inputs/TLB_3/TLB_3.sv:128` | `O/1` | Generated | `io_ptw_req_2_bits_getGpa` | 请求 G 阶段地址 | `E-RTL-PORTS` |
| `IO-082` | `ptw.resp.*` | PTW 响应 | `inputs/TLB_3/TLB_3.sv:129` | `I/1` | Generated | `io_ptw_resp_valid` | PTW 单拍响应有效 | `E-RTL-PORTS` |
| `IO-083` | `ptw.resp.*` | PTW 响应 | `inputs/TLB_3/TLB_3.sv:130` | `I/2` | Generated | `io_ptw_resp_bits_s2xlate` | 翻译阶段编码 | `E-RTL-PORTS` |
| `IO-084` | `ptw.resp.*` | PTW 响应 | `inputs/TLB_3/TLB_3.sv:131` | `I/35` | Generated | `io_ptw_resp_bits_s1_entry_tag` | S1 表项标签 | `E-RTL-PORTS` |
| `IO-085` | `ptw.resp.*` | PTW 响应 | `inputs/TLB_3/TLB_3.sv:132` | `I/16` | Generated | `io_ptw_resp_bits_s1_entry_asid` | S1 ASID | `E-RTL-PORTS` |
| `IO-086` | `ptw.resp.*` | PTW 响应 | `inputs/TLB_3/TLB_3.sv:133` | `I/14` | Generated | `io_ptw_resp_bits_s1_entry_vmid` | S1 VMID | `E-RTL-PORTS` |
| `IO-087` | `ptw.resp.*` | PTW 响应 | `inputs/TLB_3/TLB_3.sv:134` | `I/1` | Generated | `io_ptw_resp_bits_s1_entry_n` | 非叶/大页标志 | `E-RTL-PORTS` |
| `IO-088` | `ptw.resp.*` | PTW 响应 | `inputs/TLB_3/TLB_3.sv:135` | `I/2` | Generated | `io_ptw_resp_bits_s1_entry_pbmt` | S1 PBMT | `E-RTL-PORTS` |
| `IO-089` | `ptw.resp.*` | PTW 响应 | `inputs/TLB_3/TLB_3.sv:136` | `I/1` | Generated | `io_ptw_resp_bits_s1_entry_perm_d` | S1 D 位 | `E-RTL-PORTS` |
| `IO-090` | `ptw.resp.*` | PTW 响应 | `inputs/TLB_3/TLB_3.sv:137` | `I/1` | Generated | `io_ptw_resp_bits_s1_entry_perm_a` | S1 A 位 | `E-RTL-PORTS` |
| `IO-091` | `ptw.resp.*` | PTW 响应 | `inputs/TLB_3/TLB_3.sv:138` | `I/1` | Generated | `io_ptw_resp_bits_s1_entry_perm_g` | 全局位 | `E-RTL-PORTS` |
| `IO-092` | `ptw.resp.*` | PTW 响应 | `inputs/TLB_3/TLB_3.sv:139` | `I/1` | Generated | `io_ptw_resp_bits_s1_entry_perm_u` | S1 U 位 | `E-RTL-PORTS` |
| `IO-093` | `ptw.resp.*` | PTW 响应 | `inputs/TLB_3/TLB_3.sv:140` | `I/1` | Generated | `io_ptw_resp_bits_s1_entry_perm_x` | S1 X 位 | `E-RTL-PORTS` |
| `IO-094` | `ptw.resp.*` | PTW 响应 | `inputs/TLB_3/TLB_3.sv:141` | `I/1` | Generated | `io_ptw_resp_bits_s1_entry_perm_w` | S1 W 位 | `E-RTL-PORTS` |
| `IO-095` | `ptw.resp.*` | PTW 响应 | `inputs/TLB_3/TLB_3.sv:142` | `I/1` | Generated | `io_ptw_resp_bits_s1_entry_perm_r` | S1 R 位 | `E-RTL-PORTS` |
| `IO-096` | `ptw.resp.*` | PTW 响应 | `inputs/TLB_3/TLB_3.sv:143` | `I/2` | Generated | `io_ptw_resp_bits_s1_entry_level` | S1 页级别 | `E-RTL-PORTS` |
| `IO-097` | `ptw.resp.*` | PTW 响应 | `inputs/TLB_3/TLB_3.sv:144` | `I/1` | Generated | `io_ptw_resp_bits_s1_entry_v` | S1 V 位 | `E-RTL-PORTS` |
| `IO-098` | `ptw.resp.*` | PTW 响应 | `inputs/TLB_3/TLB_3.sv:145` | `I/41` | Generated | `io_ptw_resp_bits_s1_entry_ppn` | S1 PPN | `E-RTL-PORTS` |
| `IO-099` | `ptw.resp.*` | PTW 响应 | `inputs/TLB_3/TLB_3.sv:146` | `I/3` | Generated | `io_ptw_resp_bits_s1_addr_low` | S1 低地址 | `E-RTL-PORTS` |
| `IO-100` | `ptw.resp.*` | PTW 响应 | `inputs/TLB_3/TLB_3.sv:147` | `I/3` | Generated | `io_ptw_resp_bits_s1_ppn_low_0` | 低 PPN 字节 0 | `E-RTL-PORTS` |
| `IO-101` | `ptw.resp.*` | PTW 响应 | `inputs/TLB_3/TLB_3.sv:148` | `I/3` | Generated | `io_ptw_resp_bits_s1_ppn_low_1` | 低 PPN 字节 1 | `E-RTL-PORTS` |
| `IO-102` | `ptw.resp.*` | PTW 响应 | `inputs/TLB_3/TLB_3.sv:149` | `I/3` | Generated | `io_ptw_resp_bits_s1_ppn_low_2` | 低 PPN 字节 2 | `E-RTL-PORTS` |
| `IO-103` | `ptw.resp.*` | PTW 响应 | `inputs/TLB_3/TLB_3.sv:150` | `I/3` | Generated | `io_ptw_resp_bits_s1_ppn_low_3` | 低 PPN 字节 3 | `E-RTL-PORTS` |
| `IO-104` | `ptw.resp.*` | PTW 响应 | `inputs/TLB_3/TLB_3.sv:151` | `I/3` | Generated | `io_ptw_resp_bits_s1_ppn_low_4` | 低 PPN 字节 4 | `E-RTL-PORTS` |
| `IO-105` | `ptw.resp.*` | PTW 响应 | `inputs/TLB_3/TLB_3.sv:152` | `I/3` | Generated | `io_ptw_resp_bits_s1_ppn_low_5` | 低 PPN 字节 5 | `E-RTL-PORTS` |
| `IO-106` | `ptw.resp.*` | PTW 响应 | `inputs/TLB_3/TLB_3.sv:153` | `I/3` | Generated | `io_ptw_resp_bits_s1_ppn_low_6` | 低 PPN 字节 6 | `E-RTL-PORTS` |
| `IO-107` | `ptw.resp.*` | PTW 响应 | `inputs/TLB_3/TLB_3.sv:154` | `I/3` | Generated | `io_ptw_resp_bits_s1_ppn_low_7` | 低 PPN 字节 7 | `E-RTL-PORTS` |
| `IO-108` | `ptw.resp.*` | PTW 响应 | `inputs/TLB_3/TLB_3.sv:155` | `I/1` | Generated | `io_ptw_resp_bits_s1_valididx_0` | 有效索引 0 | `E-RTL-PORTS` |
| `IO-109` | `ptw.resp.*` | PTW 响应 | `inputs/TLB_3/TLB_3.sv:156` | `I/1` | Generated | `io_ptw_resp_bits_s1_valididx_1` | 有效索引 1 | `E-RTL-PORTS` |
| `IO-110` | `ptw.resp.*` | PTW 响应 | `inputs/TLB_3/TLB_3.sv:157` | `I/1` | Generated | `io_ptw_resp_bits_s1_valididx_2` | 有效索引 2 | `E-RTL-PORTS` |
| `IO-111` | `ptw.resp.*` | PTW 响应 | `inputs/TLB_3/TLB_3.sv:158` | `I/1` | Generated | `io_ptw_resp_bits_s1_valididx_3` | 有效索引 3 | `E-RTL-PORTS` |
| `IO-112` | `ptw.resp.*` | PTW 响应 | `inputs/TLB_3/TLB_3.sv:159` | `I/1` | Generated | `io_ptw_resp_bits_s1_valididx_4` | 有效索引 4 | `E-RTL-PORTS` |
| `IO-113` | `ptw.resp.*` | PTW 响应 | `inputs/TLB_3/TLB_3.sv:160` | `I/1` | Generated | `io_ptw_resp_bits_s1_valididx_5` | 有效索引 5 | `E-RTL-PORTS` |
| `IO-114` | `ptw.resp.*` | PTW 响应 | `inputs/TLB_3/TLB_3.sv:161` | `I/1` | Generated | `io_ptw_resp_bits_s1_valididx_6` | 有效索引 6 | `E-RTL-PORTS` |
| `IO-115` | `ptw.resp.*` | PTW 响应 | `inputs/TLB_3/TLB_3.sv:162` | `I/1` | Generated | `io_ptw_resp_bits_s1_valididx_7` | 有效索引 7 | `E-RTL-PORTS` |
| `IO-116` | `ptw.resp.*` | PTW 响应 | `inputs/TLB_3/TLB_3.sv:163` | `I/1` | Generated | `io_ptw_resp_bits_s1_pteidx_0` | PTE 索引 0 | `E-RTL-PORTS` |
| `IO-117` | `ptw.resp.*` | PTW 响应 | `inputs/TLB_3/TLB_3.sv:164` | `I/1` | Generated | `io_ptw_resp_bits_s1_pteidx_1` | PTE 索引 1 | `E-RTL-PORTS` |
| `IO-118` | `ptw.resp.*` | PTW 响应 | `inputs/TLB_3/TLB_3.sv:165` | `I/1` | Generated | `io_ptw_resp_bits_s1_pteidx_2` | PTE 索引 2 | `E-RTL-PORTS` |
| `IO-119` | `ptw.resp.*` | PTW 响应 | `inputs/TLB_3/TLB_3.sv:166` | `I/1` | Generated | `io_ptw_resp_bits_s1_pteidx_3` | PTE 索引 3 | `E-RTL-PORTS` |
| `IO-120` | `ptw.resp.*` | PTW 响应 | `inputs/TLB_3/TLB_3.sv:167` | `I/1` | Generated | `io_ptw_resp_bits_s1_pteidx_4` | PTE 索引 4 | `E-RTL-PORTS` |
| `IO-121` | `ptw.resp.*` | PTW 响应 | `inputs/TLB_3/TLB_3.sv:168` | `I/1` | Generated | `io_ptw_resp_bits_s1_pteidx_5` | PTE 索引 5 | `E-RTL-PORTS` |
| `IO-122` | `ptw.resp.*` | PTW 响应 | `inputs/TLB_3/TLB_3.sv:169` | `I/1` | Generated | `io_ptw_resp_bits_s1_pteidx_6` | PTE 索引 6 | `E-RTL-PORTS` |
| `IO-123` | `ptw.resp.*` | PTW 响应 | `inputs/TLB_3/TLB_3.sv:170` | `I/1` | Generated | `io_ptw_resp_bits_s1_pteidx_7` | PTE 索引 7 | `E-RTL-PORTS` |
| `IO-124` | `ptw.resp.*` | PTW 响应 | `inputs/TLB_3/TLB_3.sv:171` | `I/1` | Generated | `io_ptw_resp_bits_s1_pf` | S1 页错误 | `E-RTL-PORTS` |
| `IO-125` | `ptw.resp.*` | PTW 响应 | `inputs/TLB_3/TLB_3.sv:172` | `I/1` | Generated | `io_ptw_resp_bits_s1_af` | S1 访问错误 | `E-RTL-PORTS` |
| `IO-126` | `ptw.resp.*` | PTW 响应 | `inputs/TLB_3/TLB_3.sv:173` | `I/38` | Generated | `io_ptw_resp_bits_s2_entry_tag` | S2 表项标签 | `E-RTL-PORTS` |
| `IO-127` | `ptw.resp.*` | PTW 响应 | `inputs/TLB_3/TLB_3.sv:174` | `I/14` | Generated | `io_ptw_resp_bits_s2_entry_vmid` | S2 VMID | `E-RTL-PORTS` |
| `IO-128` | `ptw.resp.*` | PTW 响应 | `inputs/TLB_3/TLB_3.sv:175` | `I/1` | Generated | `io_ptw_resp_bits_s2_entry_n` | 非叶/大页标志 | `E-RTL-PORTS` |
| `IO-129` | `ptw.resp.*` | PTW 响应 | `inputs/TLB_3/TLB_3.sv:176` | `I/2` | Generated | `io_ptw_resp_bits_s2_entry_pbmt` | S2 PBMT | `E-RTL-PORTS` |
| `IO-130` | `ptw.resp.*` | PTW 响应 | `inputs/TLB_3/TLB_3.sv:177` | `I/38` | Generated | `io_ptw_resp_bits_s2_entry_ppn` | S2 PPN | `E-RTL-PORTS` |
| `IO-131` | `ptw.resp.*` | PTW 响应 | `inputs/TLB_3/TLB_3.sv:178` | `I/1` | Generated | `io_ptw_resp_bits_s2_entry_perm_d` | S2 D 位 | `E-RTL-PORTS` |
| `IO-132` | `ptw.resp.*` | PTW 响应 | `inputs/TLB_3/TLB_3.sv:179` | `I/1` | Generated | `io_ptw_resp_bits_s2_entry_perm_a` | S2 A 位 | `E-RTL-PORTS` |
| `IO-133` | `ptw.resp.*` | PTW 响应 | `inputs/TLB_3/TLB_3.sv:180` | `I/1` | Generated | `io_ptw_resp_bits_s2_entry_perm_x` | S2 X 位 | `E-RTL-PORTS` |
| `IO-134` | `ptw.resp.*` | PTW 响应 | `inputs/TLB_3/TLB_3.sv:181` | `I/1` | Generated | `io_ptw_resp_bits_s2_entry_perm_w` | S2 W 位 | `E-RTL-PORTS` |
| `IO-135` | `ptw.resp.*` | PTW 响应 | `inputs/TLB_3/TLB_3.sv:182` | `I/1` | Generated | `io_ptw_resp_bits_s2_entry_perm_r` | S2 R 位 | `E-RTL-PORTS` |
| `IO-136` | `ptw.resp.*` | PTW 响应 | `inputs/TLB_3/TLB_3.sv:183` | `I/2` | Generated | `io_ptw_resp_bits_s2_entry_level` | S2 页级别 | `E-RTL-PORTS` |
| `IO-137` | `ptw.resp.*` | PTW 响应 | `inputs/TLB_3/TLB_3.sv:184` | `I/1` | Generated | `io_ptw_resp_bits_s2_gpf` | S2 客户页错误 | `E-RTL-PORTS` |
| `IO-138` | `ptw.resp.*` | PTW 响应 | `inputs/TLB_3/TLB_3.sv:185` | `I/1` | Generated | `io_ptw_resp_bits_s2_gaf` | S2 客户访问错误 | `E-RTL-PORTS` |
| `IO-139` | `ptw.resp.*` | PTW 响应 | `inputs/TLB_3/TLB_3.sv:186` | `I/1` | Generated | `io_ptw_resp_bits_getGpa` | G 阶段地址响应 | `E-RTL-PORTS` |
| `IO-140` | `pmp[0..2].*` | PMP | `inputs/TLB_3/TLB_3.sv:187` | `O/1` | Generated | `io_pmp_0_valid` | PMP 观察有效 | `E-RTL-PORTS` |
| `IO-141` | `pmp[0..2].*` | PMP | `inputs/TLB_3/TLB_3.sv:188` | `O/48` | Generated | `io_pmp_0_bits_addr` | 物理地址 | `E-RTL-PORTS` |
| `IO-142` | `pmp[0..2].*` | PMP | `inputs/TLB_3/TLB_3.sv:189` | `O/1` | Generated | `io_pmp_1_valid` | PMP 观察有效 | `E-RTL-PORTS` |
| `IO-143` | `pmp[0..2].*` | PMP | `inputs/TLB_3/TLB_3.sv:190` | `O/48` | Generated | `io_pmp_1_bits_addr` | 物理地址 | `E-RTL-PORTS` |
| `IO-144` | `pmp[0..2].*` | PMP | `inputs/TLB_3/TLB_3.sv:191` | `O/1` | Generated | `io_pmp_2_valid` | PMP 观察有效 | `E-RTL-PORTS` |
| `IO-145` | `pmp[0..2].*` | PMP | `inputs/TLB_3/TLB_3.sv:192` | `O/48` | Generated | `io_pmp_2_bits_addr` | 物理地址 | `E-RTL-PORTS` |
| `IO-146` | `pmp[0..2].mode` | PMP | `inputs/TLB_3/TLB_3.sv:193` | `O/2` | Generated | `io_pmpMode_0` | 特权模式 | `E-RTL-PORTS` |
| `IO-147` | `pmp[0..2].mode` | PMP | `inputs/TLB_3/TLB_3.sv:194` | `O/2` | Generated | `io_pmpMode_1` | 特权模式 | `E-RTL-PORTS` |
| `IO-148` | `pmp[0..2].mode` | PMP | `inputs/TLB_3/TLB_3.sv:195` | `O/2` | Generated | `io_pmpMode_2` | 特权模式 | `E-RTL-PORTS` |
| `IO-149` | `rob.pending.*` | ROB 指针 | `inputs/TLB_3/TLB_3.sv:196` | `I/1` | Generated | `io_robPendingPtr_flag` | ROB 指针回绕位 | `E-RTL-PORTS` |
| `IO-150` | `rob.pending.*` | ROB 指针 | `inputs/TLB_3/TLB_3.sv:197` | `I/8` | Generated | `io_robPendingPtr_value` | ROB 指针值 | `E-RTL-PORTS` |
| `IO-151` | `rob.pending.*` | ROB 指针 | `inputs/TLB_3/TLB_3.sv:198` | `I/1` | Generated | `io_robPendingPtr_isFormer` | ROB 指针前段位 | `E-RTL-PORTS` |

端口表覆盖当前 RTL 的全部 152 个端口（110 input、42 output、0 inout），与 `ports.csv` 逐项一致；没有额外状态或错误接口。`req[i]` 无 ready，`resp[i]` 为单拍有效，`ptw.req[i]` 无 ready，`ptw.resp` 为单拍输入，`pmp[i]` 镜像响应。

## 附录 B：参数、编码、状态与复位

### 参数与配置

| 参数 ID | 参数 / 派生常量 | 配置值 | 约束或裁剪 | 证据 |
| --- | --- | --- | --- | --- |
| `PARAM-01` | requestor 数量 | `3` | 由顶层端口固定，无参数覆盖 | E-RTL-TOP |
| `PARAM-02` | TLB 表项数量 | `48` | `TLBFA_3` 的 `v_0`…`v_47` | E-REL-6065BABEB03A |
| `PARAM-03` | 虚拟地址宽度 | `50` | `req[i].vaddr[49:0]` | E-RTL-TOP |
| `PARAM-04` | 物理地址宽度 | `48` | `resp[i].paddr[47:0]` | E-RTL-TOP |
| `PARAM-05` | VPN 宽度 | `38` | `vaddr[49:12]` | E-RTL-PTWREQ |
| `PARAM-06` | PTW 请求端口数 | `3` | 每个 requestor 一路 | E-RTL-PTWREQ |
| `PARAM-07` | PMP 观察口数量 | `3` | 每个 requestor 一路 | E-RTL-PMP |
| `PARAM-08` | GPA 重填计数宽度 | `9` | 饱和后强制清除 | E-RTL-GPA |

### 编码、状态与复位

| 状态/编码 ID | 名称或编码 | 进入条件 | 退出条件 | reset 值 / 复位行为 | 证据 |
| --- | --- | --- | --- | --- | --- |
| `STATE-01` | `s2xlate`：0 仅 S1，1 仅 S1（VS），2 仅 S2，3 S1+S2 | 由 `virt` 与 satp/vsatp/hgatp 模式组合产生 | 配置改变后随请求重新计算 | 复位不直接赋值，相关寄存器清零后由新请求计算 | E-RTL-ACCESSINFO |
| `STATE-02` | `csr.*.mode`：4'h8=Sv39/ Sv39x4，4'h9=Sv48/ Sv48x4，其余视为未使能 | CSR 延迟副本更新 | CSR 延迟副本更新 | 复位期间不假设模式有效 | E-REL-E3D4DF7F4F85 |
| `STATE-03` | `need_gpa` 跟踪与 9 位计数 | 命中项需要 G 阶段转换且非预取 | 匹配响应、redirect 清除或计数饱和 | 复位清 0 | E-RTL-GPA |

没有其他公开协议状态；内部替换索引与表项有效位属于资源实现，不在此表展开。复位后所有表项无效、响应有效为低，首个请求重新走查找/PTW 流程。

## 附录 C：范围、文档控制、证据与版本变更

### 范围与文档控制

| 项目 | 内容 |
| --- | --- |
| 使用模板版本 | v6.0.0 |
| DUT / 顶层模块 | `TLB_3` |
| Elaborated RTL 顶层 | `TLB_3` |
| 文档状态 | Draft |
| RTL/source 基线 | `XiangShan e716c7658；source digest d504bec3ab75c1ee6e060436bf576bff36bbf2e93b1a1e9a1434c03dce4e036f` |
| 适用配置 | `Generic` |
| RTL 生成状态 | `provided` |
| RTL 证据 | `outputs/evidence/manifest.json；rtl_sha256 7bc63a9105260fcd5f5412fe7a367ecb1e9432874139dfb424830835bc298784；152 ports` |
| Mermaid 图形源码 | `1` |
| 生成日期 | `2026-12-10` |

| 范围或条件 | 裁定 | 理由 / 证据 |
| --- | --- | --- |
| DUT 边界 | `included`：3 路 DTLB 翻译、权限检查、PTW 请求/响应、sfence、PMP 观察口 | E-RTL-TOP |
| 相关模块源码（支撑正文的） | `TlbStorageWrapper_3`、`TLBFA_3`、`TlbRequestPrepare_1`、`TlbAccessCheck`、`DelayN_3`、`DelayN_5` | E-REL-108C6FA92EFF、E-REL-6065BABEB03A、E-REL-E3D4DF7F4F85、E-REL-C311470C3E07、E-REL-B5D3B9438FC6、E-REL-BBE8745045CA |
| 未覆盖验证 | 仿真、综合、回归、SVA、formal、coverage | `OPEN-VERIF-01` |
| 特性门控 | `applied`：仅 load 语义；存储/取指异常与 fullVA 预检查关闭 | E-RTL-ACCESS、E-REL-E3D4DF7F4F85 |

### 证据与版本变更

| Evidence ID | 类型 | 来源位置 | Commit / 配置 | 支持内容 |
| --- | --- | --- | --- | --- |
| `E-RTL-PORTS` | RTL/ports | `outputs/evidence/ports.csv:1-153` | `Generic` | 152 端口的方向、位宽和类型 |
| `E-RTL-TOP` | RTL/ports | `outputs/evidence/TLB_3.preprocessed.sv:18020-18173` | `Generic` | 顶层模块与端口声明 |
| `E-RTL-CAPTURE` | RTL | `outputs/evidence/TLB_3.preprocessed.sv:19268-19283` | `Generic` | 3 路请求锁存与 virt 采样 |
| `E-RTL-ACCESSINFO` | RTL | `outputs/evidence/TLB_3.preprocessed.sv:18324-18364` | `Generic` | s2xlate 与 translateEnable 计算 |
| `E-RTL-BYPASS` | RTL | `outputs/evidence/TLB_3.preprocessed.sv:18365-18477` | `Generic` | PTW 响应旁路 hitFast 与 tag/level 比较 |
| `E-RTL-RESP-LATCH` | RTL | `outputs/evidence/TLB_3.preprocessed.sv:19310-19436` | `Generic` | PTW 响应旁路快照锁存 |
| `E-RTL-HIT` | RTL | `outputs/evidence/TLB_3.preprocessed.sv:18549-18562` | `Generic` | requestor 0 命中/未命中/物理地址 |
| `E-RTL-HIT1` | RTL | `outputs/evidence/TLB_3.preprocessed.sv:18702-18715` | `Generic` | requestor 1 命中/未命中/物理地址 |
| `E-RTL-HIT2` | RTL | `outputs/evidence/TLB_3.preprocessed.sv:18858-18871` | `Generic` | requestor 2 命中/未命中/物理地址 |
| `E-RTL-ACCESS` | RTL | `outputs/evidence/TLB_3.preprocessed.sv:20187-20283` | `Generic` | load 权限检查实例与异常输出 |
| `E-RTL-OUT` | RTL | `outputs/evidence/TLB_3.preprocessed.sv:20481-20507` | `Generic` | 响应与异常的顶层连接 |
| `E-RTL-PTWREQ` | RTL | `outputs/evidence/TLB_3.preprocessed.sv:20508-20841` | `Generic` | 3 路 PTW 请求生成 |
| `E-RTL-GPA` | RTL | `outputs/evidence/TLB_3.preprocessed.sv:18314-18323` | `Generic` | need_gpa 状态寄存器定义 |
| `E-RTL-GPA2` | RTL | `outputs/evidence/TLB_3.preprocessed.sv:18498-18546` | `Generic` | GPA 匹配、redirect 清除与重放条件 |
| `E-RTL-SFENCE` | RTL | `outputs/evidence/TLB_3.preprocessed.sv:19885-19901` | `Generic` | sfence 两级延迟与 TLB 存储连接 |
| `E-RTL-SFENCE2` | RTL | `outputs/evidence/TLB_3.preprocessed.sv:20126-20130` | `Generic` | 失效/配置变更阻止回填 |
| `E-RTL-REDIRECT` | RTL | `outputs/evidence/TLB_3.preprocessed.sv:19438-19455` | `Generic` | redirect 历史寄存器与下一拍抑制 |
| `E-RTL-PMP` | RTL | `outputs/evidence/TLB_3.preprocessed.sv:20842-20850` | `Generic` | PMP valid/addr/mode 输出 |
| `E-RTL-RESET` | RTL | `outputs/evidence/TLB_3.preprocessed.sv:19603-19671` | `Generic` | 异步复位状态清除 |
| `E-REL-108C6FA92EFF` | Related source | `inputs/TLB_3/TlbStorageWrapper_3.sv:195-884` | `Generic / sha256:5b021ca5b36e14e67a9eed43e1e15bb0ab57c06bcce14f049fb2ea1e699c93c4` | 回填索引与 48 项存储包装 |
| `E-REL-6065BABEB03A` | Related source | `inputs/TLB_3/TLBFA_3.sv:5991-6244` | `Generic / sha256:ccce2b85c00dbd90880729e1da09ebbc9da08681ccb884323b433f4b3d7995d8` | 48 项有效位、sfence/hfence 失效 |
| `E-RTL-FA-HIT` | RTL | `inputs/TLB_3/TLBFA_3.sv:11301-11325` | `Generic` | 表项匹配与 hitVec 生成 |
| `E-RTL-FA-HITOUT` | RTL | `inputs/TLB_3/TLBFA_3.sv:16002` | `Generic` | hit 输出与表项字段选择 |
| `E-REL-E3D4DF7F4F85` | Related source | `inputs/TLB_3/TlbRequestPrepare_1.sv:31-100` | `Generic / sha256:e97da2c345c7f7461eb46b9809dbb035b926cea5db68abcf69494de9b80e210a` | premode、s2xlate 选择与 preFault |
| `E-REL-C311470C3E07` | Related source | `inputs/TLB_3/TlbAccessCheck.sv:45-101` | `Generic / sha256:5e6ab93e45b58508d49be1df43235012f1b9e2dbb352fc1797c6589fcf741dc8` | 权限异常与 pbmt 产生 |
| `E-REL-B5D3B9438FC6` | Related source | `inputs/TLB_3/DelayN_3.sv:78-93` | `Generic / sha256:8bb75aa83aa3186f514cbefec0b11aef757ae1770789d01661d6b80085e5395d` | sfence 两级延迟 |
| `E-REL-BBE8745045CA` | Related source | `inputs/TLB_3/DelayN_5.sv:154-207` | `Generic / sha256:6cc4a2285e03cb125e7ea0a50b9cdea707da4a74d20429225311edaf0d393590` | CSR 两级延迟 |

| 版本变更 ID | 变更类型 | 本次变更 | 影响范围 | 依据 |
| --- | --- | --- | --- | --- |
| `CHANGE-01` | Initial | 初始设计文档与功能检测点 | 全部章节 | E-RTL-PORTS、E-RTL-TOP、OPEN-VERIF-01 |

## 附录 D：CK 追溯矩阵

### 功能组与 FC

| FC | 所属 FG | 验证目标 | 关联行为 | Testplan 行 |
| --- | --- | --- | --- | --- |
| `FC-REQ-CONTRACT` | `FG-API` | 入口有效与地址契约 | `P-REQ-ACCEPT` | 1 |
| `FC-RESP-CONTRACT` | `FG-API` | 单拍响应契约 | `P-REQ-ACCEPT` | 2 |
| `FC-LOOKUP` | `FG-CORE` | 命中/未命中与物理地址 | `P-LOOKUP` | 3,4 |
| `FC-PTW` | `FG-CORE` | PTW 请求、旁路、回填与等待 | `P-PTW` | 5,6,13 |
| `FC-ACCESS` | `FG-CORE` | 权限异常与 pbmt | `P-ACCESS-CHECK` | 7,8,14 |
| `FC-PMP` | `FG-CORE` | PMP 观察口 | `P-PMP` | 12 |
| `FC-SFENCE` | `FG-RECOVERY` | 失效与回填抑制 | `P-SFENCE` | 9 |
| `FC-REDIRECT` | `FG-RECOVERY` | GPA 重放/清除 | `P-REDIRECT` | 10 |
| `FC-RESET` | `FG-RECOVERY` | 异步复位恢复 | `P-REQ-ACCEPT` | 11 |

### CK 追溯

| CK | FC | 检查目标 | Style | 属性状态 | Test Case | Coverage | 签核状态 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `CK-REQ-ACCEPT` | `FC-REQ-CONTRACT` | 入口采样时序 | Assume | Planned | `CASE-REQ` | `COV-REQ` | OPEN |
| `CK-RESP-VALID` | `FC-RESP-CONTRACT` | 单拍响应有效 | Assert/Seq | Planned | `CASE-REQ` | `COV-REQ` | OPEN |
| `CK-LOOKUP-PADDR` | `FC-LOOKUP` | 物理地址拼接/透传 | Assert/Seq | Planned | `CASE-HIT` | `COV-HITMISS` | OPEN |
| `CK-MISS-DECIDE` | `FC-LOOKUP` | 未命中判定 | Assert/Seq | Planned | `CASE-MISS` | `COV-HITMISS` | OPEN |
| `CK-PTW-REQ` | `FC-PTW` | PTW 请求字段 | Assert/Seq | Planned | `CASE-MISS` | `COV-PTW` | OPEN |
| `CK-PTW-BYPASS-REFILL` | `FC-PTW` | 旁路与回填 | Assert/Seq | Planned | `CASE-BYPASS` | `COV-PTW` | OPEN |
| `CK-ACCESS-FAULT` | `FC-ACCESS` | 权限异常 | Assert/Seq | Planned | `CASE-FAULT` | `COV-FAULT` | OPEN |
| `CK-PBMT` | `FC-ACCESS` | pbmt 选择 | Assert/Seq | Planned | `CASE-FAULT` | `COV-FAULT` | OPEN |
| `CK-SFENCE` | `FC-SFENCE` | 失效集合与回填抑制 | Assert/Seq | Planned | `CASE-SFENCE` | `COV-SFENCE` | OPEN |
| `CK-REDIRECT` | `FC-REDIRECT` | 重放/清除 | Assert/Seq | Planned | `CASE-REDIRECT` | `COV-REDIRECT` | OPEN |
| `CK-RESET` | `FC-RESET` | 复位恢复 | Assert/Seq | Planned | `CASE-RESET` | `COV-RESET` | OPEN |
| `CK-PMP` | `FC-PMP` | PMP 观察口 | Assert/Seq | Planned | `CASE-PMP` | `COV-PMP` | OPEN |
| `CK-COVER-WAIT` | `FC-PTW` | PTW 等待可达 | Cover | Planned | `CASE-MISS` | `COV-WAIT` | OPEN |
| `CK-COVER-CONFIG` | `FC-ACCESS` | 配置空间可达 | Cover | Planned | `CASE-CONFIG` | `COV-CONFIG` | OPEN |

## 附录 E：场景视角 Test Case

### CASE-REQ：入口接受与响应

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| requestor、DUT、monitor | 复位释放 | `req[i].valid` 与地址 | `resp[i].valid` 下一拍有效 | `FC-REQ-CONTRACT`, `FC-RESP-CONTRACT`, `CK-REQ-ACCEPT`, `CK-RESP-VALID` |

**参与者与前置条件**：requestor 驱动合法请求；monitor 在响应有效拍采样。

1. 在周期 t 驱动 `req[i].valid`。
2. 周期 t+1 采样 `resp[i]`。
3. 检查响应有效与 payload。

**验收标准**：响应有效对应入口有效；引用 P-REQ-ACCEPT、CK-RESP-VALID、COV-REQ。

### CASE-HIT：命中翻译

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| requestor、DUT、checker | TLB 已回填目标地址 | 命中虚拟地址 | `paddr` 为 PPN 与低 12 位拼接 | `FC-LOOKUP`, `CK-LOOKUP-PADDR` |

**参与者与前置条件**：先通过 PTW 响应回填目标项。

1. 驱动命中地址。
2. 观察 `resp[i].paddr` 与 `miss=0`。

**验收标准**：物理地址与参考一致；引用 P-LOOKUP、CK-LOOKUP-PADDR、COV-HITMISS。

### CASE-MISS：未命中与 PTW 等待

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| requestor、DUT、PTW、checker | 目标地址未填充 | 未命中虚拟地址 | `miss=1` 且 `ptw.req` 有效 | `FC-LOOKUP`, `FC-PTW`, `CK-MISS-DECIDE`, `CK-PTW-REQ`, `CK-COVER-WAIT` |

**参与者与前置条件**：PTW 暂不返回响应，形成有效等待。

1. 驱动未命中地址。
2. 观察 `miss`、`ptw.req[i]` 字段。
3. 在 PTW 返回前保持等待采样。

**验收标准**：请求字段与等待条件正确；引用 P-PTW、CK-PTW-REQ、COV-WAIT。

### CASE-BYPASS：PTW 返回旁路与回填

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| PTW、DUT、checker | 已有未命中请求在途 | 匹配的 `ptw.resp` | 旁路命中或数组回填 | `FC-PTW`, `CK-PTW-BYPASS-REFILL` |

**参与者与前置条件**：PTW 返回与请求 vpn/s2xlate 匹配的响应。

1. 发出来自 PTW 的响应。
2. 观察同拍/下一拍响应与后续命中。

**验收标准**：旁路命中抑制重复请求，回填后再次访问命中；引用 P-PTW、CK-PTW-BYPASS-REFILL、COV-PTW。

### CASE-FAULT：权限异常与 PBMT

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| DUT、checker | 命中项权限受限或 A/D 未置位 | 不同权限表项 | `gpf/pf/af` 与 `pbmt` 正确 | `FC-ACCESS`, `CK-ACCESS-FAULT`, `CK-PBMT` |

**参与者与前置条件**：构造 U/S、SUM/MXR、A/D 和 S1/S2 pbmt 组合。

1. 驱动对应地址。
2. 比较异常与 pbmt。

**验收标准**：异常组合与 pbmt 与参考一致；引用 P-ACCESS-CHECK、CK-ACCESS-FAULT、CK-PBMT、COV-FAULT。

### CASE-SFENCE：失效

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| 流水线、DUT、checker | 目标项已填充 | `sfence.*` 事务 | 目标项失效、全局项保留 | `FC-SFENCE`, `CK-SFENCE` |

**参与者与前置条件**：选择 sfence、hfencev 或 hfenceg 及 rs1/rs2 组合。

1. 发出失效事务并等待两级延迟。
2. 再次访问目标地址与全局地址。

**验收标准**：目标地址变为未命中，全局地址仍命中；引用 P-SFENCE、CK-SFENCE、COV-SFENCE。

### CASE-REDIRECT：重定向恢复

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| 流水线、ROB、DUT、checker | 存在 GPA 跟踪或未命中请求 | `redirect.*`、`rob.pending.*` | 过期请求清除或重放 | `FC-REDIRECT`, `CK-REDIRECT` |

**参与者与前置条件**：在 GPA 请求在途时施加重定向。

1. 施加 redirect 与 ROB 指针。
2. 观察 `ptw.req` 与后续响应。

**验收标准**：过期请求按 RTL 清除或重放；引用 P-REDIRECT、CK-REDIRECT、COV-REDIRECT。

### CASE-RESET：复位恢复

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| 控制、DUT、checker | 空闲或请求在途 | `control.reset` 拉高再释放 | 响应有效清零、表项失效 | `FC-RESET`, `CK-RESET` |

**参与者与前置条件**：在两种状态下复位。

1. 拉高 reset 并释放。
2. 发出首个新请求。

**验收标准**：复位后响应有效为低，首请求重新走查找/PTW；引用 P-REQ-ACCEPT、CK-RESET、COV-RESET。

### CASE-PMP：PMP 观察口

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| DUT、PMP 监视器 | 响应有效 | 命中或异常响应 | `pmp[i]` 地址与模式镜像 | `FC-PMP`, `CK-PMP` |

**参与者与前置条件**：在正常与异常响应下观察 PMP 输出。

1. 施加请求。
2. 比较 `pmp[i].addr` 与 `resp[i].paddr`，`pmp[i].mode` 与 `dmode`。

**验收标准**：三路观察口一致；引用 P-PMP、CK-PMP、COV-PMP。

### CASE-CONFIG：配置空间

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| CSR、DUT、checker | 可切换 translateEnable 与 s2xlate | 不同 CSR 配置 | 翻译透传或拼接、pbmt 选择变化 | `FC-ACCESS`, `CK-COVER-CONFIG` |

**参与者与前置条件**：遍历 translateEnable=0/1 与 s2xlate 编码。

1. 切换配置并发出请求。
2. 观察地址与 pbmt。

**验收标准**：各配置分箱命中且结果正确；引用 P-ACCESS-CHECK、CK-COVER-CONFIG、COV-CONFIG。

<!-- rtl2spec: {"config": "Generic", "date": "2026-12-10", "generation_status": "provided", "module": "TLB_3", "rtl_sha256": "7bc63a9105260fcd5f5412fe7a367ecb1e9432874139dfb424830835bc298784", "source_baseline": "d504bec3ab75c1ee6e060436bf576bff36bbf2e93b1a1e9a1434c03dce4e036f", "template_version": "v6.0.0"} -->
