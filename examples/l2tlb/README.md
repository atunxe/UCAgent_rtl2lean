# L2TLB · 源码对照与修复复验

**候选组合中仍出现等待期间响应标签变化，阻塞事件 10 仍为零。WFI 撤销请求的保持要求待确认。**

待处理 2 项，修复或判据处置 0 项，关联观察 1 项。整模签核仍为 `blocked`。

GPT 新建 · openai/gpt-6.3-astra，运行 20261221-194438-29neofac。工作流 1.5.0，原生工具 0.1.0+4b138ea。

[复验结论 JSON](reports/final_review.json) · [断言及证明](reports/assertions.csv) · [全部性质](reports/properties.csv) · [规格检查项](reports/module_report_zh.md) · [包索引](bundle.json)

## 源码和回放

[发布 RTL](sources/rtl/L2TLB.sv) · [L2TLB.scala](sources/scala/L2TLB.scala) · [PageTableCache.scala](sources/scala/PageTableCache.scala) · [许可证](sources/LICENSE-MulanPSL2.txt)

[候选修改](sources/changes/)按实验分开保存。各项结论只适用于对应的输入、监视器和修改范围。

`gate` 检查 WFI 与请求保持，`drain` 检查冲刷后旧响应的处理。两者都使用局部模型。回放的候选组合替换了 HPTW、LLPTW、PtwCache、BitmapCache，未修改 L2TLB 的仲裁逻辑。

[测试台](sources/replay/test/run.py) · [输入与替换文件](sources/replay/src/) · [逐拍记录](reports/replay/) · [回放比对](reports/replay_comparison.csv)

在本组件目录执行。部分反例测试预期会触发断言，复现记录仍需按下列判据解读。

```bash
python3 sources/replay/test/run.py "$(mktemp -d)"
```

### A05

**L2TLB / 响应 · 候选仍复现**

两版 147 拍均与原轨迹一致。t116→117 无冲刷且 ready=0，tag 从 0x246A 变成 0x2468。t127、128 两笔都被接收。 L2TLB.sv 19762 行及响应仲裁器的输出在等待期间重选。轨迹中两笔请求最后都被接收。 按接口稳定性要求决定是否锁定响应源，保留两笔均消费的对照。

RTL [L2TLB:19762](sources/rtl/L2TLB.sv#L19762) Arbiter1_L2TLBImp_Anon · Scala L2TLB.scala

[记录 1](reports/replay/l2tlb/original/trace.csv) · [记录 2](reports/replay/l2tlb/candidate/trace.csv)

### A06

**L2TLB / 事件 10 · 候选仍复现**

两版 t4–146 的事件 10 均为 0。上游 valid 已包含 ready，计数条件又要求同一 ready 为 0，计数条件恒假。 L2TLB.scala 382 行用 fire 驱动请求有效，PageTableCache.scala 1433 行再次与非 ready 相与，阻塞条件无法成立。 若目标是统计阻塞，在 ready 门控前取有效意图，增加能触发计数的正向测试。

RTL [L2TLB:12413](sources/rtl/L2TLB.sv#L12413)–12415 [PtwCache:35821](sources/rtl/PtwCache.sv#L35821),44430 · Scala L2TLB.scala \| PageTableCache.scala

[记录 1](reports/replay/l2tlb/original/trace.csv) · [记录 2](reports/replay/l2tlb/candidate/trace.csv)

### S05

**CK-MEM-REQ-FORMAT · 关联观察**

已覆盖组件的补充见证。run1 在 t21–23 撤销，t26 握手。与原 A08 为同类门控问题，保留独立 CK，不重复计入增量。

RTL [L2TLB:19758](sources/rtl/L2TLB.sv#L19758) · Scala [L2TLB:501](sources/scala/L2TLB.scala#L501)-504,526,565

[记录 1](reports/related/run1.txt)

## 锁定模型与证明

发布版原生结果为 3 条已证、1 条反例、0 条未决、4 条覆盖见证和 0 条假设。候选回放没有改写这些证明。默认入口为 `gate`，其余检查组按名称单独保存。

|检查组|范围|顶层|模型与目标|证明及结果|
|---|---|---|---|---|
|[gate](reports/gate/plan.md)|slice|Gate|[模型](model/Model.lean) · [目标索引](evidence/LeanGoals.lean)|[证明](evidence/proofs/) · [结果](certificates/gate/result_proof.json) · [复查](reports/gate/native_recheck.txt)|
|[drain](reports/drain/plan.md)|slice|Drain|[模型](model/drain/Model.lean) · [目标索引](evidence/drain/LeanGoals.lean)|[证明](evidence/drain/proofs/) · [结果](certificates/drain/result_proof.json) · [复查](reports/drain/native_recheck.txt)|

### 原反例与复验的对应关系

|检查组|性质|原反例见证|复核条目|
|---|---|---|---|
|gate|[p1_goal_hold](certificates/gate/result_proof.json)|[Lean](evidence/proofs/proof_hold.lean)|[S05 关联观察](#s05)|

## 复查

在本目录校验文件。在仓库根目录可以用 `python3 recheck_mmu.py --example l2tlb gate` 复查默认组的原生结果。

```bash
sha256sum --quiet -c SHA256SUMS
```
