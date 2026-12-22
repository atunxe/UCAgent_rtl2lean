# PMP · 源码复核后保留的断言

**11 条 open，0 条反例。** 整模签核仍为 `blocked`。

GPT 新建 · openai/gpt-6.3-astra，运行 20261221-194438-29neofac。工作流 1.5.0，原生工具 0.1.0+4b138ea。

[本组件剩余断言](reports/assertions.csv) · [源码检查方法](../source_check/README.md) · [原锁全部性质](reports/properties.csv) · [历史复核记录](reports/final_review.json) · [包索引](bundle.json)

|检查组|未决断言|本次结果|
|---|---|---|
|packed|[lean_goal_csr_capture_all](evidence/LeanGoals.lean#L466)|逐拍对照无差异，7168 拍|
|packed|[lean_goal_output_map_all](evidence/LeanGoals.lean#L472)|逐拍对照无差异，7168 拍|
|packed|[lean_goal_no_effect_all](evidence/LeanGoals.lean#L478)|逐拍对照无差异，7168 拍|
|packed|[lean_goal_reset_all](evidence/LeanGoals.lean#L484)|逐拍对照无差异，7168 拍|
|packed|[lean_goal_pmp_lock_all](evidence/LeanGoals.lean#L490)|逐拍对照无差异，7168 拍|
|packed|[lean_goal_pmp_cfg_all](evidence/LeanGoals.lean#L496)|逐拍对照无差异，7168 拍|
|packed|[lean_goal_pmp_addr_all](evidence/LeanGoals.lean#L502)|逐拍对照无差异，7168 拍|
|packed|[lean_goal_pmp_mask_all](evidence/LeanGoals.lean#L508)|逐拍对照无差异，7168 拍|
|packed|[lean_goal_pma_cfg_all](evidence/LeanGoals.lean#L514)|逐拍对照无差异，7168 拍|
|packed|[lean_goal_pma_addr_all](evidence/LeanGoals.lean#L520)|逐拍对照无差异，7168 拍|
|packed|[lean_goal_pma_mask_all](evidence/LeanGoals.lean#L526)|逐拍对照无差异，7168 拍|

## 源码和回放

[发布 RTL](sources/rtl/PMP.sv) · [PMP.scala](sources/scala/PMP.scala) · [许可证](sources/LICENSE-MulanPSL2.txt)

## 原锁模型与证明归档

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
