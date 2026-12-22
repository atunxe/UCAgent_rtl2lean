# PTWFilterEntry · 源码对照与修复复验

**等待载荷被抢占、无匹配及冲刷后的 getGpa 仍需确认。双阶段模式与提示 ID 判据需改。**

待处理 3 项，修复或判据处置 2 项，关联观察 0 项。整模签核仍为 `blocked`。

沿用工程 · 原建模模型未确认，初始规格锁 1.4.0。工作流 1.5.0，原生工具 0.1.0+4b138ea。

[复验结论 JSON](reports/final_review.json) · [断言及证明](reports/assertions.csv) · [全部性质](reports/properties.csv) · [规格检查项](reports/module_report_zh.md) · [包索引](bundle.json)

## 源码和回放

[发布 RTL](sources/rtl/PTWFilterEntry.sv) · [MMUBundle.scala](sources/scala/MMUBundle.scala) · [MMUConst.scala](sources/scala/MMUConst.scala) · [Repeater.scala](sources/scala/Repeater.scala) · [许可证](sources/LICENSE-MulanPSL2.txt)

[候选修改](sources/changes/)按实验分开保存。各项结论只适用于对应的输入、监视器和修改范围。

[测试台](sources/replay/test/run.py) · [输入与替换文件](sources/replay/src/) · [逐拍记录](reports/replay/) · [回放比对](reports/replay_comparison.csv)

在本组件目录执行。部分反例测试预期会触发断言，复现记录仍需按下列判据解读。

```bash
python3 sources/replay/test/run.py "$(mktemp -d)"
```

### C12

**CK-ISSUE · 候选仍复现**

候选版 t3→4 的 ready=0、valid=1，发射 VPN 由 5 换成 9。期间没有响应或冲刷。 Repeater.scala 260–272 行每拍重新选择待发索引，直到握手才标记已发。 定义仲裁是否允许重选。若要求保持，阻塞时锁存发射索引和载荷。

RTL [PTWFilterEntry:3125](sources/rtl/PTWFilterEntry.sv#L3125)–3126 · Scala Repeater.scala

[记录 1](reports/replay/entry/original/0.txt) · [记录 2](reports/replay/entry/candidate/0.txt)

### C13

**CK-REFILL · 候选仍复现**

无匹配的 t15，getGpa=1，同拍 refill=0 且 hint_valid=0。候选回填门控仍允许无效字段带值。 Repeater.scala 175–182、275–279 行在响应到达时按匹配索引读 getGpa，匹配向量为空时索引可回到 0。 验证消费端是否按有效位屏蔽，单独检查跨组匹配。该轨迹未显示有效写回。

RTL [PTWFilterEntry:1811](sources/rtl/PTWFilterEntry.sv#L1811),3137–3138 · Scala Repeater.scala

[记录 1](reports/replay/entry/original/1.txt) · [记录 2](reports/replay/entry/candidate/1.txt) · [记录 3](reports/replay/mode/original/trace.txt) · [记录 4](reports/replay/mode/candidate/trace.txt)

### C15

**CK-FLUSH · 候选仍复现**

t14 冲刷后，t15 迟到响应暴露 getGpa=1，但 refill 与 hint_valid 均为 0。 Repeater.scala 275–283 行冲刷清槽有效位，未同步清除全部载荷。应单独看完成有效位。 检查迟到响应是否引发状态更新，核对消费端的有效位门控。

RTL [PTWFilterEntry:1811](sources/rtl/PTWFilterEntry.sv#L1811),3137–3138 · Scala Repeater.scala

[记录 1](reports/replay/entry/original/4.txt) · [记录 2](reports/replay/entry/candidate/4.txt) · [记录 3](reports/replay/mode/original/trace.txt) · [记录 4](reports/replay/mode/candidate/trace.txt)

### C11

**CK-ACCEPT · 判据待改**

请求 VPN=1、返回 VPN=0，S1 页级 1、S2 页级 0。模式 01 仅检查 S1，下一拍无请求。双阶段 11 下下一拍 VPN=1 有效。 修正模式表，恢复对合法 11 的 normal 和 fast 激励，重新生成断言。

RTL [PTWFilterEntry:1811](sources/rtl/PTWFilterEntry.sv#L1811)–1815,3125 · Scala MMUConst.scala \| MMUBundle.scala \| Repeater.scala

[记录 1](reports/replay/entry/original/2.txt) · [记录 2](reports/replay/entry/candidate/2.txt) · [记录 3](reports/replay/mode/original/trace.txt) · [记录 4](reports/replay/mode/candidate/trace.txt)

### C14

**CK-HINT · 判据待改**

模式 01 时 full=1，已被返回覆盖。模式 11 时 full=0，空表分配 ID 3，已有旧请求时分配 ID 2。 检查器需结合模式、页级和槽占用计算 full 和 ID，补齐双阶段向量。

RTL [PTWFilterEntry:3129](sources/rtl/PTWFilterEntry.sv#L3129) · Scala MMUConst.scala \| MMUBundle.scala \| Repeater.scala

[记录 1](reports/replay/entry/original/3.txt) · [记录 2](reports/replay/entry/candidate/3.txt) · [记录 3](reports/replay/mode/original/trace.txt) · [记录 4](reports/replay/mode/candidate/trace.txt)

## 锁定模型与证明

发布版原生结果为 9 条已证、5 条反例、0 条未决、4 条覆盖见证和 1 条假设。候选回放没有改写这些证明。默认入口为 `original`，其余检查组按名称单独保存。

|检查组|范围|顶层|模型与目标|证明及结果|
|---|---|---|---|---|
|[original](reports/original/plan.md)|full|PTWFilterEntry|[模型](model/Model.lean) · [自定义目标](evidence/LeanGoals.lean)|[证明](evidence/proofs/) · [结果](certificates/original/result_proof.json) · [复查](reports/original/native_recheck.txt)|
|[monitor](reports/monitor/plan.md)|slice|EntryCheck|[模型](model/monitor/Model.lean) · [目标索引](evidence/monitor/LeanGoals.lean)|[证明](evidence/monitor/proofs/) · [结果](certificates/monitor/result_proof.json) · [复查](reports/monitor/native_recheck.txt)|

### 原反例与复验的对应关系

|检查组|性质|原反例见证|复核条目|
|---|---|---|---|
|monitor|[p1_goal_stall_hold](certificates/monitor/result_proof.json)|[Lean](evidence/monitor/proofs/proof_goal_stall_hold.lean)|[C12 候选仍复现](#c12)|
|monitor|[p2_goal_gpa_needs_hit](certificates/monitor/result_proof.json)|[Lean](evidence/monitor/proofs/proof_goal_gpa_needs_hit.lean)|[C13 候选仍复现](#c13)|
|monitor|[p3_goal_fine_page_accept](certificates/monitor/result_proof.json)|[Lean](evidence/monitor/proofs/proof_goal_fine_page_accept.lean)|[C11 判据待改](#c11)|
|monitor|[p4_goal_fine_page_hint](certificates/monitor/result_proof.json)|[Lean](evidence/monitor/proofs/proof_goal_fine_page_hint.lean)|[C14 判据待改](#c14)|
|monitor|[p5_goal_no_stale_completion](certificates/monitor/result_proof.json)|[Lean](evidence/monitor/proofs/proof_goal_no_stale_completion.lean)|[C15 候选仍复现](#c15)|

## 复查

在本目录校验文件。在仓库根目录可以用 `python3 recheck_mmu.py --example ptwfilter_entry original` 复查默认组的原生结果。

```bash
sha256sum --quiet -c SHA256SUMS
```
