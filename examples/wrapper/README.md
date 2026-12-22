# TlbStorageWrapper · 源码对照与修复复验

**连续写 48 次只覆盖 24 路，空闲复位保留旧命中。子模块修正尚未在此顶层回放。**

待处理 0 项，修复或判据处置 0 项，关联观察 2 项。整模签核仍为 `blocked`。

沿用工程 · 原建模模型未确认，初始规格锁 1.4.0。工作流 1.5.0，原生工具 0.1.0+4b138ea。

[复验结论 JSON](reports/final_review.json) · [断言及证明](reports/assertions.csv) · [全部性质](reports/properties.csv) · [规格检查项](reports/module_report_zh.md) · [包索引](bundle.json)

## 源码和回放

[发布 RTL](sources/rtl/TlbStorageWrapper.sv) · [TLBStorage.scala](sources/scala/TLBStorage.scala) · [许可证](sources/LICENSE-MulanPSL2.txt)

### S03

**CK-REPLACE-PLRU · 关联观察**

替换更新延迟一拍，连续写前六次为 0、0、32、32、16、16。与延迟模型相符，需定义轮转窗口。

RTL [TlbStorageWrapper:355](sources/rtl/TlbStorageWrapper.sv#L355)-426 · Scala [TLBStorage:114](sources/scala/TLBStorage.scala#L114)-119,361-368

[记录 1](reports/related/sim.txt)

### S04

**CK-RESET · 关联观察**

无读复位时保留 hit=1、PPN=0x12345，首读后清除。与 R01 有关，未对 Wrapper 重新编译候选版。

RTL [TLBFA:9970](sources/rtl/TLBFA.sv#L9970),10629 · Scala [TLBStorage:65](sources/scala/TLBStorage.scala#L65)-77

[记录 1](reports/related/sim.txt)

## 锁定模型与证明

发布版原生结果为 12 条已证、0 条反例、0 条未决、0 条覆盖见证和 0 条假设。候选回放没有改写这些证明。默认入口为 `scenarios`，其余检查组按名称单独保存。

|检查组|范围|顶层|模型与目标|证明及结果|
|---|---|---|---|---|
|[scenarios](reports/scenarios/plan.md)|full|TlbStorageWrapper|[模型](model/Model.lean) · [自定义目标](evidence/LeanGoals.lean)|[证明](evidence/proofs/) · [结果](certificates/scenarios/result_proof.json) · [复查](reports/scenarios/native_recheck.txt)|
|[range](reports/range/plan.md)|cone|Selector|[模型](model/range/Model.lean) · [自定义目标](evidence/range/LeanGoals.lean)|[证明](evidence/range/proofs/) · [结果](certificates/range/result_proof.json) · [复查](reports/range/native_recheck.txt)|

## 复查

在本目录校验文件。在仓库根目录可以用 `python3 recheck_mmu.py --example wrapper scenarios` 复查默认组的原生结果。

```bash
sha256sum --quiet -c SHA256SUMS
```
