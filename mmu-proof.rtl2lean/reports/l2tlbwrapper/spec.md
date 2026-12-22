
# L2TLBWrapper 设计与功能检测点文档

> 模板结构版本：v6.0.0

## 文档摘要

**模块职责**

L2TLBWrapper 是香山二级 TLB 的集成外壳与 MBIST 旁路封装。它把一个 L2TLB 功能实例的端口原样暴露到顶层，额外插入 19 路性能计数的两级寄存器流水，并把 21 组 SRAM BIST 通道与 2 个时钟门控 BIST 控制透传到内部存储宏。职责边界止于片上内存请求/响应通道：不包含内存控制器、CSR 寄存器堆、时钟生成或页表格式定义。

**输入与生产者**

- `tlb0.req`、`tlb1.req`：由前端取指和访存 TLB 客户端提供，携带虚拟页号与两阶段翻译类型。
- `mem.d`：由下游内存路径提供，返回页表读取数据及其源标识。
- `mmu.sfence`、`mmu.wfi`：由执行/提交逻辑提供，用于地址翻译失效和等待安全。
- `csr.tlb`、`csr.distribute`：由 CSR 模块提供，携带 satp/vsatp/hgatp、特权、PBMT/PMM/MBMC 和 PMP 配置。
- `dft.bore`、`dft.bore1`、`dft.bore2`、`dft.sram`、`dft.cg`：由 MBIST/DFT 控制器提供，用于存储宏测试。
- `control.clock`、`control.reset`：由时钟与复位控制提供。

**输出与消费者**

- `tlb0.resp`、`tlb1.resp`：由前端 TLB 客户端消费，返回一/二阶段页表项、权限与异常标志。
- `mem.a`：由下游内存路径消费，发出页表读取请求。
- `mmu.wfi_safe`：由执行/提交逻辑消费，表示翻译侧已无在途页表内存访问。
- `perf`：由性能监控器消费，输出 19 路 6 位事件值。
- `dft.bore.ack/outdata`：由 MBIST 控制器消费，返回存储宏测试结果。

**关键概念**

- **两阶段翻译**：请求可只走 VS 阶段、只走 G 阶段、同时走两阶段或不做地址翻译，由 `s2xlate` 编码与 CSR 模式共同决定。
- **L2 TLB 缓存**：内部缓存页表项及其派生信息，命中时直接返回，未命中时进入页表遍历与重放。
- **Miss Queue**：保存尚未完成的未命中请求，待页表数据回填后重新查询缓存。
- **硬件预取**：在首次未命中后记录最近 4 个 4 KiB 行，并试探下一行。
- **flush**：sfence 或 CSR 改变触发的一次性失效窗口，期间停止发出新的页表内存请求并清除待处理记录。
- **BIST 旁路**：三组存储宏测试通道通过内部 BIST 管道访问 L1/L0/bitmap 等 SRAM。

**关键延迟与容量**

- 典型时延：`tlb*.resp` 为寄存器输出且取决于命中、未命中、页表遍历与内存往返，不是固定拍数；本证据未给出精确周期，见 `OPEN-LAT-01`。
- 吞吐与容量：入口可同时在两端口各接受一个请求；未完成客户端请求计数上限为 40；Miss Queue 40 项；预取历史 4 项；内存源标识 16 个；性能通道 19 路且每路两级寄存。
- 存储宏结构：L1 阵列 4×786 位，L0 阵列 64×114 位，bitmap 阵列 32×90 位。

**验证范围**

覆盖入口接受与优先级、命中响应与两端口响应消费差异、未命中重放、内存请求门控与地址对齐、sfence/CSR flush、CSR 配置与实时预取翻译类型、WFI 安全、性能流水和 BIST 空操作隔离。未覆盖精确延迟、缓存替换策略、页表遍历逐级行为、PMP 故障语义和实际 BIST 时序。

**开放项**

`OPEN-LAT-01`、`OPEN-MISS-01`、`OPEN-PMP-01`、`OPEN-PREF-01`、`OPEN-BIST-01`、`OPEN-RESET-01`、`OPEN-FORMAL-01`、`OPEN-SIM-01`。全部状态与关闭动作见“Sign-off 与开放项”。

## 设计概览

### 职责与边界

DUT 把 `tlb0.req`、`tlb1.req` 的翻译请求汇聚到一个内部 L2TLB 实例，并把该实例的响应、内存通道、配置、flush、WFI 与性能输出映射到顶层。除性能计数两级寄存外，顶层不存在独立的数据变换、缓冲或仲裁逻辑；所有请求接受、未命中处理、响应产生和存储阵列均由内部 L2TLB 及其子模块完成。DUT 不负责 CSR 写入协议、内存一致性、页表格式合法性或 MBIST 测试向量生成。E-RTL-TOP、E-RTL-PORTS。

### 事务模型

1. **产生**：前端客户端在 `tlb*.req.valid` 有效时给出 VPN 与 `s2xlate`；sfence 与 CSR 改变由执行/控制侧产生；内存响应由下游在 `mem.d.valid` 时给出，且没有反压。
2. **接受**：`tlb*.req.ready` 由内部仲裁与在途计数共同决定；端口 0 在目标接受且计数未满时优先，端口 1 仅在端口 0 未请求时被接受。被接受当拍未命中并不阻塞入口，未命中请求转入 Miss Queue 或页表遍历。
3. **处理**：命中请求经缓存响应选择送回原端口；未命中请求排入 Miss Queue，并通过 PTW/LLPTW/HPTW 发出页表内存读取；回填后重新查询缓存。HPTW、LLPTW 和 Miss Queue 的维修请求优先于新的客户端请求，预取优先级最低。
4. **完成**：`tlb0.resp.valid` 与 `tlb0.resp.ready` 同时有效表示完成；`tlb1.resp` 没有 ready，`valid` 有效即视为被消费。响应携带页表项、权限和 pf/af/gpf/gaf 异常标志。
5. **取消与恢复**：sfence 或任一 CSR changed 产生 flush。flush 期间不发出新的 `mem.a`，清空 Miss Queue 与预取历史，使未完成的页表遍历结果失效，并把在途内存响应标记为丢弃；已经在 `tlb*.resp` 上有效的响应不被组合撤回，仍按各自握手被消费。

### 数据与控制通路

| 逻辑接口 | 生产者 / 消费者 | 方向 | 事务阶段 | 有效与背压约束 |
| --- | --- | --- | --- | --- |
| `control.clock` | 时钟控制 / DUT | 控制 | 全程 | 单时钟域，上升沿采样 |
| `control.reset` | 复位控制 / DUT | 控制 | 全程 | 异步高有效；释放后需保持输入确定，见 `OPEN-RESET-01` |
| `tlb0.req` | 前端客户端 / DUT | 输入 | 产生、接受 | ready/valid；未 ready 时生产者须保持 payload |
| `tlb0.resp` | DUT / 前端客户端 | 输出 | 完成 | valid/ready；ready 低时 payload 保持 |
| `tlb1.req` | 前端客户端 / DUT | 输入 | 产生、接受 | ready/valid；未 ready 时生产者须保持 payload |
| `tlb1.resp` | DUT / 前端客户端 | 输出 | 完成 | 仅 valid，无 ready；消费者必须当拍接收 |
| `mem.a` | DUT / 下游内存 | 输出 | 目标接受 | valid/ready；flush 或 WFI 期间 valid 强制为低 |
| `mem.d` | 下游内存 / DUT | 输入 | 响应消费 | 仅 valid，无 ready；每个有效响应当拍消费 |
| `mmu.sfence` | 执行/提交 / DUT | 控制 | 取消与恢复 | 命令脉冲；没有 ready |
| `mmu.wfi` | 执行/提交 / DUT | 控制 | 取消与恢复 | 电平请求；`wfi_safe` 为响应 |
| `csr.tlb` | CSR / DUT | 控制 | 配置 | 配置被寄存后生效；changed 视为脉冲 |
| `csr.distribute` | CSR / DUT | 控制 | 配置 | 写使能、地址与数据；用于 PMP 配置 |
| `perf` | DUT / 性能监控 | 输出 | 观测 | 连续输出，无握手 |
| `dft.bore` | MBIST/DFT / DUT | 测试 | 测试访问 | BIST 与功能访问互斥，正常功能须置无效 |
| `dft.bore1` | MBIST/DFT / DUT | 测试 | 测试访问 | BIST 与功能访问互斥，正常功能须置无效 |
| `dft.bore2` | MBIST/DFT / DUT | 测试 | 测试访问 | BIST 与功能访问互斥，正常功能须置无效 |
| `dft.sram` | MBIST/DFT / DUT | 测试 | 测试访问 | SRAM hold/bypass/时钟控制，正常功能置无效 |
| `dft.cg` | MBIST/DFT / DUT | 测试 | 测试访问 | 时钟门控 BIST 控制，正常功能置无效 |

正常路径是 `tlb*.req` 进入内部请求仲裁与缓存查询，命中经响应选择回到 `tlb*.resp`。未命中路径经 Miss Queue 与页表遍历产生 `mem.a`，`mem.d` 返回数据后回填缓存并重放。控制路径是 `mmu.sfence`、`csr.tlb` 改变和 `mmu.wfi`：前者产生 flush，中间者更新翻译配置，后者在无在途页表访问时给出 `wfi_safe`。被取消事务的去向是：不再发出新内存请求、队列记录被清除、已发出的响应被内部吸收而不形成新的客户端完成。E-RTL-TOP、E-RTL-ARB1、E-RTL-RESP、E-RTL-MEM、E-RTL-FLUSH、E-RTL-WFI。

### 关键资源与冲突

| 资源 | 类型 / 容量 | 写入 / 产生 | 读取 / 消费 | 冲突 / 优先级 | 观测点 |
| --- | --- | --- | --- | --- | --- |
| 客户端在途计数 | 计数器 / 上限 40 | 端口请求被接受时加 | 响应被消费时减 | 达到 40 时两个请求端口的 ready 均可能为低 | `tlb*.req.ready`、`tlb*.resp.valid` |
| Miss Queue | 队列 / 40 项 | 缓存未命中的客户端或 LLPTW 请求 | 页表回填后的重放 | 满时阻塞未命中入队并反压缓存响应 | `tlb*.resp.valid`、内部重放请求 |
| 预取历史 | 寄存器组 / 4 项 4 KiB 行 | 首次未命中响应 | 预取去重判断 | 预取请求优先级最低，不阻塞客户端 | 内部预取请求 |
| PtwCache L1 阵列 | SRAM / 4×786 位 | 页表回填与失效 | 命中查询 | 与 L0、bitmap 共享内存仲裁 | `mem.a`、`mem.d` |
| PtwCache L0 阵列 | SRAM / 64×114 位 | 页表回填与失效 | 命中查询 | 与 L1 同时被查询 | `mem.a`、`mem.d` |
| Bitmap 阵列 | SRAM / 32×90 位 | bitmap 模式回填 | bitmap 查询 | 与 PTW/LLPTW/HPTW 共享内存仲裁 | `mem.a`、`mem.d` |
| 页表内存请求仲裁 | 组合仲裁 / 4 源 | PTW、LLPTW、HPTW、bitmap | `mem.a` | 固定优先级 PTW > LLPTW > HPTW > bitmap | `mem.a.valid/ready` |
| 响应源跟踪 | 寄存器组 / 16 个源标识 | `mem.a` 发出 | `mem.d` 返回 | 同源多响应视为冲突，按源标识丢弃或归并 | `mem.d` |
| 性能流水 | 寄存器 / 19×2 | 内部性能值 | 性能输出 | 无冲突，无复位 | `perf` |
| BIST 管道 | 测试通道 / 3 组 | BIST 控制器 | BIST 控制器 | 与功能访问互斥 | `dft.*` |

资源容量来自名称与实例结构：Miss Queue 由 40 项队列构成，预取历史显式保存 4 个旧行，`tlbCounter` 与 40 比较，PtwCache 包装 4×786、64×114 与 32×90 的存储宏。E-RTL-MQ、E-RTL-QUEUE40、E-RTL-PREF、E-RTL-L2TLB、E-RTL-SRAM、E-RTL-MBIST。

### 时序与状态

入口 ready 是组合信号，取决于端口优先级、内部请求仲裁、在途计数和缓存入口 ready；接受发生在 valid 与 ready 同为高的上升沿。命中响应、未命中重放响应和页表遍历响应都经过响应选择后寄存输出，因此到 `tlb*.resp` 的延迟随命中/未命中路径变化，不能按固定拍数断言。`tlb0.resp` 必须等待 ready，`tlb1.resp` 没有 ready，任何有效响应都必须在当拍被消费者接收。`mem.a` 的 valid 是内部内存仲裁输出与 `~flush & ~wfi_req_delayed` 的组合，ready 低时保持请求；`mem.d` 没有 ready，下游必须保证每个有效响应只出现一次且对应已发出的请求。

复位为异步高有效。绝大多数功能寄存器在复位时清零，但 sfence/CSR 复制寄存器和性能流水寄存器没有复位端口，`flush` 与 `perf` 在复位释放后的前两个时钟沿之前可能不是确定值，验证环境应先保持复位并驱动 sfence/CSR changed 为低至少两个时钟，见 `OPEN-RESET-01`。公开协议编码只有 `s2xlate`、响应权限位和 pf/af/gpf/gaf 异常标志，详见附录 B。E-RTL-TOP、E-RTL-FLUSH、E-RTL-CSR、E-RTL-RESP、E-RTL-PERF。

```mermaid
flowchart LR
    P0[TLB 客户端 0]
    P1[TLB 客户端 1]
    C0[TLB 客户端 0]
    C1[TLB 客户端 1]
    M[下游内存]
    S[执行/CSR 控制]
    subgraph DUT["L2TLBWrapper"]
        RA[请求接受与优先级]
        CACHE[L2 缓存与页表项]
        MQ[未命中队列与遍历]
        RESP[响应选择]
        CTRL[flush / WFI / CSR]
        PERF[性能两级流水]
    end
    P0 -->|tlb0.req| RA
    P1 -->|tlb1.req| RA
    RA --> CACHE
    CACHE -->|命中| RESP
    CACHE -->|未命中| MQ
    MQ -->|mem.a| M
    M -->|mem.d| MQ
    MQ --> CACHE
    RESP -->|tlb0.resp| C0
    RESP -->|tlb1.resp| C1
    S -.->|sfence / csr / wfi| CTRL
    CTRL -.-> RA
    CTRL -.-> MQ
    CTRL -.-> PERF
```

## 功能行为

### P-REQ-ACCEPT：双端口请求接受与优先级

DUT 在一个时钟域内接受两个客户端端口的翻译请求，并把它们与内部维修、预取流量一起送入缓存。

**激励条件**：`tlb0.req.valid` 或 `tlb1.req.valid` 为高，payload 中 `vpn` 与 `s2xlate` 稳定；复位已释放；客户端在途计数未达到 40；内部请求仲裁的下游缓存入口可接受。

**处理过程**：端口 0 的 ready 直接取内部请求仲裁的 `out_ready`；端口 1 的 ready 还要求端口 0 当前没有有效请求，因此同周期双请求时端口 0 优先，端口 1 等待。被选中的客户端请求再与 HPTW、LLPTW、Miss Queue 维修请求和预取请求竞争：维修请求优先级高于客户端请求，预取最低；只有更高优先级源都没有请求时，客户端请求才被目标缓存接受。

**输出与状态结果**：被接受端口的 ready 与 valid 同拍为高；请求的 VPN、`s2xlate` 和来源标识进入缓存查询或被拒绝端口的请求保持原值。接受不会产生 `tlb*.resp`，也不改变页表项；允许同拍两个端口各接受一个请求，也允许只接受端口 0 而让端口 1 等待。

**时延与顺序**：ready 为组合输出，接受是单拍事件。端口之间没有公平轮转保证：端口 0 持续有效时端口 1 可以长期得不到接受。被拒绝的请求必须由生产者保持 payload 稳定，DUT 不缓存入口请求。

**边界与恢复**：在途计数达到 40 时，内部请求仲裁的 `out_ready` 变低，两个端口的 ready 都可能为低；flush 当拍同理会抑制目标接受。复位释放后需要两个时钟沿使 sfence/CSR 复制寄存器确定，见 `OPEN-RESET-01`。不适用配置裁剪：本行为无参数门控。

**配置裁剪**：无参数或 CSR 位关闭该接受路径；两端口结构由生成 RTL 固定为各一个请求子通道。

**证据**：E-RTL-ARB2、E-RTL-ARB5、E-RTL-ARB1、E-RTL-L2TLB。

### P-HIT-RESP：命中响应与两端口响应消费

缓存命中后，DUT 把页表项与权限信息选择到原请求端口，形成客户端可见的翻译完成。

**激励条件**：一个已接受的请求在缓存中命中；响应选择器没有更高优先级的页表遍历或 LLPTW 响应占用；端口 0 的 `tlb0.resp.ready` 为高（端口 1 无需 ready）。

**处理过程**：缓存响应携带来源标识，响应选择按来源把命中结果分到端口 0 或端口 1，再经每端口的响应仲裁寄存输出。响应 payload 包括 `s2xlate`、一级/二级页表项字段、权限位以及 pf/af/gpf/gaf 异常标志。

**输出与状态结果**：对应端口的 `resp.valid` 为高，payload 在握手完成前保持。端口 0 在 valid 与 ready 同拍时完成；端口 1 没有 ready，valid 为高的当拍即被视为完成并被消费者取走。命中不会产生 `mem.a`，也不会入 Miss Queue。

**时延与顺序**：响应为寄存输出，延迟取决于缓存流水与响应仲裁，未给出固定拍数。同一端口的多个响应按内部选择顺序逐个输出；不同端口可并行输出。`tlb1.resp` 不能被反压，消费者必须始终有接收能力，否则响应会丢失。

**边界与恢复**：在响应已经有效时发生 flush，DUT 不会把该 valid 组合撤回；已有效的端口 0 响应仍需 ready 完成，端口 1 响应仍按 valid 完成。`tlb1.resp` 没有 ready 是结构性边界，不是可配置裁剪。命中响应的精确延迟见 `OPEN-LAT-01`。

**配置裁剪**：无参数关闭命中响应；`s2xlate` 和页表项字段宽度由生成 RTL 固定。

**证据**：E-RTL-RESP、E-RTL-RESP0、E-RTL-RESP3、E-RTL-TOP。

### P-MISS-WALK：未命中排队、页表遍历与重放

缓存未命中的客户端请求不会要求客户端重试，而是由 DUT 内部保存并驱动页表遍历，回填后重新查询。

**激励条件**：客户端请求被缓存接受但查询未命中；请求不是 HPTW 内部请求；Miss Queue 未满；页表遍历或 LLPTW 可接受工作。

**处理过程**：未命中响应按请求类型进入 Miss Queue 或直接触发页表遍历；Miss Queue 保存 VPN、`s2xlate`、来源和是否 LLPTW 等重放信息。页表遍历通过 `mem.a` 读取页表，`mem.d` 返回数据后回填 PtwCache；Miss Queue 中的请求在回填后重新送入缓存查询，最终以命中响应完成。HPTW 与 LLPTW 的页表访问和客户端未命中共享内存仲裁。

**输出与状态结果**：客户端最终在 `tlb*.resp` 上收到页表项或异常标志；Miss Queue 条目在重放完成或 flush 时释放。未命中期间客户端在途计数保持占用，因此入口不会因单个未命中而无限接收新请求。

**时延与顺序**：未命中延迟远大于命中，且随页表级数、内存往返和队列占用变化，未给出固定拍数。Miss Queue 按入队顺序重放；LLPTW/HPTW 的维修请求优先于新的客户端请求。缓存响应只有在 Miss Queue 能接收时才被消费，队列满会反压未命中处理。

**边界与恢复**：Miss Queue 容量为 40；满时新的未命中不能入队。flush 清空 Miss Queue 并使未完成遍历结果失效；已经发出的内存响应由 flush 标记吸收，不形成新的客户端完成。未命中与 flush 同拍时的取舍以 flush 优先。精确遍历分级与多级页表交互见 `OPEN-MISS-01`。

**配置裁剪**：两阶段翻译模式与 PBMT/bitmap 相关路径影响未命中处理；具体分支未全部复核，见 `OPEN-MISS-01` 和 `OPEN-PMP-01`。

**证据**：E-RTL-MQ、E-RTL-QUEUE40、E-RTL-PTW、E-RTL-MEM、E-RTL-RESP3。

### P-MEM-ISSUE：页表内存请求发出与响应吸收

DUT 把页表遍历、LLPTW、HPTW 和 bitmap 的读取请求仲裁为单一 `mem.a` 通道，并在控制条件下抑制发出。

**激励条件**：至少一个内部消费者有页表读取请求；`mem.a.ready` 为高；`flush` 为低；延迟后的 WFI 请求为低。

**处理过程**：四个内部来源按固定优先级 PTW > LLPTW > HPTW > bitmap 选出一个，地址低 6 位被清零形成 64 字节对齐的读请求，源标识随地址一起发出。`mem.a.valid` 是仲裁输出 valid 与 `~flush & ~wfi_req_delayed` 的与；`mem.a.ready` 同时反压仲裁器和内部消费者。

**输出与状态结果**：被接受的请求在 `mem.a` 上出现，`source` 标识用于匹配 `mem.d` 返回；地址对齐使低 6 位恒为 0。`mem.d.valid` 有效时 DUT 当拍消费，返回数据的源标识与在途表匹配；`source[3]` 为 1 的响应不进入普通缓存回填路径。

**时延与顺序**：`mem.a.valid` 为组合门控，flush 或 WFI 可以在仲裁输出有效时仍把 valid 拉低；`mem.a.ready` 反压会同时阻塞四个来源。`mem.d` 没有 ready，下游必须每个有效响应只给一次，且不得在 DUT 未发出请求时返回数据。内存响应按源标识匹配，不保证与请求发出顺序相同。

**边界与恢复**：flush 和 WFI 优先于内存请求发出；flush 当拍不发出新请求。`mem.d` 与 flush 同拍时，响应仍被吸收但不用于形成新的客户端完成。下游响应必须对应已发出的源标识，这是环境假设而非 DUT 能检查的义务。精确的源标识分配见 `OPEN-MISS-01`。

**配置裁剪**：无参数关闭内存通道；bitmap 模式影响 bitmap 来源是否参与仲裁。

**证据**：E-RTL-MEM、E-RTL-MEMRDY、E-RTL-WFI、E-RTL-ARB1。

### P-SFENCE-FLUSH：sfence 与 CSR 改变触发的失效窗口

sfence 命令或任一翻译相关 CSR 改变会产生一次 flush，清除待处理翻译并阻止新的页表内存访问。

**激励条件**：`mmu.sfence.valid` 为单周期脉冲，或 `csr.tlb` 的 satp/vsatp/hgatp/priv_virt changed 之一有效；两者都经过寄存器延迟后形成 `flush`。

**处理过程**：sfence 先经一级延迟，再复制到多个内部消费者；CSR 改变同样先寄存再复制。`flush` 是复制后 changed/valid 位的组合或。flush 当拍：`mem.a.valid` 与 `mem.a.ready` 均被强制为低；Miss Queue 被清空；预取历史被清空；页表遍历的未完成记录被置为失效；在途内存响应被标记为丢弃；客户端在途计数清零。

**输出与状态结果**：flush 期间不产生新的 `mem.a` 请求；Miss Queue 与预取历史回到空；已发出内存访问的返回数据被吸收而不写入新的有效页表项。已经在 `tlb*.resp` 上有效的响应不被撤回，端口 0 仍需 ready，端口 1 仍按 valid 完成。flush 结束后，新请求使用新的 CSR 配置和空的队列状态。

**时延与顺序**：sfence 与 CSR changed 到 `flush` 之间有两级寄存器延迟；flush 的持续时间等于 changed/valid 脉冲宽度，RTL 不做边沿检测。若 changed 持续多个周期，flush 也会持续多个周期并持续阻塞内存请求。flush 与正常请求同拍时 flush 优先。

**边界与恢复**：在途页表访问的响应会被丢弃，因此客户端不会收到基于旧配置的迟到结果；但已经呈现的响应不被撤回。复位期间 sfence/CSR 复制寄存器没有复位值，flush 可能不确定，见 `OPEN-RESET-01`。`csr.tlb.*_changed` 必须按脉冲驱动，见“Assume”。

**配置裁剪**：flush 源由 RTL 固定为 sfence 与五个 changed 位；没有 CSR 位可以关闭单个 flush 源。

**证据**：E-RTL-FLUSH、E-RTL-CSR、E-RTL-MQ、E-RTL-PREF、E-RTL-MEM。

### P-CSR-CONFIG：翻译配置的寄存与实时使用

DUT 接收 satp/vsatp/hgatp、特权、PBMT、PMM、MBMC 和 PMP 配置，并把它们用于页表遍历、权限判断和预取类型生成。

**激励条件**：`csr.tlb` 各字段稳定；`csr.tlb.*_changed` 在配置更新时给出脉冲；`csr.distribute` 在 PMP 更新时给出写使能、地址和数据。

**处理过程**：所有 `csr.tlb` 字段先经过一级寄存器，再复制给内部使用者；因此同一拍改变不会组合穿透到页表遍历。satp/vsatp/hgatp 的模式、ASID/VMID 和 PPN 用于选择翻译阶段与页表基址；特权与 mxr/sum/vmxr/vsum 用于权限判断；PBMTE 用于内存类型；PMM/MBMC 用于安全与 bitmap 模式；distribute 写直接进入 PMP 配置路径。预取请求的 `s2xlate` 在预取发出时按当前 `priv_virt` 与 vsatp/hgatp 模式实时计算，而不是沿用原始请求的值。

**输出与状态结果**：配置改变后，后续请求与页表遍历使用新值；已经发出的内存访问和已经有效的响应不追溯修改。`csr.tlb.*_changed` 同时参与 flush，使旧配置下的未完成翻译失效。PMP 配置影响页表读取的 load/mmio 判定；具体故障传播见 `OPEN-PMP-01`。

**时延与顺序**：`csr.tlb` 到内部使用者至少一级寄存器；changed 到 flush 为两级寄存器。配置输入在 changed 有效前后必须保持稳定，直到被寄存。多个 CSR 字段同一拍改变时，flush 只产生一个窗口。

**边界与恢复**：配置改变不会清除已经有效的客户端响应；它通过 flush 清除未完成翻译。复位释放后配置寄存器需要时钟沿才能确定，见 `OPEN-RESET-01`。PMP 写入与功能访问同拍时的优先级未完全复核，见 `OPEN-PMP-01`。

**配置裁剪**：PBMT、PMM、MBMC、PMP 的存在由生成 RTL 固定；没有顶层参数可以裁剪这些字段。

**证据**：E-RTL-CSR、E-RTL-FLUSH、E-REL-7F20BDF168DC、E-RTL-PREF。

### P-PREFETCH：四行历史的下一行预取

DUT 在首次未命中后记录最近访问的 4 KiB 行，并试探下一行，以减少顺序访问的后续未命中。

**激励条件**：一个首次请求（`isFirst`）的缓存响应有效且被消费，响应不是命中或响应本身标记为预取，且来源不是内部预取源；预取历史未记录相同的下一行。

**处理过程**：预取逻辑从当前 VPN 计算下一 4 KiB 行（`vpn[37:3] + 1`），与 4 个历史行比较；不重复时才产生预取请求。预取请求的 `s2xlate` 按当前 `priv_virt`、vsatp/hgatp 模式实时生成。预取请求以最低优先级进入缓存查询；其响应来源标识为内部预取，不送回 `tlb*.resp`，也不进入 Miss Queue。

**输出与状态结果**：预取命中会更新缓存状态但不产生客户端响应；预取未命中不会触发页表遍历，只被内部吸收。历史记录在预取请求被目标接受时更新，flush 清空历史。预取不改变客户端在途计数。

**时延与顺序**：预取在客户端请求之后竞争缓存入口，优先级低于客户端请求；因此不会推迟已有客户端请求，但可能被长期饥饿。历史只有 4 项，超出后按轮转覆盖。

**边界与恢复**：历史满或重复行时不再发预取；flush 清空历史；复位后历史为空。预取的缓存填充副作用未被完整追踪，见 `OPEN-PREF-01`。

**配置裁剪**：预取的 `s2xlate` 编码随当前 CSR 模式变化；没有 CSR 位直接关闭预取。

**证据**：E-RTL-PREF、E-RTL-ARB1、E-RTL-CSR。

### P-WFI-SAFE：WFI 请求与安全响应

DUT 在收到 WFI 请求后停止发出新的页表内存请求，并在没有在途页表响应时给出安全指示。

**激励条件**：`mmu.wfi.req` 为高；复位已释放；`mem.d` 没有尚未吸收的页表响应。

**处理过程**：`wfi.req` 先经一级寄存器形成延迟请求，该延迟请求直接参与 `mem.a.valid` 的门控。安全输出再把“延迟请求为高且 16 个在途响应标记全为 0”寄存一级，形成 `wfi_safe`。因此在途响应全部吸收后，`wfi_safe` 才为高。

**输出与状态结果**：`mem.a.valid` 在延迟请求为高时强制为低；`wfi_safe` 为高表示没有在途页表内存访问。`wfi_safe` 不是对客户端响应的确认，也不清空 Miss Queue；未完成的客户端请求仍可在缓存命中或重放后完成。

**时延与顺序**：WFI 请求到 `mem.a` 门控有一级寄存器延迟，到 `wfi_safe` 有两级寄存器延迟。若持续有页表响应返回，`wfi_safe` 会持续为低。请求撤销后，`mem.a` 门控在下一拍释放。

**边界与恢复**：WFI 优先于新的 `mem.a` 请求，但不影响 `mem.d` 的当拍吸收。flush 与 WFI 同时有效时两者都阻止新请求。复位释放后 `wfi_safe` 的初始值取决于无复位的性能相关寄存器，未仿真确认，见 `OPEN-RESET-01`。

**配置裁剪**：无参数关闭 WFI；16 个在途响应标记由内存通道固定。

**证据**：E-RTL-WFI、E-RTL-MEM。

### P-PERF-PIPE：性能计数两级寄存

DUT 把内部 19 路 6 位性能值各延迟两拍后输出，避免性能信号直接组合引出。

**激励条件**：时钟上升沿；内部性能值有效。

**处理过程**：每个 `perf` 通道有两级寄存器：第一级采样内部值，第二级采样第一级。19 路并行，互不影响。寄存器没有复位端口，只有可选的初始化随机化。

**输出与状态结果**：`perf[k]` 输出第二级寄存值，因此相对内部值固定延迟两个时钟沿。输出没有握手、有效位或错误位；值宽固定 6 位，溢出按 6 位截断（由内部计数宽度决定）。

**时延与顺序**：固定两级寄存器延迟；每拍更新，吞吐为每周期一个新值。复位不影响该流水，复位释放后前两个时钟沿之前输出可能不确定。

**边界与恢复**：flush 不清空性能流水；复位不重置性能流水。精确的内部事件到通道映射未在本次复核中展开，见 `OPEN-LAT-01`。

**配置裁剪**：19 路通道由生成 RTL 固定，无参数裁剪。

**证据**：E-RTL-PERF、E-RTL-PERF-ASSIGN、E-RTL-TOP。

### P-DFT-BIST：存储宏 BIST 旁路

DUT 把三组 MBIST 通道和 SRAM 控制信号透传到内部存储宏，使测试控制器可以读写 L1、L0、bitmap 等阵列。

**激励条件**：`dft.bore*.all` 或 `dft.bore*.req` 有效，且 `dft.bore*.array` 选中目标宏；`dft.sram` 的 hold/bypass/clock 控制处于测试允许状态。

**处理过程**：三组 BIST 通道分别覆盖不同地址宽度的存储组；BIST 管道在请求被接受后寄存地址、写使能、字节使能、写数据和读地址，选中对应 SRAM 宏，并返回 ack 与 outdata。BIST 传输与正常缓存访问共用存储宏，因此测试时必须停止功能流量。

**输出与状态结果**：被选中的宏返回 `ack` 和 `outdata`；未选中宏不应答。正常功能模式下 BIST 请求为低时，功能访问不受影响。`dft.sram` 的 bypass、hold 和时钟控制改变存储宏行为，具体有效极性未在文档中确认。

**时延与顺序**：BIST ack/outdata 相对请求有内部寄存延迟；不同组的地址宽度不同（6、3、7 位等），但协议一致。多个 BIST 组同时请求时的互斥由外部测试控制器保证。

**边界与恢复**：BIST 与功能访问冲突时结果未定义，必须外部互斥；复位期间 BIST 寄存器清零。正常功能须把 BIST 请求和 bypass 置于无效值，具体 tie-off 见 `OPEN-BIST-01`。

**配置裁剪**：BIST 组数与端口由生成 RTL 固定；没有 CSR 位关闭 BIST。

**证据**：E-RTL-MBIST、E-RTL-SRAM、E-RTL-TOP。

## 验证策略与 Testplan

### 验证策略

本设计的大部分行为位于内部 L2TLB 与存储阵列，顶层只做直连和性能流水，因此验证采用分层策略：顶层用协议断言和 scoreboard 检查入口/响应/内存握手、优先级、flush 与 WFI 的可观察结果；内部未命中重放和页表遍历用定向场景和参考模型比对页表项与异常标志；配置和 BIST 用组合场景覆盖。由于没有运行任何工具，所有属性、覆盖和场景均为 Planned/Unrun。

**优先级原则**

- `P0`：响应丢失、端口 1 无 ready、flush 后旧响应被误用、在途计数死锁、`mem.a`/`mem.d` 不匹配。
- `P1`：40 项上限、Miss Queue 满、优先级饥饿、CSR 延迟、WFI 安全、预取去重。
- `P2`：性能流水延迟、BIST 空操作隔离、复位后前两拍不确定性的观测。

### 验证架构与采样点

| 组件 | 责任 | 输入 / 输出 | 采样点或工件 |
| --- | --- | --- | --- |
| `stimulus` | 产生合法和边界的 TLB 请求、sfence、CSR 改变、WFI 与内存响应 | `tlb*.req`、`mmu.*`、`csr.*`、`mem.d` | 每拍驱动并在未 ready 时保持 payload |
| `monitor` | 采集入口接受、响应完成、内存请求/响应、flush 和 WFI 事件 | 全部逻辑接口 | transaction 记录与时间戳 |
| `checker` | 检查端口优先级、响应路由、地址对齐、flush 吸收和计数上限 | monitor / reference model | 断言与 scoreboard 结果 |
| `reference model` | 维护页表项、权限和异常标志的期望值 | CSR 配置与内存数据 | 与 `tlb*.resp` 比对 |
| `formal harness` | 约束时钟、复位、输入稳定性和合法响应 | DUT / assumptions | 属性编译工件（未生成） |

### 功能分组

`<FG-API>`

- FC-INPUT-CONTRACT：入口 ready/valid、payload 保持、端口 1 无响应 ready、内存响应无 ready 的协议风险。

`<FG-CORE>`

- FC-BEHAVIOR：命中响应、未命中重放、预取和性能流水的功能正确性。
- FC-MEMORY：`mem.a` 门控、地址对齐、源标识匹配和 WFI 安全。

`<FG-RECOVERY>`

- FC-RECOVERY：sfence/CSR flush 对在途事务、队列和响应的取消与恢复。
- FC-CONFIG：CSR 寄存、实时预取类型和配置切换后的新事务行为。

`<FG-DFT>`

- FC-DFT：BIST 通道选择、应答和功能模式隔离。

### Testplan

| 优先级 | FC | CK | Style | 关联行为 | 检查机制 | 激励 / 前置条件 | 可观察结果 | Coverage / 场景 | 关闭标准 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| P0 | `FC-INPUT-CONTRACT` | `CK-REQ-HANDSHAKE` | Assume | `P-REQ-ACCEPT` | Assertion | 复位释放两拍后，`tlb*.req` 在未 ready 时保持 payload | `tlb*.req.ready/valid` | `COV-NORMAL` / `CASE-NORMAL` | 连续 1000 次随机接受中无 payload 变化违规 |
| P0 | `FC-BEHAVIOR` | `CK-REQ-PRIORITY` | Assert | `P-REQ-ACCEPT` | Assertion | 两端口同拍有效且端口 0 持续有效 | `tlb0.req.ready`、`tlb1.req.ready` | `COV-BOUNDARY` / `CASE-BOUNDARY` | 端口 0 有效时端口 1 ready 不得为高 |
| P0 | `FC-BEHAVIOR` | `CK-RESP-PORT` | Assert | `P-HIT-RESP` | Scoreboard | 构造端口 0 和端口 1 的命中请求 | `tlb*.resp.valid` 与 payload | `COV-NORMAL` / `CASE-NORMAL` | 响应来源与请求端口一致且页表项匹配 |
| P0 | `FC-INPUT-CONTRACT` | `CK-RESP-P1-NOREADY` | Assert | `P-HIT-RESP` | Assertion | 端口 1 持续有响应且消费者始终接收 | `tlb1.resp.valid` | `COV-NORMAL` / `CASE-NORMAL` | 端口 1 响应无丢失且无 ready 依赖 |
| P0 | `FC-BEHAVIOR` | `CK-MISS-REPLAY` | Seq | `P-MISS-WALK` | Scoreboard | 构造缓存未命中并返回页表数据 | `mem.a`、`mem.d`、`tlb*.resp` | `COV-NORMAL` / `CASE-NORMAL` | 未命中请求最终收到正确页表项且无重复响应 |
| P0 | `FC-MEMORY` | `CK-MEM-GATE` | Assert | `P-MEM-ISSUE` | Assertion | flush 或 WFI 有效时内部仍有内存请求 | `mem.a.valid/ready` | `COV-BOUNDARY` / `CASE-BOUNDARY` | 门控期间 `mem.a.valid` 恒为低 |
| P0 | `FC-MEMORY` | `CK-MEM-ALIGN` | Assert | `P-MEM-ISSUE` | Assertion | 任意地址的页表读取 | `mem.a.address` | `COV-NORMAL` / `CASE-NORMAL` | 每次 `mem.a` 地址低 6 位为 0 |
| P0 | `FC-INPUT-CONTRACT` | `CK-D-BITS` | Assume | `P-MEM-ISSUE` | Assertion | 下游返回与已发请求匹配的 `mem.d` | `mem.d.valid`、`source` | `COV-NORMAL` / `CASE-NORMAL` | 每个响应只出现一次且源标识在已发集合内 |
| P0 | `FC-RECOVERY` | `CK-FLUSH-DRAIN` | Seq | `P-SFENCE-FLUSH` | Assertion + scoreboard | 先发出未完成页表读取，再施加 sfence | `mem.a`、Miss Queue 状态、`tlb*.resp` | `COV-RECOVERY` / `CASE-RECOVERY` | flush 后无旧配置响应被当作新完成 |
| P1 | `FC-CONFIG` | `CK-CSR-LATCH` | Seq | `P-CSR-CONFIG` | Scoreboard | 改变 satp/vsatp/hgatp 并观察至少两个时钟 | `tlb*.resp`、内部页表基址 | `COV-CONFIG` / `CASE-CONFIG` | 新请求使用新配置，旧事务被 flush |
| P1 | `FC-CONFIG` | `CK-PREFETCH-HISTORY` | Seq | `P-PREFETCH` | Scoreboard | 连续首次未命中同一 4 KiB 行与下一行 | 内部预取请求 | `COV-CONFIG` / `CASE-CONFIG` | 重复下一行不再发预取，4 行历史可覆盖 |
| P1 | `FC-MEMORY` | `CK-WFI-SAFE` | Assert | `P-WFI-SAFE` | Assertion | 先在途页表响应，再拉高 WFI | `mem.a.valid`、`mmu.wfi_safe` | `COV-BOUNDARY` / `CASE-BOUNDARY` | 在途响应清零后两拍内 `wfi_safe` 为高 |
| P2 | `FC-BEHAVIOR` | `CK-PERF-PIPE` | Assert | `P-PERF-PIPE` | Assertion | 连续两个时钟沿改变内部性能值 | `perf[k]` | `COV-PERF` / `CASE-NORMAL` | 输出相对内部值固定延迟两拍 |
| P1 | `FC-DFT` | `CK-BIST-QUIESCE` | Assume | `P-DFT-BIST` | Assertion | 功能流量停止，BIST 请求有效 | `dft.bore*.ack/outdata` | `COV-DFT` / `CASE-DFT` | BIST 与功能请求不同时有效 |
| P1 | `FC-BEHAVIOR` | `CK-COVER-BOUNDARY` | Cover | `P-REQ-ACCEPT`、`P-MISS-WALK` | Coverage | 在途计数达到 40、Miss Queue 满、双端口同拍 | `tlb*.req.ready`、`tlb*.resp.valid` | `COV-BOUNDARY` / `CASE-BOUNDARY` | 三个边界分箱均在检查通过后命中 |
| P1 | `FC-RECOVERY` | `CK-COVER-RECOVERY` | Cover | `P-SFENCE-FLUSH` | Coverage | sfence 与 CSR changed 两种 flush，各有/无在途响应 | flush 窗口与后续新请求 | `COV-RECOVERY` / `CASE-RECOVERY` | 四种组合均在恢复检查通过后命中 |
| P2 | `FC-CONFIG` | `CK-COVER-CONFIG` | Cover | `P-CSR-CONFIG` | Coverage | 两阶段模式与 PBMT/bitmap 模式的代表组合 | 预取 `s2xlate` 与响应字段 | `COV-CONFIG` / `CASE-CONFIG` | 代表组合在 scoreboard 通过后命中 |
| P2 | `FC-DFT` | `CK-COVER-DFT` | Cover | `P-DFT-BIST` | Coverage | BIST 不激活与选中 L1/L0/bitmap 三种情况 | BIST ack/outdata | `COV-DFT` / `CASE-DFT` | 四个分箱在隔离检查通过后命中 |

### Coverage Summary

| Coverage ID | 目标行为 | 观察事件 | 重要取值 / 分箱 | 依赖 / 交叉 | 非法 / 忽略条件 | 有效性保护 | 关闭标准 | 状态 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `COV-NORMAL` | 正常命中、未命中重放、端口响应 | `tlb*.resp` 完成握手 | 端口 0/1、命中/未命中、页表项/异常 | 端口 × 结果 | 复位期间或未知 payload | scoreboard 通过 | 两个端口、两类结果均命中 | Planned |
| `COV-BOUNDARY` | 入口/队列/内存在途边界 | ready 等待与满条件 | 40 在途、Miss Queue 满、双端口同拍、flush/WFI 门控 | 边界 × 端口 | 非法激励或未初始化 | 边界检查通过 | 全部分箱命中且无死锁 | Planned |
| `COV-RECOVERY` | sfence/CSR flush 恢复 | flush 后首个新请求完成 | sfence/CSR changed × 有/无在途响应 | 恢复类型 × 在途历史 | 非脉冲 changed | 恢复检查通过 | 四种组合均命中 | Planned |
| `COV-CONFIG` | CSR 配置与预取类型 | 配置改变后请求完成 | satp/vsatp/hgatp 模式、PBMT、bitmap | 模式 × 请求类型 | 配置未稳定 | scoreboard 通过 | 代表组合均命中 | Planned |
| `COV-DFT` | BIST 隔离与选择 | BIST ack/outdata | 不激活、L1、L0、bitmap | 组 × 选中宏 | 功能流量未停 | 隔离检查通过 | 四个分箱均命中 | Planned |
| `COV-PERF` | 性能两级流水 | 连续时钟沿的 `perf` 输出 | 0、最大值、翻转值 | 通道 × 取值 | 复位后前两拍 | 延迟检查通过 | 代表通道与取值均命中 | Planned |

## 形式化属性契约

### 契约边界与执行条件

| 项目 | 约束或定义 | 依据 / 状态 |
| --- | --- | --- |
| 时钟与复位 | 单时钟域，`posedge clock` 采样；`reset` 异步高有效，至少保持两个时钟 | `E-RTL-TOP` / `OPEN-RESET-01` |
| X 态与未知值 | 比较前屏蔽复位后前两拍的 flush、perf 与未初始化 payload；不屏蔽稳定输入 X | `OPEN-RESET-01` |
| 公平性与等待界限 | 端口 0 优先于端口 1，维修优先于客户端；不假设端口 1 有公平等待界 | `E-RTL-ARB2`、`E-RTL-ARB5` |
| Harness 边界 | 绑定顶层端口；内存响应必须对应已发出请求；BIST 与功能互斥 | `E-RTL-MEM`、`E-RTL-MBIST` |
| 配置稳定性 | `csr.tlb` 在 changed 前后稳定直到被寄存；changed 为脉冲 | `E-RTL-CSR`、`E-RTL-FLUSH` |

### 属性实现状态

| CK | 类型 | 契约 | 当前实现 | 属性状态 | 签核状态 |
| --- | --- | --- | --- | --- | --- |
| `CK-REQ-HANDSHAKE` | Assume | 未 ready 时请求 payload 保持稳定 | 未实现 | Planned | OPEN |
| `CK-REQ-PRIORITY` | Assert | 端口 0 有效时端口 1 不得获得接受 | 未实现 | Planned | OPEN |
| `CK-RESP-PORT` | Assert | 响应来源与请求端口一致 | 未实现 | Planned | OPEN |
| `CK-RESP-P1-NOREADY` | Assert | 端口 1 每个有效响应当拍被消费 | 未实现 | Planned | OPEN |
| `CK-MISS-REPLAY` | Assert | 每个未命中请求最多一个最终响应 | 未实现 | Planned | OPEN |
| `CK-MEM-GATE` | Assert | flush/WFI 时 `mem.a.valid` 为低 | 未实现 | Planned | OPEN |
| `CK-MEM-ALIGN` | Assert | `mem.a.address[5:0] == 0` | 未实现 | Planned | OPEN |
| `CK-D-BITS` | Assume | 每个 `mem.d` 对应唯一已发源标识 | 未实现 | Planned | OPEN |
| `CK-FLUSH-DRAIN` | Assert | flush 后不形成旧配置的新完成 | 未实现 | Planned | OPEN |
| `CK-CSR-LATCH` | Assert | 配置改变后至少两拍才影响新事务 | 未实现 | Planned | OPEN |
| `CK-PREFETCH-HISTORY` | Assert | 4 行历史内的下一行不重复预取 | 未实现 | Planned | OPEN |
| `CK-WFI-SAFE` | Assert | 在途响应清零后两拍内 `wfi_safe` 为高 | 未实现 | Planned | OPEN |
| `CK-PERF-PIPE` | Assert | `perf` 等于内部值延迟两拍 | 未实现 | Planned | OPEN |
| `CK-BIST-QUIESCE` | Assume | BIST 与功能流量不同时有效 | 未实现 | Planned | OPEN |
| `CK-COVER-BOUNDARY` | Cover | 边界分箱可达 | 未实现 | Planned | OPEN |
| `CK-COVER-RECOVERY` | Cover | 恢复分箱可达 | 未实现 | Planned | OPEN |
| `CK-COVER-CONFIG` | Cover | 配置分箱可达 | 未实现 | Planned | OPEN |
| `CK-COVER-DFT` | Cover | BIST 分箱可达 | 未实现 | Planned | OPEN |

### Assume

- 复位至少保持两个时钟，释放后 `mmu.sfence.valid` 与 `csr.tlb.*_changed` 为低至少两个时钟；这是为了避开无复位的 flush 复制寄存器，见 `OPEN-RESET-01`。
- 生产者未获得 ready 时保持 `tlb*.req` 的 valid 与 payload 不变。
- 下游只在响应已发出请求时给出 `mem.d`，每个有效响应只出现一次，且源标识属于已发出集合。
- `csr.tlb.*_changed` 为单周期脉冲或至少在 flush 后被撤销；若持续为高，RTL 将持续 flush。
- BIST 与功能访问由外部控制器互斥；正常功能时 BIST 请求与 bypass 置无效。

### Assert

- `CK-REQ-PRIORITY`：`tlb0.req.valid && !tlb1.req.ready` 时，`tlb1.req` 的接受不得发生；端口 0 有效期间端口 1 ready 恒低。
- `CK-RESP-PORT`：响应中的来源标识与请求端口匹配；端口 0 响应只在 valid&ready 时完成，端口 1 响应在 valid 时完成。
- `CK-MEM-GATE`：`flush` 或延迟 WFI 为高时 `mem.a.valid` 为低；`mem.a.ready` 为低时请求保持。
- `CK-MEM-ALIGN`：`mem.a.valid` 时 `mem.a.address[5:0]` 为 0。
- `CK-FLUSH-DRAIN`：flush 后由旧配置触发的未完成页表遍历不得产生新的 `tlb*.resp.valid`；已经有效的响应不受影响。
- `CK-WFI-SAFE`：在途响应标记全为 0 后两拍内 `wfi_safe` 为高。
- `CK-PERF-PIPE`：连续两拍后 `perf[k]` 等于第一拍内部值。

### Cover

- `CK-COVER-BOUNDARY`：在途计数 40、Miss Queue 满、双端口同拍有效、端口 1 长期等待四种边界，在相应检查通过时采样。
- `CK-COVER-RECOVERY`：sfence 与 CSR changed 两种 flush，分别覆盖有在途响应和无在途响应；在恢复检查通过时采样。
- `CK-COVER-CONFIG`：两阶段翻译、PBMT、bitmap 模式与预取的交叉；在 scoreboard 通过时采样。
- `CK-COVER-DFT`：BIST 不激活、L1、L0、bitmap 四种访问；在隔离检查通过时采样。

## Sign-off 与开放项

### 开放项

| ID | 缺口或问题 | 影响 | 关闭动作与所需证据 | 状态 |
| --- | --- | --- | --- | --- |
| `OPEN-LAT-01` | 未给出命中/未命中/遍历的精确周期，性能通道的事件映射也未展开 | 时序、性能观测 | 运行带时间戳的仿真或阅读 PtwCache/PTW 全部流水 | Open |
| `OPEN-MISS-01` | 未逐级复核 PTW、LLPTW、HPTW 的遍历流程与内存源标识分配 | 未命中重放、内存通道 | 专项源码复核加未命中定向仿真 | Open |
| `OPEN-PMP-01` | PMP load/mmio 结果如何转化为页表读取抑制或异常未完整追踪 | 配置、错误路径 | 复核 PMPChecker 到 PTW/LLPTW/HPTW/bitmap 的故障传播并仿真 | Open |
| `OPEN-PREF-01` | 预取未命中是否产生缓存填充或替换副作用未确认 | 预取、缓存状态 | 跟踪 PtwCache 对预取来源的处理并仿真 | Open |
| `OPEN-BIST-01` | BIST/bypass/hold 的有效极性与功能模式 tie-off 未在文档中确认 | DFT、复位 | 阅读 SRAM 包装与 MBIST 控制器协议，补充 tie-off 表 | Open |
| `OPEN-RESET-01` | sfence/CSR 复制寄存器与性能流水没有复位，复位释放后 flush/perf 可能不确定 | 复位、flush、性能 | 仿真复位序列；确认 RANDOMIZE 配置并给出最小复位拍数 | Open |
| `OPEN-FORMAL-01` | 未编译或运行任何断言/形式化属性 | Formal / assertion | 实现上述属性并保存编译与证明工件 | Open |
| `OPEN-SIM-01` | 未运行仿真、回归或覆盖率统计 | Regression / coverage | 建立验证环境并运行 Testplan | Open |

### 签核状态

| 项目 | 状态 | 依据 |
| --- | --- | --- |
| I/O mapping | Pass | 附录 A 与 `E-RTL-PORTS` 的 381 个端口逐一对应 |
| Testplan | Review | 18 个 CK 与 10 个 P-* 的追溯见附录 D |
| Formal / assertion | Unrun | `OPEN-FORMAL-01` |
| Regression / coverage | Unrun | `OPEN-SIM-01` |
| 当前文档状态 | Draft | `OPEN-FORMAL-01`、`OPEN-SIM-01` |

## 附录 A：I/O 定义与接口约束

| IO-ID | 正文逻辑接口 | 源字段 / 端口分组 | 定义位置 | 方向 / 位宽 | 配置状态 | 精确 RTL I/O | 协议 / 对端 | 证据 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `IO-000` | `control.clock` | `control` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:47` | `I/1` | Generated | `clock` | 时钟 | `E-RTL-PORTS` |
| `IO-001` | `control.reset` | `control` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:48` | `I/1` | Generated | `reset` | 异步高有效复位 | `E-RTL-PORTS` |
| `IO-002` | `mem.a` | `mem_a` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:49` | `I/1` | Generated | `auto_out_a_ready` | Decoupled 写/读请求 ready | `E-RTL-PORTS` |
| `IO-003` | `mem.a` | `mem_a` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:50` | `O/1` | Generated | `auto_out_a_valid` | Decoupled 请求 valid | `E-RTL-PORTS` |
| `IO-004` | `mem.a` | `mem_a` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:51` | `O/4` | Generated | `auto_out_a_bits_source` | 页表请求源标识 | `E-RTL-PORTS` |
| `IO-005` | `mem.a` | `mem_a` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:52` | `O/48` | Generated | `auto_out_a_bits_address` | 64B 对齐读地址 | `E-RTL-PORTS` |
| `IO-006` | `mem.d` | `mem_d` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:53` | `I/1` | Generated | `auto_out_d_valid` | 响应 valid，无 ready | `E-RTL-PORTS` |
| `IO-007` | `mem.d` | `mem_d` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:54` | `I/4` | Generated | `auto_out_d_bits_opcode` | 响应操作码 | `E-RTL-PORTS` |
| `IO-008` | `mem.d` | `mem_d` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:55` | `I/3` | Generated | `auto_out_d_bits_size` | 响应大小 | `E-RTL-PORTS` |
| `IO-009` | `mem.d` | `mem_d` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:56` | `I/4` | Generated | `auto_out_d_bits_source` | 响应源标识 | `E-RTL-PORTS` |
| `IO-010` | `mem.d` | `mem_d` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:57` | `I/256` | Generated | `auto_out_d_bits_data` | 页表数据 | `E-RTL-PORTS` |
| `IO-011` | `tlb0.req` | `tlb0_req` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:58` | `O/1` | Generated | `io_tlb_0_req_0_ready` | Decoupled 请求 ready | `E-RTL-PORTS` |
| `IO-012` | `tlb0.req` | `tlb0_req` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:59` | `I/1` | Generated | `io_tlb_0_req_0_valid` | Decoupled 请求 valid | `E-RTL-PORTS` |
| `IO-013` | `tlb0.req` | `tlb0_req` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:60` | `I/38` | Generated | `io_tlb_0_req_0_bits_vpn` | 虚拟页号 | `E-RTL-PORTS` |
| `IO-014` | `tlb0.req` | `tlb0_req` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:61` | `I/2` | Generated | `io_tlb_0_req_0_bits_s2xlate` | 两阶段翻译类型 | `E-RTL-PORTS` |
| `IO-015` | `tlb0.resp` | `tlb0_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:62` | `I/1` | Generated | `io_tlb_0_resp_ready` | Decoupled 响应 ready | `E-RTL-PORTS` |
| `IO-016` | `tlb0.resp` | `tlb0_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:63` | `O/1` | Generated | `io_tlb_0_resp_valid` | Decoupled 响应 valid | `E-RTL-PORTS` |
| `IO-017` | `tlb0.resp` | `tlb0_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:64` | `O/2` | Generated | `io_tlb_0_resp_bits_s2xlate` | 返回翻译类型 | `E-RTL-PORTS` |
| `IO-018` | `tlb0.resp` | `tlb0_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:65` | `O/35` | Generated | `io_tlb_0_resp_bits_s1_entry_tag` | 一级页表项 tag | `E-RTL-PORTS` |
| `IO-019` | `tlb0.resp` | `tlb0_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:66` | `O/16` | Generated | `io_tlb_0_resp_bits_s1_entry_asid` | 一级 ASID | `E-RTL-PORTS` |
| `IO-020` | `tlb0.resp` | `tlb0_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:67` | `O/14` | Generated | `io_tlb_0_resp_bits_s1_entry_vmid` | 一级 VMID | `E-RTL-PORTS` |
| `IO-021` | `tlb0.resp` | `tlb0_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:68` | `O/1` | Generated | `io_tlb_0_resp_bits_s1_entry_n` | 一级 n 位 | `E-RTL-PORTS` |
| `IO-022` | `tlb0.resp` | `tlb0_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:69` | `O/2` | Generated | `io_tlb_0_resp_bits_s1_entry_pbmt` | 一级 PBMT | `E-RTL-PORTS` |
| `IO-023` | `tlb0.resp` | `tlb0_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:70` | `O/1` | Generated | `io_tlb_0_resp_bits_s1_entry_perm_d` | 一级 D 权限 | `E-RTL-PORTS` |
| `IO-024` | `tlb0.resp` | `tlb0_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:71` | `O/1` | Generated | `io_tlb_0_resp_bits_s1_entry_perm_a` | 一级 A 权限 | `E-RTL-PORTS` |
| `IO-025` | `tlb0.resp` | `tlb0_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:72` | `O/1` | Generated | `io_tlb_0_resp_bits_s1_entry_perm_g` | 一级 G 权限 | `E-RTL-PORTS` |
| `IO-026` | `tlb0.resp` | `tlb0_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:73` | `O/1` | Generated | `io_tlb_0_resp_bits_s1_entry_perm_u` | 一级 U 权限 | `E-RTL-PORTS` |
| `IO-027` | `tlb0.resp` | `tlb0_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:74` | `O/1` | Generated | `io_tlb_0_resp_bits_s1_entry_perm_x` | 一级 X 权限 | `E-RTL-PORTS` |
| `IO-028` | `tlb0.resp` | `tlb0_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:75` | `O/1` | Generated | `io_tlb_0_resp_bits_s1_entry_perm_w` | 一级 W 权限 | `E-RTL-PORTS` |
| `IO-029` | `tlb0.resp` | `tlb0_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:76` | `O/1` | Generated | `io_tlb_0_resp_bits_s1_entry_perm_r` | 一级 R 权限 | `E-RTL-PORTS` |
| `IO-030` | `tlb0.resp` | `tlb0_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:77` | `O/2` | Generated | `io_tlb_0_resp_bits_s1_entry_level` | 一级页表 level | `E-RTL-PORTS` |
| `IO-031` | `tlb0.resp` | `tlb0_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:78` | `O/1` | Generated | `io_tlb_0_resp_bits_s1_entry_v` | 一级有效位 | `E-RTL-PORTS` |
| `IO-032` | `tlb0.resp` | `tlb0_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:79` | `O/41` | Generated | `io_tlb_0_resp_bits_s1_entry_ppn` | 一级 PPN | `E-RTL-PORTS` |
| `IO-033` | `tlb0.resp` | `tlb0_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:80` | `O/3` | Generated | `io_tlb_0_resp_bits_s1_addr_low` | 页内低位 | `E-RTL-PORTS` |
| `IO-034` | `tlb0.resp` | `tlb0_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:81` | `O/3` | Generated | `io_tlb_0_resp_bits_s1_ppn_low_0` | 一级 PPN 低位 0 | `E-RTL-PORTS` |
| `IO-035` | `tlb0.resp` | `tlb0_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:82` | `O/3` | Generated | `io_tlb_0_resp_bits_s1_ppn_low_1` | 一级 PPN 低位 1 | `E-RTL-PORTS` |
| `IO-036` | `tlb0.resp` | `tlb0_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:83` | `O/3` | Generated | `io_tlb_0_resp_bits_s1_ppn_low_2` | 一级 PPN 低位 2 | `E-RTL-PORTS` |
| `IO-037` | `tlb0.resp` | `tlb0_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:84` | `O/3` | Generated | `io_tlb_0_resp_bits_s1_ppn_low_3` | 一级 PPN 低位 3 | `E-RTL-PORTS` |
| `IO-038` | `tlb0.resp` | `tlb0_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:85` | `O/3` | Generated | `io_tlb_0_resp_bits_s1_ppn_low_4` | 一级 PPN 低位 4 | `E-RTL-PORTS` |
| `IO-039` | `tlb0.resp` | `tlb0_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:86` | `O/3` | Generated | `io_tlb_0_resp_bits_s1_ppn_low_5` | 一级 PPN 低位 5 | `E-RTL-PORTS` |
| `IO-040` | `tlb0.resp` | `tlb0_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:87` | `O/3` | Generated | `io_tlb_0_resp_bits_s1_ppn_low_6` | 一级 PPN 低位 6 | `E-RTL-PORTS` |
| `IO-041` | `tlb0.resp` | `tlb0_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:88` | `O/3` | Generated | `io_tlb_0_resp_bits_s1_ppn_low_7` | 一级 PPN 低位 7 | `E-RTL-PORTS` |
| `IO-042` | `tlb0.resp` | `tlb0_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:89` | `O/1` | Generated | `io_tlb_0_resp_bits_s1_valididx_0` | 一级 idx 有效 0 | `E-RTL-PORTS` |
| `IO-043` | `tlb0.resp` | `tlb0_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:90` | `O/1` | Generated | `io_tlb_0_resp_bits_s1_valididx_1` | 一级 idx 有效 1 | `E-RTL-PORTS` |
| `IO-044` | `tlb0.resp` | `tlb0_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:91` | `O/1` | Generated | `io_tlb_0_resp_bits_s1_valididx_2` | 一级 idx 有效 2 | `E-RTL-PORTS` |
| `IO-045` | `tlb0.resp` | `tlb0_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:92` | `O/1` | Generated | `io_tlb_0_resp_bits_s1_valididx_3` | 一级 idx 有效 3 | `E-RTL-PORTS` |
| `IO-046` | `tlb0.resp` | `tlb0_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:93` | `O/1` | Generated | `io_tlb_0_resp_bits_s1_valididx_4` | 一级 idx 有效 4 | `E-RTL-PORTS` |
| `IO-047` | `tlb0.resp` | `tlb0_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:94` | `O/1` | Generated | `io_tlb_0_resp_bits_s1_valididx_5` | 一级 idx 有效 5 | `E-RTL-PORTS` |
| `IO-048` | `tlb0.resp` | `tlb0_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:95` | `O/1` | Generated | `io_tlb_0_resp_bits_s1_valididx_6` | 一级 idx 有效 6 | `E-RTL-PORTS` |
| `IO-049` | `tlb0.resp` | `tlb0_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:96` | `O/1` | Generated | `io_tlb_0_resp_bits_s1_valididx_7` | 一级 idx 有效 7 | `E-RTL-PORTS` |
| `IO-050` | `tlb0.resp` | `tlb0_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:97` | `O/1` | Generated | `io_tlb_0_resp_bits_s1_pteidx_0` | 一级 PTE index 0 | `E-RTL-PORTS` |
| `IO-051` | `tlb0.resp` | `tlb0_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:98` | `O/1` | Generated | `io_tlb_0_resp_bits_s1_pteidx_1` | 一级 PTE index 1 | `E-RTL-PORTS` |
| `IO-052` | `tlb0.resp` | `tlb0_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:99` | `O/1` | Generated | `io_tlb_0_resp_bits_s1_pteidx_2` | 一级 PTE index 2 | `E-RTL-PORTS` |
| `IO-053` | `tlb0.resp` | `tlb0_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:100` | `O/1` | Generated | `io_tlb_0_resp_bits_s1_pteidx_3` | 一级 PTE index 3 | `E-RTL-PORTS` |
| `IO-054` | `tlb0.resp` | `tlb0_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:101` | `O/1` | Generated | `io_tlb_0_resp_bits_s1_pteidx_4` | 一级 PTE index 4 | `E-RTL-PORTS` |
| `IO-055` | `tlb0.resp` | `tlb0_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:102` | `O/1` | Generated | `io_tlb_0_resp_bits_s1_pteidx_5` | 一级 PTE index 5 | `E-RTL-PORTS` |
| `IO-056` | `tlb0.resp` | `tlb0_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:103` | `O/1` | Generated | `io_tlb_0_resp_bits_s1_pteidx_6` | 一级 PTE index 6 | `E-RTL-PORTS` |
| `IO-057` | `tlb0.resp` | `tlb0_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:104` | `O/1` | Generated | `io_tlb_0_resp_bits_s1_pteidx_7` | 一级 PTE index 7 | `E-RTL-PORTS` |
| `IO-058` | `tlb0.resp` | `tlb0_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:105` | `O/1` | Generated | `io_tlb_0_resp_bits_s1_pf` | 一级 page fault | `E-RTL-PORTS` |
| `IO-059` | `tlb0.resp` | `tlb0_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:106` | `O/1` | Generated | `io_tlb_0_resp_bits_s1_af` | 一级 access fault | `E-RTL-PORTS` |
| `IO-060` | `tlb0.resp` | `tlb0_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:107` | `O/38` | Generated | `io_tlb_0_resp_bits_s2_entry_tag` | 二级页表项 tag | `E-RTL-PORTS` |
| `IO-061` | `tlb0.resp` | `tlb0_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:108` | `O/14` | Generated | `io_tlb_0_resp_bits_s2_entry_vmid` | 二级 VMID | `E-RTL-PORTS` |
| `IO-062` | `tlb0.resp` | `tlb0_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:109` | `O/1` | Generated | `io_tlb_0_resp_bits_s2_entry_n` | 二级 n 位 | `E-RTL-PORTS` |
| `IO-063` | `tlb0.resp` | `tlb0_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:110` | `O/2` | Generated | `io_tlb_0_resp_bits_s2_entry_pbmt` | 二级 PBMT | `E-RTL-PORTS` |
| `IO-064` | `tlb0.resp` | `tlb0_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:111` | `O/38` | Generated | `io_tlb_0_resp_bits_s2_entry_ppn` | 二级 PPN | `E-RTL-PORTS` |
| `IO-065` | `tlb0.resp` | `tlb0_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:112` | `O/1` | Generated | `io_tlb_0_resp_bits_s2_entry_perm_d` | 二级 D 权限 | `E-RTL-PORTS` |
| `IO-066` | `tlb0.resp` | `tlb0_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:113` | `O/1` | Generated | `io_tlb_0_resp_bits_s2_entry_perm_a` | 二级 A 权限 | `E-RTL-PORTS` |
| `IO-067` | `tlb0.resp` | `tlb0_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:114` | `O/1` | Generated | `io_tlb_0_resp_bits_s2_entry_perm_x` | 二级 X 权限 | `E-RTL-PORTS` |
| `IO-068` | `tlb0.resp` | `tlb0_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:115` | `O/1` | Generated | `io_tlb_0_resp_bits_s2_entry_perm_w` | 二级 W 权限 | `E-RTL-PORTS` |
| `IO-069` | `tlb0.resp` | `tlb0_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:116` | `O/1` | Generated | `io_tlb_0_resp_bits_s2_entry_perm_r` | 二级 R 权限 | `E-RTL-PORTS` |
| `IO-070` | `tlb0.resp` | `tlb0_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:117` | `O/2` | Generated | `io_tlb_0_resp_bits_s2_entry_level` | 二级 level | `E-RTL-PORTS` |
| `IO-071` | `tlb0.resp` | `tlb0_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:118` | `O/1` | Generated | `io_tlb_0_resp_bits_s2_gpf` | 二级 guest page fault | `E-RTL-PORTS` |
| `IO-072` | `tlb0.resp` | `tlb0_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:119` | `O/1` | Generated | `io_tlb_0_resp_bits_s2_gaf` | 二级 guest access fault | `E-RTL-PORTS` |
| `IO-073` | `tlb1.req` | `tlb1_req` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:120` | `O/1` | Generated | `io_tlb_1_req_0_ready` | Decoupled 请求 ready | `E-RTL-PORTS` |
| `IO-074` | `tlb1.req` | `tlb1_req` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:121` | `I/1` | Generated | `io_tlb_1_req_0_valid` | Decoupled 请求 valid | `E-RTL-PORTS` |
| `IO-075` | `tlb1.req` | `tlb1_req` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:122` | `I/38` | Generated | `io_tlb_1_req_0_bits_vpn` | 虚拟页号 | `E-RTL-PORTS` |
| `IO-076` | `tlb1.req` | `tlb1_req` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:123` | `I/2` | Generated | `io_tlb_1_req_0_bits_s2xlate` | 两阶段翻译类型 | `E-RTL-PORTS` |
| `IO-077` | `tlb1.resp` | `tlb1_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:124` | `O/1` | Generated | `io_tlb_1_resp_valid` | 仅 valid 响应，必须当拍消费 | `E-RTL-PORTS` |
| `IO-078` | `tlb1.resp` | `tlb1_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:125` | `O/2` | Generated | `io_tlb_1_resp_bits_s2xlate` | 返回翻译类型 | `E-RTL-PORTS` |
| `IO-079` | `tlb1.resp` | `tlb1_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:126` | `O/35` | Generated | `io_tlb_1_resp_bits_s1_entry_tag` | 一级页表项 tag | `E-RTL-PORTS` |
| `IO-080` | `tlb1.resp` | `tlb1_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:127` | `O/16` | Generated | `io_tlb_1_resp_bits_s1_entry_asid` | 一级 ASID | `E-RTL-PORTS` |
| `IO-081` | `tlb1.resp` | `tlb1_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:128` | `O/14` | Generated | `io_tlb_1_resp_bits_s1_entry_vmid` | 一级 VMID | `E-RTL-PORTS` |
| `IO-082` | `tlb1.resp` | `tlb1_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:129` | `O/1` | Generated | `io_tlb_1_resp_bits_s1_entry_n` | 一级 n 位 | `E-RTL-PORTS` |
| `IO-083` | `tlb1.resp` | `tlb1_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:130` | `O/2` | Generated | `io_tlb_1_resp_bits_s1_entry_pbmt` | 一级 PBMT | `E-RTL-PORTS` |
| `IO-084` | `tlb1.resp` | `tlb1_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:131` | `O/1` | Generated | `io_tlb_1_resp_bits_s1_entry_perm_d` | 一级 D 权限 | `E-RTL-PORTS` |
| `IO-085` | `tlb1.resp` | `tlb1_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:132` | `O/1` | Generated | `io_tlb_1_resp_bits_s1_entry_perm_a` | 一级 A 权限 | `E-RTL-PORTS` |
| `IO-086` | `tlb1.resp` | `tlb1_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:133` | `O/1` | Generated | `io_tlb_1_resp_bits_s1_entry_perm_g` | 一级 G 权限 | `E-RTL-PORTS` |
| `IO-087` | `tlb1.resp` | `tlb1_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:134` | `O/1` | Generated | `io_tlb_1_resp_bits_s1_entry_perm_u` | 一级 U 权限 | `E-RTL-PORTS` |
| `IO-088` | `tlb1.resp` | `tlb1_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:135` | `O/1` | Generated | `io_tlb_1_resp_bits_s1_entry_perm_x` | 一级 X 权限 | `E-RTL-PORTS` |
| `IO-089` | `tlb1.resp` | `tlb1_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:136` | `O/1` | Generated | `io_tlb_1_resp_bits_s1_entry_perm_w` | 一级 W 权限 | `E-RTL-PORTS` |
| `IO-090` | `tlb1.resp` | `tlb1_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:137` | `O/1` | Generated | `io_tlb_1_resp_bits_s1_entry_perm_r` | 一级 R 权限 | `E-RTL-PORTS` |
| `IO-091` | `tlb1.resp` | `tlb1_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:138` | `O/2` | Generated | `io_tlb_1_resp_bits_s1_entry_level` | 一级页表 level | `E-RTL-PORTS` |
| `IO-092` | `tlb1.resp` | `tlb1_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:139` | `O/1` | Generated | `io_tlb_1_resp_bits_s1_entry_v` | 一级有效位 | `E-RTL-PORTS` |
| `IO-093` | `tlb1.resp` | `tlb1_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:140` | `O/41` | Generated | `io_tlb_1_resp_bits_s1_entry_ppn` | 一级 PPN | `E-RTL-PORTS` |
| `IO-094` | `tlb1.resp` | `tlb1_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:141` | `O/3` | Generated | `io_tlb_1_resp_bits_s1_addr_low` | 页内低位 | `E-RTL-PORTS` |
| `IO-095` | `tlb1.resp` | `tlb1_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:142` | `O/3` | Generated | `io_tlb_1_resp_bits_s1_ppn_low_0` | 一级 PPN 低位 0 | `E-RTL-PORTS` |
| `IO-096` | `tlb1.resp` | `tlb1_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:143` | `O/3` | Generated | `io_tlb_1_resp_bits_s1_ppn_low_1` | 一级 PPN 低位 1 | `E-RTL-PORTS` |
| `IO-097` | `tlb1.resp` | `tlb1_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:144` | `O/3` | Generated | `io_tlb_1_resp_bits_s1_ppn_low_2` | 一级 PPN 低位 2 | `E-RTL-PORTS` |
| `IO-098` | `tlb1.resp` | `tlb1_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:145` | `O/3` | Generated | `io_tlb_1_resp_bits_s1_ppn_low_3` | 一级 PPN 低位 3 | `E-RTL-PORTS` |
| `IO-099` | `tlb1.resp` | `tlb1_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:146` | `O/3` | Generated | `io_tlb_1_resp_bits_s1_ppn_low_4` | 一级 PPN 低位 4 | `E-RTL-PORTS` |
| `IO-100` | `tlb1.resp` | `tlb1_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:147` | `O/3` | Generated | `io_tlb_1_resp_bits_s1_ppn_low_5` | 一级 PPN 低位 5 | `E-RTL-PORTS` |
| `IO-101` | `tlb1.resp` | `tlb1_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:148` | `O/3` | Generated | `io_tlb_1_resp_bits_s1_ppn_low_6` | 一级 PPN 低位 6 | `E-RTL-PORTS` |
| `IO-102` | `tlb1.resp` | `tlb1_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:149` | `O/3` | Generated | `io_tlb_1_resp_bits_s1_ppn_low_7` | 一级 PPN 低位 7 | `E-RTL-PORTS` |
| `IO-103` | `tlb1.resp` | `tlb1_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:150` | `O/1` | Generated | `io_tlb_1_resp_bits_s1_valididx_0` | 一级 idx 有效 0 | `E-RTL-PORTS` |
| `IO-104` | `tlb1.resp` | `tlb1_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:151` | `O/1` | Generated | `io_tlb_1_resp_bits_s1_valididx_1` | 一级 idx 有效 1 | `E-RTL-PORTS` |
| `IO-105` | `tlb1.resp` | `tlb1_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:152` | `O/1` | Generated | `io_tlb_1_resp_bits_s1_valididx_2` | 一级 idx 有效 2 | `E-RTL-PORTS` |
| `IO-106` | `tlb1.resp` | `tlb1_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:153` | `O/1` | Generated | `io_tlb_1_resp_bits_s1_valididx_3` | 一级 idx 有效 3 | `E-RTL-PORTS` |
| `IO-107` | `tlb1.resp` | `tlb1_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:154` | `O/1` | Generated | `io_tlb_1_resp_bits_s1_valididx_4` | 一级 idx 有效 4 | `E-RTL-PORTS` |
| `IO-108` | `tlb1.resp` | `tlb1_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:155` | `O/1` | Generated | `io_tlb_1_resp_bits_s1_valididx_5` | 一级 idx 有效 5 | `E-RTL-PORTS` |
| `IO-109` | `tlb1.resp` | `tlb1_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:156` | `O/1` | Generated | `io_tlb_1_resp_bits_s1_valididx_6` | 一级 idx 有效 6 | `E-RTL-PORTS` |
| `IO-110` | `tlb1.resp` | `tlb1_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:157` | `O/1` | Generated | `io_tlb_1_resp_bits_s1_valididx_7` | 一级 idx 有效 7 | `E-RTL-PORTS` |
| `IO-111` | `tlb1.resp` | `tlb1_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:158` | `O/1` | Generated | `io_tlb_1_resp_bits_s1_pteidx_0` | 一级 PTE index 0 | `E-RTL-PORTS` |
| `IO-112` | `tlb1.resp` | `tlb1_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:159` | `O/1` | Generated | `io_tlb_1_resp_bits_s1_pteidx_1` | 一级 PTE index 1 | `E-RTL-PORTS` |
| `IO-113` | `tlb1.resp` | `tlb1_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:160` | `O/1` | Generated | `io_tlb_1_resp_bits_s1_pteidx_2` | 一级 PTE index 2 | `E-RTL-PORTS` |
| `IO-114` | `tlb1.resp` | `tlb1_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:161` | `O/1` | Generated | `io_tlb_1_resp_bits_s1_pteidx_3` | 一级 PTE index 3 | `E-RTL-PORTS` |
| `IO-115` | `tlb1.resp` | `tlb1_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:162` | `O/1` | Generated | `io_tlb_1_resp_bits_s1_pteidx_4` | 一级 PTE index 4 | `E-RTL-PORTS` |
| `IO-116` | `tlb1.resp` | `tlb1_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:163` | `O/1` | Generated | `io_tlb_1_resp_bits_s1_pteidx_5` | 一级 PTE index 5 | `E-RTL-PORTS` |
| `IO-117` | `tlb1.resp` | `tlb1_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:164` | `O/1` | Generated | `io_tlb_1_resp_bits_s1_pteidx_6` | 一级 PTE index 6 | `E-RTL-PORTS` |
| `IO-118` | `tlb1.resp` | `tlb1_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:165` | `O/1` | Generated | `io_tlb_1_resp_bits_s1_pteidx_7` | 一级 PTE index 7 | `E-RTL-PORTS` |
| `IO-119` | `tlb1.resp` | `tlb1_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:166` | `O/1` | Generated | `io_tlb_1_resp_bits_s1_pf` | 一级 page fault | `E-RTL-PORTS` |
| `IO-120` | `tlb1.resp` | `tlb1_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:167` | `O/1` | Generated | `io_tlb_1_resp_bits_s1_af` | 一级 access fault | `E-RTL-PORTS` |
| `IO-121` | `tlb1.resp` | `tlb1_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:168` | `O/38` | Generated | `io_tlb_1_resp_bits_s2_entry_tag` | 二级页表项 tag | `E-RTL-PORTS` |
| `IO-122` | `tlb1.resp` | `tlb1_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:169` | `O/14` | Generated | `io_tlb_1_resp_bits_s2_entry_vmid` | 二级 VMID | `E-RTL-PORTS` |
| `IO-123` | `tlb1.resp` | `tlb1_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:170` | `O/1` | Generated | `io_tlb_1_resp_bits_s2_entry_n` | 二级 n 位 | `E-RTL-PORTS` |
| `IO-124` | `tlb1.resp` | `tlb1_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:171` | `O/2` | Generated | `io_tlb_1_resp_bits_s2_entry_pbmt` | 二级 PBMT | `E-RTL-PORTS` |
| `IO-125` | `tlb1.resp` | `tlb1_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:172` | `O/38` | Generated | `io_tlb_1_resp_bits_s2_entry_ppn` | 二级 PPN | `E-RTL-PORTS` |
| `IO-126` | `tlb1.resp` | `tlb1_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:173` | `O/1` | Generated | `io_tlb_1_resp_bits_s2_entry_perm_d` | 二级 D 权限 | `E-RTL-PORTS` |
| `IO-127` | `tlb1.resp` | `tlb1_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:174` | `O/1` | Generated | `io_tlb_1_resp_bits_s2_entry_perm_a` | 二级 A 权限 | `E-RTL-PORTS` |
| `IO-128` | `tlb1.resp` | `tlb1_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:175` | `O/1` | Generated | `io_tlb_1_resp_bits_s2_entry_perm_x` | 二级 X 权限 | `E-RTL-PORTS` |
| `IO-129` | `tlb1.resp` | `tlb1_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:176` | `O/1` | Generated | `io_tlb_1_resp_bits_s2_entry_perm_w` | 二级 W 权限 | `E-RTL-PORTS` |
| `IO-130` | `tlb1.resp` | `tlb1_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:177` | `O/1` | Generated | `io_tlb_1_resp_bits_s2_entry_perm_r` | 二级 R 权限 | `E-RTL-PORTS` |
| `IO-131` | `tlb1.resp` | `tlb1_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:178` | `O/2` | Generated | `io_tlb_1_resp_bits_s2_entry_level` | 二级 level | `E-RTL-PORTS` |
| `IO-132` | `tlb1.resp` | `tlb1_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:179` | `O/1` | Generated | `io_tlb_1_resp_bits_s2_gpf` | 二级 guest page fault | `E-RTL-PORTS` |
| `IO-133` | `tlb1.resp` | `tlb1_resp` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:180` | `O/1` | Generated | `io_tlb_1_resp_bits_s2_gaf` | 二级 guest access fault | `E-RTL-PORTS` |
| `IO-134` | `mmu.sfence` | `sfence` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:181` | `I/1` | Generated | `io_sfence_valid` | 失效命令脉冲 | `E-RTL-PORTS` |
| `IO-135` | `mmu.sfence` | `sfence` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:182` | `I/1` | Generated | `io_sfence_bits_rs1` | sfence rs1 选择 | `E-RTL-PORTS` |
| `IO-136` | `mmu.sfence` | `sfence` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:183` | `I/1` | Generated | `io_sfence_bits_rs2` | sfence rs2 选择 | `E-RTL-PORTS` |
| `IO-137` | `mmu.sfence` | `sfence` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:184` | `I/50` | Generated | `io_sfence_bits_addr` | 失效地址 | `E-RTL-PORTS` |
| `IO-138` | `mmu.sfence` | `sfence` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:185` | `I/16` | Generated | `io_sfence_bits_id` | 失效标识 | `E-RTL-PORTS` |
| `IO-139` | `mmu.sfence` | `sfence` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:186` | `I/1` | Generated | `io_sfence_bits_hv` | 虚拟化失效位 | `E-RTL-PORTS` |
| `IO-140` | `mmu.sfence` | `sfence` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:187` | `I/1` | Generated | `io_sfence_bits_hg` | guest 失效位 | `E-RTL-PORTS` |
| `IO-141` | `mmu.wfi` | `wfi` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:188` | `I/1` | Generated | `io_wfi_wfiReq` | WFI 电平请求 | `E-RTL-PORTS` |
| `IO-142` | `mmu.wfi` | `wfi` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:189` | `O/1` | Generated | `io_wfi_wfiSafe` | WFI 安全指示 | `E-RTL-PORTS` |
| `IO-143` | `csr.tlb` | `csr_tlb` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:190` | `I/4` | Generated | `io_csr_tlb_satp_mode` | satp 模式，寄存后生效 | `E-RTL-PORTS` |
| `IO-144` | `csr.tlb` | `csr_tlb` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:191` | `I/16` | Generated | `io_csr_tlb_satp_asid` | satp ASID | `E-RTL-PORTS` |
| `IO-145` | `csr.tlb` | `csr_tlb` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:192` | `I/44` | Generated | `io_csr_tlb_satp_ppn` | satp PPN | `E-RTL-PORTS` |
| `IO-146` | `csr.tlb` | `csr_tlb` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:193` | `I/1` | Generated | `io_csr_tlb_satp_changed` | satp 改变脉冲 | `E-RTL-PORTS` |
| `IO-147` | `csr.tlb` | `csr_tlb` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:194` | `I/4` | Generated | `io_csr_tlb_vsatp_mode` | vsatp 模式 | `E-RTL-PORTS` |
| `IO-148` | `csr.tlb` | `csr_tlb` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:195` | `I/16` | Generated | `io_csr_tlb_vsatp_asid` | vsatp ASID | `E-RTL-PORTS` |
| `IO-149` | `csr.tlb` | `csr_tlb` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:196` | `I/44` | Generated | `io_csr_tlb_vsatp_ppn` | vsatp PPN | `E-RTL-PORTS` |
| `IO-150` | `csr.tlb` | `csr_tlb` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:197` | `I/1` | Generated | `io_csr_tlb_vsatp_changed` | vsatp 改变脉冲 | `E-RTL-PORTS` |
| `IO-151` | `csr.tlb` | `csr_tlb` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:198` | `I/4` | Generated | `io_csr_tlb_hgatp_mode` | hgatp 模式 | `E-RTL-PORTS` |
| `IO-152` | `csr.tlb` | `csr_tlb` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:199` | `I/16` | Generated | `io_csr_tlb_hgatp_vmid` | hgatp VMID | `E-RTL-PORTS` |
| `IO-153` | `csr.tlb` | `csr_tlb` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:200` | `I/44` | Generated | `io_csr_tlb_hgatp_ppn` | hgatp PPN | `E-RTL-PORTS` |
| `IO-154` | `csr.tlb` | `csr_tlb` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:201` | `I/1` | Generated | `io_csr_tlb_hgatp_changed` | hgatp 改变脉冲 | `E-RTL-PORTS` |
| `IO-155` | `csr.tlb` | `csr_tlb` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:202` | `I/1` | Generated | `io_csr_tlb_mbmc_BME` | MBMC BME | `E-RTL-PORTS` |
| `IO-156` | `csr.tlb` | `csr_tlb` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:203` | `I/1` | Generated | `io_csr_tlb_mbmc_CMODE` | MBMC CMODE | `E-RTL-PORTS` |
| `IO-157` | `csr.tlb` | `csr_tlb` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:204` | `I/1` | Generated | `io_csr_tlb_mbmc_BCLEAR` | MBMC BCLEAR | `E-RTL-PORTS` |
| `IO-158` | `csr.tlb` | `csr_tlb` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:205` | `I/58` | Generated | `io_csr_tlb_mbmc_BMA` | MBMC BMA | `E-RTL-PORTS` |
| `IO-159` | `csr.tlb` | `csr_tlb` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:206` | `I/1` | Generated | `io_csr_tlb_priv_mxr` | MXR 权限 | `E-RTL-PORTS` |
| `IO-160` | `csr.tlb` | `csr_tlb` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:207` | `I/1` | Generated | `io_csr_tlb_priv_sum` | SUM 权限 | `E-RTL-PORTS` |
| `IO-161` | `csr.tlb` | `csr_tlb` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:208` | `I/1` | Generated | `io_csr_tlb_priv_vmxr` | VMXR 权限 | `E-RTL-PORTS` |
| `IO-162` | `csr.tlb` | `csr_tlb` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:209` | `I/1` | Generated | `io_csr_tlb_priv_vsum` | VSUM 权限 | `E-RTL-PORTS` |
| `IO-163` | `csr.tlb` | `csr_tlb` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:210` | `I/1` | Generated | `io_csr_tlb_priv_virt` | 虚拟化模式 | `E-RTL-PORTS` |
| `IO-164` | `csr.tlb` | `csr_tlb` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:211` | `I/1` | Generated | `io_csr_tlb_priv_virt_changed` | 虚拟化改变脉冲 | `E-RTL-PORTS` |
| `IO-165` | `csr.tlb` | `csr_tlb` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:212` | `I/1` | Generated | `io_csr_tlb_priv_fenceVirt` | 虚拟化 fence | `E-RTL-PORTS` |
| `IO-166` | `csr.tlb` | `csr_tlb` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:213` | `I/1` | Generated | `io_csr_tlb_priv_spvp` | SPVP 特权 | `E-RTL-PORTS` |
| `IO-167` | `csr.tlb` | `csr_tlb` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:214` | `I/2` | Generated | `io_csr_tlb_priv_imode` | 取指特权模式 | `E-RTL-PORTS` |
| `IO-168` | `csr.tlb` | `csr_tlb` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:215` | `I/2` | Generated | `io_csr_tlb_priv_dmode` | 数据特权模式 | `E-RTL-PORTS` |
| `IO-169` | `csr.tlb` | `csr_tlb` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:216` | `I/1` | Generated | `io_csr_tlb_priv_debug` | 调试模式 | `E-RTL-PORTS` |
| `IO-170` | `csr.tlb` | `csr_tlb` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:217` | `I/1` | Generated | `io_csr_tlb_mPBMTE` | 机器 PBMT 使能 | `E-RTL-PORTS` |
| `IO-171` | `csr.tlb` | `csr_tlb` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:218` | `I/1` | Generated | `io_csr_tlb_hPBMTE` | 虚拟化 PBMT 使能 | `E-RTL-PORTS` |
| `IO-172` | `csr.tlb` | `csr_tlb` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:219` | `I/2` | Generated | `io_csr_tlb_pmm_mseccfg` | PMM mseccfg | `E-RTL-PORTS` |
| `IO-173` | `csr.tlb` | `csr_tlb` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:220` | `I/2` | Generated | `io_csr_tlb_pmm_menvcfg` | PMM menvcfg | `E-RTL-PORTS` |
| `IO-174` | `csr.tlb` | `csr_tlb` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:221` | `I/2` | Generated | `io_csr_tlb_pmm_henvcfg` | PMM henvcfg | `E-RTL-PORTS` |
| `IO-175` | `csr.tlb` | `csr_tlb` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:222` | `I/2` | Generated | `io_csr_tlb_pmm_hstatus` | PMM hstatus | `E-RTL-PORTS` |
| `IO-176` | `csr.tlb` | `csr_tlb` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:223` | `I/2` | Generated | `io_csr_tlb_pmm_senvcfg` | PMM senvcfg | `E-RTL-PORTS` |
| `IO-177` | `csr.distribute` | `csr_distribute` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:224` | `I/1` | Generated | `io_csr_distribute_csr_w_valid` | PMP 写使能 | `E-RTL-PORTS` |
| `IO-178` | `csr.distribute` | `csr_distribute` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:225` | `I/12` | Generated | `io_csr_distribute_csr_w_bits_addr` | PMP 写地址 | `E-RTL-PORTS` |
| `IO-179` | `csr.distribute` | `csr_distribute` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:226` | `I/64` | Generated | `io_csr_distribute_csr_w_bits_data` | PMP 写数据 | `E-RTL-PORTS` |
| `IO-180` | `perf` | `perf` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:227` | `O/6` | Generated | `io_perf_0_value` | 两级寄存性能值 | `E-RTL-PORTS` |
| `IO-181` | `perf` | `perf` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:228` | `O/6` | Generated | `io_perf_1_value` | 两级寄存性能值 | `E-RTL-PORTS` |
| `IO-182` | `perf` | `perf` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:229` | `O/6` | Generated | `io_perf_2_value` | 两级寄存性能值 | `E-RTL-PORTS` |
| `IO-183` | `perf` | `perf` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:230` | `O/6` | Generated | `io_perf_3_value` | 两级寄存性能值 | `E-RTL-PORTS` |
| `IO-184` | `perf` | `perf` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:231` | `O/6` | Generated | `io_perf_4_value` | 两级寄存性能值 | `E-RTL-PORTS` |
| `IO-185` | `perf` | `perf` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:232` | `O/6` | Generated | `io_perf_5_value` | 两级寄存性能值 | `E-RTL-PORTS` |
| `IO-186` | `perf` | `perf` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:233` | `O/6` | Generated | `io_perf_6_value` | 两级寄存性能值 | `E-RTL-PORTS` |
| `IO-187` | `perf` | `perf` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:234` | `O/6` | Generated | `io_perf_7_value` | 两级寄存性能值 | `E-RTL-PORTS` |
| `IO-188` | `perf` | `perf` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:235` | `O/6` | Generated | `io_perf_8_value` | 两级寄存性能值 | `E-RTL-PORTS` |
| `IO-189` | `perf` | `perf` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:236` | `O/6` | Generated | `io_perf_9_value` | 两级寄存性能值 | `E-RTL-PORTS` |
| `IO-190` | `perf` | `perf` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:237` | `O/6` | Generated | `io_perf_10_value` | 两级寄存性能值 | `E-RTL-PORTS` |
| `IO-191` | `perf` | `perf` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:238` | `O/6` | Generated | `io_perf_11_value` | 两级寄存性能值 | `E-RTL-PORTS` |
| `IO-192` | `perf` | `perf` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:239` | `O/6` | Generated | `io_perf_12_value` | 两级寄存性能值 | `E-RTL-PORTS` |
| `IO-193` | `perf` | `perf` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:240` | `O/6` | Generated | `io_perf_13_value` | 两级寄存性能值 | `E-RTL-PORTS` |
| `IO-194` | `perf` | `perf` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:241` | `O/6` | Generated | `io_perf_14_value` | 两级寄存性能值 | `E-RTL-PORTS` |
| `IO-195` | `perf` | `perf` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:242` | `O/6` | Generated | `io_perf_15_value` | 两级寄存性能值 | `E-RTL-PORTS` |
| `IO-196` | `perf` | `perf` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:243` | `O/6` | Generated | `io_perf_16_value` | 两级寄存性能值 | `E-RTL-PORTS` |
| `IO-197` | `perf` | `perf` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:244` | `O/6` | Generated | `io_perf_17_value` | 两级寄存性能值 | `E-RTL-PORTS` |
| `IO-198` | `perf` | `perf` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:245` | `O/6` | Generated | `io_perf_18_value` | 两级寄存性能值 | `E-RTL-PORTS` |
| `IO-199` | `dft.bore` | `mbist_bore0` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:246` | `I/6` | Generated | `boreChildrenBd_bore_array` | BIST 阵列选择，正常置无效 | `E-RTL-PORTS` |
| `IO-200` | `dft.bore` | `mbist_bore0` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:247` | `I/1` | Generated | `boreChildrenBd_bore_all` | BIST 全阵列选择 | `E-RTL-PORTS` |
| `IO-201` | `dft.bore` | `mbist_bore0` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:248` | `I/1` | Generated | `boreChildrenBd_bore_req` | BIST 请求 | `E-RTL-PORTS` |
| `IO-202` | `dft.bore` | `mbist_bore0` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:249` | `O/1` | Generated | `boreChildrenBd_bore_ack` | BIST 应答 | `E-RTL-PORTS` |
| `IO-203` | `dft.bore` | `mbist_bore0` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:250` | `I/1` | Generated | `boreChildrenBd_bore_writeen` | BIST 写使能 | `E-RTL-PORTS` |
| `IO-204` | `dft.bore` | `mbist_bore0` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:251` | `I/2` | Generated | `boreChildrenBd_bore_be` | BIST 字节使能 | `E-RTL-PORTS` |
| `IO-205` | `dft.bore` | `mbist_bore0` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:252` | `I/6` | Generated | `boreChildrenBd_bore_addr` | BIST 写地址 | `E-RTL-PORTS` |
| `IO-206` | `dft.bore` | `mbist_bore0` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:253` | `I/90` | Generated | `boreChildrenBd_bore_indata` | BIST 写数据 | `E-RTL-PORTS` |
| `IO-207` | `dft.bore` | `mbist_bore0` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:254` | `I/1` | Generated | `boreChildrenBd_bore_readen` | BIST 读使能 | `E-RTL-PORTS` |
| `IO-208` | `dft.bore` | `mbist_bore0` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:255` | `I/6` | Generated | `boreChildrenBd_bore_addr_rd` | BIST 读地址 | `E-RTL-PORTS` |
| `IO-209` | `dft.bore` | `mbist_bore0` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:256` | `O/90` | Generated | `boreChildrenBd_bore_outdata` | BIST 读数据 | `E-RTL-PORTS` |
| `IO-210` | `dft.bore1` | `mbist_bore1` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:257` | `I/6` | Generated | `boreChildrenBd_bore_1_array` | BIST 阵列选择，正常置无效 | `E-RTL-PORTS` |
| `IO-211` | `dft.bore1` | `mbist_bore1` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:258` | `I/1` | Generated | `boreChildrenBd_bore_1_all` | BIST 全阵列选择 | `E-RTL-PORTS` |
| `IO-212` | `dft.bore1` | `mbist_bore1` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:259` | `I/1` | Generated | `boreChildrenBd_bore_1_req` | BIST 请求 | `E-RTL-PORTS` |
| `IO-213` | `dft.bore1` | `mbist_bore1` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:260` | `O/1` | Generated | `boreChildrenBd_bore_1_ack` | BIST 应答 | `E-RTL-PORTS` |
| `IO-214` | `dft.bore1` | `mbist_bore1` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:261` | `I/1` | Generated | `boreChildrenBd_bore_1_writeen` | BIST 写使能 | `E-RTL-PORTS` |
| `IO-215` | `dft.bore1` | `mbist_bore1` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:262` | `I/1` | Generated | `boreChildrenBd_bore_1_be` | BIST 字节使能 | `E-RTL-PORTS` |
| `IO-216` | `dft.bore1` | `mbist_bore1` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:263` | `I/3` | Generated | `boreChildrenBd_bore_1_addr` | BIST 写地址 | `E-RTL-PORTS` |
| `IO-217` | `dft.bore1` | `mbist_bore1` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:264` | `I/131` | Generated | `boreChildrenBd_bore_1_indata` | BIST 写数据 | `E-RTL-PORTS` |
| `IO-218` | `dft.bore1` | `mbist_bore1` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:265` | `I/1` | Generated | `boreChildrenBd_bore_1_readen` | BIST 读使能 | `E-RTL-PORTS` |
| `IO-219` | `dft.bore1` | `mbist_bore1` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:266` | `I/3` | Generated | `boreChildrenBd_bore_1_addr_rd` | BIST 读地址 | `E-RTL-PORTS` |
| `IO-220` | `dft.bore1` | `mbist_bore1` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:267` | `O/131` | Generated | `boreChildrenBd_bore_1_outdata` | BIST 读数据 | `E-RTL-PORTS` |
| `IO-221` | `dft.bore2` | `mbist_bore2` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:268` | `I/7` | Generated | `boreChildrenBd_bore_2_array` | BIST 阵列选择，正常置无效 | `E-RTL-PORTS` |
| `IO-222` | `dft.bore2` | `mbist_bore2` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:269` | `I/1` | Generated | `boreChildrenBd_bore_2_all` | BIST 全阵列选择 | `E-RTL-PORTS` |
| `IO-223` | `dft.bore2` | `mbist_bore2` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:270` | `I/1` | Generated | `boreChildrenBd_bore_2_req` | BIST 请求 | `E-RTL-PORTS` |
| `IO-224` | `dft.bore2` | `mbist_bore2` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:271` | `O/1` | Generated | `boreChildrenBd_bore_2_ack` | BIST 应答 | `E-RTL-PORTS` |
| `IO-225` | `dft.bore2` | `mbist_bore2` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:272` | `I/1` | Generated | `boreChildrenBd_bore_2_writeen` | BIST 写使能 | `E-RTL-PORTS` |
| `IO-226` | `dft.bore2` | `mbist_bore2` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:273` | `I/2` | Generated | `boreChildrenBd_bore_2_be` | BIST 字节使能 | `E-RTL-PORTS` |
| `IO-227` | `dft.bore2` | `mbist_bore2` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:274` | `I/7` | Generated | `boreChildrenBd_bore_2_addr` | BIST 写地址 | `E-RTL-PORTS` |
| `IO-228` | `dft.bore2` | `mbist_bore2` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:275` | `I/114` | Generated | `boreChildrenBd_bore_2_indata` | BIST 写数据 | `E-RTL-PORTS` |
| `IO-229` | `dft.bore2` | `mbist_bore2` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:276` | `I/1` | Generated | `boreChildrenBd_bore_2_readen` | BIST 读使能 | `E-RTL-PORTS` |
| `IO-230` | `dft.bore2` | `mbist_bore2` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:277` | `I/7` | Generated | `boreChildrenBd_bore_2_addr_rd` | BIST 读地址 | `E-RTL-PORTS` |
| `IO-231` | `dft.bore2` | `mbist_bore2` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:278` | `O/114` | Generated | `boreChildrenBd_bore_2_outdata` | BIST 读数据 | `E-RTL-PORTS` |
| `IO-232` | `dft.sram` | `sram_ctrl0` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:279` | `I/1` | Generated | `sigFromSrams_bore_ram_hold` | SRAM hold，正常置无效 | `E-RTL-PORTS` |
| `IO-233` | `dft.sram` | `sram_ctrl0` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:280` | `I/1` | Generated | `sigFromSrams_bore_ram_bypass` | SRAM bypass | `E-RTL-PORTS` |
| `IO-234` | `dft.sram` | `sram_ctrl0` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:281` | `I/1` | Generated | `sigFromSrams_bore_ram_bp_clken` | SRAM 旁路时钟使能 | `E-RTL-PORTS` |
| `IO-235` | `dft.sram` | `sram_ctrl0` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:282` | `I/1` | Generated | `sigFromSrams_bore_ram_aux_clk` | SRAM 辅助时钟 | `E-RTL-PORTS` |
| `IO-236` | `dft.sram` | `sram_ctrl0` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:283` | `I/1` | Generated | `sigFromSrams_bore_ram_aux_ckbp` | SRAM 辅助反相时钟 | `E-RTL-PORTS` |
| `IO-237` | `dft.sram` | `sram_ctrl0` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:284` | `I/1` | Generated | `sigFromSrams_bore_ram_mcp_hold` | SRAM MCP hold | `E-RTL-PORTS` |
| `IO-238` | `dft.sram` | `sram_ctrl0` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:285` | `I/1` | Generated | `sigFromSrams_bore_cgen` | SRAM 时钟门控使能 | `E-RTL-PORTS` |
| `IO-239` | `dft.sram` | `sram_ctrl1` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:286` | `I/1` | Generated | `sigFromSrams_bore_1_ram_hold` | SRAM hold，正常置无效 | `E-RTL-PORTS` |
| `IO-240` | `dft.sram` | `sram_ctrl1` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:287` | `I/1` | Generated | `sigFromSrams_bore_1_ram_bypass` | SRAM bypass | `E-RTL-PORTS` |
| `IO-241` | `dft.sram` | `sram_ctrl1` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:288` | `I/1` | Generated | `sigFromSrams_bore_1_ram_bp_clken` | SRAM 旁路时钟使能 | `E-RTL-PORTS` |
| `IO-242` | `dft.sram` | `sram_ctrl1` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:289` | `I/1` | Generated | `sigFromSrams_bore_1_ram_aux_clk` | SRAM 辅助时钟 | `E-RTL-PORTS` |
| `IO-243` | `dft.sram` | `sram_ctrl1` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:290` | `I/1` | Generated | `sigFromSrams_bore_1_ram_aux_ckbp` | SRAM 辅助反相时钟 | `E-RTL-PORTS` |
| `IO-244` | `dft.sram` | `sram_ctrl1` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:291` | `I/1` | Generated | `sigFromSrams_bore_1_ram_mcp_hold` | SRAM MCP hold | `E-RTL-PORTS` |
| `IO-245` | `dft.sram` | `sram_ctrl1` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:292` | `I/1` | Generated | `sigFromSrams_bore_1_cgen` | SRAM 时钟门控使能 | `E-RTL-PORTS` |
| `IO-246` | `dft.sram` | `sram_ctrl2` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:293` | `I/1` | Generated | `sigFromSrams_bore_2_ram_hold` | SRAM hold，正常置无效 | `E-RTL-PORTS` |
| `IO-247` | `dft.sram` | `sram_ctrl2` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:294` | `I/1` | Generated | `sigFromSrams_bore_2_ram_bypass` | SRAM bypass | `E-RTL-PORTS` |
| `IO-248` | `dft.sram` | `sram_ctrl2` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:295` | `I/1` | Generated | `sigFromSrams_bore_2_ram_bp_clken` | SRAM 旁路时钟使能 | `E-RTL-PORTS` |
| `IO-249` | `dft.sram` | `sram_ctrl2` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:296` | `I/1` | Generated | `sigFromSrams_bore_2_ram_aux_clk` | SRAM 辅助时钟 | `E-RTL-PORTS` |
| `IO-250` | `dft.sram` | `sram_ctrl2` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:297` | `I/1` | Generated | `sigFromSrams_bore_2_ram_aux_ckbp` | SRAM 辅助反相时钟 | `E-RTL-PORTS` |
| `IO-251` | `dft.sram` | `sram_ctrl2` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:298` | `I/1` | Generated | `sigFromSrams_bore_2_ram_mcp_hold` | SRAM MCP hold | `E-RTL-PORTS` |
| `IO-252` | `dft.sram` | `sram_ctrl2` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:299` | `I/1` | Generated | `sigFromSrams_bore_2_cgen` | SRAM 时钟门控使能 | `E-RTL-PORTS` |
| `IO-253` | `dft.sram` | `sram_ctrl3` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:300` | `I/1` | Generated | `sigFromSrams_bore_3_ram_hold` | SRAM hold，正常置无效 | `E-RTL-PORTS` |
| `IO-254` | `dft.sram` | `sram_ctrl3` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:301` | `I/1` | Generated | `sigFromSrams_bore_3_ram_bypass` | SRAM bypass | `E-RTL-PORTS` |
| `IO-255` | `dft.sram` | `sram_ctrl3` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:302` | `I/1` | Generated | `sigFromSrams_bore_3_ram_bp_clken` | SRAM 旁路时钟使能 | `E-RTL-PORTS` |
| `IO-256` | `dft.sram` | `sram_ctrl3` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:303` | `I/1` | Generated | `sigFromSrams_bore_3_ram_aux_clk` | SRAM 辅助时钟 | `E-RTL-PORTS` |
| `IO-257` | `dft.sram` | `sram_ctrl3` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:304` | `I/1` | Generated | `sigFromSrams_bore_3_ram_aux_ckbp` | SRAM 辅助反相时钟 | `E-RTL-PORTS` |
| `IO-258` | `dft.sram` | `sram_ctrl3` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:305` | `I/1` | Generated | `sigFromSrams_bore_3_ram_mcp_hold` | SRAM MCP hold | `E-RTL-PORTS` |
| `IO-259` | `dft.sram` | `sram_ctrl3` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:306` | `I/1` | Generated | `sigFromSrams_bore_3_cgen` | SRAM 时钟门控使能 | `E-RTL-PORTS` |
| `IO-260` | `dft.sram` | `sram_ctrl4` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:307` | `I/1` | Generated | `sigFromSrams_bore_4_ram_hold` | SRAM hold，正常置无效 | `E-RTL-PORTS` |
| `IO-261` | `dft.sram` | `sram_ctrl4` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:308` | `I/1` | Generated | `sigFromSrams_bore_4_ram_bypass` | SRAM bypass | `E-RTL-PORTS` |
| `IO-262` | `dft.sram` | `sram_ctrl4` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:309` | `I/1` | Generated | `sigFromSrams_bore_4_ram_bp_clken` | SRAM 旁路时钟使能 | `E-RTL-PORTS` |
| `IO-263` | `dft.sram` | `sram_ctrl4` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:310` | `I/1` | Generated | `sigFromSrams_bore_4_ram_aux_clk` | SRAM 辅助时钟 | `E-RTL-PORTS` |
| `IO-264` | `dft.sram` | `sram_ctrl4` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:311` | `I/1` | Generated | `sigFromSrams_bore_4_ram_aux_ckbp` | SRAM 辅助反相时钟 | `E-RTL-PORTS` |
| `IO-265` | `dft.sram` | `sram_ctrl4` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:312` | `I/1` | Generated | `sigFromSrams_bore_4_ram_mcp_hold` | SRAM MCP hold | `E-RTL-PORTS` |
| `IO-266` | `dft.sram` | `sram_ctrl4` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:313` | `I/1` | Generated | `sigFromSrams_bore_4_cgen` | SRAM 时钟门控使能 | `E-RTL-PORTS` |
| `IO-267` | `dft.sram` | `sram_ctrl5` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:314` | `I/1` | Generated | `sigFromSrams_bore_5_ram_hold` | SRAM hold，正常置无效 | `E-RTL-PORTS` |
| `IO-268` | `dft.sram` | `sram_ctrl5` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:315` | `I/1` | Generated | `sigFromSrams_bore_5_ram_bypass` | SRAM bypass | `E-RTL-PORTS` |
| `IO-269` | `dft.sram` | `sram_ctrl5` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:316` | `I/1` | Generated | `sigFromSrams_bore_5_ram_bp_clken` | SRAM 旁路时钟使能 | `E-RTL-PORTS` |
| `IO-270` | `dft.sram` | `sram_ctrl5` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:317` | `I/1` | Generated | `sigFromSrams_bore_5_ram_aux_clk` | SRAM 辅助时钟 | `E-RTL-PORTS` |
| `IO-271` | `dft.sram` | `sram_ctrl5` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:318` | `I/1` | Generated | `sigFromSrams_bore_5_ram_aux_ckbp` | SRAM 辅助反相时钟 | `E-RTL-PORTS` |
| `IO-272` | `dft.sram` | `sram_ctrl5` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:319` | `I/1` | Generated | `sigFromSrams_bore_5_ram_mcp_hold` | SRAM MCP hold | `E-RTL-PORTS` |
| `IO-273` | `dft.sram` | `sram_ctrl5` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:320` | `I/1` | Generated | `sigFromSrams_bore_5_cgen` | SRAM 时钟门控使能 | `E-RTL-PORTS` |
| `IO-274` | `dft.sram` | `sram_ctrl6` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:321` | `I/1` | Generated | `sigFromSrams_bore_6_ram_hold` | SRAM hold，正常置无效 | `E-RTL-PORTS` |
| `IO-275` | `dft.sram` | `sram_ctrl6` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:322` | `I/1` | Generated | `sigFromSrams_bore_6_ram_bypass` | SRAM bypass | `E-RTL-PORTS` |
| `IO-276` | `dft.sram` | `sram_ctrl6` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:323` | `I/1` | Generated | `sigFromSrams_bore_6_ram_bp_clken` | SRAM 旁路时钟使能 | `E-RTL-PORTS` |
| `IO-277` | `dft.sram` | `sram_ctrl6` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:324` | `I/1` | Generated | `sigFromSrams_bore_6_ram_aux_clk` | SRAM 辅助时钟 | `E-RTL-PORTS` |
| `IO-278` | `dft.sram` | `sram_ctrl6` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:325` | `I/1` | Generated | `sigFromSrams_bore_6_ram_aux_ckbp` | SRAM 辅助反相时钟 | `E-RTL-PORTS` |
| `IO-279` | `dft.sram` | `sram_ctrl6` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:326` | `I/1` | Generated | `sigFromSrams_bore_6_ram_mcp_hold` | SRAM MCP hold | `E-RTL-PORTS` |
| `IO-280` | `dft.sram` | `sram_ctrl6` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:327` | `I/1` | Generated | `sigFromSrams_bore_6_cgen` | SRAM 时钟门控使能 | `E-RTL-PORTS` |
| `IO-281` | `dft.sram` | `sram_ctrl7` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:328` | `I/1` | Generated | `sigFromSrams_bore_7_ram_hold` | SRAM hold，正常置无效 | `E-RTL-PORTS` |
| `IO-282` | `dft.sram` | `sram_ctrl7` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:329` | `I/1` | Generated | `sigFromSrams_bore_7_ram_bypass` | SRAM bypass | `E-RTL-PORTS` |
| `IO-283` | `dft.sram` | `sram_ctrl7` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:330` | `I/1` | Generated | `sigFromSrams_bore_7_ram_bp_clken` | SRAM 旁路时钟使能 | `E-RTL-PORTS` |
| `IO-284` | `dft.sram` | `sram_ctrl7` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:331` | `I/1` | Generated | `sigFromSrams_bore_7_ram_aux_clk` | SRAM 辅助时钟 | `E-RTL-PORTS` |
| `IO-285` | `dft.sram` | `sram_ctrl7` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:332` | `I/1` | Generated | `sigFromSrams_bore_7_ram_aux_ckbp` | SRAM 辅助反相时钟 | `E-RTL-PORTS` |
| `IO-286` | `dft.sram` | `sram_ctrl7` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:333` | `I/1` | Generated | `sigFromSrams_bore_7_ram_mcp_hold` | SRAM MCP hold | `E-RTL-PORTS` |
| `IO-287` | `dft.sram` | `sram_ctrl7` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:334` | `I/1` | Generated | `sigFromSrams_bore_7_cgen` | SRAM 时钟门控使能 | `E-RTL-PORTS` |
| `IO-288` | `dft.sram` | `sram_ctrl8` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:335` | `I/1` | Generated | `sigFromSrams_bore_8_ram_hold` | SRAM hold，正常置无效 | `E-RTL-PORTS` |
| `IO-289` | `dft.sram` | `sram_ctrl8` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:336` | `I/1` | Generated | `sigFromSrams_bore_8_ram_bypass` | SRAM bypass | `E-RTL-PORTS` |
| `IO-290` | `dft.sram` | `sram_ctrl8` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:337` | `I/1` | Generated | `sigFromSrams_bore_8_ram_bp_clken` | SRAM 旁路时钟使能 | `E-RTL-PORTS` |
| `IO-291` | `dft.sram` | `sram_ctrl8` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:338` | `I/1` | Generated | `sigFromSrams_bore_8_ram_aux_clk` | SRAM 辅助时钟 | `E-RTL-PORTS` |
| `IO-292` | `dft.sram` | `sram_ctrl8` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:339` | `I/1` | Generated | `sigFromSrams_bore_8_ram_aux_ckbp` | SRAM 辅助反相时钟 | `E-RTL-PORTS` |
| `IO-293` | `dft.sram` | `sram_ctrl8` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:340` | `I/1` | Generated | `sigFromSrams_bore_8_ram_mcp_hold` | SRAM MCP hold | `E-RTL-PORTS` |
| `IO-294` | `dft.sram` | `sram_ctrl8` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:341` | `I/1` | Generated | `sigFromSrams_bore_8_cgen` | SRAM 时钟门控使能 | `E-RTL-PORTS` |
| `IO-295` | `dft.sram` | `sram_ctrl9` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:342` | `I/1` | Generated | `sigFromSrams_bore_9_ram_hold` | SRAM hold，正常置无效 | `E-RTL-PORTS` |
| `IO-296` | `dft.sram` | `sram_ctrl9` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:343` | `I/1` | Generated | `sigFromSrams_bore_9_ram_bypass` | SRAM bypass | `E-RTL-PORTS` |
| `IO-297` | `dft.sram` | `sram_ctrl9` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:344` | `I/1` | Generated | `sigFromSrams_bore_9_ram_bp_clken` | SRAM 旁路时钟使能 | `E-RTL-PORTS` |
| `IO-298` | `dft.sram` | `sram_ctrl9` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:345` | `I/1` | Generated | `sigFromSrams_bore_9_ram_aux_clk` | SRAM 辅助时钟 | `E-RTL-PORTS` |
| `IO-299` | `dft.sram` | `sram_ctrl9` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:346` | `I/1` | Generated | `sigFromSrams_bore_9_ram_aux_ckbp` | SRAM 辅助反相时钟 | `E-RTL-PORTS` |
| `IO-300` | `dft.sram` | `sram_ctrl9` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:347` | `I/1` | Generated | `sigFromSrams_bore_9_ram_mcp_hold` | SRAM MCP hold | `E-RTL-PORTS` |
| `IO-301` | `dft.sram` | `sram_ctrl9` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:348` | `I/1` | Generated | `sigFromSrams_bore_9_cgen` | SRAM 时钟门控使能 | `E-RTL-PORTS` |
| `IO-302` | `dft.sram` | `sram_ctrl10` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:349` | `I/1` | Generated | `sigFromSrams_bore_10_ram_hold` | SRAM hold，正常置无效 | `E-RTL-PORTS` |
| `IO-303` | `dft.sram` | `sram_ctrl10` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:350` | `I/1` | Generated | `sigFromSrams_bore_10_ram_bypass` | SRAM bypass | `E-RTL-PORTS` |
| `IO-304` | `dft.sram` | `sram_ctrl10` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:351` | `I/1` | Generated | `sigFromSrams_bore_10_ram_bp_clken` | SRAM 旁路时钟使能 | `E-RTL-PORTS` |
| `IO-305` | `dft.sram` | `sram_ctrl10` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:352` | `I/1` | Generated | `sigFromSrams_bore_10_ram_aux_clk` | SRAM 辅助时钟 | `E-RTL-PORTS` |
| `IO-306` | `dft.sram` | `sram_ctrl10` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:353` | `I/1` | Generated | `sigFromSrams_bore_10_ram_aux_ckbp` | SRAM 辅助反相时钟 | `E-RTL-PORTS` |
| `IO-307` | `dft.sram` | `sram_ctrl10` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:354` | `I/1` | Generated | `sigFromSrams_bore_10_ram_mcp_hold` | SRAM MCP hold | `E-RTL-PORTS` |
| `IO-308` | `dft.sram` | `sram_ctrl10` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:355` | `I/1` | Generated | `sigFromSrams_bore_10_cgen` | SRAM 时钟门控使能 | `E-RTL-PORTS` |
| `IO-309` | `dft.sram` | `sram_ctrl11` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:356` | `I/1` | Generated | `sigFromSrams_bore_11_ram_hold` | SRAM hold，正常置无效 | `E-RTL-PORTS` |
| `IO-310` | `dft.sram` | `sram_ctrl11` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:357` | `I/1` | Generated | `sigFromSrams_bore_11_ram_bypass` | SRAM bypass | `E-RTL-PORTS` |
| `IO-311` | `dft.sram` | `sram_ctrl11` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:358` | `I/1` | Generated | `sigFromSrams_bore_11_ram_bp_clken` | SRAM 旁路时钟使能 | `E-RTL-PORTS` |
| `IO-312` | `dft.sram` | `sram_ctrl11` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:359` | `I/1` | Generated | `sigFromSrams_bore_11_ram_aux_clk` | SRAM 辅助时钟 | `E-RTL-PORTS` |
| `IO-313` | `dft.sram` | `sram_ctrl11` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:360` | `I/1` | Generated | `sigFromSrams_bore_11_ram_aux_ckbp` | SRAM 辅助反相时钟 | `E-RTL-PORTS` |
| `IO-314` | `dft.sram` | `sram_ctrl11` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:361` | `I/1` | Generated | `sigFromSrams_bore_11_ram_mcp_hold` | SRAM MCP hold | `E-RTL-PORTS` |
| `IO-315` | `dft.sram` | `sram_ctrl11` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:362` | `I/1` | Generated | `sigFromSrams_bore_11_cgen` | SRAM 时钟门控使能 | `E-RTL-PORTS` |
| `IO-316` | `dft.sram` | `sram_ctrl12` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:363` | `I/1` | Generated | `sigFromSrams_bore_12_ram_hold` | SRAM hold，正常置无效 | `E-RTL-PORTS` |
| `IO-317` | `dft.sram` | `sram_ctrl12` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:364` | `I/1` | Generated | `sigFromSrams_bore_12_ram_bypass` | SRAM bypass | `E-RTL-PORTS` |
| `IO-318` | `dft.sram` | `sram_ctrl12` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:365` | `I/1` | Generated | `sigFromSrams_bore_12_ram_bp_clken` | SRAM 旁路时钟使能 | `E-RTL-PORTS` |
| `IO-319` | `dft.sram` | `sram_ctrl12` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:366` | `I/1` | Generated | `sigFromSrams_bore_12_ram_aux_clk` | SRAM 辅助时钟 | `E-RTL-PORTS` |
| `IO-320` | `dft.sram` | `sram_ctrl12` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:367` | `I/1` | Generated | `sigFromSrams_bore_12_ram_aux_ckbp` | SRAM 辅助反相时钟 | `E-RTL-PORTS` |
| `IO-321` | `dft.sram` | `sram_ctrl12` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:368` | `I/1` | Generated | `sigFromSrams_bore_12_ram_mcp_hold` | SRAM MCP hold | `E-RTL-PORTS` |
| `IO-322` | `dft.sram` | `sram_ctrl12` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:369` | `I/1` | Generated | `sigFromSrams_bore_12_cgen` | SRAM 时钟门控使能 | `E-RTL-PORTS` |
| `IO-323` | `dft.sram` | `sram_ctrl13` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:370` | `I/1` | Generated | `sigFromSrams_bore_13_ram_hold` | SRAM hold，正常置无效 | `E-RTL-PORTS` |
| `IO-324` | `dft.sram` | `sram_ctrl13` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:371` | `I/1` | Generated | `sigFromSrams_bore_13_ram_bypass` | SRAM bypass | `E-RTL-PORTS` |
| `IO-325` | `dft.sram` | `sram_ctrl13` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:372` | `I/1` | Generated | `sigFromSrams_bore_13_ram_bp_clken` | SRAM 旁路时钟使能 | `E-RTL-PORTS` |
| `IO-326` | `dft.sram` | `sram_ctrl13` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:373` | `I/1` | Generated | `sigFromSrams_bore_13_ram_aux_clk` | SRAM 辅助时钟 | `E-RTL-PORTS` |
| `IO-327` | `dft.sram` | `sram_ctrl13` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:374` | `I/1` | Generated | `sigFromSrams_bore_13_ram_aux_ckbp` | SRAM 辅助反相时钟 | `E-RTL-PORTS` |
| `IO-328` | `dft.sram` | `sram_ctrl13` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:375` | `I/1` | Generated | `sigFromSrams_bore_13_ram_mcp_hold` | SRAM MCP hold | `E-RTL-PORTS` |
| `IO-329` | `dft.sram` | `sram_ctrl13` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:376` | `I/1` | Generated | `sigFromSrams_bore_13_cgen` | SRAM 时钟门控使能 | `E-RTL-PORTS` |
| `IO-330` | `dft.sram` | `sram_ctrl14` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:377` | `I/1` | Generated | `sigFromSrams_bore_14_ram_hold` | SRAM hold，正常置无效 | `E-RTL-PORTS` |
| `IO-331` | `dft.sram` | `sram_ctrl14` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:378` | `I/1` | Generated | `sigFromSrams_bore_14_ram_bypass` | SRAM bypass | `E-RTL-PORTS` |
| `IO-332` | `dft.sram` | `sram_ctrl14` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:379` | `I/1` | Generated | `sigFromSrams_bore_14_ram_bp_clken` | SRAM 旁路时钟使能 | `E-RTL-PORTS` |
| `IO-333` | `dft.sram` | `sram_ctrl14` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:380` | `I/1` | Generated | `sigFromSrams_bore_14_ram_aux_clk` | SRAM 辅助时钟 | `E-RTL-PORTS` |
| `IO-334` | `dft.sram` | `sram_ctrl14` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:381` | `I/1` | Generated | `sigFromSrams_bore_14_ram_aux_ckbp` | SRAM 辅助反相时钟 | `E-RTL-PORTS` |
| `IO-335` | `dft.sram` | `sram_ctrl14` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:382` | `I/1` | Generated | `sigFromSrams_bore_14_ram_mcp_hold` | SRAM MCP hold | `E-RTL-PORTS` |
| `IO-336` | `dft.sram` | `sram_ctrl14` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:383` | `I/1` | Generated | `sigFromSrams_bore_14_cgen` | SRAM 时钟门控使能 | `E-RTL-PORTS` |
| `IO-337` | `dft.sram` | `sram_ctrl15` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:384` | `I/1` | Generated | `sigFromSrams_bore_15_ram_hold` | SRAM hold，正常置无效 | `E-RTL-PORTS` |
| `IO-338` | `dft.sram` | `sram_ctrl15` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:385` | `I/1` | Generated | `sigFromSrams_bore_15_ram_bypass` | SRAM bypass | `E-RTL-PORTS` |
| `IO-339` | `dft.sram` | `sram_ctrl15` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:386` | `I/1` | Generated | `sigFromSrams_bore_15_ram_bp_clken` | SRAM 旁路时钟使能 | `E-RTL-PORTS` |
| `IO-340` | `dft.sram` | `sram_ctrl15` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:387` | `I/1` | Generated | `sigFromSrams_bore_15_ram_aux_clk` | SRAM 辅助时钟 | `E-RTL-PORTS` |
| `IO-341` | `dft.sram` | `sram_ctrl15` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:388` | `I/1` | Generated | `sigFromSrams_bore_15_ram_aux_ckbp` | SRAM 辅助反相时钟 | `E-RTL-PORTS` |
| `IO-342` | `dft.sram` | `sram_ctrl15` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:389` | `I/1` | Generated | `sigFromSrams_bore_15_ram_mcp_hold` | SRAM MCP hold | `E-RTL-PORTS` |
| `IO-343` | `dft.sram` | `sram_ctrl15` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:390` | `I/1` | Generated | `sigFromSrams_bore_15_cgen` | SRAM 时钟门控使能 | `E-RTL-PORTS` |
| `IO-344` | `dft.sram` | `sram_ctrl16` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:391` | `I/1` | Generated | `sigFromSrams_bore_16_ram_hold` | SRAM hold，正常置无效 | `E-RTL-PORTS` |
| `IO-345` | `dft.sram` | `sram_ctrl16` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:392` | `I/1` | Generated | `sigFromSrams_bore_16_ram_bypass` | SRAM bypass | `E-RTL-PORTS` |
| `IO-346` | `dft.sram` | `sram_ctrl16` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:393` | `I/1` | Generated | `sigFromSrams_bore_16_ram_bp_clken` | SRAM 旁路时钟使能 | `E-RTL-PORTS` |
| `IO-347` | `dft.sram` | `sram_ctrl16` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:394` | `I/1` | Generated | `sigFromSrams_bore_16_ram_aux_clk` | SRAM 辅助时钟 | `E-RTL-PORTS` |
| `IO-348` | `dft.sram` | `sram_ctrl16` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:395` | `I/1` | Generated | `sigFromSrams_bore_16_ram_aux_ckbp` | SRAM 辅助反相时钟 | `E-RTL-PORTS` |
| `IO-349` | `dft.sram` | `sram_ctrl16` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:396` | `I/1` | Generated | `sigFromSrams_bore_16_ram_mcp_hold` | SRAM MCP hold | `E-RTL-PORTS` |
| `IO-350` | `dft.sram` | `sram_ctrl16` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:397` | `I/1` | Generated | `sigFromSrams_bore_16_cgen` | SRAM 时钟门控使能 | `E-RTL-PORTS` |
| `IO-351` | `dft.sram` | `sram_ctrl17` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:398` | `I/1` | Generated | `sigFromSrams_bore_17_ram_hold` | SRAM hold，正常置无效 | `E-RTL-PORTS` |
| `IO-352` | `dft.sram` | `sram_ctrl17` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:399` | `I/1` | Generated | `sigFromSrams_bore_17_ram_bypass` | SRAM bypass | `E-RTL-PORTS` |
| `IO-353` | `dft.sram` | `sram_ctrl17` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:400` | `I/1` | Generated | `sigFromSrams_bore_17_ram_bp_clken` | SRAM 旁路时钟使能 | `E-RTL-PORTS` |
| `IO-354` | `dft.sram` | `sram_ctrl17` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:401` | `I/1` | Generated | `sigFromSrams_bore_17_ram_aux_clk` | SRAM 辅助时钟 | `E-RTL-PORTS` |
| `IO-355` | `dft.sram` | `sram_ctrl17` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:402` | `I/1` | Generated | `sigFromSrams_bore_17_ram_aux_ckbp` | SRAM 辅助反相时钟 | `E-RTL-PORTS` |
| `IO-356` | `dft.sram` | `sram_ctrl17` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:403` | `I/1` | Generated | `sigFromSrams_bore_17_ram_mcp_hold` | SRAM MCP hold | `E-RTL-PORTS` |
| `IO-357` | `dft.sram` | `sram_ctrl17` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:404` | `I/1` | Generated | `sigFromSrams_bore_17_cgen` | SRAM 时钟门控使能 | `E-RTL-PORTS` |
| `IO-358` | `dft.sram` | `sram_ctrl18` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:405` | `I/1` | Generated | `sigFromSrams_bore_18_ram_hold` | SRAM hold，正常置无效 | `E-RTL-PORTS` |
| `IO-359` | `dft.sram` | `sram_ctrl18` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:406` | `I/1` | Generated | `sigFromSrams_bore_18_ram_bypass` | SRAM bypass | `E-RTL-PORTS` |
| `IO-360` | `dft.sram` | `sram_ctrl18` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:407` | `I/1` | Generated | `sigFromSrams_bore_18_ram_bp_clken` | SRAM 旁路时钟使能 | `E-RTL-PORTS` |
| `IO-361` | `dft.sram` | `sram_ctrl18` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:408` | `I/1` | Generated | `sigFromSrams_bore_18_ram_aux_clk` | SRAM 辅助时钟 | `E-RTL-PORTS` |
| `IO-362` | `dft.sram` | `sram_ctrl18` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:409` | `I/1` | Generated | `sigFromSrams_bore_18_ram_aux_ckbp` | SRAM 辅助反相时钟 | `E-RTL-PORTS` |
| `IO-363` | `dft.sram` | `sram_ctrl18` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:410` | `I/1` | Generated | `sigFromSrams_bore_18_ram_mcp_hold` | SRAM MCP hold | `E-RTL-PORTS` |
| `IO-364` | `dft.sram` | `sram_ctrl18` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:411` | `I/1` | Generated | `sigFromSrams_bore_18_cgen` | SRAM 时钟门控使能 | `E-RTL-PORTS` |
| `IO-365` | `dft.sram` | `sram_ctrl19` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:412` | `I/1` | Generated | `sigFromSrams_bore_19_ram_hold` | SRAM hold，正常置无效 | `E-RTL-PORTS` |
| `IO-366` | `dft.sram` | `sram_ctrl19` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:413` | `I/1` | Generated | `sigFromSrams_bore_19_ram_bypass` | SRAM bypass | `E-RTL-PORTS` |
| `IO-367` | `dft.sram` | `sram_ctrl19` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:414` | `I/1` | Generated | `sigFromSrams_bore_19_ram_bp_clken` | SRAM 旁路时钟使能 | `E-RTL-PORTS` |
| `IO-368` | `dft.sram` | `sram_ctrl19` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:415` | `I/1` | Generated | `sigFromSrams_bore_19_ram_aux_clk` | SRAM 辅助时钟 | `E-RTL-PORTS` |
| `IO-369` | `dft.sram` | `sram_ctrl19` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:416` | `I/1` | Generated | `sigFromSrams_bore_19_ram_aux_ckbp` | SRAM 辅助反相时钟 | `E-RTL-PORTS` |
| `IO-370` | `dft.sram` | `sram_ctrl19` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:417` | `I/1` | Generated | `sigFromSrams_bore_19_ram_mcp_hold` | SRAM MCP hold | `E-RTL-PORTS` |
| `IO-371` | `dft.sram` | `sram_ctrl19` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:418` | `I/1` | Generated | `sigFromSrams_bore_19_cgen` | SRAM 时钟门控使能 | `E-RTL-PORTS` |
| `IO-372` | `dft.sram` | `sram_ctrl20` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:419` | `I/1` | Generated | `sigFromSrams_bore_20_ram_hold` | SRAM hold，正常置无效 | `E-RTL-PORTS` |
| `IO-373` | `dft.sram` | `sram_ctrl20` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:420` | `I/1` | Generated | `sigFromSrams_bore_20_ram_bypass` | SRAM bypass | `E-RTL-PORTS` |
| `IO-374` | `dft.sram` | `sram_ctrl20` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:421` | `I/1` | Generated | `sigFromSrams_bore_20_ram_bp_clken` | SRAM 旁路时钟使能 | `E-RTL-PORTS` |
| `IO-375` | `dft.sram` | `sram_ctrl20` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:422` | `I/1` | Generated | `sigFromSrams_bore_20_ram_aux_clk` | SRAM 辅助时钟 | `E-RTL-PORTS` |
| `IO-376` | `dft.sram` | `sram_ctrl20` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:423` | `I/1` | Generated | `sigFromSrams_bore_20_ram_aux_ckbp` | SRAM 辅助反相时钟 | `E-RTL-PORTS` |
| `IO-377` | `dft.sram` | `sram_ctrl20` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:424` | `I/1` | Generated | `sigFromSrams_bore_20_ram_mcp_hold` | SRAM MCP hold | `E-RTL-PORTS` |
| `IO-378` | `dft.sram` | `sram_ctrl20` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:425` | `I/1` | Generated | `sigFromSrams_bore_20_cgen` | SRAM 时钟门控使能 | `E-RTL-PORTS` |
| `IO-379` | `dft.cg` | `cg_ctrl` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:426` | `I/1` | Generated | `cg_bore_cgen` | 时钟门控 BIST 使能 | `E-RTL-PORTS` |
| `IO-380` | `dft.cg` | `cg_ctrl` | `inputs/L2TLBWrapper/L2TLBWrapper.sv:427` | `I/1` | Generated | `cg_bore_1_cgen` | 时钟门控 BIST 使能 | `E-RTL-PORTS` |

上表逐行覆盖 ports.csv 的全部 381 个端口，未增加、删除或改写方向与位宽。`mem.d`、`tlb1.resp` 与 `mem.a` 的 ready 不对称是本设计最重要的接口约束：`mem.d` 与 `tlb1.resp` 没有 ready，必须每个有效事件当拍消费；`mem.a` 有 ready 且被 flush/WFI 门控。

## 附录 B：参数、编码、状态与复位

### 参数与配置

| 参数 ID | 参数 / 派生常量 | 配置值 | 约束或裁剪 | 证据 |
| --- | --- | --- | --- | --- |
| `PARAM-01` | TLB 请求端口数 | 2 | 生成 RTL 固定，每端口一个请求子通道 | `E-RTL-TOP` |
| `PARAM-02` | 客户端在途请求上限 | 40 | `tlbCounter < 40` 控制入口 ready | `E-RTL-FLUSH` |
| `PARAM-03` | Miss Queue 深度 | 40 | 6 位读写指针的 40 项队列 | `E-RTL-QUEUE40` |
| `PARAM-04` | 预取历史深度 | 4 | 保存 4 个 4 KiB 行 | `E-RTL-PREF` |
| `PARAM-05` | 内存源标识宽度 | 4 | 16 个源，普通回填排除 bit3 | `E-RTL-MEM` |
| `PARAM-06` | 性能通道数量与流水级数 | 19 × 2 | 19 路 6 位，各两级寄存 | `E-RTL-PERF` |
| `PARAM-07` | PtwCache L1 存储宏 | 4 × 786 位 | 结构固定，未参数化 | `E-RTL-SRAM` |
| `PARAM-08` | PtwCache L0 存储宏 | 64 × 114 位 | 结构固定，未参数化 | `E-RTL-SRAM` |
| `PARAM-09` | bitmap 存储宏 | 32 × 90 位 | 结构固定，未参数化 | `E-RTL-SRAM` |
| `PARAM-10` | SRAM BIST 控制组 | 21 组 + 2 时钟门控 | 三组 bore 通道加 21 组 sigFromSrams | `E-RTL-TOP` |

### 编码、状态与复位

| 状态/编码 ID | 名称或编码 | 进入条件 | 退出条件 | reset 值 / 复位行为 | 证据 |
| --- | --- | --- | --- | --- | --- |
| `STATE-01` | `s2xlate`：0 不翻译，1 仅 VS，2 仅 G，3 VS+G | 请求有效时由生产者或预取逻辑给出 | 响应握手完成 | 载荷信号，无独立复位值 | `E-RTL-PREF` |
| `STATE-02` | `pf`、`af`、`gpf`、`gaf` 异常标志 | 页表项或权限检查产生异常 | 随响应被消费 | 载荷信号，无独立复位值 | `E-RTL-RESP` |
| `STATE-03` | `mem.a.valid` 门控状态 | 内部仲裁有效且非 flush、非延迟 WFI | ready 接受或门控生效 | 由无复位复制寄存器决定，见 `OPEN-RESET-01` | `E-RTL-MEM`、`E-RTL-FLUSH` |
| `STATE-04` | `perf` 输出流水 | 每个时钟上升沿 | 持续更新，无退出条件 | 无复位，前两拍可能不确定 | `E-RTL-PERF` |
| `STATE-05` | `wfi_safe` 安全指示 | 延迟 WFI 为高且 16 个在途响应标记全 0 | WFI 撤销或在途响应出现 | 寄存器无复位路径，见 `OPEN-RESET-01` | `E-RTL-WFI` |

## 附录 C：范围、文档控制、证据与版本变更

### 范围与文档控制

| 项目 | 内容 |
| --- | --- |
| 使用模板版本 | v6.0.0 |
| DUT / 顶层模块 | `L2TLBWrapper` |
| Elaborated RTL 顶层 | `L2TLBWrapper` |
| 文档状态 | Draft |
| RTL/source 基线 | `3cdeaff9437ab87c03848cba555d8274d0c5c07a7a95317d7b48ba69154d85f5` |
| 适用配置 | `Generic` |
| RTL 生成状态 | `provided`（pyslang 9.1.0 解析并展开） |
| RTL 证据 | `outputs/evidence/manifest.json`；`outputs/evidence/ports.csv`；381 ports；rtl_sha256 `1b24ec816da962ae531f2277ba5e1f1d3d68c3882b7db1c76b3bc458ed1540fe` |
| Mermaid 图形源码 | `1` |
| 生成日期 | `2026-12-10` |

| 范围或条件 | 裁定 | 理由 / 证据 |
| --- | --- | --- |
| DUT 边界 | `included` | 顶层端口与 MBIST 旁路；内部 L2TLB 行为作为子模块说明 |
| 相关模块源码（支撑正文的） | `L2TLB.sv、PtwCache.sv、PTW.sv、LLPTW.sv、L2TlbMissQueue.sv、L2TlbPrefetch.sv、Queue40_L2TlbMQBundle.sv、Arbiter1_L2TLBImp_Anon.sv、Arbiter2_PtwReq.sv、Arbiter5_L2TlbWithHptwIdBundle.sv、MbistPipePtwL1.sv、SplittedSRAM_1.sv、PMPChecker.sv、DelayN_1.sv、DelayN_8.sv、DelayN_153.sv` | `E-REL-*` 与 manifest 的 related_sources 一致 |
| 未覆盖验证 | `仿真、回归、断言编译、formal、coverage` | `OPEN-SIM-01`、`OPEN-FORMAL-01` |
| 特性门控 | `not applicable` | 无顶层参数；BIST 由输入控制 |

### 证据与版本变更

| Evidence ID | 类型 | 来源位置 | Commit / 配置 | 支持内容 |
| --- | --- | --- | --- | --- |
| `E-RTL-TOP` | RTL/ports | `outputs/evidence/L2TLBWrapper.sv:46-987` | `3cdeaff/Generic` | 顶层端口、单 L2TLB 实例、性能流水 |
| `E-RTL-PORTS` | RTL/ports | `inputs/L2TLBWrapper/L2TLBWrapper.sv:46-428` | `3cdeaff/Generic` | 381 个端口的方向、位宽与声明位置 |
| `E-RTL-PERF` | RTL | `outputs/evidence/L2TLBWrapper.sv:487-526` | `3cdeaff/Generic` | 19 路两级性能寄存器，无复位 |
| `E-RTL-PERF-ASSIGN` | RTL | `outputs/evidence/L2TLBWrapper.sv:967-985` | `3cdeaff/Generic` | `perf` 输出取第二级寄存器 |
| `E-RTL-ARB1` | Related source | `inputs/L2TLBWrapper/L2TLB.sv:13820-13870` | `3cdeaff/Generic` | 两个客户端请求仲裁与 miss/prefetch 复用入口 |
| `E-RTL-ARB2` | Related source | `inputs/L2TLBWrapper/Arbiter2_PtwReq.sv:18-24` | `3cdeaff/Generic` | 端口 0 优先、端口 1 需端口 0 无效 |
| `E-RTL-ARB5` | Related source | `inputs/L2TLBWrapper/Arbiter5_L2TlbWithHptwIdBundle.sv:40-83` | `3cdeaff/Generic` | 维修、客户端、预取的固定优先级 |
| `E-RTL-L2TLB` | Related source | `inputs/L2TLBWrapper/L2TLB.sv:19636-19722` | `3cdeaff/Generic` | 预取、Miss Queue、WFI、内存仲裁例化 |
| `E-RTL-RESP` | Related source | `inputs/L2TLBWrapper/L2TLB.sv:15727-15784` | `3cdeaff/Generic` | 端口 0 响应选择与 ready/payload 连接 |
| `E-RTL-RESP0` | Related source | `inputs/L2TLBWrapper/Arbiter1_L2TLBImp_Anon.sv:121-123` | `3cdeaff/Generic` | 响应仲裁纯组合透传 |
| `E-RTL-RESP3` | Related source | `inputs/L2TLBWrapper/L2TLB.sv:17986-17995` | `3cdeaff/Generic` | 缓存、PTW、LLPTW 响应合流 |
| `E-RTL-MEM` | Related source | `inputs/L2TLBWrapper/L2TLB.sv:19758-19764` | `3cdeaff/Generic` | A 通道 valid 门控、源标识、地址对齐 |
| `E-RTL-MEMRDY` | Related source | `inputs/L2TLBWrapper/L2TLB.sv:3079-3080` | `3cdeaff/Generic` | `mem.a.ready` 受 flush/WFI 门控 |
| `E-RTL-FLUSH` | Related source | `inputs/L2TLBWrapper/L2TLB.sv:2091-2097` | `3cdeaff/Generic` | flush 组成与 40 在途上限 |
| `E-RTL-WFI` | Related source | `inputs/L2TLBWrapper/L2TLB.sv:19686-19699` | `3cdeaff/Generic` | WFI 两级延迟与在途响应清零条件 |
| `E-RTL-CSR` | Related source | `inputs/L2TLBWrapper/L2TLB.sv:9220-9256` | `3cdeaff/Generic` | CSR 配置一级寄存与复制 |
| `E-RTL-MQ` | Related source | `inputs/L2TLBWrapper/L2TlbMissQueue.sv:26-46` | `3cdeaff/Generic` | 40 项 Miss Queue 与 flush |
| `E-RTL-QUEUE40` | Related source | `inputs/L2TLBWrapper/Queue40_L2TlbMQBundle.sv:66-70` | `3cdeaff/Generic` | 6 位指针与队列存储 |
| `E-RTL-PREF` | Related source | `inputs/L2TLBWrapper/L2TlbPrefetch.sv:65-167` | `3cdeaff/Generic` | 4 行历史、下一行计算与实时 s2xlate |
| `E-RTL-PTW` | Related source | `inputs/L2TLBWrapper/L2TLB.sv:13086-13111` | `3cdeaff/Generic` | PTW 请求接受条件与第一次/后续区分 |
| `E-RTL-MBIST` | Related source | `inputs/L2TLBWrapper/MbistPipePtwL1.sv:81-109` | `3cdeaff/Generic` | BIST 阵列选择与请求激活 |
| `E-RTL-SRAM` | Related source | `inputs/L2TLBWrapper/SplittedSRAM_1.sv:119-136` | `3cdeaff/Generic` | SRAM BIST/旁路接口与 21 组控制 |
| `E-REL-7F20BDF168DC` | Related source | `inputs/L2TLBWrapper/PMPChecker.sv:2-11` | `3cdeaff/Generic；sha256=3dc22116d1294c2abb48279a102c36b06c710f603446457bf940493cb4bdff11` | PMP 检查器配置与地址输入 |

| 版本变更 ID | 变更类型 | 本次变更 | 影响范围 | 依据 |
| --- | --- | --- | --- | --- |
| `CHANGE-01` | Initial | 初始文档，覆盖 10 个行为、18 个 CK、6 个覆盖组与 381 端口映射 | 全部章节 | `E-RTL-TOP`、`E-RTL-PORTS` / `OPEN-*` |

## 附录 D：CK 追溯矩阵

### 功能组与 FC

| FC | 所属 FG | 验证目标 | 关联行为 | Testplan 行 |
| --- | --- | --- | --- | --- |
| `FC-INPUT-CONTRACT` | `FG-API` | 入口与响应握手、payload 保持、无 ready 通道 | `P-REQ-ACCEPT`、`P-HIT-RESP`、`P-MEM-ISSUE` | 1,4,8 |
| `FC-BEHAVIOR` | `FG-CORE` | 接受优先级、命中/未命中响应、性能流水 | `P-REQ-ACCEPT`、`P-HIT-RESP`、`P-MISS-WALK`、`P-PERF-PIPE` | 2,3,5,13,15 |
| `FC-MEMORY` | `FG-CORE` | 内存通道门控、对齐、WFI 安全 | `P-MEM-ISSUE`、`P-WFI-SAFE` | 6,7,12 |
| `FC-RECOVERY` | `FG-RECOVERY` | sfence/CSR flush 与恢复 | `P-SFENCE-FLUSH` | 9,16 |
| `FC-CONFIG` | `FG-RECOVERY` | CSR 寄存、配置切换与预取类型 | `P-CSR-CONFIG`、`P-PREFETCH` | 10,11,17 |
| `FC-DFT` | `FG-DFT` | BIST 选择与功能隔离 | `P-DFT-BIST` | 14,18 |

### CK 追溯

| CK | FC | 检查目标 | Style | 属性状态 | Test Case | Coverage | 签核状态 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `CK-REQ-HANDSHAKE` | `FC-INPUT-CONTRACT` | 入口 payload 保持 | Assume | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-REQ-PRIORITY` | `FC-BEHAVIOR` | 端口 0 优先 | Assert | Planned | `CASE-BOUNDARY` | `COV-BOUNDARY` | OPEN |
| `CK-RESP-PORT` | `FC-BEHAVIOR` | 响应路由与页表项 | Assert/Seq | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-RESP-P1-NOREADY` | `FC-INPUT-CONTRACT` | 端口 1 无 ready 消费 | Assert | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-MISS-REPLAY` | `FC-BEHAVIOR` | 未命中单次完成 | Seq | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-MEM-GATE` | `FC-MEMORY` | flush/WFI 门控 | Assert | Planned | `CASE-BOUNDARY` | `COV-BOUNDARY` | OPEN |
| `CK-MEM-ALIGN` | `FC-MEMORY` | 64B 地址对齐 | Assert | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-D-BITS` | `FC-INPUT-CONTRACT` | 响应源匹配 | Assume | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-FLUSH-DRAIN` | `FC-RECOVERY` | flush 后旧事务隔离 | Assert/Seq | Planned | `CASE-RECOVERY` | `COV-RECOVERY` | OPEN |
| `CK-CSR-LATCH` | `FC-CONFIG` | 配置寄存后生效 | Seq | Planned | `CASE-CONFIG` | `COV-CONFIG` | OPEN |
| `CK-PREFETCH-HISTORY` | `FC-CONFIG` | 4 行预取去重 | Seq | Planned | `CASE-CONFIG` | `COV-CONFIG` | OPEN |
| `CK-WFI-SAFE` | `FC-MEMORY` | WFI 安全延迟 | Assert | Planned | `CASE-BOUNDARY` | `COV-BOUNDARY` | OPEN |
| `CK-PERF-PIPE` | `FC-BEHAVIOR` | 性能两级延迟 | Assert | Planned | `CASE-NORMAL` | `COV-PERF` | OPEN |
| `CK-BIST-QUIESCE` | `FC-DFT` | BIST/功能互斥 | Assume | Planned | `CASE-DFT` | `COV-DFT` | OPEN |
| `CK-COVER-BOUNDARY` | `FC-BEHAVIOR` | 边界可达 | Cover | Planned | `CASE-BOUNDARY` | `COV-BOUNDARY` | OPEN |
| `CK-COVER-RECOVERY` | `FC-RECOVERY` | 恢复可达 | Cover | Planned | `CASE-RECOVERY` | `COV-RECOVERY` | OPEN |
| `CK-COVER-CONFIG` | `FC-CONFIG` | 配置交叉可达 | Cover | Planned | `CASE-CONFIG` | `COV-CONFIG` | OPEN |
| `CK-COVER-DFT` | `FC-DFT` | BIST 分箱可达 | Cover | Planned | `CASE-DFT` | `COV-DFT` | OPEN |

## 附录 E：场景视角 Test Case

### CASE-NORMAL：命中与未命中完成

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| TLB 客户端、DUT、内存、页表参考模型 | 复位释放两拍；CSR 为合法配置；内存能返回页表数据 | `tlb*.req` 一个命中请求和一个未命中请求 | `tlb*.resp` 返回对应页表项，未命中最终完成 | `FC-BEHAVIOR`, `FC-INPUT-CONTRACT`, `CK-REQ-HANDSHAKE`, `CK-RESP-PORT`, `CK-RESP-P1-NOREADY`, `CK-MISS-REPLAY`, `CK-MEM-ALIGN`, `CK-D-BITS`, `CK-PERF-PIPE` |

**参与者与前置条件**：客户端保持 payload 直到 ready；内存模型按源标识返回数据；参考模型保存当前 CSR 下的期望页表项。

1. 发送一个命中请求，等待 `tlb0.resp`。
2. 发送一个未命中请求，观察 `mem.a` 与 `mem.d`，等待重放后的 `tlb0.resp`。
3. 比较页表项、权限与异常标志；在两个时钟沿后比较 `perf`。

**验收标准**：页表项与参考模型一致，未命中只产生一个最终响应，`mem.a` 地址对齐，`perf` 延迟两拍；引用 `P-HIT-RESP`、`P-MISS-WALK`、`CK-RESP-PORT`、`COV-NORMAL`。

### CASE-BOUNDARY：40 在途与优先级饥饿

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| TLB 客户端、DUT、WFI 控制 | 在途计数接近 40；端口 0 持续有效；Miss Queue 接近满 | 双端口连续请求、flush/WFI 脉冲 | ready 按优先级与上限变化，无死锁 | `FC-BEHAVIOR`, `FC-MEMORY`, `CK-REQ-PRIORITY`, `CK-MEM-GATE`, `CK-WFI-SAFE`, `CK-COVER-BOUNDARY` |

**参与者与前置条件**：构造 40 个已接受未完成请求；端口 0 保持 valid；同时在途响应和 flush/WFI 交替出现。

1. 施加双端口同拍请求，确认端口 0 优先。
2. 达到 40 后在途上限，确认 ready 变低。
3. 在仍有在途响应时拉高 WFI，确认 `mem.a` 停止且 `wfi_safe` 延迟给出。

**验收标准**：端口 0 有效时端口 1 不接受；上限后不再接受；WFI 后无新 `mem.a` 且 `wfi_safe` 在在途清零后两拍内为高；引用 `P-REQ-ACCEPT`、`P-MEM-ISSUE`、`P-WFI-SAFE`、`COV-BOUNDARY`。

### CASE-RECOVERY：sfence 与在途页表访问

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| 执行/提交、DUT、内存、TLB 客户端 | 已发出未完成页表读取；Miss Queue 非空 | `mmu.sfence.valid` 脉冲或 CSR changed | 旧响应被吸收，队列清空，新请求使用新配置 | `FC-RECOVERY`, `CK-FLUSH-DRAIN`, `CK-COVER-RECOVERY` |

**参与者与前置条件**：内存延迟响应使页表访问在 flush 后返回；客户端保持已有响应 pending。

1. 发出未命中请求并等待 `mem.a`。
2. 在响应返回前施加 sfence。
3. flush 后发送新请求，确认旧响应不形成新的完成。

**验收标准**：flush 后无旧配置对应的 `tlb*.resp` 新完成；Miss Queue 与预取历史为空；新请求完成；引用 `P-SFENCE-FLUSH`、`CK-FLUSH-DRAIN`、`COV-RECOVERY`。

### CASE-CONFIG：CSR 模式切换与预取类型

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| CSR、DUT、TLB 客户端 | 当前为单阶段配置 | satp/vsatp/hgatp 与 changed 改变 | 配置寄存后新请求使用新翻译，预取 `s2xlate` 实时更新 | `FC-CONFIG`, `CK-CSR-LATCH`, `CK-PREFETCH-HISTORY`, `CK-COVER-CONFIG` |

**参与者与前置条件**：先完成一个单阶段请求，再切换到两阶段或 bitmap 模式。

1. 改变 CSR 并保持字段稳定至少两个时钟。
2. 发送新请求，观察翻译阶段和响应字段。
3. 触发首次未命中，检查预取 `s2xlate` 与 4 行历史。

**验收标准**：新请求使用新配置；旧未完成事务被 flush；重复下一行不再预取；引用 `P-CSR-CONFIG`、`P-PREFETCH`、`COV-CONFIG`。

### CASE-DFT：BIST 选择与功能隔离

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| MBIST 控制器、DUT | 功能流量停止；时钟稳定 | `dft.bore*.req` 选择 L1/L0/bitmap | 对应 ack/outdata 返回，未选中宏不应答 | `FC-DFT`, `CK-BIST-QUIESCE`, `CK-COVER-DFT` |

**参与者与前置条件**：外部控制器保证没有功能请求；BIST 请求一次只选一组。

1. 驱动 BIST 请求并等待 ack。
2. 读取 outdata，与写入模式比较。
3. 撤销 BIST 请求，恢复功能流量并确认正常工作。

**验收标准**：选中宏应答且数据匹配；撤销后功能请求正常；引用 `P-DFT-BIST`、`CK-BIST-QUIESCE`、`COV-DFT`。



<!-- rtl2spec: {"config": "Generic", "date": "2026-12-10", "generation_status": "provided", "module": "L2TLBWrapper", "rtl_sha256": "1b24ec816da962ae531f2277ba5e1f1d3d68c3882b7db1c76b3bc458ed1540fe", "source_baseline": "3cdeaff9437ab87c03848cba555d8274d0c5c07a7a95317d7b48ba69154d85f5", "template_version": "v6.0.0"} -->
