# MMU 源码对照与修复复验

2026 年 12 月 22 日 · XiangShan DefaultConfig · `e716c765824900ff78816b92ac827fd4aa2cab35`

**21 个组件中，13 个仍有 23 项待处理。** 其中 19 项在对应候选版仍复现，4 项只在发布版或同源复测中确认。部分现象涉及接口约定和检查判据。21 个组件均未完成整模签核。

[组件汇总](modules.csv) · [待处理清单](open.csv) · [全部复核记录](review.csv) · [断言与证明](assertions.csv) · [原反例与复验对应表](counterexamples.csv) · [基础示例 mask](mask/)

## 按组件查看

点组件名可查看源码、修复前后记录、候选补丁和原生证明。表中的编号沿用源码复核包。处置栏共 16 项，含 10 项候选定向通过、1 项局部通过、1 项子模块通过、1 项参考模型局部修正及 3 项判据待改。另有 5 项关联观察。空栏表示该类没有登记记录。

|组件|模型来源|待处理|处置|观察|修复复验结论|
|---|---|---|---|---|---|
|[bitmap](bitmap/)|沿用工程|C01|—|—|唤醒受阻时 valid 撤销或载荷变化。需明确等待期间是否锁定选中槽，并核对消费次数。|
|[bitmapcache](bitmapcache/)|沿用工程|A04|—|—|冲刷与回填同拍的旧命中由 1 次降至 0 次。MBIST 写入仍改变活跃行，退出协议待确认。|
|[dtlb_load](dtlb_load/)|沿用工程|—|—|S01、S02|同键 GPA 请求重复发出，PF 与 GPF 并发的优先级待定。尚未证明下游发生重复遍历。|
|[dtlb_prefetch](dtlb_prefetch/)|沿用工程|—|C02|—|修正 VS 与 G 阶段属性选择顺序后，局部 SAT 检查通过。原规格与 Lean 检查器仍需同步重锁。|
|[dtlb_store](dtlb_store/)|沿用工程|C04|C03|—|S1 取消应对应前一拍接收的请求。热复位拍仍可看到旧性能事件，下一拍清零。|
|[hptw](hptw/)|GPT 新建|N03|X01|—|PMP 地址不一致由 24/32 降至 0/32。背压期间 mask 拉高时，请求仍被撤销。|
|[l2mq](l2mq/)|GPT 新建|—|—|—|未发现已核验反例。深度 40 的队列仍需证明地址 40–63 不可达、任意历史下的 FIFO 顺序及单次消费。|
|[l2pf](l2pf/)|沿用工程|—|C05|—|候选预取器在五类冲刷下均未写历史表，重复发送由 8/8 降至 0/8。仍需定义等待时允许替换的条件。|
|[l2tlb](l2tlb/)|GPT 新建|A05、A06|—|S05|候选组合中仍出现等待期间响应标签变化，阻塞事件 10 仍为零。WFI 撤销请求的保持要求待确认。|
|[l2tlbwrapper](l2tlbwrapper/)|GPT 新建|A08、A07|X06|—|预取子模块重复发送见证已消失。父级 WFI 撤销与 BIST 无效编号应答仍复现。|
|[llptw](llptw/)|沿用工程|C06、C07、C08|C09|—|增加 SYNTHESIS 后时钟预检通过。候选仲裁依次发出 VPN 9 和 a，输出保持、冲刷及位图配置仍待处理。|
|[pmp](pmp/)|GPT 新建|—|—|—|原锁记录 11 条未决性质。TOR 掩码规则存在规格分歧，需确认 CSR 锁定与更新时序。未登记核验反例。|
|[pmp_checker](pmp_checker/)|沿用工程|C10|—|—|原始模式与掩码期望仍有分歧。应区分任意组合输入与正常 CSR 写入后可达的配置。|
|[ptw](ptw/)|GPT 新建|N04、N05|X02|—|旁路 VPN 已从 0x10 改为 0x8。无效拍改变 PTE 时仍影响 PPN 和权限，保持数据后现象消失。|
|[ptwcache](ptwcache/)|GPT 新建|N06、N07、N08|X03|—|候选已屏蔽冲刷同拍的旧响应。入口握手、相邻事务重叠和事件计数仍需确认。|
|[ptwfilter](ptwfilter/)|GPT 新建|N01、N02|X04、X05|—|候选消除了旧回填及第九笔丢失。冲刷后迟到返回仍令计数从 0 变为 15，等待请求仍可被撤销。|
|[ptwfilter_entry](ptwfilter_entry/)|沿用工程|C12、C13、C15|C11、C14|—|等待载荷被抢占、无匹配及冲刷后的 getGpa 仍需确认。双阶段模式与提示 ID 判据需改。|
|[ptwrepeater](ptwrepeater/)|沿用工程|—|C16、C17、C18|—|清零拍暂停接收后，三组重试均仅转发一次。短复位四态 X 与旧事务能否重试仍需核实。|
|[tlb](tlb/)|GPT 新建|N09|—|—|全 ASID 冲刷清除全局项的见证在发布版复现。应区分指定 ASID 与全 ASID 的规则。|
|[tlbfa](tlbfa/)|GPT 新建|—|R01|—|候选在原热复位向量上将 hit/PPN 从 1/9 清至 0/0。其余变体和父级待验证。|
|[wrapper](wrapper/)|沿用工程|—|—|S03、S04|连续写 48 次只覆盖 24 路，空闲复位保留旧命中。子模块修正尚未在此顶层回放。|

## 待处理清单

优先查看 N01 的计数下溢、N04 和 N05 的返回数据保持条件，以及 N06 的冲刷拍入口握手。点编号可查看关键拍、源码定位和验收建议。

|编号|组件|检查项|现象|复验范围|
|---|---|---|---|---|
|[A04](bitmapcache/README.md#a04)|bitmapcache|BitmapCache / MBIST|测试写入改变活跃行命中值|候选仍复现|
|[A05](l2tlb/README.md#a05)|l2tlb|L2TLB / 响应|响应阻塞时标签改变|候选仍复现|
|[A06](l2tlb/README.md#a06)|l2tlb|L2TLB / 事件 10|事件 10 的阻塞条件无法成立|候选仍复现|
|[A07](l2tlbwrapper/README.md#a07)|l2tlbwrapper|L2TLBWrapper / BIST|无效阵列编号也得到通道应答|候选仍复现|
|[A08](l2tlbwrapper/README.md#a08)|l2tlbwrapper|L2TLBWrapper / WFI|延迟 WFI 门控撤销 A 通道请求|候选仍复现|
|[C01](bitmap/README.md#c01)|bitmap|CK-RESP-PAYLOAD|唤醒受阻时撤销有效信号或更换响应|同源复测|
|[C04](dtlb_store/README.md#c04)|dtlb_store|CK-PERF|热复位沿仍能观察到旧性能事件|同源复测|
|[C06](llptw/README.md#c06)|llptw|CK-OUT-HANDSHAKE|等待期间结果 ID、VPN 和 AF 改变|候选仍复现|
|[C07](llptw/README.md#c07)|llptw|CK-RECOVERY|冲刷当拍的两路有效信号仍高|候选仍复现|
|[C08](llptw/README.md#c08)|llptw|CK-BITMAP-CFG|关闭位图后在途请求仍握手|候选仍复现|
|[C10](pmp_checker/README.md#c10)|pmp_checker|CK-PMP-HIT|原始模式与掩码期望不一致|同源复测|
|[C12](ptwfilter_entry/README.md#c12)|ptwfilter_entry|CK-ISSUE|高优先级请求抢占等待载荷|候选仍复现|
|[C13](ptwfilter_entry/README.md#c13)|ptwfilter_entry|CK-REFILL|未匹配时 getGpa 仍为高|候选仍复现|
|[C15](ptwfilter_entry/README.md#c15)|ptwfilter_entry|CK-FLUSH|冲刷后迟到响应暴露旧 getGpa|候选仍复现|
|[N01](ptwfilter/README.md#n01)|ptwfilter|CK-INFLIGHT-COUNT|冲刷后迟到的返回使在途计数下溢|候选仍复现|
|[N02](ptwfilter/README.md#n02)|ptwfilter|CK-ISSUE-VALID|冲刷解除前的等待请求被撤销|候选仍复现|
|[N03](hptw/README.md#n03)|hptw|CK-MEM-HS|背压期间 mask 拉高，访存请求撤销|候选仍复现|
|[N04](ptw/README.md#n04)|ptw|CK-S1-WALK|无效返回拍的数据改变叶节点 PPN|候选仍复现|
|[N05](ptw/README.md#n05)|ptw|CK-RESP-RESULT|等待消费的响应权限位发生变化|候选仍复现|
|[N06](ptwcache/README.md#n06)|ptwcache|CK-FLUSH-EFFECT|冲刷同拍仍接受新请求|候选仍复现|
|[N07](ptwcache/README.md#n07)|ptwcache|CK-API-REQ|旧响应与下一笔请求同拍握手|候选仍复现|
|[N08](ptwcache/README.md#n08)|ptwcache|CK-PERF-COUNT|阻塞事件只维持一拍|候选仍复现|
|[N09](tlb/README.md#n09)|tlb|CK-REFILL-SFENCE|全 ASID 冲刷清除了全局项|基线复现|

## 如何读这些结果

- 模型来源分为 10 个由 `openai/gpt-6.3-astra` 新建的工程和 11 个沿用工程。沿用工程保留初始规格锁版本，原建模模型未统一追溯。仅收录这套基线及其源码复核，PMP 的额外补测见证 N10 已排除。
- 每个组件的 `reports/final_review.json` 记录修复复验结论。候选修改在副本中定向验证，部分检查只涉及子模块或参考模型。未对整套候选 RTL 重新生成 Lean 模型、证明及签核。
- `model/`、`evidence/`、`certificates/` 与 `reports/module_result.json` 对应锁定发布版。共 252 个原规格检查项、61 个检查组。284 条断言和自定义命题中，182 条已证、47 条反例、55 条未决。另有 130 条覆盖见证、1 条未决覆盖和 7 条假设。47 条反例性质已逐一关联复核条目。一次轨迹可触发多条性质，主表也包含额外的 RTL 实测。
- 各组复验使用 rtl2lean-workflow 1.5.0 和原生 0.1.0+4b138ea。LLPTW 采用添加 SYNTHESIS 后的复验配置。每个组件优先以 full 组为默认入口，没有 full 时取锁中第一组。其他组放在同一组件的 `model/<组名>/` 和 `evidence/<组名>/`，分别由 `bundle.json` 索引。slice 和 cone 仅覆盖局部逻辑。
- 21 组保留自定义 LeanGoals.lean，40 组 RTL 命题另附只读的 #check 索引。索引不参与证明。原生证书按实际生成情况保存。包内清单从组件根目录解析。审计快照用 `@PROJECTS@` 表示原工程前缀，历史锁中的指纹仍对应原输入。请用各组件的 SHA256SUMS 校验发布文件。
- 使用打包后的 17 个组件回放脚本复跑，89 份信号记录或退出码表与历史观测一致。另有 6 个组件目录提供专项复跑，其中 L2TLBWrapper 与 L2TlbPrefetch 共享预取子模块测试。回放依赖按用例选用 Verilator 5.048、Icarus Verilog 或 Yosys。负向用例可能触发预期的断言失败。每个实验以随附输入和替换文件为准，勿把独立补丁直接叠加。

## 复查示例

从仓库根目录执行。Lean 复查需要[仓库指定的原生工具](../README.md)。两条原生复查分别核对同一组件的两个检查组。最后一条命令重放响应竞争场景。

```bash
(cd examples/l2tlb && sha256sum --quiet -c SHA256SUMS)
python3 recheck_mmu.py --example l2tlb gate
python3 recheck_mmu.py --example l2tlb drain
python3 examples/l2tlb/sources/replay/test/run.py "$(mktemp -d)"
```
