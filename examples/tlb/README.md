# TLB · 源码对照与修复复验

**全 ASID 冲刷清除全局项的见证在发布版复现。应区分指定 ASID 与全 ASID 的规则。**

待处理 1 项，修复或判据处置 0 项，关联观察 0 项。整模签核仍为 `blocked`。

GPT 新建 · openai/gpt-6.3-astra，运行 20261221-194438-29neofac。工作流 1.5.0，原生工具 0.1.0+4b138ea。

[复验结论 JSON](reports/final_review.json) · [断言及证明](reports/assertions.csv) · [全部性质](reports/properties.csv) · [规格检查项](reports/module_report_zh.md) · [包索引](bundle.json)

## 源码和回放

[发布 RTL](sources/rtl/TLB.sv) · [Fence.scala](sources/scala/Fence.scala) · [TLB.scala](sources/scala/TLB.scala) · [TLBStorage.scala](sources/scala/TLBStorage.scala) · [许可证](sources/LICENSE-MulanPSL2.txt)

[测试台](sources/replay/test/run.py) · [输入与替换文件](sources/replay/src/) · [逐拍记录](reports/replay/) · [回放比对](reports/replay_comparison.csv)

在本组件目录执行。部分反例测试预期会触发断言，复现记录仍需按下列判据解读。

```bash
python3 sources/replay/test/run.py "$(mktemp -d)"
```

### N09

**CK-REFILL-SFENCE · 基线复现**

t7 之前已命中 0x8805a。发出 hfencev 后 t11 miss=walk=1，无冲刷对照仍命中 0x8805a。 rs2 标志表示寄存器为 x0。全 ASID 分支按 VMID 清除，只有指定 ASID 的分支检查非全局位。原规格第 284 行未区分。 分别定义全 ASID、指定 ASID 的全局页规则，加入不同 VMID 的保留对照。

RTL [TLBFA:4879](sources/rtl/TLBFA.sv#L4879)-4884,7487 · Scala [Fence:70](sources/scala/Fence.scala#L70)-71 [TLBStorage:157](sources/scala/TLBStorage.scala#L157)-165

[记录 1](reports/replay/tlb/rtl/p0_goal_global.txt) · [记录 2](reports/replay/tlb/rtl/no_hfence.txt)

## 锁定模型与证明

发布版原生结果为 14 条已证、1 条反例、0 条未决、1 条覆盖见证和 0 条假设。候选回放没有改写这些证明。默认入口为 `full`，其余检查组按名称单独保存。

|检查组|范围|顶层|模型与目标|证明及结果|
|---|---|---|---|---|
|[full](reports/full/plan.md)|full|TLB|[模型](model/Model.lean) · [自定义目标](evidence/LeanGoals.lean)|[证明](evidence/proofs/) · [结果](certificates/full/result_proof.json) · [复查](reports/full/native_recheck.txt)|
|[fence](reports/fence/plan.md)|slice|FenceCase|[模型](model/fence/Model.lean) · [目标索引](evidence/fence/LeanGoals.lean)|[证明](evidence/fence/proofs/) · [结果](certificates/fence/result_proof.json) · [复查](reports/fence/native_recheck.txt)|
|[access](reports/access/plan.md)|slice|TlbAccessCheck|[模型](model/access/Model.lean) · [自定义目标](evidence/access/LeanGoals.lean)|[证明](evidence/access/proofs/) · [结果](certificates/access/result_proof.json) · [复查](reports/access/native_recheck.txt)|
|[prepare](reports/prepare/plan.md)|slice|TlbRequestPrepare|[模型](model/prepare/Model.lean) · [自定义目标](evidence/prepare/LeanGoals.lean)|[证明](evidence/prepare/proofs/) · [结果](certificates/prepare/result_proof.json) · [复查](reports/prepare/native_recheck.txt)|

### 原反例与复验的对应关系

|检查组|性质|原反例见证|复核条目|
|---|---|---|---|
|fence|[p0_goal_global](certificates/fence/result_proof.json)|[Lean](evidence/fence/proofs/proof_goal_global.lean)|[N09 基线复现](#n09)|

## 复查

在本目录校验文件。在仓库根目录可以用 `python3 recheck_mmu.py --example tlb full` 复查默认组的原生结果。

```bash
sha256sum --quiet -c SHA256SUMS
```
