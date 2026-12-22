# L2TLBWrapper · 源码对照与修复复验

**预取子模块重复发送见证已消失。父级 WFI 撤销与 BIST 无效编号应答仍复现。**

待处理 2 项，修复或判据处置 1 项，关联观察 0 项。整模签核仍为 `blocked`。

GPT 新建 · openai/gpt-6.3-astra，运行 20261221-194438-29neofac。工作流 1.5.0，原生工具 0.1.0+4b138ea。

[复验结论 JSON](reports/final_review.json) · [断言及证明](reports/assertions.csv) · [全部性质](reports/properties.csv) · [规格检查项](reports/module_report_zh.md) · [包索引](bundle.json)

## 源码和回放

[发布 RTL](sources/rtl/L2TLBWrapper.sv) · [L2TLB.scala](sources/scala/L2TLB.scala) · [L2TlbPrefetch.scala](sources/scala/L2TlbPrefetch.scala) · [许可证](sources/LICENSE-MulanPSL2.txt)

[候选修改](sources/changes/)按实验分开保存。各项结论只适用于对应的输入、监视器和修改范围。

建模外层进程遇到目录权限错误。保留下来的 audit.lock.json 经独立复验得到 2 条反例。两条 wrapper_a 轨迹均解析到 0 个样本，退出码 3，不能用于判定通过。X06 单独修改预取子模块，父级回放使用另一组替换文件。

[测试台](sources/replay/test/run.py) · [输入与替换文件](sources/replay/src/) · [逐拍记录](reports/replay/) · [回放比对](reports/replay_comparison.csv)

[专项测试台](sources/focused/test.sv) · [专项复跑结果](reports/focused.txt)

在本组件目录执行。部分反例测试预期会触发断言，复现记录仍需按下列判据解读。

```bash
python3 sources/replay/test/run.py "$(mktemp -d)"
bash sources/focused/run.sh
```

### A08

**L2TLBWrapper / WFI · 候选仍复现**

两版 t38 请求仍有效，t39 延迟 WFI 生效，ready=0、flush=0 时 A.valid 降为 0，触发严格保持断言。 L2TLB.scala 501、526、565 行将延迟 WFI 同时用于门控仲裁 ready 和出口 valid。另见 S05 的独立门控见证。 规定 WFI 前已有请求的保持与撤销边界，检查恢复后的进度和重复发送。

RTL L2TLBWrapper [L2TLB:3079](sources/rtl/L2TLB.sv#L3079)–3080,19758 · Scala L2TLB.scala

[记录 1](reports/replay/wrapper/original/strict.txt) · [记录 2](reports/replay/wrapper/candidate/strict.txt) · [记录 3](reports/replay/wrapper/original/withdraw.txt) · [记录 4](reports/replay/wrapper/candidate/withdraw.txt)

### A07

**L2TLBWrapper / BIST · 候选仍复现**

无效阵列编号为 0 时，三个通道分别请求，原版和候选版均在 t13 出现对应 ack，触发严格断言。该轨迹只能确认通道应答。 三个 Mbist 管线的 ack 是通道级观测值，需另核对宏选择和写使能。原用例仅观察到通道应答。 确认 ack 表示通道接收还是选中宏应答，单独验证未选中宏写使能。

RTL L2TLBWrapper [MbistBitmapCache:199](sources/rtl/MbistBitmapCache.sv#L199) [MbistPipePtwL0:375](sources/rtl/MbistPipePtwL0.sv#L375) [MbistPipePtwL1:167](sources/rtl/MbistPipePtwL1.sv#L167) · Scala L2TLB.scala

[记录 1](reports/replay/wrapper/original/invalid0.txt) · [记录 2](reports/replay/wrapper/candidate/invalid0.txt) · [记录 3](reports/replay/wrapper/original/invalid1.txt) · [记录 4](reports/replay/wrapper/candidate/invalid1.txt) · [记录 5](reports/replay/wrapper/original/invalid2.txt) · [记录 6](reports/replay/wrapper/candidate/invalid2.txt)

### X06

**CK-PREFETCH-HISTORY · 子模块候选通过**

相同下一行重复发送由 8/8 降至 0/8。仍需父级连续输入验证。

[记录 1](reports/focused.txt)

## 锁定模型与证明

发布版原生结果为 5 条已证、2 条反例、0 条未决、3 条覆盖见证和 0 条假设。候选回放没有改写这些证明。默认入口为 `control`，其余检查组按名称单独保存。

|检查组|范围|顶层|模型与目标|证明及结果|
|---|---|---|---|---|
|[control](reports/control/plan.md)|slice|Control|[模型](model/Model.lean) · [目标索引](evidence/LeanGoals.lean)|[证明](evidence/proofs/) · [结果](certificates/control/result_proof.json) · [复查](reports/control/native_recheck.txt)|
|[pipeline](reports/pipeline/plan.md)|slice|Pipeline|[模型](model/pipeline/Model.lean) · [自定义目标](evidence/pipeline/LeanGoals.lean)|[证明](evidence/pipeline/proofs/) · [结果](certificates/pipeline/result_proof.json) · [复查](reports/pipeline/native_recheck.txt)|
|[prefetch](reports/prefetch/plan.md)|slice|Prefetch|[模型](model/prefetch/Model.lean) · [目标索引](evidence/prefetch/LeanGoals.lean)|[证明](evidence/prefetch/proofs/) · [结果](certificates/prefetch/result_proof.json) · [复查](reports/prefetch/native_recheck.txt)|

### 原反例与复验的对应关系

|检查组|性质|原反例见证|复核条目|
|---|---|---|---|
|control|[p4_goal_hold](certificates/control/result_proof.json)|[Lean](evidence/proofs/proof_hold.lean)|[A08 候选仍复现](#a08)|
|prefetch|[p0_goal_unique](certificates/prefetch/result_proof.json)|[Lean](evidence/prefetch/proofs/proof_unique.lean)|[X06 子模块候选通过](#x06)|

## 复查

在本目录校验文件。在仓库根目录可以用 `python3 recheck_mmu.py --example l2tlbwrapper control` 复查默认组的原生结果。

```bash
sha256sum --quiet -c SHA256SUMS
```
