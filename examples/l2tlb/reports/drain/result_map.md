> 仅检查锁定的局部计划。整模块状态见 verify-spec 的 module_result.json。


# Drain verification map

Plan `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/l2tlb/attempt-k0mkmsol/drain/plan_functions.md`
Model `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/l2tlb/attempt-k0mkmsol/build/drain`
Timebase `global_timestep`
Lean exit `0` · Verification exit `0`

Mapped **1/1** · Goal checkpoints resolved **1/1** · Environment only **0** (excluded from proof counts)

| Checkpoint | Plan line | Status | Goal · status · source |
| --- | ---: | --- | --- |
| `FG-RECOVERY/FC-FLUSH/CK-FLUSH-DRAIN` | 7 | resolved | `p0_goal_drop` (assert) · proven · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/l2tlb/attempt-k0mkmsol/drain/checks/check_drain.sv:45`<br>A refill must not target an expired transaction or coincide with cancellation.<br>`p1_goal_fresh` (cover) · covered at cycle 0 · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/l2tlb/attempt-k0mkmsol/drain/checks/check_drain.sv:47`<br>A fresh PTW completion can issue a refill.<br>`p2_goal_stale` (cover) · covered at cycle 0 · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/l2tlb/attempt-k0mkmsol/drain/checks/check_drain.sv:49`<br>An expired PTW completion is dropped after release. |

## Lean files

| File | Purpose | Goal | Compilation | Matched evidence |
| --- | --- | --- | --- | --- |
| `proof_drop.lean` | One-hot destination exclusion | `p0_goal_drop` | compiled | `RTL2LeanProofs.p0_goal_drop` · accepted |
| `proof_fresh.lean` | Normal completion | `p1_goal_fresh` | compiled | `RTL2LeanProofs.p1_goal_fresh_witness` · accepted |
| `proof_stale.lean` | Expired completion | `p2_goal_stale` | compiled | `RTL2LeanProofs.p2_goal_stale_witness` · accepted |
