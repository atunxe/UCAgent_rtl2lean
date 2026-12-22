# L2TlbPrefetch · 源码对照与修复复验

**候选预取器在五类冲刷下均未写历史表，重复发送由 8/8 降至 0/8。仍需定义等待时允许替换的条件。**

待处理 0 项，修复或判据处置 1 项，关联观察 0 项。整模签核仍为 `blocked`。

沿用工程 · 原建模模型未确认，初始规格锁 1.5.0。工作流 1.5.0，原生工具 0.1.0+4b138ea。

[复验结论 JSON](reports/final_review.json) · [断言及证明](reports/assertions.csv) · [全部性质](reports/properties.csv) · [规格检查项](reports/module_report_zh.md) · [包索引](bundle.json)

## 源码和回放

[发布 RTL](sources/rtl/L2TlbPrefetch.sv) · [L2TlbPrefetch.scala](sources/scala/L2TlbPrefetch.scala) · [许可证](sources/LICENSE-MulanPSL2.txt)

[候选修改](sources/changes/)按实验分开保存。各项结论只适用于对应的输入、监视器和修改范围。

[测试台](sources/replay/test/run.py) · [输入与替换文件](sources/replay/src/) · [逐拍记录](reports/replay/) · [回放比对](reports/replay_comparison.csv)

[专项测试台](sources/focused/test.sv) · [专项复跑结果](reports/focused.txt)

在本组件目录执行。部分反例测试预期会触发断言，复现记录仍需按下列判据解读。

```bash
python3 sources/replay/test/run.py "$(mktemp -d)"
bash sources/focused/run.sh
```

### C05

**CK-FLUSH · 候选定向通过**

五类冲刷写入从 5/5 降到 0/5。

[记录 1](reports/focused.txt)

## 锁定模型与证明

发布版原生结果为 10 条已证、2 条反例、0 条未决、4 条覆盖见证和 0 条假设。候选回放没有改写这些证明。默认入口为 `full`，其余检查组按名称单独保存。

|检查组|范围|顶层|模型与目标|证明及结果|
|---|---|---|---|---|
|[full](reports/full/plan.md)|full|L2TlbPrefetch|[模型](model/Model.lean) · [自定义目标](evidence/LeanGoals.lean)|[证明](evidence/proofs/) · [结果](certificates/full/result_proof.json) · [复查](reports/full/native_recheck.txt)|
|[monitor](reports/monitor/plan.md)|slice|L2TlbPrefetch|[模型](model/monitor/Model.lean) · [目标索引](evidence/monitor/LeanGoals.lean)|[证明](evidence/monitor/proofs/) · [结果](certificates/monitor/result_proof.json) · [复查](reports/monitor/native_recheck.txt)|

### 原反例与复验的对应关系

|检查组|性质|原反例见证|复核条目|
|---|---|---|---|
|monitor|[p4_goal_flush_pointer](certificates/monitor/result_proof.json)|[Lean](evidence/monitor/proofs/proof_flush_pointer.lean)|[C05 候选定向通过](#c05)|
|monitor|[p5_goal_flush_storage](certificates/monitor/result_proof.json)|[Lean](evidence/monitor/proofs/proof_flush_storage.lean)|[C05 候选定向通过](#c05)|

## 复查

在本目录校验文件。在仓库根目录可以用 `python3 recheck_mmu.py --example l2pf full` 复查默认组的原生结果。

```bash
sha256sum --quiet -c SHA256SUMS
```
