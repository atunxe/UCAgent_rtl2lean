# MMU 源码复核后剩余的断言

**21 个组件中，15 个组件保留 83 条断言。** [55 条 open](open.csv) 和 [28 条原锁反例](counterexamples.csv) 按组件、检查组、性质 ID 分列。[合并表](assertions.csv) 可直接筛选。两类不重叠，同一现象可能对应多个检查组或多个断言。

[源码检查与回放](source_check/README.md) · [20 项反例复核记录](review.csv) · [全部组件及来源](modules.csv) · [基础示例](mask/)

## 建议先查 PTW

在 12 拍的模块回放中，[PTW](ptw/) 的 15 条 open 能触发。加入请求配对、PMP 采样窗口和父级 PTE 寄存时序后，仍有 12 条触发。先复查 [transactions 的请求归属轨迹](source_check/traces/registered/ptw_transactions/goal_owner12.trace)。第 10 拍响应握手，第 11 拍监视器已结束事务，HPTW 请求仍有效。需继续从 L2TLB 入口确认这组输入是否可达。

|组件断言表|模型来源|open|反例|关联复核记录|
|---|---|---:|---:|---|
|[bitmap](bitmap/reports/assertions.csv)|沿用工程|0|2|[C01](bitmap/README.md#c01)|
|[dtlb_store](dtlb_store/reports/assertions.csv)|沿用工程|0|1|[C04](dtlb_store/README.md#c04)|
|[hptw](hptw/reports/assertions.csv)|GPT 新建|0|1|[N03](hptw/README.md#n03)|
|[l2mq](l2mq/reports/assertions.csv)|GPT 新建|1|0|—|
|[l2tlb](l2tlb/reports/assertions.csv)|GPT 新建|0|1|[S05](l2tlb/README.md#s05)|
|[l2tlbwrapper](l2tlbwrapper/reports/assertions.csv)|GPT 新建|0|1|[A08](l2tlbwrapper/README.md#a08)|
|[llptw](llptw/reports/assertions.csv)|沿用工程|0|6|[C06](llptw/README.md#c06)、[C07](llptw/README.md#c07)、[C08](llptw/README.md#c08)|
|[pmp](pmp/reports/assertions.csv)|GPT 新建|11|0|—|
|[pmp_checker](pmp_checker/reports/assertions.csv)|沿用工程|0|2|[C10](pmp_checker/README.md#c10)|
|[ptw](ptw/reports/assertions.csv)|GPT 新建|21|4|[N04](ptw/README.md#n04)、[N05](ptw/README.md#n05)|
|[ptwcache](ptwcache/reports/assertions.csv)|GPT 新建|0|3|[N06](ptwcache/README.md#n06)、[N07](ptwcache/README.md#n07)、[N08](ptwcache/README.md#n08)|
|[ptwfilter](ptwfilter/reports/assertions.csv)|GPT 新建|19|3|[N01](ptwfilter/README.md#n01)、[N02](ptwfilter/README.md#n02)|
|[ptwfilter_entry](ptwfilter_entry/reports/assertions.csv)|沿用工程|0|3|[C12](ptwfilter_entry/README.md#c12)、[C13](ptwfilter_entry/README.md#c13)、[C15](ptwfilter_entry/README.md#c15)|
|[tlb](tlb/reports/assertions.csv)|GPT 新建|0|1|[N09](tlb/README.md#n09)|
|[tlbfa](tlbfa/reports/assertions.csv)|GPT 新建|3|0|—|

## 收录范围

- 采用 XiangShan DefaultConfig `e716c765824900ff78816b92ac827fd4aa2cab35`，10 个 GPT 新建模型和 11 个沿用工程。复验工作流 1.5.0，原生版本 0.1.0+4b138ea。候选修改在独立副本上检查。
- open 指原锁状态 `unresolved` 的 43 条 SV 断言和 12 条自定义 Lean 命题。排除覆盖和假设。有限拍、连线和仿真检查均保留原生证明状态。2 条 PTWFilter 旧判据的改写建议见 `recheck_expression`，等待重锁和证明。
- 47 条原锁反例中，16 条在对应定向、局部、子模块或参考模型修正范围内不再列入，另有 3 条旧判据与源码不符，单独排除。保留的 28 条中，21 条在对应候选上复现，5 条同源复测，1 条仅基线复现，1 条为未针对修复的 L2TLB 门控见证。按 `review_status` 区分证据范围。不能据此认定 28 个独立硬件缺陷。
- 原锁证书、模型、`reports/properties.csv` 和历史 `reports/final_review.json` 仍可追溯原始结果。交付清单以本页的三张断言表及组件内 `reports/assertions.csv` 为准。其余 6 个组件没有符合条件的断言。21 个组件的整模签核均为 `blocked`。

## 复查

在仓库根目录执行。第一条校验组件包，第二条复查原锁，第三条重新检查 55 条 open，依赖见[说明](source_check/README.md)。

```bash
(cd examples/l2tlb && sha256sum --quiet -c SHA256SUMS)
python3 recheck_mmu.py --example l2tlb gate
python3 examples/source_check/run.py "$(mktemp -d)/checks"
```
