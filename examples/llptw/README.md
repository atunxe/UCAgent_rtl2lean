# LLPTW · 源码对照与修复复验

**增加 SYNTHESIS 后时钟预检通过。候选仲裁依次发出 VPN 9 和 a，输出保持、冲刷及位图配置仍待处理。**

待处理 3 项，修复或判据处置 1 项，关联观察 0 项。整模签核仍为 `blocked`。

沿用工程 · 原建模模型未确认，初始规格锁 1.4.0。工作流 1.5.0，原生工具 0.1.0+4b138ea。

[复验结论 JSON](reports/final_review.json) · [断言及证明](reports/assertions.csv) · [全部性质](reports/properties.csv) · [规格检查项](reports/module_report_zh.md) · [包索引](bundle.json)

## 源码和回放

[发布 RTL](sources/rtl/LLPTW.sv) · [PageTableWalker.scala](sources/scala/PageTableWalker.scala) · [许可证](sources/LICENSE-MulanPSL2.txt)

[候选修改](sources/changes/)按实验分开保存。各项结论只适用于对应的输入、监视器和修改范围。

原 1.4.0 锁受仿真初始化影响，时钟预检报错。复验配置添加 `SYNTHESIS` 并重锁为 1.5.0，预检通过，8 条反例性质保留。缓存仲裁的候选改动另由定向回放检查。

[测试台](sources/replay/test/run.py) · [输入与替换文件](sources/replay/src/) · [逐拍记录](reports/replay/) · [回放比对](reports/replay_comparison.csv)

在本组件目录执行。部分反例测试预期会触发断言，复现记录仍需按下列判据解读。

```bash
python3 sources/replay/test/run.py "$(mktemp -d)"
```

### C06

**CK-OUT-HANDSHAKE · 候选仍复现**

两版在 t7→8 均处于背压，输出 ID 从 1 到 0，VPN 从 0x10 到 0x8，AF 从 1 到 0。 PageTableWalker.scala 1226–1239 行实时按 mem_ptr 读取结果。多槽缓存通知补丁没有锁定该结果端口。 单独检查结果输出的载荷保持、消费顺序，以及同一结果能否被重复消费。

RTL [LLPTW:732](sources/rtl/LLPTW.sv#L732),4427 · Scala PageTableWalker.scala

[记录 1](reports/replay/llptw/original/trace.txt) · [记录 2](reports/replay/llptw/candidate/trace.txt)

### C07

**CK-RECOVERY · 候选仍复现**

候选版 t43 冲刷当拍结果和 cache 的 valid 均为 1，两路 ready 都是 0。t44 已清空。 PageTableWalker.scala 1220–1227、1288–1289 行在冲刷时更新状态，结果和缓存输出仍可反映沿前状态。 原同拍撤销要求仍冲突。补测 ready=1，并跟踪下游是否采纳旧事务。

RTL [LLPTW:4427](sources/rtl/LLPTW.sv#L4427),4482 · Scala PageTableWalker.scala

[记录 1](reports/replay/llptw/original/trace.txt) · [记录 2](reports/replay/llptw/candidate/trace.txt)

### C08

**CK-BITMAP-CFG · 候选仍复现**

t30 CMODE 改变使 bitmap_enable=0，在途请求仍有效。测试台 t31 拉高 ready，完成握手。 PageTableWalker.scala 1293 行位图请求由仲裁结果和冲刷门控，未直接按当前 CMODE 再次过滤在途项。 确定动态禁用时在途请求应排空还是撤销，分别验证存量和新请求。

RTL [LLPTW:4489](sources/rtl/LLPTW.sv#L4489) · Scala PageTableWalker.scala

[记录 1](reports/replay/llptw/original/trace.txt) · [记录 2](reports/replay/llptw/candidate/trace.txt)

### C09

**CK-CACHE · 候选定向通过**

多槽不再合并为错误 VPN，顺序发出 9 和 a。

[记录 1](reports/related/llptw-summary.txt)

## 锁定模型与证明

发布版原生结果为 11 条已证、8 条反例、0 条未决、6 条覆盖见证和 0 条假设。候选回放没有改写这些证明。默认入口为 `dispatch`，其余检查组按名称单独保存。

|检查组|范围|顶层|模型与目标|证明及结果|
|---|---|---|---|---|
|[dispatch](reports/dispatch/plan.md)|slice|Slice|[模型](model/Model.lean) · [目标索引](evidence/LeanGoals.lean)|[证明](evidence/proofs/) · [结果](certificates/dispatch/result_proof.json) · [复查](reports/dispatch/native_recheck.txt)|
|[slots](reports/slots/plan.md)|slice|Slice|[模型](model/slots/Model.lean) · [目标索引](evidence/slots/LeanGoals.lean)|[证明](evidence/slots/proofs/) · [结果](certificates/slots/result_proof.json) · [复查](reports/slots/native_recheck.txt)|
|[fault](reports/fault/plan.md)|slice|Slice|[模型](model/fault/Model.lean) · [目标索引](evidence/fault/LeanGoals.lean)|[证明](evidence/fault/proofs/) · [结果](certificates/fault/result_proof.json) · [复查](reports/fault/native_recheck.txt)|
|[config](reports/config/plan.md)|slice|Slice|[模型](model/config/Model.lean) · [目标索引](evidence/config/LeanGoals.lean)|[证明](evidence/config/proofs/) · [结果](certificates/config/result_proof.json) · [复查](reports/config/native_recheck.txt)|
|[merge](reports/merge/plan.md)|slice|Slice|[模型](model/merge/Model.lean) · [目标索引](evidence/merge/LeanGoals.lean)|[证明](evidence/merge/proofs/) · [结果](certificates/merge/result_proof.json) · [复查](reports/merge/native_recheck.txt)|
|[result](reports/result/plan.md)|slice|Slice|[模型](model/result/Model.lean) · [目标索引](evidence/result/LeanGoals.lean)|[证明](evidence/result/proofs/) · [结果](certificates/result/result_proof.json) · [复查](reports/result/native_recheck.txt)|
|[events](reports/events/plan.md)|slice|Slice|[模型](model/events/Model.lean) · [目标索引](evidence/events/LeanGoals.lean)|[证明](evidence/events/proofs/) · [结果](certificates/events/result_proof.json) · [复查](reports/events/native_recheck.txt)|
|[conflict](reports/conflict/plan.md)|slice|Slice|[模型](model/conflict/Model.lean) · [目标索引](evidence/conflict/LeanGoals.lean)|[证明](evidence/conflict/proofs/) · [结果](certificates/conflict/result_proof.json) · [复查](reports/conflict/native_recheck.txt)|
|[observed](reports/observed/plan.md)|slice|Slice|[模型](model/observed/Model.lean) · [目标索引](evidence/observed/LeanGoals.lean)|[证明](evidence/observed/proofs/) · [结果](certificates/observed/result_proof.json) · [复查](reports/observed/native_recheck.txt)|

### 原反例与复验的对应关系

|检查组|性质|原反例见证|复核条目|
|---|---|---|---|
|conflict|[p0_goal_stable_id](certificates/conflict/result_proof.json)|[Lean](evidence/conflict/proofs/proof_p0_goal_stable_id.lean)|[C06 候选仍复现](#c06)|
|conflict|[p1_goal_stable_cache](certificates/conflict/result_proof.json)|[Lean](evidence/conflict/proofs/proof_p1_goal_stable_cache.lean)|[C09 候选定向通过](#c09)|
|conflict|[p2_goal_immediate](certificates/conflict/result_proof.json)|[Lean](evidence/conflict/proofs/proof_p2_goal_immediate.lean)|[C07 候选仍复现](#c07)|
|conflict|[p3_goal_live](certificates/conflict/result_proof.json)|[Lean](evidence/conflict/proofs/proof_p3_goal_live.lean)|[C08 候选仍复现](#c08)|
|observed|[p0_goal_stable_id](certificates/observed/result_proof.json)|[Lean](evidence/observed/proofs/proof_p0_goal_stable_id.lean)|[C06 候选仍复现](#c06)|
|observed|[p1_goal_stable_cache](certificates/observed/result_proof.json)|[Lean](evidence/observed/proofs/proof_p1_goal_stable_cache.lean)|[C09 候选定向通过](#c09)|
|observed|[p2_goal_immediate](certificates/observed/result_proof.json)|[Lean](evidence/observed/proofs/proof_p2_goal_immediate.lean)|[C07 候选仍复现](#c07)|
|observed|[p3_goal_live](certificates/observed/result_proof.json)|[Lean](evidence/observed/proofs/proof_p3_goal_live.lean)|[C08 候选仍复现](#c08)|

## 复查

在本目录校验文件。在仓库根目录可以用 `python3 recheck_mmu.py --example llptw dispatch` 复查默认组的原生结果。

```bash
sha256sum --quiet -c SHA256SUMS
```
