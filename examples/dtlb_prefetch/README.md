# TLB_3 · 源码对照与修复复验

**修正 VS 与 G 阶段属性选择顺序后，局部 SAT 检查通过。原规格与 Lean 检查器仍需同步重锁。**

待处理 0 项，修复或判据处置 1 项，关联观察 0 项。整模签核仍为 `blocked`。

沿用工程 · 原建模模型未确认，初始规格锁 1.4.0。工作流 1.5.0，原生工具 0.1.0+4b138ea。

[复验结论 JSON](reports/final_review.json) · [断言及证明](reports/assertions.csv) · [全部性质](reports/properties.csv) · [规格检查项](reports/module_report_zh.md) · [包索引](bundle.json)

## 源码和回放

[发布 RTL](sources/rtl/TLB_3.sv) · [TLB.scala](sources/scala/TLB.scala) · [许可证](sources/LICENSE-MulanPSL2.txt)

[候选修改](sources/changes/)按实验分开保存。各项结论只适用于对应的输入、监视器和修改范围。

[测试台](sources/replay/test/run.py) · [输入与替换文件](sources/replay/src/) · [逐拍记录](reports/replay/) · [回放比对](reports/replay_comparison.csv)

[专项测试台](sources/focused/test.sv) · [专项复跑结果](reports/focused.txt)

在本组件目录执行。部分反例测试预期会触发断言，复现记录仍需按下列判据解读。

```bash
python3 sources/replay/test/run.py "$(mktemp -d)"
bash sources/focused/run.sh
```

### C02

**CK-PBMT · 参考模型已有修正**

VS 优先的选择逻辑通过局部 SAT 检查。原锁和旧规格仍可报错，等待重锁。

[记录 1](reports/focused.txt)

## 锁定模型与证明

发布版原生结果为 4 条已证、1 条反例、0 条未决、6 条覆盖见证和 0 条假设。候选回放没有改写这些证明。默认入口为 `ports`，其余检查组按名称单独保存。

|检查组|范围|顶层|模型与目标|证明及结果|
|---|---|---|---|---|
|[ports](reports/ports/plan.md)|cone|PortCheck|[模型](model/Model.lean) · [目标索引](evidence/LeanGoals.lean)|[证明](evidence/proofs/) · [结果](certificates/ports/result_proof.json) · [复查](reports/ports/native_recheck.txt)|
|[access](reports/access/plan.md)|slice|AccessCheck|[模型](model/access/Model.lean) · [目标索引](evidence/access/LeanGoals.lean)|[证明](evidence/access/proofs/) · [结果](certificates/access/result_proof.json) · [复查](reports/access/native_recheck.txt)|
|[reach](reports/reach/plan.md)|slice|Reach|[模型](model/reach/Model.lean) · [目标索引](evidence/reach/LeanGoals.lean)|[证明](evidence/reach/proofs/) · [结果](certificates/reach/result_proof.json) · [复查](reports/reach/native_recheck.txt)|

### 原反例与复验的对应关系

|检查组|性质|原反例见证|复核条目|
|---|---|---|---|
|access|[p1_goal_pbmt](certificates/access/result_proof.json)|[Lean](evidence/access/proofs/proof_pbmt.lean)|[C02 参考模型已有修正](#c02)|

## 复查

在本目录校验文件。在仓库根目录可以用 `python3 recheck_mmu.py --example dtlb_prefetch ports` 复查默认组的原生结果。

```bash
sha256sum --quiet -c SHA256SUMS
```
