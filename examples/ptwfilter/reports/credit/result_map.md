> 仅检查锁定的局部计划。整模块状态见 verify-spec 的 module_result.json。


# Credit verification map

Plan `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/ptwfilter/attempt-2wowhac8/credit/plan_functions.md`
Model `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/ptwfilter/attempt-2wowhac8/build/credit`
Timebase `global_timestep`
Lean exit `0` · Verification exit `0`

Mapped **1/1** · Goal checkpoints resolved **1/1** · Environment only **0** (excluded from proof counts)

| Checkpoint | Plan line | Status | Goal · status · source |
| --- | ---: | --- | --- |
| `FG-CORE/FC-ACCEPT/CK-ACCEPT-READY` | 4 | resolved | `p0_goal_ready` (assert) · proven · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/ptwfilter/attempt-2wowhac8/checks/credit.sv:5`<br>Credit on both sides of capacity with and without a presented request |

## Lean files

| File | Purpose | Goal | Compilation | Matched evidence |
| --- | --- | --- | --- | --- |
| `proof_ready.lean` | All 32 combinations of occupancy and presented valid | `p0_goal_ready` | compiled | `RTL2LeanProofs.p0_goal_ready` · accepted |
