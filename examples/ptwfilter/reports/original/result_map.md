> 仅检查锁定的局部计划。整模块状态见 verify-spec 的 module_result.json。


# PTWFilter verification map

Plan `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/ptwfilter/attempt-2wowhac8/full/plan_functions.md`
Model `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/ptwfilter/attempt-2wowhac8/build/full`
Timebase `rising_edge`
Lean exit `0` · Verification exit `0`

Mapped **1/1** · Goal checkpoints resolved **1/1** · Environment only **0** (excluded from proof counts)

| Checkpoint | Plan line | Status | Goal · status · source |
| --- | ---: | --- | --- |
| `FG-CORE/FC-ACCEPT/CK-ACCEPT-READY` | 4 | resolved | `lean_goal_ready` (lean · custom) · proven · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/ptwfilter/attempt-2wowhac8/build/full/LeanGoals.lean:4`<br>For every state and input outside reset the presented request must fit the eight credits. |

## Lean files

| File | Purpose | Goal | Compilation | Matched evidence |
| --- | --- | --- | --- | --- |
| `LeanGoals.lean` | Original model custom contract and its bit projection | `helper` | compiled | — |
| `proof_ready.lean` | Universal credit proof on original gate network | `lean_goal_ready` | compiled | `RTL2LeanProofs.lean_goal_ready` · accepted |
