# L2TlbMissQueue · 源码复核后保留的断言

**1 条 open，0 条反例。** 整模签核仍为 `blocked`。

GPT 新建 · openai/gpt-6.3-astra，运行 20261221-194438-29neofac。工作流 1.5.0，原生工具 0.1.0+4b138ea。

[本组件剩余断言](reports/assertions.csv) · [源码检查方法](../source_check/README.md) · [原锁全部性质](reports/properties.csv) · [历史复核记录](reports/final_review.json) · [包索引](bundle.json)

|检查组|未决断言|本次结果|
|---|---|---|
|data|[lean_goal_all_histories](evidence/data/LeanGoals.lean#L52)|逐拍对照无差异，6401 拍|

## 源码和回放

[发布 RTL](sources/rtl/L2TlbMissQueue.sv) · [L2TLBMissQueue.scala](sources/scala/L2TLBMissQueue.scala) · [许可证](sources/LICENSE-MulanPSL2.txt)

[原顶层转换诊断](reports/conversion.txt)记录了未定义位独立性检查失败。

## 原锁模型与证明归档

发布版原生结果为 9 条已证、0 条反例、1 条未决、1 条覆盖见证和 1 条假设。候选回放没有改写这些证明。默认入口为 `boundary`，其余检查组按名称单独保存。

|检查组|范围|顶层|模型与目标|证明及结果|
|---|---|---|---|---|
|[boundary](reports/boundary/plan.md)|cone|control|[模型](model/Model.lean) · [目标索引](evidence/LeanGoals.lean)|[证明](evidence/proofs/) · [结果](certificates/boundary/result_proof.json) · [复查](reports/boundary/native_recheck.txt)|
|[positions](reports/positions/plan.md)|cone|positions|[模型](model/positions/Model.lean) · [自定义目标](evidence/positions/LeanGoals.lean)|[证明](evidence/positions/proofs/) · [结果](certificates/positions/result_proof.json) · [复查](reports/positions/native_recheck.txt)|
|[data](reports/data/plan.md)|slice|L2TlbMissQueue|[模型](model/data/Model.lean) · [自定义目标](evidence/data/LeanGoals.lean)|[证明](evidence/data/proofs/) · [结果](certificates/data/result_proof.json) · [复查](reports/data/native_recheck.txt)|

## 复查

在本目录校验文件。在仓库根目录可以用 `python3 recheck_mmu.py --example l2mq boundary` 复查默认组的原生结果。

```bash
sha256sum --quiet -c SHA256SUMS
```
