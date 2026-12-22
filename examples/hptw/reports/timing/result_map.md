> 仅检查锁定的局部计划。整模块状态见 verify-spec 的 module_result.json。


# Observe verification map

Plan `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/hptw/attempt-w2rs7ahi/timing/plan_functions.md`
Model `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/hptw/attempt-w2rs7ahi/build/timing`
Timebase `rising_edge`
Lean exit `1` · Verification exit `1`

Mapped **2/2** · Goal checkpoints resolved **1/2** · Environment only **0** (excluded from proof counts)

| Checkpoint | Plan line | Status | Goal · status · source |
| --- | ---: | --- | --- |
| `FG-MEM/FC-MEM/CK-PMP-FAULT` | 9 | counterexample | `p0_goal_pmp_address` (assert) · counterexample at cycle 7 · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/hptw/attempt-w2rs7ahi/timing/top_observe.sv:90`<br>The PTE read must use the address just authorized by PMP at the inter-level update. |
| `FG-RECOVERY/FC-RECOVERY/CK-COVER-RECOVERY` | 17 | resolved | `p1_goal_inherit` (cover) · covered at cycle 7 · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/hptw/attempt-w2rs7ahi/timing/top_observe.sv:98`<br>GAF appears after denial, reset and first cached request without bitmap response.<br>`p2_goal_overlap` (cover) · covered at cycle 3 · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/hptw/attempt-w2rs7ahi/timing/top_observe.sv:100`<br>Flush cancels concurrent request acceptance. |

## Lean files

| File | Purpose | Goal | Compilation | Matched evidence |
| --- | --- | --- | --- | --- |
| `proof_pmp_address.lean` | 中间级授权与实读地址不同 | `p0_goal_pmp_address` | compiled | `RTL2LeanProofs.p0_goal_pmp_address_counterexample` · accepted |
| `proof_inherit.lean` | PMP 拒绝后复位，首次旁路继承错误 | `p1_goal_inherit` | compiled | `RTL2LeanProofs.p1_goal_inherit_witness` · accepted |
| `proof_overlap.lean` | 接受与 flush 同拍 | `p2_goal_overlap` | compiled | `RTL2LeanProofs.p2_goal_overlap_witness` · accepted |
