# PMP · 源码对照与修复复验

**原锁记录 11 条未决性质。TOR 掩码规则存在规格分歧，需确认 CSR 锁定与更新时序。未登记核验反例。**

待处理 0 项，修复或判据处置 0 项，关联观察 0 项。整模签核仍为 `blocked`。

GPT 新建 · openai/gpt-6.3-astra，运行 20261221-194438-29neofac。工作流 1.5.0，原生工具 0.1.0+4b138ea。

[复验结论 JSON](reports/final_review.json) · [断言及证明](reports/assertions.csv) · [全部性质](reports/properties.csv) · [规格检查项](reports/module_report_zh.md) · [包索引](bundle.json)

## 源码和回放

[发布 RTL](sources/rtl/PMP.sv) · [PMP.scala](sources/scala/PMP.scala) · [许可证](sources/LICENSE-MulanPSL2.txt)

## 锁定模型与证明

发布版原生结果为 18 条已证、0 条反例、11 条未决、1 条覆盖见证和 0 条假设。候选回放没有改写这些证明。默认入口为 `packed`，其余检查组按名称单独保存。

|检查组|范围|顶层|模型与目标|证明及结果|
|---|---|---|---|---|
|[packed](reports/packed/plan.md)|slice|Pack|[模型](model/Model.lean) · [自定义目标](evidence/LeanGoals.lean)|[证明](evidence/proofs/) · [结果](certificates/packed/result_proof.json) · [复查](reports/packed/native_recheck.txt)|
|[byte](reports/byte/plan.md)|cone|ByteCheck|[模型](model/byte/Model.lean) · [自定义目标](evidence/byte/LeanGoals.lean)|[证明](evidence/byte/proofs/) · [结果](certificates/byte/result_proof.json) · [复查](reports/byte/native_recheck.txt)|

## 复查

在本目录校验文件。在仓库根目录可以用 `python3 recheck_mmu.py --example pmp packed` 复查默认组的原生结果。

```bash
sha256sum --quiet -c SHA256SUMS
```
