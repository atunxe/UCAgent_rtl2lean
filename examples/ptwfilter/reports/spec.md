
# PTWFilter 设计与功能检测点文档

> 模板结构版本：v6.0.0

## 文档摘要

**模块职责**

PTWFilter 位于 TLB 与 PTW 之间，接收 TLB 发出的页表遍历请求，按 VPN 与两阶段翻译模式进行去重过滤后以环形队列缓存，再向 PTW 发出页表遍历请求；PTW 返回的翻译结果按 ASID/VMID/地址匹配回原请求条目，清除对应队列项并把结果以单拍有效响应转发回 TLB。模块另外在 SFENCE 或地址空间标识配置变化时清空队列与在途计数。

**输入与生产者**

- `tlb.req`：由 TLB 提供，用于发起一次页表遍历请求（VPN、两阶段翻译模式、GPA 请求标记）。
- `ptw.resp`：由 PTW 提供，返回页表项翻译结果（S1/S2 条目、错误标记）。
- `cfg.satp_asid`、`cfg.vsatp_asid`、`cfg.hgatp_vmid`：由 CSR 提供，用于响应/请求地址匹配的实时上下文比较。
- `sfence.valid`、`cfg.satp_changed`、`cfg.vsatp_changed`、`cfg.hgatp_changed`、`cfg.priv_virt_changed`：由 SFENCE/CSR 控制路径提供，用于触发队列清空。
- `control.clock`、`control.reset`：由系统提供时钟与异步复位。

**输出与消费者**

- `ptw.req`：由 PTW 接收，向 PTW 发起页表遍历请求（VPN、两阶段翻译模式）。
- `tlb.resp`：由 TLB 接收，返回匹配到的翻译条目结果（S1/S2 条目、错误标记、getGpa 标记）。
- `tlb.req.ready`：由 TLB 采样，表示入口是否还有可用队列信用。

**关键概念**

- **请求队列**：8 项环形缓冲，保存已接受但尚未被 PTW 响应消费的请求。
- **去重过滤**：新请求与队列现有项或最近一次 PTW 响应匹配时不重复入队；队头请求与最近响应匹配时直接丢弃而不发 PTW 请求。
- **在途计数**：`inflight_counter` 记录已发出但未返回的 PTW 请求数，上限 8。
- **flush 延迟**：flush 触发信号经两拍延迟后才清队列。

**关键延迟与容量**

- 典型时延：入口握手到入队约 2 个时钟周期（先采样再入队）；PTW 响应到 TLB 响应 1 个时钟周期；flush 触发到清空 2 个时钟周期。
- 吞吐与容量：8 项请求队列，单 PTW 请求通道，最多 8 个在途 PTW 请求；每周期最多接受 1 个 TLB 请求、发出 1 个 PTW 请求、消费 1 个 PTW 响应。

**验证范围**

覆盖入口接受与容量边界、重复请求过滤、PTW 请求发出与在途上限、PTW 响应匹配与转发、getGpa 选择、flush 恢复与复位行为、实时 CSR 上下文匹配。未运行仿真、形式化、综合与覆盖率统计。

**开放项**

OPEN-VERIFY-01、OPEN-ENV-01、OPEN-RESET-01、OPEN-READY-01、OPEN-MATCH-01、OPEN-CFG-01、OPEN-FILTER-SCOPE-01。

## 设计概览

### 职责与边界

PTWFilter 的职责是把 TLB 的页表遍历请求排队并去重后转发给 PTW，再把 PTW 的翻译结果匹配回请求并发回 TLB。模块不负责生成页表项内容、不执行实际的地址翻译，也不缓存翻译后的 TLB 表项；它只保存请求的 VPN/翻译模式/getGpa 标记并匹配 PTW 返回的条目上下文。P-ACCEPT、P-FILTER、P-ISSUE、P-RESPONSE 描述主通路，P-GETGPA、P-CFG、P-FLUSH 描述旁路选择、配置匹配与恢复。证据见 E-RTL-PORTS、E-RTL-ACCEPT。

### 事务模型

1. **产生**：TLB 在需要遍历页表时置 `tlb.req.valid` 并给出 `tlb.req.vpn`、`tlb.req.s2xlate`、`tlb.req.getGpa`。
2. **接受**：入口 `tlb.req.ready = (counter + tlb.req.valid) < 9`，即队列信用未满时接受；被接受的请求先在下一拍进入一级请求寄存器，再经去重过滤决定是否真正入队。未接受时 TLB 需保持 payload 稳定并继续置 valid（环境假设 OPEN-READY-01）。
3. **处理**：入队请求按入队顺序由队头指针发往 PTW；发往 PTW 时使用独立的 `ptw.req.ready` 握手，`ptw.req.valid` 仅在队头有效且 `inflight_counter != 8` 时有效。
4. **完成**：PTW 置 `ptw.resp.valid` 并给出条目后，DUT 在下一拍以 `tlb.resp.valid` 单拍脉冲给出结果，同时清除匹配的队列项。
5. **取消与恢复**：`sfence.valid` 或任一 `cfg.*_changed` 经两拍延迟后清空队列、指针、在途计数与占用计数，并抑制该拍的 `tlb.resp.valid`；异步复位同样清空上述状态。

### 数据与控制通路

| 逻辑接口 | 生产者 / 消费者 | 方向 | 事务阶段 | 有效与背压约束 |
| --- | --- | --- | --- | --- |
| `tlb.req` | TLB / DUT | 输入 | 产生/入口接受 | valid/ready；ready 组合依赖 counter 与 valid |
| `tlb.resp` | DUT / TLB | 输出 | 完成/响应消费 | 单拍 valid 脉冲，无 ready；消费者须在 valid 拍采样 |
| `ptw.req` | DUT / PTW | 输出 | 目标接受 | valid/ready；ready 由 PTW 提供，等待期间 payload 保持 |
| `ptw.resp` | PTW / DUT | 输入 | 响应进入 | valid + 载荷，无 ready；DUT 每拍可接收 |
| `cfg.satp_asid` | CSR / DUT | 输入 | 实时配置匹配 | 组合参与匹配，不锁存 |
| `cfg.satp_changed` | CSR / DUT | 控制 | 取消/恢复 | 经两拍延迟后 flush |
| `cfg.vsatp_asid` | CSR / DUT | 输入 | 实时配置匹配 | 组合参与匹配，不锁存 |
| `cfg.vsatp_changed` | CSR / DUT | 控制 | 取消/恢复 | 经两拍延迟后 flush |
| `cfg.hgatp_vmid` | CSR / DUT | 输入 | 实时配置匹配 | 组合参与匹配，不锁存 |
| `cfg.hgatp_changed` | CSR / DUT | 控制 | 取消/恢复 | 经两拍延迟后 flush |
| `cfg.priv_virt_changed` | CSR / DUT | 控制 | 取消/恢复 | 经两拍延迟后 flush |
| `sfence.valid` | 控制 / DUT | 控制 | 取消/恢复 | 经两拍延迟后 flush，优先清空 |
| `control.clock` | 系统 / DUT | 控制 | 全局 | 上升沿采样 |
| `control.reset` | 系统 / DUT | 控制 | 全局 | 异步复位，高有效 |

正常路径为 `tlb.req` → 一级请求寄存器 → 去重 → 8 项队列 → `ptw.req` → `ptw.resp` → 匹配 → `tlb.resp`。控制路径为 flush 聚合信号经延迟链清空队列；错误与取消事务（匹配失败、flush）不产生 TLB 响应。

### 关键资源与冲突

| 资源 | 类型 / 容量 | 写入 / 产生 | 读取 / 消费 | 冲突 / 优先级 | 观测点 |
| --- | --- | --- | --- | --- | --- |
| 请求队列 | 环形缓冲 / 8 项 | 入口去重后入队写 enqPtr 槽 | 队头 issPtr 发往 PTW；PTW 响应按匹配清除 | 入队与出队/发请求可同周期；flush 优先级最高 | `tlb.req`、`ptw.req`、队列占用 `counter` |
| 一级请求寄存器 | 寄存器 / 1 项 | `tlb.req.valid` 采样 | 去重与入队决策 | 新采样覆盖上一拍 | `tlb.req` |
| 在途计数 | 计数器 / 0..8 | `ptw.req` 实际握手 +1 | `ptw.resp.valid` -1 | 达到 8 阻止新发请求 | `ptw.req`、`ptw.resp` |
| 最近响应锁存 | 寄存器组 / 1 份 | `ptw.resp.valid` 锁存 | 响应匹配、入口过滤、队头发请求过滤 | 新响应覆盖旧响应 | `ptw.resp`、`tlb.resp` |

### 时序与状态

入口 `tlb.req.ready` 为组合输出，依赖当前 `counter` 与 `tlb.req.valid`。入口握手后请求在下一拍锁存到一级寄存器，再在下一拍写入队列，因此从握手到队列可见约 2 拍。PTW 请求 handshake 在 `ptw.req.valid & ptw.req.ready` 时生效并递增在途计数；PTW 响应到达后，匹配结果在下一拍以 `tlb.resp.valid` 单拍呈现，同时对应队列项在本拍被清除。flush 触发经两拍延迟后在当拍清空所有队列状态并抑制响应。复位为异步高有效，清空有效位、指针与计数；延迟链寄存器本身无复位（OPEN-RESET-01）。无公开协议状态机，外部公开编码仅 `tlb.req.s2xlate`/`ptw.req.s2xlate` 的翻译模式。

```mermaid
flowchart LR
    TLB[TLB]
    PTW[PTW]
    CSR[CSR / SFENCE]
    subgraph DUT["DUT: PTWFilter"]
        REQ[入口采样与去重]
        Q[8 项请求队列]
        ISS[队头发请求]
        MATCH[响应匹配]
        FL[flush 延迟与清空]
        REQ --> Q --> ISS --> MATCH
        FL -.-> Q
        FL -.-> ISS
    end
    TLB -->|tlb.req| REQ
    ISS -->|ptw.req| PTW
    PTW -->|ptw.resp| MATCH
    MATCH -->|tlb.resp| TLB
    CSR -.->|flush| FL
    CSR -->|asid/vmid| MATCH
```

## 功能行为

### P-ACCEPT：入口接受与请求入队

TLB 请求在入口按队列信用被接受，并在通过去重后写入 8 项请求队列。

**激励条件**：`control.reset=0`，`tlb.req.valid=1` 并给出 `tlb.req.vpn`、`tlb.req.s2xlate`、`tlb.req.getGpa`；队列占用 `counter` 满足 `(counter + tlb.req.valid) < 9`。

**处理过程**：`tlb.req.ready` 由 `(counter + tlb.req.valid) < 9` 组合产生。`tlb.req.valid` 为高时请求被采样到一级请求寄存器（VPN/s2xlate/getGpa）。被采样请求若未在 P-FILTER 中被过滤，则 `do_enq` 成立，在 `enqPtr` 指向槽写入 payload 并置有效位，`enqPtr` 与 `counter` 递增。

**输出与状态结果**：该槽有效位置 1，`counter` 增加 1；`tlb.req.ready` 反映剩余信用。`tlb.req.ready` 在 `counter==8` 且 `tlb.req.valid=1` 时为 0，表示不接受新请求。

**时延与顺序**：ready 为组合；握手后第 1 拍进入一级寄存器，第 2 拍写入队列槽并可见；请求按入队顺序保留在环中。

**边界与恢复**：队列满（`counter==8`）时不再接受；队列空（`counter==0`）时仍可接受。flush 期间入队被抑制并清空指针/计数；异步复位把 `v_0..v_7`、指针与 `counter` 清 0。

**配置裁剪**：队列深度固定为 8，VPN 位宽 38，无参数覆盖；不存在被裁剪的旁路或关闭路径。

**证据**：E-RTL-ACCEPT、E-RTL-ACCEPT2、E-RTL-FLUSH、E-RTL-FLUSH2。完整位置见附录 C。

### P-FILTER：重复请求过滤

新到达的请求若与队列中已有项或最近一次 PTW 响应匹配，则不重复入队；队头请求若与最近响应匹配，则直接丢弃不发 PTW 请求。

**激励条件**：一级请求寄存器中出现一个新采样请求；该请求的 VPN/翻译模式可能与 `v_0..v_7` 中某项或最近锁存响应 `ptwResp` 匹配。

**处理过程**：对采样请求计算 `oldMatchVec`：若存在 `v_i` 且 `vpn_i == req_vpn` 且 `s2xlate_i == req_s2xlate`，则为旧请求。`reqs_0_valid = tlb_req_0_valid_last_REG & ~(ptwResp_match | oldMatchVec)`；其中 `ptwResp_match` 要求最近响应有效、翻译模式相同且地址/上下文匹配（S1/S2 条目 tag、level、页内低位、ASID/VMID 或全局位）。此外，连续相同的请求在容量允许时被 `tlb_req_0_valid_last_REG` 的重复判定合并。

**输出与状态结果**：被过滤的请求不写队列、不改变 `counter`、不产生 `ptw.req`；接受侧 `tlb.req.ready` 仍可保持高（信用空闲）。

**时延与顺序**：过滤在入队决策当拍组合决定；结果通过队列占用与 `ptw.req.valid` 在后续拍可观察。

**边界与恢复**：匹配范围仅限当前队列项与最近一次响应；已经出队或被后续响应覆盖的历史条目不再参与比较（OPEN-FILTER-SCOPE-01）。flush/复位清空队列后 `oldMatchVec` 恒为 0。

**配置裁剪**：无参数；过滤使用固定地址字段。

**证据**：E-RTL-FILTER、E-RTL-FILTER2、E-RTL-FLUSH2。完整位置见附录 C。

### P-ISSUE：PTW 请求发出与在途计数

队列头部的有效请求按序发往 PTW，受在途上限与队头过滤约束。

**激励条件**：队列非空（`isEmptyIss` 为假，即 `enqPtr!=issPtr` 或 `mayFullIss` 为真），队头槽 `v[issPtr]=1`，`inflight_counter != 8`。

**处理过程**：`issue_valid = v[issPtr] & ~isEmptyIss & (inflight_counter != 8)`。`ptw.req.valid = issue_valid & ~issue_filtered`，其中 `issue_filtered` 表示队头请求与最近响应匹配、无需再发 PTW。`ptw.req.vpn`、`ptw.req.s2xlate` 取自队头槽寄存的 payload。`issue_fire_fake = issue_valid & ptw.req.ready` 推进 `issPtr`；实际有效请求在 `ptw.req.valid & ptw.req.ready` 时把 `inflight_counter` 加 1。队头为空的非空队列会跳过空槽。

**输出与状态结果**：`ptw.req.valid/vpn/s2xlate` 呈现队头事务；在途计数在真实发出时加 1，在 `ptw.resp.valid` 时减 1；被过滤的队头只推进指针、不增加在途计数、不发请求。

**时延与顺序**：payload 取自寄存槽，等待 `ptw.req.ready` 期间保持不变（`issPtr` 不推进、槽未被覆盖）；请求严格按 `issPtr` 顺序发出。

**边界与恢复**：`inflight_counter==8` 时 `ptw.req.valid=0` 直到有响应返回；空队列不发请求；flush 清 `issPtr`、`inflight_counter` 并抑制后续状态更新。

**配置裁剪**：单请求通道，无多 lane 或参数；深度与在途上限固定为 8。

**证据**：E-RTL-ISSUE、E-RTL-ISSUE2、E-RTL-ISSUE3、E-RTL-FLUSH2。完整位置见附录 C。

### P-RESPONSE：PTW 响应匹配与 TLB 响应转发

PTW 返回的翻译条目与队列中请求匹配，匹配项被清除，结果以单拍有效转发回 TLB。

**激励条件**：`ptw.resp.valid=1` 并给出 `ptw.resp` 的 S1/S2 条目、地址低位、ASID/VMID、权限与错误标记。

**处理过程**：当拍锁存 `ptwResp_*` 寄存器；对每个队列槽计算 `OldMatchVec_i`：`v_i` 有效、`s2xlate` 与响应一致，且按翻译模式比较 S1/S2 条目 tag、level、页内低位，并校验 ASID/VMID 命中或全局位。只要任一槽匹配，`ptwResp_valid_last_REG` 在下一拍置位；`ptwResp_valid = ~flush & ptwResp_valid_last_REG` 驱动 `tlb.resp.valid`。清除所有匹配槽的有效位（同拍还可清除被过滤的队头槽）。

**输出与状态结果**：下一拍 `tlb.resp.valid` 单拍有效，`tlb.resp` 的 s2xlate/S1/S2 条目、权限、pf/af、gpf/gaf 等于锁存的 `ptwResp` 字段；匹配槽被清除使对应请求不再占用队列容量。

**时延与顺序**：响应在 `ptw.resp.valid` 之后 1 拍呈现；同一响应若匹配多个槽，则一次响应清除全部匹配槽，只向 TLB 呈现一次结果。

**边界与恢复**：无匹配时 `tlb.resp.valid=0`，锁存数据不上送；`tlb.resp` 无 ready，消费者须在 valid 拍采样（OPEN-ENV-01）；flush 当拍抑制 valid。

**配置裁剪**：无参数；S1/S2 字段宽度固定。

**证据**：E-RTL-RESPONSE、E-RTL-RESPONSE2、E-RTL-RESPONSE3、E-RTL-RESPONSE4。完整位置见附录 C。

### P-GETGPA：getGpa 标记选择

转发给 TLB 的 `getGpa` 标记来自匹配请求条目在入队时保存的 getGpa。

**激励条件**：PTW 响应到达并解析出 `OldMatchVec`。

**处理过程**：以 `OldMatchVec_0..7` 的优先级选择 `getGpa_0..7`，锁存到 `io_tlb_resp_bits_data_getGpa_REG`；无匹配时组合默认取最后一个条目的 getGpa。

**输出与状态结果**：`tlb.resp.data.getGpa` 等于命中槽保存的 getGpa；仅当 `tlb.resp.valid=1` 时有意义。

**时延与顺序**：与响应数据同拍寄存，在 `tlb.resp.valid` 拍与其余 data 字段对齐。

**边界与恢复**：无匹配时该输出无效（valid=0）；flush/复位不单独清除该寄存器，但因 valid 抑制而不被消费。

**配置裁剪**：无参数。

**证据**：E-RTL-GETGPA、E-RTL-GETGPA2。完整位置见附录 C。

### P-FLUSH：flush 清空与恢复

SFENCE 或地址空间上下文变化时清空队列与在途状态，并抑制随后的 TLB 响应。

**激励条件**：`sfence.valid` 或 `cfg.satp_changed`、`cfg.vsatp_changed`、`cfg.hgatp_changed`、`cfg.priv_virt_changed` 任一为 1。

**处理过程**：上述信号相或后送入两级延迟链，得到延迟两拍的 flush 脉冲。在生效拍，`v_0..v_7` 全部清 0，`enqPtr`、`issPtr`、`deqPtr`、`inflight_counter`、`counter` 清 0；同拍入队/出队/发请求的指针更新被 flush 覆盖。`ptwResp_valid` 用 flush 门控，flush 拍不向 TLB 输出响应。

**输出与状态结果**：flush 生效后队列为空、指针归零、在途计数归零；被取消的在途请求不再产生 TLB 响应；flush 后新到请求从空队列重新开始。

**时延与顺序**：触发到清空有 2 拍延迟；延迟链本身无复位。

**边界与恢复**：flush 优先级高于同拍 enq/iss/deq；异步复位另行清空有效位、指针、计数与 `ptwResp_valid_last_REG`（OPEN-RESET-01）。

**配置裁剪**：无参数；flush 触发源固定为 5 个输入。

**证据**：E-RTL-FLUSH、E-RTL-FLUSH2、E-RTL-FLUSH3、E-REL-FE9313650C74。完整位置见附录 C。

### P-CFG：实时 CSR 上下文匹配

ASID/VMID 等上下文在响应匹配时实时采样，changed 信号只用于触发 flush。

**激励条件**：PTW 响应到达，需要按当前 ASID/VMID 判断请求是否命中；或 CSR changed 触发 flush。

**处理过程**：S1 条目 ASID 与 `cfg.satp_asid`（无 S2 模式）或 `cfg.vsatp_asid`（S1+S2 模式）实时比较；S2 条目 VMID 与 `cfg.hgatp_vmid` 实时比较；全局位 `perm_g` 可替代 ASID 命中。`cfg.*_changed` 仅参与 flush 聚合，不直接改写匹配结果。

**输出与状态结果**：上下文匹配结果影响 `OldMatchVec`、入口过滤与队头发请求过滤；配置变化在两拍延迟后清空队列。

**时延与顺序**：asid/vmid 为组合实时输入，在响应匹配当拍采样；changed 到清空为 2 拍。

**边界与恢复**：CSR 值与 changed 可能不同拍更新，期间在途请求按新实时上下文比较（OPEN-CFG-01）；复位不影响实时输入本身。

**配置裁剪**：ASID 16 位、VMID 14 位固定；无参数。

**证据**：E-RTL-CFG、E-RTL-FLUSH。完整位置见附录 C。

## 验证策略与 Testplan

### 验证策略

采用断言、scoreboard 与覆盖结合：入口/目标握手与计数用断言；请求 payload、响应匹配与数据一致性用 scoreboard/reference model；flush、复位与重复过滤用序列检查；容量边界、背压等待与过滤命中用覆盖。由于未运行任何工具，所有属性仅规划，状态保持 Planned/OPEN。

**优先级原则**

- `P0`：入口 accept 语义、PTW 握手与在途上限、响应匹配/转发、flush 正确性等数据/死锁风险。
- `P1`：容量边界、背压等待、重复过滤、实时配置与复位恢复风险。
- `P2`：可观测性与辅助覆盖。

### 验证架构与采样点

| 组件 | 责任 | 输入 / 输出 | 采样点或工件 |
| --- | --- | --- | --- |
| `stimulus` | 产生合法 TLB 请求、PTW 响应与 flush | `tlb.req`、`ptw.resp`、`sfence.valid`、`cfg.*_changed` | 入口握手指令序列 |
| `monitor` | 采集 accept、issue、response、flush 事件 | `tlb.req`、`ptw.req`、`ptw.resp`、`tlb.resp` | transaction 记录 |
| `checker` | 比较 payload/顺序/计数与响应数据 | monitor / reference model | scoreboard 与断言结果 |
| `formal harness` | 绑定时钟复位与输入假设 | DUT / assumptions | 未运行（OPEN-VERIFY-01） |

### 功能分组

`<FG-API>`

- FC-INPUT-CONTRACT：TLB 请求与 PTW 响应的 valid/ready 与 payload 稳定性假设。
- FC-CONFIG：实时 ASID/VMID 上下文匹配。

`<FG-CORE>`

- FC-ACCEPT：入口接受、入队 payload 与容量。
- FC-FILTER：重复请求过滤。
- FC-ISSUE：PTW 请求发出与在途计数。
- FC-RESPONSE：PTW 响应匹配、清除与 TLB 转发。

`<FG-RECOVERY>`

- FC-RECOVERY：flush 与复位清空、存活/取消事务。

### Testplan

| 优先级 | FC | CK | Style | 关联行为 | 检查机制 | 激励 / 前置条件 | 可观察结果 | Coverage / 场景 | 关闭标准 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| P0 | `FC-INPUT-CONTRACT` | `CK-API-INPUT` | Assume | `P-ACCEPT` | Assertion | 合法 `tlb.req` 与 `ptw.resp` 握手 | `tlb.req`/`ptw.resp` 协议 | `COV-NORMAL` / `CASE-NORMAL` | 假设编译通过且无违约 |
| P0 | `FC-ACCEPT` | `CK-ACCEPT-READY` | Assert | `P-ACCEPT` | Assertion | 改变 `counter` 与 `tlb.req.valid` | `tlb.req.ready` | `COV-NORMAL` / `CASE-NORMAL` | ready 恒等于 (counter+valid)<9 |
| P0 | `FC-ACCEPT` | `CK-ENQ-PAYLOAD` | Seq | `P-ACCEPT` | Scoreboard | 单请求被接受并入队 | 队列槽 payload | `COV-NORMAL` / `CASE-NORMAL` | 入队 vpn/s2xlate/getGpa 与请求一致 |
| P0 | `FC-FILTER` | `CK-DUP-FILTER` | Seq | `P-FILTER` | Scoreboard | 重复 VPN/s2xlate 请求 | 无新入队、counter 不变 | `COV-FILTER` / `CASE-FILTER` | 重复请求不入队且无 ptw.req |
| P0 | `FC-ISSUE` | `CK-ISSUE-VALID` | Assert | `P-ISSUE` | Assertion | 队头有效、inflight<8 | `ptw.req.valid`/payload | `COV-NORMAL` / `CASE-NORMAL` | valid 条件与 payload=head 一致 |
| P0 | `FC-ISSUE` | `CK-INFLIGHT-COUNT` | Assert | `P-ISSUE` | Assertion | 连续发出与返回响应 | `inflight_counter` | `COV-BOUNDARY` / `CASE-BOUNDARY` | 计数增减正确且不超 8 |
| P0 | `FC-RESPONSE` | `CK-RESP-VALID` | Assert | `P-RESPONSE` | Assertion | 响应命中/未命中队列项 | `tlb.resp.valid` | `COV-NORMAL` / `CASE-NORMAL` | valid 当且仅当有效匹配 |
| P0 | `FC-RESPONSE` | `CK-RESP-DATA` | Seq | `P-RESPONSE` | Scoreboard | 响应命中单槽 | `tlb.resp` data 与匹配槽清除 | `COV-NORMAL` / `CASE-NORMAL` | data 等于锁存响应且匹配槽被清 |
| P0 | `FC-RESPONSE` | `CK-GETGPA` | Assert | `P-GETGPA` | Assertion | 响应命中带 getGpa 的请求 | `tlb.resp.data.getGpa` | `COV-NORMAL` / `CASE-NORMAL` | getGpa 等于命中槽保存值 |
| P1 | `FC-ACCEPT` | `CK-COVER-BOUNDARY` | Cover | `P-ACCEPT` | Coverage | counter 从 0 增至 8 | 满/空/近满 | `COV-BOUNDARY` / `CASE-BOUNDARY` | 满与空分箱均命中 |
| P1 | `FC-ISSUE` | `CK-COVER-BACKPRESSURE` | Cover | `P-ISSUE` | Coverage | `ptw.req.valid=1` 且 ready=0 | 有效等待而非完成 | `COV-BOUNDARY` / `CASE-BOUNDARY` | 背压等待分箱命中 |
| P1 | `FC-FILTER` | `CK-COVER-FILTER` | Cover | `P-FILTER` | Coverage | 重复与非重复请求交替 | 过滤/通过分箱 | `COV-FILTER` / `CASE-FILTER` | 过滤命中与放行均出现 |
| P0 | `FC-RECOVERY` | `CK-FLUSH` | Seq | `P-FLUSH` | Assertion + scoreboard | 在途请求时触发 flush | 队列/指针/计数清零、resp 抑制 | `COV-RECOVERY` / `CASE-RECOVERY` | flush 后状态全零且无残留响应 |
| P1 | `FC-RECOVERY` | `CK-RESET` | Seq | `P-FLUSH` | Scoreboard | 拉高 `control.reset` | 有效位/指针/计数清 0 | `COV-RECOVERY` / `CASE-RECOVERY` | 复位后状态清 0 |
| P1 | `FC-RECOVERY` | `CK-COVER-RECOVERY` | Cover | `P-FLUSH` | Coverage | flush 时有 0/1/8 在途 | 恢复分箱 | `COV-RECOVERY` / `CASE-RECOVERY` | 各在途档位命中 |
| P1 | `FC-CONFIG` | `CK-CFG-LIVE` | Assert | `P-CFG` | Assertion | 改变 satp/vsatp asid 或 hgatp vmid | 匹配结果随实时值变化 | `COV-CONFIG` / `CASE-CONFIG` | 实时比较与全局位替代正确 |

### Coverage Summary

| Coverage ID | 目标行为 | 观察事件 | 重要取值 / 分箱 | 依赖 / 交叉 | 非法 / 忽略条件 | 有效性保护 | 关闭标准 | 状态 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `COV-NORMAL` | 正常请求-响应往返 | 接受+响应匹配 | 单请求、双请求串行 | 模式 x 命中 | valid=0 不采样 | scoreboard 通过 | 单/串行往返均命中 | Planned |
| `COV-BOUNDARY` | 容量与背压 | ready=0 等待、counter 0/8 | 空、满、近满、inflight=8 | 占用 x 背压 | 非法握手忽略 | 结果有效 | 全部分箱命中 | Planned |
| `COV-FILTER` | 重复请求过滤 | 过滤决策 | 队列命中、响应命中、未命中 | 过滤类型 x 模式 | 无 | 过滤检查通过 | 三类分箱命中 | Planned |
| `COV-RECOVERY` | flush/复位恢复 | flush 生效、复位释放 | 在途 0/1/8 | 在途档位 x 触发源 | 无 | 恢复检查通过 | 各档位命中 | Planned |
| `COV-CONFIG` | 实时上下文匹配 | 响应匹配 | asid 命中/未命中、g 替代、vmid 命中 | 模式 x 上下文命中 | 无 | 匹配检查通过 | 分箱命中 | Planned |

## 形式化属性契约

### 契约边界与执行条件

| 项目 | 约束或定义 | 依据 / 状态 |
| --- | --- | --- |
| 时钟与复位 | `control.clock` 上升沿采样，`control.reset` 异步高有效 | `E-RTL-PORTS`、`OPEN-RESET-01` |
| X 态与未知值 | 仅采样已知有效事务与合法 payload | `OPEN-VERIFY-01` |
| 公平性与等待界限 | 单通道按序服务；`ptw.req` 等待无上界，依赖 PTW 最终 ready | `E-RTL-ISSUE`、`OPEN-ENV-01` |
| Harness 边界 | 绑定 DUT 端口，假设 TLB 遵守 valid/ready、PTW 在 valid 拍给稳定响应 | `E-RTL-PORTS` |

### 属性实现状态

| CK | 类型 | 契约 | 当前实现 | 属性状态 | 签核状态 |
| --- | --- | --- | --- | --- | --- |
| `CK-API-INPUT` | Assume | 输入协议与 payload 稳定 | 未实现 | Planned | OPEN |
| `CK-ACCEPT-READY` | Assert | ready 与占用/valid 关系 | 未实现 | Planned | OPEN |
| `CK-ENQ-PAYLOAD` | Assert | 入队 payload 与请求一致 | 未实现 | Planned | OPEN |
| `CK-DUP-FILTER` | Assert | 重复请求不入队 | 未实现 | Planned | OPEN |
| `CK-ISSUE-VALID` | Assert | 发请求条件与 payload=head | 未实现 | Planned | OPEN |
| `CK-INFLIGHT-COUNT` | Assert | 在途计数正确且不超 8 | 未实现 | Planned | OPEN |
| `CK-RESP-VALID` | Assert | 响应 valid 与匹配等价 | 未实现 | Planned | OPEN |
| `CK-RESP-DATA` | Assert | 响应数据和清除正确 | 未实现 | Planned | OPEN |
| `CK-GETGPA` | Assert | getGpa 来自命中槽 | 未实现 | Planned | OPEN |
| `CK-FLUSH` | Assert | flush 清空且抑制响应 | 未实现 | Planned | OPEN |
| `CK-RESET` | Assert | 复位清空状态 | 未实现 | Planned | OPEN |
| `CK-CFG-LIVE` | Assert | 实时上下文匹配 | 未实现 | Planned | OPEN |
| `CK-COVER-BOUNDARY` | Cover | 容量边界可达 | 未实现 | Planned | OPEN |
| `CK-COVER-BACKPRESSURE` | Cover | 背压等待可达 | 未实现 | Planned | OPEN |
| `CK-COVER-FILTER` | Cover | 过滤分箱可达 | 未实现 | Planned | OPEN |
| `CK-COVER-RECOVERY` | Cover | 恢复分箱可达 | 未实现 | Planned | OPEN |

### Assume

CK-API-INPUT：`tlb.req.valid` 仅在被接受或有信用时保持 payload 稳定；`ptw.resp.valid=1` 时其条目字段稳定。`control.reset` 释放后至少两拍再采样 flush 相关结果（OPEN-RESET-01）。

### Assert

CK-ACCEPT-READY：`tlb.req.ready == ((counter + tlb.req.valid) < 9)`。CK-ISSUE-VALID：`ptw.req.valid` 仅在队头有效且 `inflight_counter!=8` 时为 1，payload 等于队头槽。CK-RESP-VALID：`tlb.resp.valid` 当且仅当上一拍 `ptw.resp.valid` 且存在匹配槽。CK-FLUSH：flush 生效拍后 `v_0..v_7`、指针、`counter`、`inflight_counter` 均为 0 且该拍 `tlb.resp.valid=0`。属性均未实现或运行。

### Cover

CK-COVER-BOUNDARY：在有效 accept 事件下覆盖 `counter` 0、近满、满。CK-COVER-BACKPRESSURE：在 `ptw.req.valid=1 & ptw.req.ready=0` 时采样等待分箱。CK-COVER-FILTER：在有效请求采样下覆盖队列命中、响应命中、未命中。CK-COVER-RECOVERY：在 flush 生效时按 `inflight_counter` 0/1/8 采样。仅定义目标，无覆盖结果。

## Sign-off 与开放项

### 开放项

| ID | 缺口或问题 | 影响 | 关闭动作与所需证据 | 状态 |
| --- | --- | --- | --- | --- |
| `OPEN-VERIFY-01` | 未运行仿真、formal、综合、回归与覆盖率 | I/O 行为与验证结论 | 编译并运行断言/回归/覆盖，保存工件 | Open |
| `OPEN-ENV-01` | `tlb.resp` 无 ready，单拍 valid 脉冲，消费者须每拍采样 | 响应可能丢失 | 确认接口协议或增加消费保证 | Open |
| `OPEN-RESET-01` | flush 延迟链寄存器无复位，复位释放后前两拍状态未知 | 复位后 flush 行为 | 仿真确认复位释放首拍行为 | Open |
| `OPEN-READY-01` | `tlb.req.ready` 组合依赖 `tlb.req.valid` | 环境握手语义 | 确认生产者按当拍 valid/ready 解释 | Open |
| `OPEN-MATCH-01` | S1/S2 地址匹配含 level/s2xlate/asid/vmid/g/valididx 复杂组合 | 响应命中判定 | 以形式化或定向仿真确认匹配意图 | Open |
| `OPEN-CFG-01` | CSR 值与 changed 可能不同拍更新，flush 2 拍延迟 | 配置切换一致性 | 确认变更时在途请求处理策略 | Open |
| `OPEN-FILTER-SCOPE-01` | 过滤仅对照当前队列项与最近一次响应 | 去重完整性 | 确认是否需保留更久历史响应 | Open |

### 签核状态

| 项目 | 状态 | 依据 |
| --- | --- | --- |
| I/O mapping | Pass | 附录 A / E-RTL-PORTS |
| Testplan | Review | FC / CK 追溯 |
| Formal / assertion | Unrun | OPEN-VERIFY-01 |
| Regression / coverage | Unrun | OPEN-VERIFY-01 |
| 当前文档状态 | Draft | OPEN-VERIFY-01 |

## 附录 A：I/O 定义与接口约束

| IO-ID | 正文逻辑接口 | 源字段 / 端口分组 | 定义位置 | 方向 / 位宽 | 配置状态 | 精确 RTL I/O | 协议 / 对端 | 证据 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `IO-000` | `control.clock` | control | `inputs/PTWFilter/PTWFilter.sv:47` | `I/1` | Generated | `clock` | 时钟 | `E-RTL-PORTS` |
| `IO-001` | `control.reset` | control | `inputs/PTWFilter/PTWFilter.sv:48` | `I/1` | Generated | `reset` | 异步复位，高有效 | `E-RTL-PORTS` |
| `IO-002` | `sfence.valid` | recovery | `inputs/PTWFilter/PTWFilter.sv:49` | `I/1` | Generated | `io_sfence_valid` | flush 触发 | `E-RTL-PORTS` |
| `IO-003` | `cfg.satp_asid` | cfg | `inputs/PTWFilter/PTWFilter.sv:50` | `I/16` | Generated | `io_csr_satp_asid` | 实时配置 | `E-RTL-PORTS` |
| `IO-004` | `cfg.satp_changed` | recovery | `inputs/PTWFilter/PTWFilter.sv:51` | `I/1` | Generated | `io_csr_satp_changed` | flush 触发 | `E-RTL-PORTS` |
| `IO-005` | `cfg.vsatp_asid` | cfg | `inputs/PTWFilter/PTWFilter.sv:52` | `I/16` | Generated | `io_csr_vsatp_asid` | 实时配置 | `E-RTL-PORTS` |
| `IO-006` | `cfg.vsatp_changed` | recovery | `inputs/PTWFilter/PTWFilter.sv:53` | `I/1` | Generated | `io_csr_vsatp_changed` | flush 触发 | `E-RTL-PORTS` |
| `IO-007` | `cfg.hgatp_vmid` | cfg | `inputs/PTWFilter/PTWFilter.sv:54` | `I/16` | Generated | `io_csr_hgatp_vmid` | 实时配置 | `E-RTL-PORTS` |
| `IO-008` | `cfg.hgatp_changed` | recovery | `inputs/PTWFilter/PTWFilter.sv:55` | `I/1` | Generated | `io_csr_hgatp_changed` | flush 触发 | `E-RTL-PORTS` |
| `IO-009` | `cfg.priv_virt_changed` | recovery | `inputs/PTWFilter/PTWFilter.sv:56` | `I/1` | Generated | `io_csr_priv_virt_changed` | flush 触发 | `E-RTL-PORTS` |
| `IO-010` | `tlb.req` | tlb.req | `inputs/PTWFilter/PTWFilter.sv:57` | `O/1` | Generated | `io_tlb_req_0_ready` | valid/ready 请求握手 | `E-RTL-PORTS` |
| `IO-011` | `tlb.req` | tlb.req | `inputs/PTWFilter/PTWFilter.sv:58` | `I/1` | Generated | `io_tlb_req_0_valid` | valid/ready 请求握手 | `E-RTL-PORTS` |
| `IO-012` | `tlb.req` | tlb.req | `inputs/PTWFilter/PTWFilter.sv:59` | `I/38` | Generated | `io_tlb_req_0_bits_vpn` | valid/ready 请求握手 | `E-RTL-PORTS` |
| `IO-013` | `tlb.req` | tlb.req | `inputs/PTWFilter/PTWFilter.sv:60` | `I/2` | Generated | `io_tlb_req_0_bits_s2xlate` | valid/ready 请求握手 | `E-RTL-PORTS` |
| `IO-014` | `tlb.req` | tlb.req | `inputs/PTWFilter/PTWFilter.sv:61` | `I/1` | Generated | `io_tlb_req_0_bits_getGpa` | valid/ready 请求握手 | `E-RTL-PORTS` |
| `IO-015` | `tlb.resp` | tlb.resp | `inputs/PTWFilter/PTWFilter.sv:62` | `O/1` | Generated | `io_tlb_resp_valid` | 单拍 valid 响应，无 ready | `E-RTL-PORTS` |
| `IO-016` | `tlb.resp` | tlb.resp | `inputs/PTWFilter/PTWFilter.sv:63` | `O/2` | Generated | `io_tlb_resp_bits_data_s2xlate` | 单拍 valid 响应，无 ready | `E-RTL-PORTS` |
| `IO-017` | `tlb.resp` | tlb.resp | `inputs/PTWFilter/PTWFilter.sv:64` | `O/35` | Generated | `io_tlb_resp_bits_data_s1_entry_tag` | 单拍 valid 响应，无 ready | `E-RTL-PORTS` |
| `IO-018` | `tlb.resp` | tlb.resp | `inputs/PTWFilter/PTWFilter.sv:65` | `O/16` | Generated | `io_tlb_resp_bits_data_s1_entry_asid` | 单拍 valid 响应，无 ready | `E-RTL-PORTS` |
| `IO-019` | `tlb.resp` | tlb.resp | `inputs/PTWFilter/PTWFilter.sv:66` | `O/14` | Generated | `io_tlb_resp_bits_data_s1_entry_vmid` | 单拍 valid 响应，无 ready | `E-RTL-PORTS` |
| `IO-020` | `tlb.resp` | tlb.resp | `inputs/PTWFilter/PTWFilter.sv:67` | `O/1` | Generated | `io_tlb_resp_bits_data_s1_entry_n` | 单拍 valid 响应，无 ready | `E-RTL-PORTS` |
| `IO-021` | `tlb.resp` | tlb.resp | `inputs/PTWFilter/PTWFilter.sv:68` | `O/2` | Generated | `io_tlb_resp_bits_data_s1_entry_pbmt` | 单拍 valid 响应，无 ready | `E-RTL-PORTS` |
| `IO-022` | `tlb.resp` | tlb.resp | `inputs/PTWFilter/PTWFilter.sv:69` | `O/1` | Generated | `io_tlb_resp_bits_data_s1_entry_perm_d` | 单拍 valid 响应，无 ready | `E-RTL-PORTS` |
| `IO-023` | `tlb.resp` | tlb.resp | `inputs/PTWFilter/PTWFilter.sv:70` | `O/1` | Generated | `io_tlb_resp_bits_data_s1_entry_perm_a` | 单拍 valid 响应，无 ready | `E-RTL-PORTS` |
| `IO-024` | `tlb.resp` | tlb.resp | `inputs/PTWFilter/PTWFilter.sv:71` | `O/1` | Generated | `io_tlb_resp_bits_data_s1_entry_perm_g` | 单拍 valid 响应，无 ready | `E-RTL-PORTS` |
| `IO-025` | `tlb.resp` | tlb.resp | `inputs/PTWFilter/PTWFilter.sv:72` | `O/1` | Generated | `io_tlb_resp_bits_data_s1_entry_perm_u` | 单拍 valid 响应，无 ready | `E-RTL-PORTS` |
| `IO-026` | `tlb.resp` | tlb.resp | `inputs/PTWFilter/PTWFilter.sv:73` | `O/1` | Generated | `io_tlb_resp_bits_data_s1_entry_perm_x` | 单拍 valid 响应，无 ready | `E-RTL-PORTS` |
| `IO-027` | `tlb.resp` | tlb.resp | `inputs/PTWFilter/PTWFilter.sv:74` | `O/1` | Generated | `io_tlb_resp_bits_data_s1_entry_perm_w` | 单拍 valid 响应，无 ready | `E-RTL-PORTS` |
| `IO-028` | `tlb.resp` | tlb.resp | `inputs/PTWFilter/PTWFilter.sv:75` | `O/1` | Generated | `io_tlb_resp_bits_data_s1_entry_perm_r` | 单拍 valid 响应，无 ready | `E-RTL-PORTS` |
| `IO-029` | `tlb.resp` | tlb.resp | `inputs/PTWFilter/PTWFilter.sv:76` | `O/2` | Generated | `io_tlb_resp_bits_data_s1_entry_level` | 单拍 valid 响应，无 ready | `E-RTL-PORTS` |
| `IO-030` | `tlb.resp` | tlb.resp | `inputs/PTWFilter/PTWFilter.sv:77` | `O/1` | Generated | `io_tlb_resp_bits_data_s1_entry_v` | 单拍 valid 响应，无 ready | `E-RTL-PORTS` |
| `IO-031` | `tlb.resp` | tlb.resp | `inputs/PTWFilter/PTWFilter.sv:78` | `O/41` | Generated | `io_tlb_resp_bits_data_s1_entry_ppn` | 单拍 valid 响应，无 ready | `E-RTL-PORTS` |
| `IO-032` | `tlb.resp` | tlb.resp | `inputs/PTWFilter/PTWFilter.sv:79` | `O/3` | Generated | `io_tlb_resp_bits_data_s1_addr_low` | 单拍 valid 响应，无 ready | `E-RTL-PORTS` |
| `IO-033` | `tlb.resp` | tlb.resp | `inputs/PTWFilter/PTWFilter.sv:80` | `O/3` | Generated | `io_tlb_resp_bits_data_s1_ppn_low_0` | 单拍 valid 响应，无 ready | `E-RTL-PORTS` |
| `IO-034` | `tlb.resp` | tlb.resp | `inputs/PTWFilter/PTWFilter.sv:81` | `O/3` | Generated | `io_tlb_resp_bits_data_s1_ppn_low_1` | 单拍 valid 响应，无 ready | `E-RTL-PORTS` |
| `IO-035` | `tlb.resp` | tlb.resp | `inputs/PTWFilter/PTWFilter.sv:82` | `O/3` | Generated | `io_tlb_resp_bits_data_s1_ppn_low_2` | 单拍 valid 响应，无 ready | `E-RTL-PORTS` |
| `IO-036` | `tlb.resp` | tlb.resp | `inputs/PTWFilter/PTWFilter.sv:83` | `O/3` | Generated | `io_tlb_resp_bits_data_s1_ppn_low_3` | 单拍 valid 响应，无 ready | `E-RTL-PORTS` |
| `IO-037` | `tlb.resp` | tlb.resp | `inputs/PTWFilter/PTWFilter.sv:84` | `O/3` | Generated | `io_tlb_resp_bits_data_s1_ppn_low_4` | 单拍 valid 响应，无 ready | `E-RTL-PORTS` |
| `IO-038` | `tlb.resp` | tlb.resp | `inputs/PTWFilter/PTWFilter.sv:85` | `O/3` | Generated | `io_tlb_resp_bits_data_s1_ppn_low_5` | 单拍 valid 响应，无 ready | `E-RTL-PORTS` |
| `IO-039` | `tlb.resp` | tlb.resp | `inputs/PTWFilter/PTWFilter.sv:86` | `O/3` | Generated | `io_tlb_resp_bits_data_s1_ppn_low_6` | 单拍 valid 响应，无 ready | `E-RTL-PORTS` |
| `IO-040` | `tlb.resp` | tlb.resp | `inputs/PTWFilter/PTWFilter.sv:87` | `O/3` | Generated | `io_tlb_resp_bits_data_s1_ppn_low_7` | 单拍 valid 响应，无 ready | `E-RTL-PORTS` |
| `IO-041` | `tlb.resp` | tlb.resp | `inputs/PTWFilter/PTWFilter.sv:88` | `O/1` | Generated | `io_tlb_resp_bits_data_s1_valididx_0` | 单拍 valid 响应，无 ready | `E-RTL-PORTS` |
| `IO-042` | `tlb.resp` | tlb.resp | `inputs/PTWFilter/PTWFilter.sv:89` | `O/1` | Generated | `io_tlb_resp_bits_data_s1_valididx_1` | 单拍 valid 响应，无 ready | `E-RTL-PORTS` |
| `IO-043` | `tlb.resp` | tlb.resp | `inputs/PTWFilter/PTWFilter.sv:90` | `O/1` | Generated | `io_tlb_resp_bits_data_s1_valididx_2` | 单拍 valid 响应，无 ready | `E-RTL-PORTS` |
| `IO-044` | `tlb.resp` | tlb.resp | `inputs/PTWFilter/PTWFilter.sv:91` | `O/1` | Generated | `io_tlb_resp_bits_data_s1_valididx_3` | 单拍 valid 响应，无 ready | `E-RTL-PORTS` |
| `IO-045` | `tlb.resp` | tlb.resp | `inputs/PTWFilter/PTWFilter.sv:92` | `O/1` | Generated | `io_tlb_resp_bits_data_s1_valididx_4` | 单拍 valid 响应，无 ready | `E-RTL-PORTS` |
| `IO-046` | `tlb.resp` | tlb.resp | `inputs/PTWFilter/PTWFilter.sv:93` | `O/1` | Generated | `io_tlb_resp_bits_data_s1_valididx_5` | 单拍 valid 响应，无 ready | `E-RTL-PORTS` |
| `IO-047` | `tlb.resp` | tlb.resp | `inputs/PTWFilter/PTWFilter.sv:94` | `O/1` | Generated | `io_tlb_resp_bits_data_s1_valididx_6` | 单拍 valid 响应，无 ready | `E-RTL-PORTS` |
| `IO-048` | `tlb.resp` | tlb.resp | `inputs/PTWFilter/PTWFilter.sv:95` | `O/1` | Generated | `io_tlb_resp_bits_data_s1_valididx_7` | 单拍 valid 响应，无 ready | `E-RTL-PORTS` |
| `IO-049` | `tlb.resp` | tlb.resp | `inputs/PTWFilter/PTWFilter.sv:96` | `O/1` | Generated | `io_tlb_resp_bits_data_s1_pteidx_0` | 单拍 valid 响应，无 ready | `E-RTL-PORTS` |
| `IO-050` | `tlb.resp` | tlb.resp | `inputs/PTWFilter/PTWFilter.sv:97` | `O/1` | Generated | `io_tlb_resp_bits_data_s1_pteidx_1` | 单拍 valid 响应，无 ready | `E-RTL-PORTS` |
| `IO-051` | `tlb.resp` | tlb.resp | `inputs/PTWFilter/PTWFilter.sv:98` | `O/1` | Generated | `io_tlb_resp_bits_data_s1_pteidx_2` | 单拍 valid 响应，无 ready | `E-RTL-PORTS` |
| `IO-052` | `tlb.resp` | tlb.resp | `inputs/PTWFilter/PTWFilter.sv:99` | `O/1` | Generated | `io_tlb_resp_bits_data_s1_pteidx_3` | 单拍 valid 响应，无 ready | `E-RTL-PORTS` |
| `IO-053` | `tlb.resp` | tlb.resp | `inputs/PTWFilter/PTWFilter.sv:100` | `O/1` | Generated | `io_tlb_resp_bits_data_s1_pteidx_4` | 单拍 valid 响应，无 ready | `E-RTL-PORTS` |
| `IO-054` | `tlb.resp` | tlb.resp | `inputs/PTWFilter/PTWFilter.sv:101` | `O/1` | Generated | `io_tlb_resp_bits_data_s1_pteidx_5` | 单拍 valid 响应，无 ready | `E-RTL-PORTS` |
| `IO-055` | `tlb.resp` | tlb.resp | `inputs/PTWFilter/PTWFilter.sv:102` | `O/1` | Generated | `io_tlb_resp_bits_data_s1_pteidx_6` | 单拍 valid 响应，无 ready | `E-RTL-PORTS` |
| `IO-056` | `tlb.resp` | tlb.resp | `inputs/PTWFilter/PTWFilter.sv:103` | `O/1` | Generated | `io_tlb_resp_bits_data_s1_pteidx_7` | 单拍 valid 响应，无 ready | `E-RTL-PORTS` |
| `IO-057` | `tlb.resp` | tlb.resp | `inputs/PTWFilter/PTWFilter.sv:104` | `O/1` | Generated | `io_tlb_resp_bits_data_s1_pf` | 单拍 valid 响应，无 ready | `E-RTL-PORTS` |
| `IO-058` | `tlb.resp` | tlb.resp | `inputs/PTWFilter/PTWFilter.sv:105` | `O/1` | Generated | `io_tlb_resp_bits_data_s1_af` | 单拍 valid 响应，无 ready | `E-RTL-PORTS` |
| `IO-059` | `tlb.resp` | tlb.resp | `inputs/PTWFilter/PTWFilter.sv:106` | `O/38` | Generated | `io_tlb_resp_bits_data_s2_entry_tag` | 单拍 valid 响应，无 ready | `E-RTL-PORTS` |
| `IO-060` | `tlb.resp` | tlb.resp | `inputs/PTWFilter/PTWFilter.sv:107` | `O/14` | Generated | `io_tlb_resp_bits_data_s2_entry_vmid` | 单拍 valid 响应，无 ready | `E-RTL-PORTS` |
| `IO-061` | `tlb.resp` | tlb.resp | `inputs/PTWFilter/PTWFilter.sv:108` | `O/1` | Generated | `io_tlb_resp_bits_data_s2_entry_n` | 单拍 valid 响应，无 ready | `E-RTL-PORTS` |
| `IO-062` | `tlb.resp` | tlb.resp | `inputs/PTWFilter/PTWFilter.sv:109` | `O/2` | Generated | `io_tlb_resp_bits_data_s2_entry_pbmt` | 单拍 valid 响应，无 ready | `E-RTL-PORTS` |
| `IO-063` | `tlb.resp` | tlb.resp | `inputs/PTWFilter/PTWFilter.sv:110` | `O/38` | Generated | `io_tlb_resp_bits_data_s2_entry_ppn` | 单拍 valid 响应，无 ready | `E-RTL-PORTS` |
| `IO-064` | `tlb.resp` | tlb.resp | `inputs/PTWFilter/PTWFilter.sv:111` | `O/1` | Generated | `io_tlb_resp_bits_data_s2_entry_perm_d` | 单拍 valid 响应，无 ready | `E-RTL-PORTS` |
| `IO-065` | `tlb.resp` | tlb.resp | `inputs/PTWFilter/PTWFilter.sv:112` | `O/1` | Generated | `io_tlb_resp_bits_data_s2_entry_perm_a` | 单拍 valid 响应，无 ready | `E-RTL-PORTS` |
| `IO-066` | `tlb.resp` | tlb.resp | `inputs/PTWFilter/PTWFilter.sv:113` | `O/1` | Generated | `io_tlb_resp_bits_data_s2_entry_perm_x` | 单拍 valid 响应，无 ready | `E-RTL-PORTS` |
| `IO-067` | `tlb.resp` | tlb.resp | `inputs/PTWFilter/PTWFilter.sv:114` | `O/1` | Generated | `io_tlb_resp_bits_data_s2_entry_perm_w` | 单拍 valid 响应，无 ready | `E-RTL-PORTS` |
| `IO-068` | `tlb.resp` | tlb.resp | `inputs/PTWFilter/PTWFilter.sv:115` | `O/1` | Generated | `io_tlb_resp_bits_data_s2_entry_perm_r` | 单拍 valid 响应，无 ready | `E-RTL-PORTS` |
| `IO-069` | `tlb.resp` | tlb.resp | `inputs/PTWFilter/PTWFilter.sv:116` | `O/2` | Generated | `io_tlb_resp_bits_data_s2_entry_level` | 单拍 valid 响应，无 ready | `E-RTL-PORTS` |
| `IO-070` | `tlb.resp` | tlb.resp | `inputs/PTWFilter/PTWFilter.sv:117` | `O/1` | Generated | `io_tlb_resp_bits_data_s2_gpf` | 单拍 valid 响应，无 ready | `E-RTL-PORTS` |
| `IO-071` | `tlb.resp` | tlb.resp | `inputs/PTWFilter/PTWFilter.sv:118` | `O/1` | Generated | `io_tlb_resp_bits_data_s2_gaf` | 单拍 valid 响应，无 ready | `E-RTL-PORTS` |
| `IO-072` | `tlb.resp` | tlb.resp | `inputs/PTWFilter/PTWFilter.sv:119` | `O/1` | Generated | `io_tlb_resp_bits_data_getGpa` | 单拍 valid 响应，无 ready | `E-RTL-PORTS` |
| `IO-073` | `ptw.req` | ptw.req | `inputs/PTWFilter/PTWFilter.sv:120` | `I/1` | Generated | `io_ptw_req_0_ready` | valid/ready 请求握手 | `E-RTL-PORTS` |
| `IO-074` | `ptw.req` | ptw.req | `inputs/PTWFilter/PTWFilter.sv:121` | `O/1` | Generated | `io_ptw_req_0_valid` | valid/ready 请求握手 | `E-RTL-PORTS` |
| `IO-075` | `ptw.req` | ptw.req | `inputs/PTWFilter/PTWFilter.sv:122` | `O/38` | Generated | `io_ptw_req_0_bits_vpn` | valid/ready 请求握手 | `E-RTL-PORTS` |
| `IO-076` | `ptw.req` | ptw.req | `inputs/PTWFilter/PTWFilter.sv:123` | `O/2` | Generated | `io_ptw_req_0_bits_s2xlate` | valid/ready 请求握手 | `E-RTL-PORTS` |
| `IO-077` | `ptw.resp` | ptw.resp | `inputs/PTWFilter/PTWFilter.sv:124` | `I/1` | Generated | `io_ptw_resp_valid` | valid 响应载荷，无 ready | `E-RTL-PORTS` |
| `IO-078` | `ptw.resp` | ptw.resp | `inputs/PTWFilter/PTWFilter.sv:125` | `I/2` | Generated | `io_ptw_resp_bits_s2xlate` | valid 响应载荷，无 ready | `E-RTL-PORTS` |
| `IO-079` | `ptw.resp` | ptw.resp | `inputs/PTWFilter/PTWFilter.sv:126` | `I/35` | Generated | `io_ptw_resp_bits_s1_entry_tag` | valid 响应载荷，无 ready | `E-RTL-PORTS` |
| `IO-080` | `ptw.resp` | ptw.resp | `inputs/PTWFilter/PTWFilter.sv:127` | `I/16` | Generated | `io_ptw_resp_bits_s1_entry_asid` | valid 响应载荷，无 ready | `E-RTL-PORTS` |
| `IO-081` | `ptw.resp` | ptw.resp | `inputs/PTWFilter/PTWFilter.sv:128` | `I/14` | Generated | `io_ptw_resp_bits_s1_entry_vmid` | valid 响应载荷，无 ready | `E-RTL-PORTS` |
| `IO-082` | `ptw.resp` | ptw.resp | `inputs/PTWFilter/PTWFilter.sv:129` | `I/1` | Generated | `io_ptw_resp_bits_s1_entry_n` | valid 响应载荷，无 ready | `E-RTL-PORTS` |
| `IO-083` | `ptw.resp` | ptw.resp | `inputs/PTWFilter/PTWFilter.sv:130` | `I/2` | Generated | `io_ptw_resp_bits_s1_entry_pbmt` | valid 响应载荷，无 ready | `E-RTL-PORTS` |
| `IO-084` | `ptw.resp` | ptw.resp | `inputs/PTWFilter/PTWFilter.sv:131` | `I/1` | Generated | `io_ptw_resp_bits_s1_entry_perm_d` | valid 响应载荷，无 ready | `E-RTL-PORTS` |
| `IO-085` | `ptw.resp` | ptw.resp | `inputs/PTWFilter/PTWFilter.sv:132` | `I/1` | Generated | `io_ptw_resp_bits_s1_entry_perm_a` | valid 响应载荷，无 ready | `E-RTL-PORTS` |
| `IO-086` | `ptw.resp` | ptw.resp | `inputs/PTWFilter/PTWFilter.sv:133` | `I/1` | Generated | `io_ptw_resp_bits_s1_entry_perm_g` | valid 响应载荷，无 ready | `E-RTL-PORTS` |
| `IO-087` | `ptw.resp` | ptw.resp | `inputs/PTWFilter/PTWFilter.sv:134` | `I/1` | Generated | `io_ptw_resp_bits_s1_entry_perm_u` | valid 响应载荷，无 ready | `E-RTL-PORTS` |
| `IO-088` | `ptw.resp` | ptw.resp | `inputs/PTWFilter/PTWFilter.sv:135` | `I/1` | Generated | `io_ptw_resp_bits_s1_entry_perm_x` | valid 响应载荷，无 ready | `E-RTL-PORTS` |
| `IO-089` | `ptw.resp` | ptw.resp | `inputs/PTWFilter/PTWFilter.sv:136` | `I/1` | Generated | `io_ptw_resp_bits_s1_entry_perm_w` | valid 响应载荷，无 ready | `E-RTL-PORTS` |
| `IO-090` | `ptw.resp` | ptw.resp | `inputs/PTWFilter/PTWFilter.sv:137` | `I/1` | Generated | `io_ptw_resp_bits_s1_entry_perm_r` | valid 响应载荷，无 ready | `E-RTL-PORTS` |
| `IO-091` | `ptw.resp` | ptw.resp | `inputs/PTWFilter/PTWFilter.sv:138` | `I/2` | Generated | `io_ptw_resp_bits_s1_entry_level` | valid 响应载荷，无 ready | `E-RTL-PORTS` |
| `IO-092` | `ptw.resp` | ptw.resp | `inputs/PTWFilter/PTWFilter.sv:139` | `I/1` | Generated | `io_ptw_resp_bits_s1_entry_v` | valid 响应载荷，无 ready | `E-RTL-PORTS` |
| `IO-093` | `ptw.resp` | ptw.resp | `inputs/PTWFilter/PTWFilter.sv:140` | `I/41` | Generated | `io_ptw_resp_bits_s1_entry_ppn` | valid 响应载荷，无 ready | `E-RTL-PORTS` |
| `IO-094` | `ptw.resp` | ptw.resp | `inputs/PTWFilter/PTWFilter.sv:141` | `I/3` | Generated | `io_ptw_resp_bits_s1_addr_low` | valid 响应载荷，无 ready | `E-RTL-PORTS` |
| `IO-095` | `ptw.resp` | ptw.resp | `inputs/PTWFilter/PTWFilter.sv:142` | `I/3` | Generated | `io_ptw_resp_bits_s1_ppn_low_0` | valid 响应载荷，无 ready | `E-RTL-PORTS` |
| `IO-096` | `ptw.resp` | ptw.resp | `inputs/PTWFilter/PTWFilter.sv:143` | `I/3` | Generated | `io_ptw_resp_bits_s1_ppn_low_1` | valid 响应载荷，无 ready | `E-RTL-PORTS` |
| `IO-097` | `ptw.resp` | ptw.resp | `inputs/PTWFilter/PTWFilter.sv:144` | `I/3` | Generated | `io_ptw_resp_bits_s1_ppn_low_2` | valid 响应载荷，无 ready | `E-RTL-PORTS` |
| `IO-098` | `ptw.resp` | ptw.resp | `inputs/PTWFilter/PTWFilter.sv:145` | `I/3` | Generated | `io_ptw_resp_bits_s1_ppn_low_3` | valid 响应载荷，无 ready | `E-RTL-PORTS` |
| `IO-099` | `ptw.resp` | ptw.resp | `inputs/PTWFilter/PTWFilter.sv:146` | `I/3` | Generated | `io_ptw_resp_bits_s1_ppn_low_4` | valid 响应载荷，无 ready | `E-RTL-PORTS` |
| `IO-100` | `ptw.resp` | ptw.resp | `inputs/PTWFilter/PTWFilter.sv:147` | `I/3` | Generated | `io_ptw_resp_bits_s1_ppn_low_5` | valid 响应载荷，无 ready | `E-RTL-PORTS` |
| `IO-101` | `ptw.resp` | ptw.resp | `inputs/PTWFilter/PTWFilter.sv:148` | `I/3` | Generated | `io_ptw_resp_bits_s1_ppn_low_6` | valid 响应载荷，无 ready | `E-RTL-PORTS` |
| `IO-102` | `ptw.resp` | ptw.resp | `inputs/PTWFilter/PTWFilter.sv:149` | `I/3` | Generated | `io_ptw_resp_bits_s1_ppn_low_7` | valid 响应载荷，无 ready | `E-RTL-PORTS` |
| `IO-103` | `ptw.resp` | ptw.resp | `inputs/PTWFilter/PTWFilter.sv:150` | `I/1` | Generated | `io_ptw_resp_bits_s1_valididx_0` | valid 响应载荷，无 ready | `E-RTL-PORTS` |
| `IO-104` | `ptw.resp` | ptw.resp | `inputs/PTWFilter/PTWFilter.sv:151` | `I/1` | Generated | `io_ptw_resp_bits_s1_valididx_1` | valid 响应载荷，无 ready | `E-RTL-PORTS` |
| `IO-105` | `ptw.resp` | ptw.resp | `inputs/PTWFilter/PTWFilter.sv:152` | `I/1` | Generated | `io_ptw_resp_bits_s1_valididx_2` | valid 响应载荷，无 ready | `E-RTL-PORTS` |
| `IO-106` | `ptw.resp` | ptw.resp | `inputs/PTWFilter/PTWFilter.sv:153` | `I/1` | Generated | `io_ptw_resp_bits_s1_valididx_3` | valid 响应载荷，无 ready | `E-RTL-PORTS` |
| `IO-107` | `ptw.resp` | ptw.resp | `inputs/PTWFilter/PTWFilter.sv:154` | `I/1` | Generated | `io_ptw_resp_bits_s1_valididx_4` | valid 响应载荷，无 ready | `E-RTL-PORTS` |
| `IO-108` | `ptw.resp` | ptw.resp | `inputs/PTWFilter/PTWFilter.sv:155` | `I/1` | Generated | `io_ptw_resp_bits_s1_valididx_5` | valid 响应载荷，无 ready | `E-RTL-PORTS` |
| `IO-109` | `ptw.resp` | ptw.resp | `inputs/PTWFilter/PTWFilter.sv:156` | `I/1` | Generated | `io_ptw_resp_bits_s1_valididx_6` | valid 响应载荷，无 ready | `E-RTL-PORTS` |
| `IO-110` | `ptw.resp` | ptw.resp | `inputs/PTWFilter/PTWFilter.sv:157` | `I/1` | Generated | `io_ptw_resp_bits_s1_valididx_7` | valid 响应载荷，无 ready | `E-RTL-PORTS` |
| `IO-111` | `ptw.resp` | ptw.resp | `inputs/PTWFilter/PTWFilter.sv:158` | `I/1` | Generated | `io_ptw_resp_bits_s1_pteidx_0` | valid 响应载荷，无 ready | `E-RTL-PORTS` |
| `IO-112` | `ptw.resp` | ptw.resp | `inputs/PTWFilter/PTWFilter.sv:159` | `I/1` | Generated | `io_ptw_resp_bits_s1_pteidx_1` | valid 响应载荷，无 ready | `E-RTL-PORTS` |
| `IO-113` | `ptw.resp` | ptw.resp | `inputs/PTWFilter/PTWFilter.sv:160` | `I/1` | Generated | `io_ptw_resp_bits_s1_pteidx_2` | valid 响应载荷，无 ready | `E-RTL-PORTS` |
| `IO-114` | `ptw.resp` | ptw.resp | `inputs/PTWFilter/PTWFilter.sv:161` | `I/1` | Generated | `io_ptw_resp_bits_s1_pteidx_3` | valid 响应载荷，无 ready | `E-RTL-PORTS` |
| `IO-115` | `ptw.resp` | ptw.resp | `inputs/PTWFilter/PTWFilter.sv:162` | `I/1` | Generated | `io_ptw_resp_bits_s1_pteidx_4` | valid 响应载荷，无 ready | `E-RTL-PORTS` |
| `IO-116` | `ptw.resp` | ptw.resp | `inputs/PTWFilter/PTWFilter.sv:163` | `I/1` | Generated | `io_ptw_resp_bits_s1_pteidx_5` | valid 响应载荷，无 ready | `E-RTL-PORTS` |
| `IO-117` | `ptw.resp` | ptw.resp | `inputs/PTWFilter/PTWFilter.sv:164` | `I/1` | Generated | `io_ptw_resp_bits_s1_pteidx_6` | valid 响应载荷，无 ready | `E-RTL-PORTS` |
| `IO-118` | `ptw.resp` | ptw.resp | `inputs/PTWFilter/PTWFilter.sv:165` | `I/1` | Generated | `io_ptw_resp_bits_s1_pteidx_7` | valid 响应载荷，无 ready | `E-RTL-PORTS` |
| `IO-119` | `ptw.resp` | ptw.resp | `inputs/PTWFilter/PTWFilter.sv:166` | `I/1` | Generated | `io_ptw_resp_bits_s1_pf` | valid 响应载荷，无 ready | `E-RTL-PORTS` |
| `IO-120` | `ptw.resp` | ptw.resp | `inputs/PTWFilter/PTWFilter.sv:167` | `I/1` | Generated | `io_ptw_resp_bits_s1_af` | valid 响应载荷，无 ready | `E-RTL-PORTS` |
| `IO-121` | `ptw.resp` | ptw.resp | `inputs/PTWFilter/PTWFilter.sv:168` | `I/38` | Generated | `io_ptw_resp_bits_s2_entry_tag` | valid 响应载荷，无 ready | `E-RTL-PORTS` |
| `IO-122` | `ptw.resp` | ptw.resp | `inputs/PTWFilter/PTWFilter.sv:169` | `I/14` | Generated | `io_ptw_resp_bits_s2_entry_vmid` | valid 响应载荷，无 ready | `E-RTL-PORTS` |
| `IO-123` | `ptw.resp` | ptw.resp | `inputs/PTWFilter/PTWFilter.sv:170` | `I/1` | Generated | `io_ptw_resp_bits_s2_entry_n` | valid 响应载荷，无 ready | `E-RTL-PORTS` |
| `IO-124` | `ptw.resp` | ptw.resp | `inputs/PTWFilter/PTWFilter.sv:171` | `I/2` | Generated | `io_ptw_resp_bits_s2_entry_pbmt` | valid 响应载荷，无 ready | `E-RTL-PORTS` |
| `IO-125` | `ptw.resp` | ptw.resp | `inputs/PTWFilter/PTWFilter.sv:172` | `I/38` | Generated | `io_ptw_resp_bits_s2_entry_ppn` | valid 响应载荷，无 ready | `E-RTL-PORTS` |
| `IO-126` | `ptw.resp` | ptw.resp | `inputs/PTWFilter/PTWFilter.sv:173` | `I/1` | Generated | `io_ptw_resp_bits_s2_entry_perm_d` | valid 响应载荷，无 ready | `E-RTL-PORTS` |
| `IO-127` | `ptw.resp` | ptw.resp | `inputs/PTWFilter/PTWFilter.sv:174` | `I/1` | Generated | `io_ptw_resp_bits_s2_entry_perm_a` | valid 响应载荷，无 ready | `E-RTL-PORTS` |
| `IO-128` | `ptw.resp` | ptw.resp | `inputs/PTWFilter/PTWFilter.sv:175` | `I/1` | Generated | `io_ptw_resp_bits_s2_entry_perm_x` | valid 响应载荷，无 ready | `E-RTL-PORTS` |
| `IO-129` | `ptw.resp` | ptw.resp | `inputs/PTWFilter/PTWFilter.sv:176` | `I/1` | Generated | `io_ptw_resp_bits_s2_entry_perm_w` | valid 响应载荷，无 ready | `E-RTL-PORTS` |
| `IO-130` | `ptw.resp` | ptw.resp | `inputs/PTWFilter/PTWFilter.sv:177` | `I/1` | Generated | `io_ptw_resp_bits_s2_entry_perm_r` | valid 响应载荷，无 ready | `E-RTL-PORTS` |
| `IO-131` | `ptw.resp` | ptw.resp | `inputs/PTWFilter/PTWFilter.sv:178` | `I/2` | Generated | `io_ptw_resp_bits_s2_entry_level` | valid 响应载荷，无 ready | `E-RTL-PORTS` |
| `IO-132` | `ptw.resp` | ptw.resp | `inputs/PTWFilter/PTWFilter.sv:179` | `I/1` | Generated | `io_ptw_resp_bits_s2_gpf` | valid 响应载荷，无 ready | `E-RTL-PORTS` |
| `IO-133` | `ptw.resp` | ptw.resp | `inputs/PTWFilter/PTWFilter.sv:180` | `I/1` | Generated | `io_ptw_resp_bits_s2_gaf` | valid 响应载荷，无 ready | `E-RTL-PORTS` |

端口表覆盖当前 RTL 全部 134 个端口（72 input、62 output、0 inout）。`tlb.req` 的 ready 为输出、valid/bits 为输入；`ptw.req` 恰好相反；`tlb.resp` 与 `ptw.resp` 均为无 ready 的有效载荷接口。

## 附录 B：参数、编码、状态与复位

### 参数与配置

| 参数 ID | 参数 / 派生常量 | 配置值 | 约束或裁剪 | 证据 |
| --- | --- | --- | --- | --- |
| `PARAM-01` | 请求队列深度 | `8` | 固定常量，enqPtr/issPtr/deqPtr 为 3 位 | `E-RTL-ACCEPT` |
| `PARAM-02` | 在途请求上限 | `8` | `inflight_counter` 为 4 位，等于 8 时阻止发请求 | `E-RTL-ISSUE` |
| `PARAM-03` | VPN 位宽 | `38` | `io_tlb_req_0_bits_vpn`/`io_ptw_req_0_bits_vpn` | `E-RTL-PORTS` |
| `PARAM-04` | 队列占用计数位宽 | `4` | `counter` 0..8 | `E-RTL-ACCEPT` |
| `PARAM-05` | flush 延迟拍数 | `2` | DelayN_6 两级寄存 | `E-REL-FE9313650C74` |

### 编码、状态与复位

| 状态/编码 ID | 名称或编码 | 进入条件 | 退出条件 | reset 值 / 复位行为 | 证据 |
| --- | --- | --- | --- | --- | --- |
| `STATE-01` | `s2xlate=2'h0`（仅 S1，无 S2 路径） | 请求/响应携带该模式 | 换成其他模式 | 无复位；为组合输入编码 | `E-RTL-RESPONSE` |
| `STATE-02` | `s2xlate=2'h1`（S1+S2 两阶段） | 请求/响应携带该模式 | 换成其他模式 | 无复位；为组合输入编码 | `E-RTL-RESPONSE` |
| `STATE-03` | `s2xlate=2'h2`（仅 S2 路径） | 请求/响应携带该模式 | 换成其他模式 | 无复位；为组合输入编码 | `E-RTL-RESPONSE` |

`s2xlate` 的模式含义由匹配分支使用方式推断（0 走 noS2、2 走 onlyS2、1 走 S1+S2 联合判定），属外部协议编码，复位不由内部状态机定义；内部队列有效位与指针的复位行为在 P-FLUSH 说明，不在此列。

## 附录 C：范围、文档控制、证据与版本变更

### 范围与文档控制

| 项目 | 内容 |
| --- | --- |
| 使用模板版本 | v6.0.0 |
| DUT / 顶层模块 | `PTWFilter` |
| Elaborated RTL 顶层 | `PTWFilter` |
| 文档状态 | Draft |
| RTL/source 基线 | `source_baseline 77ff4ce3cc28822a42bf115973c491b23092ba8dbebf9ec6ef1b779e45247b3b` |
| 适用配置 | `Generic` |
| RTL 生成状态 | `provided` |
| RTL 证据 | `outputs/evidence/manifest.json；134 ports；rtl_sha256 2c07fcf5...` |
| Mermaid 图形源码 | `1` |
| 生成日期 | `2026-12-10` |

| 范围或条件 | 裁定 | 理由 / 证据 |
| --- | --- | --- |
| DUT 边界 | `included` | `PTWFilter` 顶层全部端口 |
| 相关模块源码（支撑正文的） | `DelayN_6` | `E-REL-FE9313650C74` |
| 未覆盖验证 | `仿真、formal、综合、回归、覆盖` | `OPEN-VERIFY-01` |
| 特性门控 | `not applicable` | 无参数或条件编译分支，固定深度 8 |

### 证据与版本变更

| Evidence ID | 类型 | 来源位置 | Commit / 配置 | 支持内容 |
| --- | --- | --- | --- | --- |
| `E-RTL-PORTS` | RTL/ports | `outputs/evidence/PTWFilter.sv:46-181` | `Generic` | 模块与端口声明 |
| `E-RTL-ACCEPT` | RTL | `outputs/evidence/PTWFilter.sv:930-981` | `Generic` | ready、入队 payload、counter |
| `E-RTL-ACCEPT2` | RTL | `outputs/evidence/PTWFilter.sv:1269-1367` | `Generic` | do_enq 与指针/计数更新 |
| `E-RTL-FILTER` | RTL | `outputs/evidence/PTWFilter.sv:930-978` | `Generic` | reqs_0_valid 去重过滤 |
| `E-RTL-FILTER2` | RTL | `outputs/evidence/PTWFilter.sv:1378-1436` | `Generic` | 入口相邻重复与 oldMatchVec |
| `E-RTL-ISSUE` | RTL | `outputs/evidence/PTWFilter.sv:979-1070` | `Generic` | isEmptyIss、issue_valid、issue_filtered |
| `E-RTL-ISSUE2` | RTL | `outputs/evidence/PTWFilter.sv:1256-1280` | `Generic` | issue_fire_fake、do_iss、issPtr |
| `E-RTL-ISSUE3` | RTL | `outputs/evidence/PTWFilter.sv:1349-1360` | `Generic` | 指针与 inflight 更新 |
| `E-RTL-RESPONSE` | RTL | `outputs/evidence/PTWFilter.sv:282-864` | `Generic` | OldMatchVec 匹配表达式 |
| `E-RTL-RESPONSE2` | RTL | `outputs/evidence/PTWFilter.sv:1080-1342` | `Generic` | ptwResp_valid 与有效位清除 |
| `E-RTL-RESPONSE3` | RTL | `outputs/evidence/PTWFilter.sv:1368-1537` | `Generic` | 响应锁存与 valid_last_REG |
| `E-RTL-RESPONSE4` | RTL | `outputs/evidence/PTWFilter.sv:1707-1763` | `Generic` | tlb.resp 输出赋值 |
| `E-RTL-GETGPA` | RTL | `outputs/evidence/PTWFilter.sv:1543-1556` | `Generic` | getGpa 选择寄存 |
| `E-RTL-GETGPA2` | RTL | `outputs/evidence/PTWFilter.sv:1764` | `Generic` | getGpa 输出 |
| `E-RTL-FLUSH` | RTL | `outputs/evidence/PTWFilter.sv:1699-1705` | `Generic` | flush 聚合与 DelayN 实例 |
| `E-RTL-FLUSH2` | RTL | `outputs/evidence/PTWFilter.sv:1281-1302` | `Generic` | 异步复位 |
| `E-RTL-FLUSH3` | RTL | `outputs/evidence/PTWFilter.sv:1343-1367` | `Generic` | flush 清空与计数 |
| `E-RTL-CFG` | RTL | `outputs/evidence/PTWFilter.sv:282-339` | `Generic` | asid/vmid 实时比较 |
| `E-REL-FE9313650C74` | Related source | `inputs/PTWFilter/DelayN_6.sv:46-78` | `Generic; path=inputs/PTWFilter/DelayN_6.sv; sha256=2974e300874a9b0873745582b8d995a81907d274866b97e143ae7787ee21ed25` | 两拍延迟链，无复位 |

| 版本变更 ID | 变更类型 | 本次变更 | 影响范围 | 依据 |
| --- | --- | --- | --- | --- |
| `CHANGE-01` | Initial | 初始文档，基于 generic_evidence 证据 | 全部章节 | `E-RTL-PORTS` / `OPEN-*` |

## 附录 D：CK 追溯矩阵

### 功能组与 FC

| FC | 所属 FG | 验证目标 | 关联行为 | Testplan 行 |
| --- | --- | --- | --- | --- |
| `FC-INPUT-CONTRACT` | `FG-API` | 输入协议与 payload 稳定 | `P-ACCEPT` | 1 |
| `FC-CONFIG` | `FG-API` | 实时上下文匹配 | `P-CFG` | 16 |
| `FC-ACCEPT` | `FG-CORE` | 入口接受与入队 | `P-ACCEPT` | 2,3,10 |
| `FC-FILTER` | `FG-CORE` | 重复请求过滤 | `P-FILTER` | 4,12 |
| `FC-ISSUE` | `FG-CORE` | 发请求与在途计数 | `P-ISSUE` | 5,6,11 |
| `FC-RESPONSE` | `FG-CORE` | 响应匹配与转发 | `P-RESPONSE`,`P-GETGPA` | 7,8,9 |
| `FC-RECOVERY` | `FG-RECOVERY` | flush/复位恢复 | `P-FLUSH` | 13,14,15 |

### CK 追溯

| CK | FC | 检查目标 | Style | 属性状态 | Test Case | Coverage | 签核状态 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `CK-API-INPUT` | `FC-INPUT-CONTRACT` | 输入协议 | Assume | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-ACCEPT-READY` | `FC-ACCEPT` | ready 关系 | Assert | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-ENQ-PAYLOAD` | `FC-ACCEPT` | 入队 payload | Seq | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-DUP-FILTER` | `FC-FILTER` | 过滤正确 | Seq | Planned | `CASE-FILTER` | `COV-FILTER` | OPEN |
| `CK-ISSUE-VALID` | `FC-ISSUE` | 发请求条件 | Assert | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-INFLIGHT-COUNT` | `FC-ISSUE` | 在途计数 | Assert | Planned | `CASE-BOUNDARY` | `COV-BOUNDARY` | OPEN |
| `CK-RESP-VALID` | `FC-RESPONSE` | 响应 valid | Assert | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-RESP-DATA` | `FC-RESPONSE` | 响应数据 | Seq | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-GETGPA` | `FC-RESPONSE` | getGpa 选择 | Assert | Planned | `CASE-NORMAL` | `COV-NORMAL` | OPEN |
| `CK-COVER-BOUNDARY` | `FC-ACCEPT` | 容量边界 | Cover | Planned | `CASE-BOUNDARY` | `COV-BOUNDARY` | OPEN |
| `CK-COVER-BACKPRESSURE` | `FC-ISSUE` | 背压等待 | Cover | Planned | `CASE-BOUNDARY` | `COV-BOUNDARY` | OPEN |
| `CK-COVER-FILTER` | `FC-FILTER` | 过滤分箱 | Cover | Planned | `CASE-FILTER` | `COV-FILTER` | OPEN |
| `CK-FLUSH` | `FC-RECOVERY` | flush 清空 | Seq | Planned | `CASE-RECOVERY` | `COV-RECOVERY` | OPEN |
| `CK-RESET` | `FC-RECOVERY` | 复位清空 | Seq | Planned | `CASE-RECOVERY` | `COV-RECOVERY` | OPEN |
| `CK-COVER-RECOVERY` | `FC-RECOVERY` | 恢复分箱 | Cover | Planned | `CASE-RECOVERY` | `COV-RECOVERY` | OPEN |
| `CK-CFG-LIVE` | `FC-CONFIG` | 实时上下文 | Assert | Planned | `CASE-CONFIG` | `COV-CONFIG` | OPEN |

## 附录 E：场景视角 Test Case

### CASE-NORMAL：请求往返

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| TLB、DUT、PTW | 队列空、无在途 | 单条 `tlb.req`，随后 PTW 返回匹配响应 | `ptw.req` 一次、`tlb.resp` 一次 | `FC-ACCEPT`,`FC-ISSUE`,`FC-RESPONSE`,`CK-ACCEPT-READY`,`CK-ISSUE-VALID`,`CK-RESP-VALID` |

**参与者与前置条件**：队列空、`inflight_counter=0`，TLB 给出一条合法请求。

1. TLB 置 valid 并在 ready 拍给出 VPN/s2xlate/getGpa。
2. DUT 入队后发 `ptw.req`，PTW 返回匹配条目。
3. DUT 在下一拍给出 `tlb.resp.valid` 与对应数据，匹配槽清除。

**验收标准**：`P-ACCEPT`、`P-ISSUE`、`P-RESPONSE` 成立；`CK-ENQ-PAYLOAD`、`CK-RESP-DATA` 通过；`COV-NORMAL` 命中。

### CASE-BOUNDARY：容量与背压

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| TLB、DUT、PTW | 队列填充至 8、PTW ready=0 | 持续请求与 PTW 背压 | ready 收缩、payload 保持、在途不超 8 | `FC-ACCEPT`,`FC-ISSUE`,`CK-COVER-BOUNDARY`,`CK-COVER-BACKPRESSURE`,`CK-INFLIGHT-COUNT` |

**参与者与前置条件**：先填满 8 项，再制造 `ptw.req.valid=1 & ptw.req.ready=0`。

1. 持续入队至 `counter==8`，观察 `tlb.req.ready` 在 valid=1 时为 0。
2. 保持 PTW ready=0，观察 `ptw.req` payload 稳定、`inflight_counter` 不超 8。
3. 释放 ready 与响应，观察计数回落。

**验收标准**：`P-ACCEPT`、`P-ISSUE` 边界成立；`COV-BOUNDARY` 空/满/近满与背压分箱命中（等待分箱按 `valid & ~ready` 采样）。

### CASE-FILTER：重复请求过滤

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| TLB、DUT | 队列中已有某 VPN 请求，或最近响应已匹配 | 相同 VPN/s2xlate 的再次请求 | 不再入队、无第二次 `ptw.req` | `FC-FILTER`,`CK-DUP-FILTER`,`CK-COVER-FILTER` |

**参与者与前置条件**：队列已有条目或刚产生匹配响应。

1. 先行发出请求并保持在队列。
2. 发出相同 VPN/s2xlate 的请求。
3. 观察 `counter` 不变、无额外 `ptw.req`。

**验收标准**：`P-FILTER` 成立；`CK-DUP-FILTER` 通过；`COV-FILTER` 过滤与放行分箱命中。

### CASE-RECOVERY：flush 与复位

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| 控制路径、DUT | 队列有 0/1/8 在途请求 | `sfence.valid` 或 `cfg.*_changed`；或 `control.reset` | 队列/指针/计数清零、响应抑制 | `FC-RECOVERY`,`CK-FLUSH`,`CK-RESET`,`CK-COVER-RECOVERY` |

**参与者与前置条件**：队列中存在在途请求。

1. 施加 flush 触发，等待两拍延迟。
2. 观察 `v_0..v_7`、指针、`counter`、`inflight_counter` 全 0，且该拍无 `tlb.resp.valid`。
3. 释放后重新发起请求验证可正常往返；异步复位重复检查。

**验收标准**：`P-FLUSH` 成立；`CK-FLUSH`、`CK-RESET` 通过；`COV-RECOVERY` 在途档位分箱命中。

### CASE-CONFIG：实时上下文匹配

| 参与者 | 前置条件 | 输入 | 预期输出 | 关联 FC / CK |
| --- | --- | --- | --- | --- |
| CSR、DUT、PTW | 队列有请求 | 改变 `cfg.satp_asid`/`cfg.vsatp_asid`/`cfg.hgatp_vmid`，或置 `perm_g` | 匹配结果随实时值变化 | `FC-CONFIG`,`CK-CFG-LIVE` |

**参与者与前置条件**：队列中存在等待匹配的请求。

1. 以旧 ASID/VMID 返回响应验证不命中。
2. 更新 CSR 值后返回响应验证命中，或置全局位验证替代。
3. 观察 `OldMatchVec` 与 `tlb.resp.valid` 变化。

**验收标准**：`P-CFG` 成立；`CK-CFG-LIVE` 通过；`COV-CONFIG` 分箱命中。

<!-- rtl2spec: {"config": "Generic", "date": "2026-12-10", "generation_status": "provided", "module": "PTWFilter", "rtl_sha256": "2c07fcf51b37de0d0f328ad2a448167727c731c82adaf63451591e9893057386", "source_baseline": "77ff4ce3cc28822a42bf115973c491b23092ba8dbebf9ec6ef1b779e45247b3b", "template_version": "v6.0.0"} -->
