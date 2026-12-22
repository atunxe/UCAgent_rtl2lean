# HPTW · 源码对照与修复复验

**PMP 地址不一致由 24/32 降至 0/32。背压期间 mask 拉高时，请求仍被撤销。**

待处理 1 项，修复或判据处置 1 项，关联观察 0 项。整模签核仍为 `blocked`。

GPT 新建 · openai/gpt-6.3-astra，运行 20261221-194438-29neofac。工作流 1.5.0，原生工具 0.1.0+4b138ea。

[复验结论 JSON](reports/final_review.json) · [断言及证明](reports/assertions.csv) · [全部性质](reports/properties.csv) · [规格检查项](reports/module_report_zh.md) · [包索引](bundle.json)

## 源码和回放

[发布 RTL](sources/rtl/HPTW.sv) · [L2TLB.scala](sources/scala/L2TLB.scala) · [PageTableWalker.scala](sources/scala/PageTableWalker.scala) · [许可证](sources/LICENSE-MulanPSL2.txt)

[候选修改](sources/changes/)按实验分开保存。各项结论只适用于对应的输入、监视器和修改范围。

[复位专项记录](reports/reset.txt)显示两个版本各跑 8 个种子，候选消除了 pending 场景的错误 GAF。与地址专项和背压场景分开判断。

[测试台](sources/replay/test/run.py) · [输入与替换文件](sources/replay/src/) · [逐拍记录](reports/replay/) · [回放比对](reports/replay_comparison.csv)

[专项测试台](sources/focused/test.sv) · [专项复跑结果](reports/focused.txt)

在本组件目录执行。部分反例测试预期会触发断言，复现记录仍需按下列判据解读。

```bash
python3 sources/replay/test/run.py "$(mktemp -d)"
bash sources/focused/run.sh
```

### N03

**CK-MEM-HS · 候选仍复现**

t4 valid=1、ready=0，t5 mask=1 时 valid 降至 0，仍未握手。两版均复现，无冲刷。 请求有效信号直接受 mask 门控。父级从对应 ID 的 waiting_resp 取值，需检查独立激励能否在集成环境出现。 验证同 ID 在未握手时能否新置 mask。若允许撤销，证明解除后只重试一次。

RTL [HPTW:222](sources/rtl/HPTW.sv#L222)-223,456 · Scala [PageTableWalker:1527](sources/scala/PageTableWalker.scala#L1527) [L2TLB:510](sources/scala/L2TLB.scala#L510)-512,551-554,878-881

[记录 1](reports/replay/hptw/rtl/p0_goal_hold.txt) · [记录 2](reports/replay/hptw/candidate/p0_goal_hold.txt)

### X01

**CK-PMP-FAULT · 候选定向通过**

允许路径地址不符由 24/32 降至 0/32。

[记录 1](reports/focused.txt)

## 锁定模型与证明

发布版原生结果为 15 条已证、2 条反例、0 条未决、3 条覆盖见证和 0 条假设。候选回放没有改写这些证明。默认入口为 `original`，其余检查组按名称单独保存。

|检查组|范围|顶层|模型与目标|证明及结果|
|---|---|---|---|---|
|[original](reports/original/plan.md)|full|HPTW|[模型](model/Model.lean) · [自定义目标](evidence/LeanGoals.lean)|[证明](evidence/proofs/) · [结果](certificates/original/result_proof.json) · [复查](reports/original/native_recheck.txt)|
|[stall](reports/stall/plan.md)|slice|Stall|[模型](model/stall/Model.lean) · [目标索引](evidence/stall/LeanGoals.lean)|[证明](evidence/stall/proofs/) · [结果](certificates/stall/result_proof.json) · [复查](reports/stall/native_recheck.txt)|
|[timing](reports/timing/plan.md)|slice|Observe|[模型](model/timing/Model.lean) · [目标索引](evidence/timing/LeanGoals.lean)|[证明](evidence/timing/proofs/) · [结果](certificates/timing/result_proof.json) · [复查](reports/timing/native_recheck.txt)|

### 原反例与复验的对应关系

|检查组|性质|原反例见证|复核条目|
|---|---|---|---|
|stall|[p0_goal_hold](certificates/stall/result_proof.json)|[Lean](evidence/stall/proofs/aligned_hold.lean)|[N03 候选仍复现](#n03)|
|timing|[p0_goal_pmp_address](certificates/timing/result_proof.json)|[Lean](evidence/timing/proofs/proof_pmp_address.lean)|[X01 候选定向通过](#x01)|

## 复查

在本目录校验文件。在仓库根目录可以用 `python3 recheck_mmu.py --example hptw original` 复查默认组的原生结果。

```bash
sha256sum --quiet -c SHA256SUMS
```
