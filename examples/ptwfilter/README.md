# PTWFilter · 源码对照与修复复验

**候选消除了旧回填及第九笔丢失。冲刷后迟到返回仍令计数从 0 变为 15，等待请求仍可被撤销。**

待处理 2 项，修复或判据处置 2 项，关联观察 0 项。整模签核仍为 `blocked`。

GPT 新建 · openai/gpt-6.3-astra，运行 20261221-194438-29neofac。工作流 1.5.0，原生工具 0.1.0+4b138ea。

[复验结论 JSON](reports/final_review.json) · [断言及证明](reports/assertions.csv) · [全部性质](reports/properties.csv) · [规格检查项](reports/module_report_zh.md) · [包索引](bundle.json)

## 源码和回放

[发布 RTL](sources/rtl/PTWFilter.sv) · [Repeater.scala](sources/scala/Repeater.scala) · [许可证](sources/LICENSE-MulanPSL2.txt)

[候选修改](sources/changes/)按实验分开保存。各项结论只适用于对应的输入、监视器和修改范围。

[重映射实验](reports/remap.csv)中，240 组带冲刷的输入在原版和仅改 PtwCache 时各读到 40 次旧映射。只改过滤器路径及[组合候选](reports/combined.csv)均为 0 次。无冲刷的 4 组对照均保留原映射。参见[原始时序](reports/original-warm-d-offset1.csv)和[过滤器候选时序](reports/filter-warm-d-offset1.csv)。

[测试台](sources/replay/test/run.py) · [输入与替换文件](sources/replay/src/) · [逐拍记录](reports/replay/) · [回放比对](reports/replay_comparison.csv)

[专项测试台](sources/focused/test.sv) · [专项复跑结果](reports/focused.txt)

在本组件目录执行。部分反例测试预期会触发断言，复现记录仍需按下列判据解读。

```bash
python3 sources/replay/test/run.py "$(mktemp -d)"
bash sources/focused/run.sh
```

### N01

**CK-INFLIGHT-COUNT · 候选仍复现**

t6 已发出一笔，t8 冲刷清空，t9 旧返回到达且计数为 0，t10 变成 15，超过容量 8。原版和候选版一致。 没有请求握手而响应有效时就减一。冲刷清零后没有区分返回所属代次。两条断言来自同一轨迹。 先确认父级能否隔离旧响应。允许迟到时按已发事务认领，覆盖旧返回与新发同拍、同键重用和 0–8 上界。

RTL [PTWFilter:1081](sources/rtl/PTWFilter.sv#L1081),1343-1360 · Scala [Repeater:487](sources/scala/Repeater.scala#L487)-496,648-658

[记录 1](reports/replay/ptwfilter/rtl/p6_goal_balance.txt) · [记录 2](reports/replay/ptwfilter/candidate/p6_goal_balance.txt) · [记录 3](reports/replay/ptwfilter/rtl/p7_goal_limit.txt) · [记录 4](reports/replay/ptwfilter/candidate/p7_goal_limit.txt)

### N02

**CK-ISSUE-VALID · 候选仍复现**

t6–8 的 valid=1、ready=0，t8 冲刷生效，t9 未握手就撤销 valid。两版一致。 发射依赖有效槽和指针。冲刷会清空队列，严格保持断言仍要求继续呈现。 定义取消与保持的优先级。分别检查无冲刷背压保持和合法取消后不会完成旧请求。

RTL [PTWFilter:1057](sources/rtl/PTWFilter.sv#L1057),1343-1350,1765 · Scala [Repeater:581](sources/scala/Repeater.scala#L581)-585,648-658

[记录 1](reports/replay/ptwfilter/rtl/p5_goal_strict_wait.txt) · [记录 2](reports/replay/ptwfilter/candidate/p5_goal_strict_wait.txt)

### X04

**CK-ENQ-PAYLOAD · 候选定向通过**

原来接收 9 发出 8，预留槽位后接收 9 发出 9。

[记录 1](reports/focused.txt)

### X05

**CK-FLUSH · 候选定向通过**

冲刷沿匹配的旧返回在 t9 不再产生有效回填。

[记录 1](reports/replay/ptwfilter/candidate/p14_goal_no_stale.txt) · [记录 2](reports/remap.csv) · [记录 3](reports/combined.csv)

## 锁定模型与证明

发布版原生结果为 2 条已证、5 条反例、20 条未决、16 条覆盖见证和 1 条假设。候选回放没有改写这些证明。默认入口为 `original`，其余检查组按名称单独保存。

|检查组|范围|顶层|模型与目标|证明及结果|
|---|---|---|---|---|
|[original](reports/original/plan.md)|full|PTWFilter|[模型](model/Model.lean) · [自定义目标](evidence/LeanGoals.lean)|[证明](evidence/proofs/) · [结果](certificates/original/result_proof.json) · [复查](reports/original/native_recheck.txt)|
|[burst](reports/burst/plan.md)|slice|PTWFilter|[模型](model/burst/Model.lean) · [目标索引](evidence/burst/LeanGoals.lean)|[证明](evidence/burst/proofs/) · [结果](certificates/burst/result_proof.json) · [复查](reports/burst/native_recheck.txt)|
|[monitor](reports/monitor/plan.md)|slice|PTWFilter|[模型](model/monitor/Model.lean) · [目标索引](evidence/monitor/LeanGoals.lean)|[证明](evidence/monitor/proofs/) · [结果](certificates/monitor/result_proof.json) · [复查](reports/monitor/native_recheck.txt)|
|[credit](reports/credit/plan.md)|cone|Credit|[模型](model/credit/Model.lean) · [目标索引](evidence/credit/LeanGoals.lean)|[证明](evidence/credit/proofs/) · [结果](certificates/credit/result_proof.json) · [复查](reports/credit/native_recheck.txt)|

### 原反例与复验的对应关系

|检查组|性质|原反例见证|复核条目|
|---|---|---|---|
|burst|[p0_goal_ninth](certificates/burst/result_proof.json)|[Lean](evidence/burst/proofs/proof_p0_goal_ninth_counterexample.lean)|[X04 候选定向通过](#x04)|
|monitor|[p5_goal_strict_wait](certificates/monitor/result_proof.json)|[Lean](evidence/monitor/proofs/proof_strict_wait.lean)|[N02 候选仍复现](#n02)|
|monitor|[p6_goal_balance](certificates/monitor/result_proof.json)|[Lean](evidence/monitor/proofs/proof_balance.lean)|[N01 候选仍复现](#n01)|
|monitor|[p7_goal_limit](certificates/monitor/result_proof.json)|[Lean](evidence/monitor/proofs/proof_limit.lean)|[N01 候选仍复现](#n01)|
|monitor|[p14_goal_no_stale](certificates/monitor/result_proof.json)|[Lean](evidence/monitor/proofs/proof_no_stale.lean)|[X05 候选定向通过](#x05)|

## 复查

在本目录校验文件。在仓库根目录可以用 `python3 recheck_mmu.py --example ptwfilter original` 复查默认组的原生结果。

```bash
sha256sum --quiet -c SHA256SUMS
```
