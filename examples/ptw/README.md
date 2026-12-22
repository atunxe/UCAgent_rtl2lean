# PTW · 源码复核后保留的断言

**21 条 open，4 条反例。** 整模签核仍为 `blocked`。

GPT 新建 · openai/gpt-6.3-astra，运行 20261221-194438-29neofac。工作流 1.5.0，原生工具 0.1.0+4b138ea。

[本组件剩余断言](reports/assertions.csv) · [源码检查方法](../source_check/README.md) · [原锁全部性质](reports/properties.csv) · [历史复核记录](reports/final_review.json) · [包索引](bundle.json)

|检查组|未决断言|本次结果|
|---|---|---|
|transactions|[p1_goal_owner](sources/monitors/transactions/check_packed_walk.sv#L478)|模块触发，上层可达性待查，12 拍|
|transactions|[p3_goal_entries](sources/monitors/transactions/check_packed_walk.sv#L482)|有界内未发现违反，5 拍|
|transactions|[p5_goal_guest](sources/monitors/transactions/check_packed_walk.sv#L486)|模块触发，上层可达性待查，12 拍|
|transactions|[p6_goal_lower](sources/monitors/transactions/check_packed_walk.sv#L488)|模块触发，上层可达性待查，12 拍|
|transactions|[p7_goal_bitmap](sources/monitors/transactions/check_packed_walk.sv#L490)|模块触发，上层可达性待查，12 拍|
|transactions|[p8_goal_denied](sources/monitors/transactions/check_packed_walk.sv#L492)|模块触发，上层可达性待查，12 拍|
|transactions|[p10_goal_recover](sources/monitors/transactions/check_packed_walk.sv#L496)|有界内未发现违反，12 拍|
|directed|[p1_goal_owner](sources/monitors/directed/check_directed.sv#L463)|模块触发，上层可达性待查，12 拍|
|directed|[p3_goal_entries](sources/monitors/directed/check_directed.sv#L467)|有界内未发现违反，8 拍|
|directed|[p5_goal_guest](sources/monitors/directed/check_directed.sv#L471)|模块触发，上层可达性待查，12 拍|
|directed|[p6_goal_lower](sources/monitors/directed/check_directed.sv#L473)|模块触发，上层可达性待查，12 拍|
|directed|[p7_goal_bitmap](sources/monitors/directed/check_directed.sv#L475)|模块触发，上层可达性待查，12 拍|
|directed|[p8_goal_denied](sources/monitors/directed/check_directed.sv#L477)|模块触发，上层可达性待查，12 拍|
|directed|[p10_goal_recover](sources/monitors/directed/check_directed.sv#L481)|有界内未发现违反，12 拍|
|control|[p0_goal_owner](sources/monitors/control/check_packed.sv#L473)|模块触发，上层可达性待查，12 拍|
|control|[p2_goal_entries](sources/monitors/control/check_packed.sv#L477)|有界内未发现违反，8 拍|
|control|[p4_goal_guest](sources/monitors/control/check_packed.sv#L481)|模块触发，上层可达性待查，12 拍|
|control|[p6_goal_lower](sources/monitors/control/check_packed.sv#L485)|模块触发，上层可达性待查，12 拍|
|control|[p8_goal_bitmap](sources/monitors/control/check_packed.sv#L489)|模块触发，上层可达性待查，12 拍|
|control|[p10_goal_denied](sources/monitors/control/check_packed.sv#L493)|模块触发，上层可达性待查，12 拍|
|control|[p12_goal_recover](sources/monitors/control/check_packed.sv#L497)|有界内未发现违反，12 拍|

## 源码和回放

[发布 RTL](sources/rtl/PTW.sv) · [L2TLB.scala](sources/scala/L2TLB.scala) · [PageTableWalker.scala](sources/scala/PageTableWalker.scala) · [许可证](sources/LICENSE-MulanPSL2.txt)

[候选修改](sources/changes/)按实验分开保存。各项结论只适用于对应的输入、监视器和修改范围。

[测试台](sources/replay/test/run.py) · [输入与替换文件](sources/replay/src/) · [逐拍记录](reports/replay/) · [回放比对](reports/replay_comparison.csv)

在本组件目录执行。部分反例测试预期会触发断言，复现记录仍需按下列判据解读。

```bash
python3 sources/replay/test/run.py "$(mktemp -d)"
```

### N04

**CK-S1-WALK · 候选仍复现**

t5 有效返回 0xc3，t6 无效拍改为 0x400000c3，响应 PPN 高段变为 0x20000。保持原数据时为 0。两版相同。 普通路径组合读取返回总线。父级按来源保存 PTE，需确认到消费前能否被覆盖。 证明父级数据寿命，或在 PTW 内保存有效返回，再以同一自由输入序列复验。

RTL [PTW:497](sources/rtl/PTW.sv#L497)-503,1632-1635 · Scala [PageTableWalker:141](sources/scala/PageTableWalker.scala#L141)-142,266-268 [L2TLB:589](sources/scala/L2TLB.scala#L589)-595,649-651

[记录 1](reports/replay/ptw/rtl/p4_goal_leaf.txt) · [记录 2](reports/replay/ptw/candidate/p4_goal_leaf.txt) · [记录 3](reports/replay/ptw/rtl/p4_goal_leaf_hold_data.txt) · [记录 4](reports/replay/ptw/candidate/p4_goal_leaf_hold_data.txt) · [记录 5](reports/pte_control.txt)

### N05

**CK-RESP-RESULT · 候选仍复现**

t6→7 响应一直有效、ready=0。内存无效拍数据从 0xc3 换为 0xcb，X 位由 0 变 1。保持数据时 X 始终为 0。两版相同。 执行权限来自实时 PTE 的 bit 3。与 N04 共享数据寿命问题，本项针对背压期间载荷稳定。 检查所有权限位和故障字段在等待期间的稳定性，并确认同源下一笔响应是否能覆盖。

RTL [PTW:509](sources/rtl/PTW.sv#L509)-510,1622-1625 · Scala [PageTableWalker:141](sources/scala/PageTableWalker.scala#L141)-142,266-268 [L2TLB:589](sources/scala/L2TLB.scala#L589)-595,649-651

[记录 1](reports/replay/ptw/rtl/p9_goal_hold.txt) · [记录 2](reports/replay/ptw/candidate/p9_goal_hold.txt) · [记录 3](reports/replay/ptw/rtl/p9_goal_hold_hold_data.txt) · [记录 4](reports/replay/ptw/candidate/p9_goal_hold_hold_data.txt) · [记录 5](reports/pte_control.txt)

## 原锁模型与证明归档

发布版原生结果为 3 条已证、6 条反例、21 条未决、31 条覆盖见证和 2 条假设。候选回放没有改写这些证明。默认入口为 `interfaces`，其余检查组按名称单独保存。

|检查组|范围|顶层|模型与目标|证明及结果|
|---|---|---|---|---|
|[interfaces](reports/interfaces/plan.md)|full|PTW|[模型](model/Model.lean) · [自定义目标](evidence/LeanGoals.lean)|[证明](evidence/proofs/) · [结果](certificates/interfaces/result_proof.json) · [复查](reports/interfaces/native_recheck.txt)|
|[transactions](reports/transactions/plan.md)|cone|PackedWalk|[模型](model/transactions/Model.lean) · [目标索引](evidence/transactions/LeanGoals.lean)|[证明](evidence/transactions/proofs/) · [结果](certificates/transactions/result_proof.json) · [复查](reports/transactions/native_recheck.txt)|
|[directed](reports/directed/plan.md)|slice|Directed|[模型](model/directed/Model.lean) · [目标索引](evidence/directed/LeanGoals.lean)|[证明](evidence/directed/proofs/) · [结果](certificates/directed/result_proof.json) · [复查](reports/directed/native_recheck.txt)|
|[control](reports/control/plan.md)|cone|Packed|[模型](model/control/Model.lean) · [目标索引](evidence/control/LeanGoals.lean)|[证明](evidence/control/proofs/) · [结果](certificates/control/result_proof.json) · [复查](reports/control/native_recheck.txt)|

### 保留反例与原锁见证

|检查组|性质|原反例见证|复核条目|
|---|---|---|---|
|transactions|[p4_goal_leaf](certificates/transactions/result_proof.json)|[Lean](evidence/transactions/proofs/proof_goal_leaf.lean)|[N04 候选仍复现](#n04)|
|transactions|[p9_goal_hold](certificates/transactions/result_proof.json)|[Lean](evidence/transactions/proofs/proof_goal_hold.lean)|[N05 候选仍复现](#n05)|
|directed|[p4_goal_leaf](certificates/directed/result_proof.json)|[Lean](evidence/directed/proofs/proof_goal_leaf.lean)|[N04 候选仍复现](#n04)|
|directed|[p9_goal_hold](certificates/directed/result_proof.json)|[Lean](evidence/directed/proofs/proof_goal_hold.lean)|[N05 候选仍复现](#n05)|

## 复查

在本目录校验文件。在仓库根目录可以用 `python3 recheck_mmu.py --example ptw interfaces` 复查默认组的原生结果。

```bash
sha256sum --quiet -c SHA256SUMS
```
