> 仅检查锁定的局部计划。整模块状态见 verify-spec 的 module_result.json。


# Selector verification map

Plan `@PROJECTS@/rtl2lean-verify/wrapper/cone/plan_functions.md`
Model `@PROJECTS@/rtl2lean-verify/wrapper/cone/model`
Timebase `global_timestep`
Lean exit `0` · Verification exit `0`

Mapped **1/1** · Goal checkpoints resolved **1/1** · Environment only **0** (excluded from proof counts)

| Checkpoint | Plan line | Status | Goal · status · source |
| --- | ---: | --- | --- |
| `FG-API/FC-INPUT-CONTRACT/CK-API-INPUT` | 7 | resolved | `lean_goal_range` (lean · custom) · proven · `@PROJECTS@/rtl2lean-verify/wrapper/cone/model/LeanGoals.lean:4`<br>All PLRU states produce legal write indices. |

## Lean files

| File | Purpose | Goal | Compilation | Matched evidence |
| --- | --- | --- | --- | --- |
| `LeanGoals.lean` | Range statement | `helper` | compiled | — |
| `proof_range.lean` | All tree states | `lean_goal_range` | compiled | `RTL2LeanProofs.lean_goal_range` · accepted |
