> 仅检查锁定的局部计划。整模块状态见 verify-spec 的 module_result.json。


# Stall verification map

Plan `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/hptw/attempt-w2rs7ahi/checks/plan_functions.md`
Model `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/hptw/attempt-w2rs7ahi/build/stall`
Timebase `rising_edge`
Lean exit `1` · Verification exit `1`

Mapped **2/2** · Goal checkpoints resolved **1/2** · Environment only **0** (excluded from proof counts)

| Checkpoint | Plan line | Status | Goal · status · source |
| --- | ---: | --- | --- |
| `FG-MEM/FC-MEM/CK-MEM-HS` | 9 | counterexample | `p0_goal_hold` (assert) · counterexample at cycle 5 · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/hptw/attempt-w2rs7ahi/checks/top_stall.sv:60`<br>Stalled request stays valid with unchanged address until accepted. |
| `FG-WALK/FC-WALK/CK-COVER-BOUNDARY` | 17 | resolved | `p1_goal_retry` (cover) · covered at cycle 6 · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/hptw/attempt-w2rs7ahi/checks/top_stall.sv:63`<br>Mask withdrawal followed by a successful retry. |

## Lean files

| File | Purpose | Goal | Compilation | Matched evidence |
| --- | --- | --- | --- | --- |
| `aligned_hold.lean` | 严格保持的 mask 突变反例 | `p0_goal_hold` | compiled | `RTL2LeanProofs.p0_goal_hold_counterexample` · accepted |
| `aligned_retry.lean` | 解除 mask 后重试握手 | `p1_goal_retry` | compiled | `RTL2LeanProofs.p1_goal_retry_witness` · accepted |
