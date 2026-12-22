# Bitmap · 源码对照与修复复验

**唤醒受阻时 valid 撤销或载荷变化。需明确等待期间是否锁定选中槽，并核对消费次数。**

待处理 1 项，修复或判据处置 0 项，关联观察 0 项。整模签核仍为 `blocked`。

沿用工程 · 原建模模型未确认，初始规格锁 1.5.0。工作流 1.5.0，原生工具 0.1.0+4b138ea。

[复验结论 JSON](reports/final_review.json) · [断言及证明](reports/assertions.csv) · [全部性质](reports/properties.csv) · [规格检查项](reports/module_report_zh.md) · [包索引](bundle.json)

## 源码和回放

[发布 RTL](sources/rtl/Bitmap.sv) · [BitmapCheck.scala](sources/scala/BitmapCheck.scala) · [许可证](sources/LICENSE-MulanPSL2.txt)

[测试台](sources/replay/test/run.py) · [输入与替换文件](sources/replay/src/) · [逐拍记录](reports/replay/) · [回放比对](reports/replay_comparison.csv)

在本组件目录执行。部分反例测试预期会触发断言，复现记录仍需按下列判据解读。

```bash
python3 sources/replay/test/run.py "$(mktemp -d)"
```

### C01

**CK-RESP-PAYLOAD · 同源复测**

唤醒阻塞时 t4→5 的 valid 从 1 降到 0。另一条轨迹在 ready=0 时，t7→8 的响应 ID 从 6 换成 3。两例均无 SFENCE。 BitmapCheck.scala 323–336 行用 wakeup_stall 门控响应有效位，并按当前 mem_ptr 选取载荷。两条见证分别覆盖撤回和换槽。 约定背压时能否撤销或重选。若须稳定，锁定选中槽至握手或取消。

RTL [Bitmap:600](sources/rtl/Bitmap.sv#L600),2924,2934 · Scala BitmapCheck.scala

[记录 1](reports/replay/bitmap/original/0.txt) · [记录 2](reports/replay/bitmap/original/1.txt)

## 锁定模型与证明

发布版原生结果为 18 条已证、2 条反例、0 条未决、1 条覆盖见证和 0 条假设。候选回放没有改写这些证明。默认入口为 `original`，其余检查组按名称单独保存。

|检查组|范围|顶层|模型与目标|证明及结果|
|---|---|---|---|---|
|[original](reports/original/plan.md)|full|Bitmap|[模型](model/Model.lean) · [自定义目标](evidence/LeanGoals.lean)|[证明](evidence/proofs/) · [结果](certificates/original/result_proof.json) · [复查](reports/original/native_recheck.txt)|
|[selection](reports/selection/plan.md)|slice|BitmapSelect|[模型](model/selection/Model.lean) · [自定义目标](evidence/selection/LeanGoals.lean)|[证明](evidence/selection/proofs/) · [结果](certificates/selection/result_proof.json) · [复查](reports/selection/native_recheck.txt)|
|[monitor](reports/monitor/plan.md)|slice|BitmapMonitor|[模型](model/monitor/Model.lean) · [目标索引](evidence/monitor/LeanGoals.lean)|[证明](evidence/monitor/proofs/) · [结果](certificates/monitor/result_proof.json) · [复查](reports/monitor/native_recheck.txt)|

### 原反例与复验的对应关系

|检查组|性质|原反例见证|复核条目|
|---|---|---|---|
|monitor|[p0_goal_keep_valid](certificates/monitor/result_proof.json)|[Lean](evidence/monitor/proofs/proof_goal_keep_valid.lean)|[C01 同源复测](#c01)|
|monitor|[p1_goal_keep_bits](certificates/monitor/result_proof.json)|[Lean](evidence/monitor/proofs/proof_goal_keep_bits.lean)|[C01 同源复测](#c01)|

## 复查

在本目录校验文件。在仓库根目录可以用 `python3 recheck_mmu.py --example bitmap original` 复查默认组的原生结果。

```bash
sha256sum --quiet -c SHA256SUMS
```
