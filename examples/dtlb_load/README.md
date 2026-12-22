# TLB_1 · 源码对照与修复复验

**同键 GPA 请求重复发出，PF 与 GPF 并发的优先级待定。尚未证明下游发生重复遍历。**

待处理 0 项，修复或判据处置 0 项，关联观察 2 项。整模签核仍为 `blocked`。

沿用工程 · 原建模模型未确认，初始规格锁 1.4.0。工作流 1.5.0，原生工具 0.1.0+4b138ea。

[复验结论 JSON](reports/final_review.json) · [断言及证明](reports/assertions.csv) · [全部性质](reports/properties.csv) · [规格检查项](reports/module_report_zh.md) · [包索引](bundle.json)

## 源码和回放

[发布 RTL](sources/rtl/TLB_1.sv) · [TLB.scala](sources/scala/TLB.scala) · [许可证](sources/LICENSE-MulanPSL2.txt)

### S01

**CK-GPA-WAIT · 关联观察**

t426 和 t428 均发出 VPN=0、模式 3 的请求，中间无返回。等待逻辑只阻止异键。尚未证明下游重复遍历。

RTL [TLB_1:1883](sources/rtl/TLB_1.sv#L1883)-1888 · Scala [TLB:397](sources/scala/TLB.scala#L397)-406

[记录 1](reports/related/replay.txt)

### S02

**CK-EXCP · 关联观察**

权限切片强制双故障且无 AF 时只报 PF。规格第 202、409 行口径不同。需确认顶层可达性。

RTL [TlbAccessCheck:72](sources/rtl/TlbAccessCheck.sv#L72)-96 · Scala [TLB:592](sources/scala/TLB.scala#L592),605-607

[记录 1](reports/related/trace.txt)

## 锁定模型与证明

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
