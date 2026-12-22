# TLB_2 · 源码对照与修复复验

**S1 取消应对应前一拍接收的请求。热复位拍仍可看到旧性能事件，下一拍清零。**

待处理 1 项，修复或判据处置 1 项，关联观察 0 项。整模签核仍为 `blocked`。

沿用工程 · 原建模模型未确认，初始规格锁 1.4.0。工作流 1.5.0，原生工具 0.1.0+4b138ea。

[复验结论 JSON](reports/final_review.json) · [断言及证明](reports/assertions.csv) · [全部性质](reports/properties.csv) · [规格检查项](reports/module_report_zh.md) · [包索引](bundle.json)

## 源码和回放

[发布 RTL](sources/rtl/TLB_2.sv) · [NewStoreUnit.scala](sources/scala/NewStoreUnit.scala) · [TLB.scala](sources/scala/TLB.scala) · [许可证](sources/LICENSE-MulanPSL2.txt)

[候选修改](sources/changes/)按实验分开保存。各项结论只适用于对应的输入、监视器和修改范围。

[测试台](sources/replay/test/run.py) · [输入与替换文件](sources/replay/src/) · [逐拍记录](reports/replay/) · [回放比对](reports/replay_comparison.csv)

在本组件目录执行。部分反例测试预期会触发断言，复现记录仍需按下列判据解读。

```bash
python3 sources/replay/test/run.py "$(mktemp -d)"
```

### C04

**CK-PERF · 同源复测**

热复位 t11–12，沿前 t12 两路事件仍为 2、2，t13 变为 0、0。 TLB.scala 451–458 行生成访问和缺失事件，须核对复位与事件寄存级的采样关系。 定义复位清零期限，按首沿清零或允许排空的规定检查。

RTL [TLB_2:1673](sources/rtl/TLB_2.sv#L1673)–1676,2545 · Scala TLB.scala

[记录 1](reports/replay/perf/original/trace.txt)

### C03

**CK-MISS-PTW · 判据待改**

t6 发请求。无取消或 t6 拉高 req_kill 时 t7 的 PTW 均为 1。将取消对齐 t7 的 S1，PTW 为 0，响应仍有效。 把取消绑定上拍 fire。补测连续 A、B 仅取消 A 及重放，保留原向量作对照。

RTL [TLB_2:1050](sources/rtl/TLB_2.sv#L1050),2527 · Scala TLB.scala \| NewStoreUnit.scala

[记录 1](reports/replay/store/original/6.txt) · [记录 2](reports/replay/store/original/7.txt) · [记录 3](reports/replay/store/original/99.txt)

## 锁定模型与证明

发布版原生结果为 5 条已证、2 条反例、0 条未决、0 条覆盖见证和 0 条假设。候选回放没有改写这些证明。默认入口为 `outputs`，其余检查组按名称单独保存。

|检查组|范围|顶层|模型与目标|证明及结果|
|---|---|---|---|---|
|[outputs](reports/outputs/plan.md)|cone|top_store|[模型](model/Model.lean) · [目标索引](evidence/LeanGoals.lean)|[证明](evidence/proofs/) · [结果](certificates/outputs/result_proof.json) · [复查](reports/outputs/native_recheck.txt)|
|[strict](reports/strict/plan.md)|slice|top_repro|[模型](model/strict/Model.lean) · [目标索引](evidence/strict/LeanGoals.lean)|[证明](evidence/strict/proofs/) · [结果](certificates/strict/result_proof.json) · [复查](reports/strict/native_recheck.txt)|

### 原反例与复验的对应关系

|检查组|性质|原反例见证|复核条目|
|---|---|---|---|
|strict|[p0_goal_kill](certificates/strict/result_proof.json)|[Lean](evidence/strict/proofs/witness_kill.lean)|[C03 判据待改](#c03)|
|strict|[p1_goal_clear](certificates/strict/result_proof.json)|[Lean](evidence/strict/proofs/witness_clear.lean)|[C04 同源复测](#c04)|

## 复查

在本目录校验文件。在仓库根目录可以用 `python3 recheck_mmu.py --example dtlb_store outputs` 复查默认组的原生结果。

```bash
sha256sum --quiet -c SHA256SUMS
```
