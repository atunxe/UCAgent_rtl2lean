# BitmapCache · 源码对照与修复复验

**冲刷与回填同拍的旧命中由 1 次降至 0 次。MBIST 写入仍改变活跃行，退出协议待确认。**

待处理 1 项，修复或判据处置 0 项，关联观察 0 项。整模签核仍为 `blocked`。

沿用工程 · 原建模模型未确认，初始规格锁 1.5.0。工作流 1.5.0，原生工具 0.1.0+4b138ea。

[复验结论 JSON](reports/final_review.json) · [断言及证明](reports/assertions.csv) · [全部性质](reports/properties.csv) · [规格检查项](reports/module_report_zh.md) · [包索引](bundle.json)

## 源码和回放

[发布 RTL](sources/rtl/BitmapCache.sv) · [BitmapCheck.scala](sources/scala/BitmapCheck.scala) · [许可证](sources/LICENSE-MulanPSL2.txt)

[候选修改](sources/changes/)按实验分开保存。各项结论只适用于对应的输入、监视器和修改范围。

[测试台](sources/replay/test/run.py) · [输入与替换文件](sources/replay/src/) · [逐拍记录](reports/replay/) · [回放比对](reports/replay_comparison.csv)

在本组件目录执行。部分反例测试预期会触发断言，复现记录仍需按下列判据解读。

```bash
python3 sources/replay/test/run.py "$(mktemp -d)"
```

### A04

**BitmapCache / MBIST · 候选仍复现**

两版均在 t150 读到 0x88，MBIST 写入后 t161 同一活跃行命中 0x34。 BitmapCheck.scala 418–421 行接入 MBIST。阵列被测试写入后原行仍有效，是否允许直接返回功能模式取决于恢复协议。 明确测试模式是否要求破坏性写入后的失效、恢复或重建，增加退出流程检查。

RTL [BitmapCache:794](sources/rtl/BitmapCache.sv#L794) MbistBitmapCache · Scala BitmapCheck.scala

[记录 1](reports/replay/bitmapcache/original/trace.txt) · [记录 2](reports/replay/bitmapcache/candidate/trace.txt) · [记录 3](reports/bitmap_refill.txt)

## 锁定模型与证明

发布版原生结果为 8 条已证、0 条反例、0 条未决、0 条覆盖见证和 0 条假设。候选回放没有改写这些证明。默认入口为 `control`，其余检查组按名称单独保存。

|检查组|范围|顶层|模型与目标|证明及结果|
|---|---|---|---|---|
|[control](reports/control/plan.md)|slice|Control|[模型](model/Model.lean) · [自定义目标](evidence/LeanGoals.lean)|[证明](evidence/proofs/) · [结果](certificates/control/result_proof.json) · [复查](reports/control/native_recheck.txt)|

## 复查

在本目录校验文件。在仓库根目录可以用 `python3 recheck_mmu.py --example bitmapcache control` 复查默认组的原生结果。

```bash
sha256sum --quiet -c SHA256SUMS
```
