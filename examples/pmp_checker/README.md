# PMPChecker · 源码对照与修复复验

**原始模式与掩码期望仍有分歧。应区分任意组合输入与正常 CSR 写入后可达的配置。**

待处理 1 项，修复或判据处置 0 项，关联观察 0 项。整模签核仍为 `blocked`。

沿用工程 · 原建模模型未确认，初始规格锁 1.4.0。工作流 1.5.0，原生工具 0.1.0+4b138ea。

[复验结论 JSON](reports/final_review.json) · [断言及证明](reports/assertions.csv) · [全部性质](reports/properties.csv) · [规格检查项](reports/module_report_zh.md) · [包索引](bundle.json)

## 源码和回放

[发布 RTL](sources/rtl/PMPChecker.sv) · [PMP.scala](sources/scala/PMP.scala) · [许可证](sources/LICENSE-MulanPSL2.txt)

[测试台](sources/replay/test/run.py) · [输入与替换文件](sources/replay/src/) · [逐拍记录](reports/replay/) · [回放比对](reports/replay_comparison.csv)

在本组件目录执行。部分反例测试预期会触发断言，复现记录仍需按下列判据解读。

```bash
python3 sources/replay/test/run.py "$(mktemp -d)"
```

### C10

**CK-PMP-HIT · 同源复测**

编码 10、零掩码以及编码 11、全 1 掩码两例均命中，响应 00001。关闭配置后为 10010。原规格对 10 的描述有冲突。 PMP.scala 53–56、98、233–244 行区分配置写入规范化与组合掩码比较。直接驱动的编码未必能经 CSR 写入。 确认 CSR 可达编码与掩码含义，统一规格第 134、140 行后复验。

RTL [PMPChecker:496](sources/rtl/PMPChecker.sv#L496) · Scala PMP.scala

[记录 1](reports/replay/pmp/original/trace.txt)

## 锁定模型与证明

发布版原生结果为 18 条已证、2 条反例、0 条未决、10 条覆盖见证和 0 条假设。候选回放没有改写这些证明。默认入口为 `vectors`，其余检查组按名称单独保存。

|检查组|范围|顶层|模型与目标|证明及结果|
|---|---|---|---|---|
|[vectors](reports/vectors/plan.md)|slice|Monitor|[模型](model/Model.lean) · [目标索引](evidence/LeanGoals.lean)|[证明](evidence/proofs/) · [结果](certificates/vectors/result_proof.json) · [复查](reports/vectors/native_recheck.txt)|
|[permissions](reports/permissions/plan.md)|slice|Monitor|[模型](model/permissions/Model.lean) · [目标索引](evidence/permissions/LeanGoals.lean)|[证明](evidence/permissions/proofs/) · [结果](certificates/permissions/result_proof.json) · [复查](reports/permissions/native_recheck.txt)|
|[indexed](reports/indexed/plan.md)|slice|Monitor|[模型](model/indexed/Model.lean) · [目标索引](evidence/indexed/LeanGoals.lean)|[证明](evidence/indexed/proofs/) · [结果](certificates/indexed/result_proof.json) · [复查](reports/indexed/native_recheck.txt)|
|[packed](reports/packed/plan.md)|slice|Packed|[模型](model/packed/Model.lean) · [自定义目标](evidence/packed/LeanGoals.lean)|[证明](evidence/packed/proofs/) · [结果](certificates/packed/result_proof.json) · [复查](reports/packed/native_recheck.txt)|

### 原反例与复验的对应关系

|检查组|性质|原反例见证|复核条目|
|---|---|---|---|
|vectors|[p0_goal_strict0](certificates/vectors/result_proof.json)|[Lean](evidence/proofs/proof_p0_goal_strict0.lean)|[C10 同源复测](#c10)|
|vectors|[p1_goal_strict1](certificates/vectors/result_proof.json)|[Lean](evidence/proofs/proof_p1_goal_strict1.lean)|[C10 同源复测](#c10)|

## 复查

在本目录校验文件。在仓库根目录可以用 `python3 recheck_mmu.py --example pmp_checker vectors` 复查默认组的原生结果。

```bash
sha256sum --quiet -c SHA256SUMS
```
