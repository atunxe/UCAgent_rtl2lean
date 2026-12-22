# PTWRepeaterNB · 源码对照与修复复验

**清零拍暂停接收后，三组重试均仅转发一次。短复位四态 X 与旧事务能否重试仍需核实。**

待处理 0 项，修复或判据处置 3 项，关联观察 0 项。整模签核仍为 `blocked`。

沿用工程 · 原建模模型未确认，初始规格锁 1.4.0。工作流 1.5.0，原生工具 0.1.0+4b138ea。

[复验结论 JSON](reports/final_review.json) · [断言及证明](reports/assertions.csv) · [全部性质](reports/properties.csv) · [规格检查项](reports/module_report_zh.md) · [包索引](bundle.json)

## 源码和回放

[发布 RTL](sources/rtl/PTWRepeaterNB.sv) · [Repeater.scala](sources/scala/Repeater.scala) · [许可证](sources/LICENSE-MulanPSL2.txt)

[候选修改](sources/changes/)按实验分开保存。各项结论只适用于对应的输入、监视器和修改范围。

[测试台](sources/replay/test/run.py) · [输入与替换文件](sources/replay/src/) · [逐拍记录](reports/replay/) · [回放比对](reports/replay_comparison.csv)

[专项测试台](sources/focused/test.sv) · [专项复跑结果](reports/focused.txt)

在本组件目录执行。部分反例测试预期会触发断言，复现记录仍需按下列判据解读。

```bash
python3 sources/replay/test/run.py "$(mktemp -d)"
bash sources/focused/run.sh
```

### C16

**CK-REQ-ACCEPT · 候选定向通过**

延迟清零拍不再接受请求，发送方保持后重试成功。

[记录 1](reports/focused.txt)

### C17

**CK-RESP-ACCEPT · 候选定向通过**

清零拍不接受响应，随后重试成功。是否允许旧响应重试仍需明确。

[记录 1](reports/focused.txt)

### C18

**CK-RESET · 候选定向通过**

热复位释放首笔重试成功。短复位四态 X 和取消协议仍待验证。

[记录 1](reports/focused.txt)

## 锁定模型与证明

发布版原生结果为 7 条已证、3 条反例、0 条未决、29 条覆盖见证和 2 条假设。候选回放没有改写这些证明。默认入口为 `core`，其余检查组按名称单独保存。

|检查组|范围|顶层|模型与目标|证明及结果|
|---|---|---|---|---|
|[core](reports/core/plan.md)|full|PTWRepeaterNB|[模型](model/Model.lean) · [自定义目标](evidence/LeanGoals.lean)|[证明](evidence/proofs/) · [结果](certificates/core/result_proof.json) · [复查](reports/core/native_recheck.txt)|
|[api](reports/api/plan.md)|slice|Protocol|[模型](model/api/Model.lean) · [目标索引](evidence/api/LeanGoals.lean)|[证明](evidence/api/proofs/) · [结果](certificates/api/result_proof.json) · [复查](reports/api/native_recheck.txt)|
|[race](reports/race/plan.md)|slice|Race|[模型](model/race/Model.lean) · [目标索引](evidence/race/LeanGoals.lean)|[证明](evidence/race/proofs/) · [结果](certificates/race/result_proof.json) · [复查](reports/race/native_recheck.txt)|

### 原反例与复验的对应关系

|检查组|性质|原反例见证|复核条目|
|---|---|---|---|
|race|[p0_goal_strict_req](certificates/race/result_proof.json)|[Lean](evidence/race/proofs/proof_goal_strict_req.lean)|[C16 候选定向通过](#c16)|
|race|[p1_goal_strict_resp](certificates/race/result_proof.json)|[Lean](evidence/race/proofs/proof_goal_strict_resp.lean)|[C17 候选定向通过](#c17)|
|race|[p2_goal_first](certificates/race/result_proof.json)|[Lean](evidence/race/proofs/proof_goal_first.lean)|[C18 候选定向通过](#c18)|

## 复查

在本目录校验文件。在仓库根目录可以用 `python3 recheck_mmu.py --example ptwrepeater core` 复查默认组的原生结果。

```bash
sha256sum --quiet -c SHA256SUMS
```
