> 仅检查锁定的局部计划。整模块状态见 verify-spec 的 module_result.json。


# TlbRequestPrepare verification map

Plan `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/tlb/attempt-ee2cxqo0/checks/prepare/plan_functions.md`
Model `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/tlb/attempt-ee2cxqo0/build/prepare`
Timebase `global_timestep`
Lean exit `0` · Verification exit `0`

Mapped **1/1** · Goal checkpoints resolved **1/1** · Environment only **0** (excluded from proof counts)

| Checkpoint | Plan line | Status | Goal · status · source |
| --- | ---: | --- | --- |
| `FG-CORE/FC-LOOKUP/CK-PREFAULT` | 4 | resolved | `lean_goal_range` (lean · custom) · proven · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/tlb/attempt-ee2cxqo0/build/prepare/LeanGoals.lean:5`<br>Classify full virtual address by signed canonicality or unsigned guest/physical range. |

## Lean files

| File | Purpose | Goal | Compilation | Matched evidence |
| --- | --- | --- | --- | --- |
| `LeanGoals.lean` | Model-specific custom proposition definitions | `helper` | compiled | — |
| `proof_goal_range.lean` | [FG-CORE/FC-LOOKUP/CK-PREFAULT] Classify full virtual address by signed canonicality or unsigned guest/physical range. | `lean_goal_range` | compiled | `RTL2LeanProofs.lean_goal_range` · accepted |
