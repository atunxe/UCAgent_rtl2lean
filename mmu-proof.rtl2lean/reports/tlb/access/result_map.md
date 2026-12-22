> 仅检查锁定的局部计划。整模块状态见 verify-spec 的 module_result.json。


# TlbAccessCheck verification map

Plan `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/tlb/attempt-ee2cxqo0/checks/access/plan_functions.md`
Model `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/tlb/attempt-ee2cxqo0/build/access`
Timebase `global_timestep`
Lean exit `0` · Verification exit `0`

Mapped **1/1** · Goal checkpoints resolved **1/1** · Environment only **0** (excluded from proof counts)

| Checkpoint | Plan line | Status | Goal · status · source |
| --- | ---: | --- | --- |
| `FG-CORE/FC-FAULT/CK-FAULT` | 4 | resolved | `lean_goal_fetch` (lean · custom) · proven · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/tlb/attempt-ee2cxqo0/build/access/LeanGoals.lean:5`<br>Arbitrary instruction fetch: stage eligibility, AF priority, U/S, execute and accessed permissions, fake and nonleaf PTEs. |

## Lean files

| File | Purpose | Goal | Compilation | Matched evidence |
| --- | --- | --- | --- | --- |
| `LeanGoals.lean` | Model-specific custom proposition definitions | `helper` | compiled | — |
| `proof_goal_fetch.lean` | [FG-CORE/FC-FAULT/CK-FAULT] Arbitrary instruction fetch: stage eligibility, AF priority, U/S, execute and accessed permissions, fake and nonleaf PTEs. | `lean_goal_fetch` | compiled | `RTL2LeanProofs.lean_goal_fetch` · accepted |
