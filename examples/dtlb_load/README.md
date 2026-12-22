# TLB_1 · 源码复核后保留的断言

**0 条 open，0 条反例。** 整模签核仍为 `blocked`。

沿用工程 · 原建模模型未确认，初始规格锁 1.4.0。工作流 1.5.0，原生工具 0.1.0+4b138ea。

[本组件剩余断言](reports/assertions.csv) · [源码检查方法](../source_check/README.md) · [原锁全部性质](reports/properties.csv) · [历史复核记录](reports/final_review.json) · [包索引](bundle.json)

## 源码和回放

[发布 RTL](sources/rtl/TLB_1.sv) · [TLB.scala](sources/scala/TLB.scala) · [许可证](sources/LICENSE-MulanPSL2.txt)

## 原锁模型与证明归档

发布版原生结果为 4 条已证、0 条反例、0 条未决、0 条覆盖见证和 0 条假设。候选回放没有改写这些证明。默认入口为 `load`，其余检查组按名称单独保存。

|检查组|范围|顶层|模型与目标|证明及结果|
|---|---|---|---|---|
|[load](reports/load/plan.md)|cone|top_slots|[模型](model/Model.lean) · [目标索引](evidence/LeanGoals.lean)|[证明](evidence/proofs/) · [结果](certificates/load/result_proof.json) · [复查](reports/load/native_recheck.txt)|
|[access](reports/access/plan.md)|slice|top_access|[模型](model/access/Model.lean) · [目标索引](evidence/access/LeanGoals.lean)|[证明](evidence/access/proofs/) · [结果](certificates/access/result_proof.json) · [复查](reports/access/native_recheck.txt)|

## 复查

在本目录校验文件。在仓库根目录可以用 `python3 recheck_mmu.py --example dtlb_load load` 复查默认组的原生结果。

```bash
sha256sum --quiet -c SHA256SUMS
```
