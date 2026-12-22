# PtwCache · 源码对照与修复复验

**候选已屏蔽冲刷同拍的旧响应。入口握手、相邻事务重叠和事件计数仍需确认。**

待处理 3 项，修复或判据处置 1 项，关联观察 0 项。整模签核仍为 `blocked`。

GPT 新建 · openai/gpt-6.3-astra，运行 20261221-194438-29neofac。工作流 1.5.0，原生工具 0.1.0+4b138ea。

[复验结论 JSON](reports/final_review.json) · [断言及证明](reports/assertions.csv) · [全部性质](reports/properties.csv) · [规格检查项](reports/module_report_zh.md) · [包索引](bundle.json)

## 源码和回放

[发布 RTL](sources/rtl/PtwCache.sv) · [PageTableCache.scala](sources/scala/PageTableCache.scala) · [许可证](sources/LICENSE-MulanPSL2.txt)

[候选修改](sources/changes/)按实验分开保存。各项结论只适用于对应的输入、监视器和修改范围。

[测试台](sources/replay/test/run.py) · [输入与替换文件](sources/replay/src/) · [逐拍记录](reports/replay/) · [回放比对](reports/replay_comparison.csv)

在本组件目录执行。部分反例测试预期会触发断言，复现记录仍需按下列判据解读。

```bash
python3 sources/replay/test/run.py "$(mktemp -d)"
```

### N06

**CK-FLUSH-EFFECT · 候选仍复现**

p5 在 t1 观测到 fence=req=ready=1，两版都接受。另一条 p4 在 t4 的旧响应有效位已由 1 变 0。只保留 p5。 入口 ready 只反映流水及资源冲突。候选版屏蔽旧响应，未同步阻止入口握手。握手本身不能证明请求被保留。 对齐入口取消语义和规格第 132 行，跟踪同拍接受的请求是否被消费、取消或重试。

RTL [PtwCache:3040](sources/rtl/PtwCache.sv#L3040)-3042,44430-44431 · Scala [PageTableCache:231](sources/scala/PageTableCache.scala#L231)-248,813

[记录 1](reports/replay/ptwcache/rtl/p5_goal_admit.txt) · [记录 2](reports/replay/ptwcache/candidate/p5_goal_admit.txt) · [记录 3](reports/replay/ptwcache/rtl/p4_goal_cancel.txt) · [记录 4](reports/replay/ptwcache/candidate/p4_goal_cancel.txt)

### N07

**CK-API-REQ · 候选仍复现**

t1 接受一笔请求，t4 新请求和旧响应的 valid、ready 同时为 1。两版一致。 多级流水允许不同事务重叠。按端口全局互斥判定会失败，尚无证据说明新请求零延时返回。 按事务身份记录接受和完成时间，确认是否只禁止同一笔请求同拍返回。

RTL [PtwCache:3040](sources/rtl/PtwCache.sv#L3040)-3042,44430-44431 · Scala [PageTableCache:231](sources/scala/PageTableCache.scala#L231)-248,813

[记录 1](reports/replay/ptwcache/rtl/p2_goal_overlap.txt) · [记录 2](reports/replay/ptwcache/candidate/p2_goal_overlap.txt)

### N08

**CK-PERF-COUNT · 候选仍复现**

t1 请求阻塞，t2 接受。通道 6 在 t3 输出 1，t4 回到 0，累计检查器预期仍为 1。两版一致。 两级寄存传递单拍阻塞事件，输出零扩展，未在此接口累计。 确认累计发生在哪一级。若接口为事件脉冲，改用两拍前的阻塞条件逐拍比较。

RTL [PtwCache:35821](sources/rtl/PtwCache.sv#L35821)-35822,44965 · Scala [PageTableCache:1389](sources/scala/PageTableCache.scala#L1389)-1390,1433-1434

[记录 1](reports/replay/ptwcache/rtl/p7_goal_count.txt) · [记录 2](reports/replay/ptwcache/candidate/p7_goal_count.txt)

### X03

**CK-FLUSH-EFFECT / p4 · 局部通过**

t4 旧响应被屏蔽。入口 p5 仍列 N06。

[记录 1](reports/replay/ptwcache/candidate/p4_goal_cancel.txt)

## 锁定模型与证明

发布版原生结果为 4 条已证、4 条反例、0 条未决、3 条覆盖见证和 0 条假设。候选回放没有改写这些证明。默认入口为 `control`，其余检查组按名称单独保存。

|检查组|范围|顶层|模型与目标|证明及结果|
|---|---|---|---|---|
|[control](reports/control/plan.md)|slice|Control|[模型](model/Model.lean) · [目标索引](evidence/LeanGoals.lean)|[证明](evidence/proofs/) · [结果](certificates/control/result_proof.json) · [复查](reports/control/native_recheck.txt)|

### 原反例与复验的对应关系

|检查组|性质|原反例见证|复核条目|
|---|---|---|---|
|control|[p2_goal_overlap](certificates/control/result_proof.json)|[Lean](evidence/proofs/proof_overlap.lean)|[N07 候选仍复现](#n07)|
|control|[p4_goal_cancel](certificates/control/result_proof.json)|[Lean](evidence/proofs/proof_cancel.lean)|[X03 局部通过](#x03)|
|control|[p5_goal_admit](certificates/control/result_proof.json)|[Lean](evidence/proofs/proof_admit.lean)|[N06 候选仍复现](#n06)|
|control|[p7_goal_count](certificates/control/result_proof.json)|[Lean](evidence/proofs/proof_count.lean)|[N08 候选仍复现](#n08)|

## 复查

在本目录校验文件。在仓库根目录可以用 `python3 recheck_mmu.py --example ptwcache control` 复查默认组的原生结果。

```bash
sha256sum --quiet -c SHA256SUMS
```
