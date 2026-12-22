# TLBFA · 源码对照与修复复验

**候选在原热复位向量上将 hit/PPN 从 1/9 清至 0/0。其余变体和父级待验证。**

待处理 0 项，修复或判据处置 1 项，关联观察 0 项。整模签核仍为 `blocked`。

GPT 新建 · openai/gpt-6.3-astra，运行 20261221-194438-29neofac。工作流 1.5.0，原生工具 0.1.0+4b138ea。

[复验结论 JSON](reports/final_review.json) · [断言及证明](reports/assertions.csv) · [全部性质](reports/properties.csv) · [规格检查项](reports/module_report_zh.md) · [包索引](bundle.json)

## 源码和回放

[发布 RTL](sources/rtl/TLBFA.sv) · [TLBStorage.scala](sources/scala/TLBStorage.scala) · [许可证](sources/LICENSE-MulanPSL2.txt)

[候选修改](sources/changes/)按实验分开保存。各项结论只适用于对应的输入、监视器和修改范围。

[测试台](sources/replay/test/run.py) · [输入与替换文件](sources/replay/src/) · [逐拍记录](reports/replay/) · [回放比对](reports/replay_comparison.csv)

在本组件目录执行。部分反例测试预期会触发断言，复现记录仍需按下列判据解读。

```bash
python3 sources/replay/test/run.py "$(mktemp -d)"
```

### R01

**CK-RESET · 候选定向通过**

重放原见证，t4 热复位时 hit/PPN 由 1/9 变为 0/0。未外推至所有变体。

[记录 1](reports/replay/tlbfa/candidate/p0_goal_reset.txt)

## 锁定模型与证明

发布版原生结果为 3 条已证、1 条反例、3 条未决、7 条覆盖见证和 0 条假设。候选回放没有改写这些证明。默认入口为 `vectors`，其余检查组按名称单独保存。

|检查组|范围|顶层|模型与目标|证明及结果|
|---|---|---|---|---|
|[transactions](reports/transactions/plan.md)|slice|Check|[模型](model/transactions/Model.lean) · [目标索引](evidence/transactions/LeanGoals.lean)|[证明](evidence/transactions/proofs/) · [结果](certificates/transactions/result_proof.json) · [复查](reports/transactions/native_recheck.txt)|
|[vectors](reports/vectors/plan.md)|full|TLBFA|[模型](model/Model.lean) · [自定义目标](evidence/LeanGoals.lean)|[证明](evidence/proofs/) · [结果](certificates/vectors/result_proof.json) · [复查](reports/vectors/native_recheck.txt)|

### 原反例与复验的对应关系

|检查组|性质|原反例见证|复核条目|
|---|---|---|---|
|transactions|[p0_goal_reset](certificates/transactions/result_proof.json)|[Lean](evidence/transactions/proofs/proof_p0_goal_reset.lean)|[R01 候选定向通过](#r01)|

## 复查

在本目录校验文件。在仓库根目录可以用 `python3 recheck_mmu.py --example tlbfa vectors` 复查默认组的原生结果。

```bash
sha256sum --quiet -c SHA256SUMS
```
