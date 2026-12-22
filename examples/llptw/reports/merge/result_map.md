> 仅检查锁定的局部计划。整模块状态见 verify-spec 的 module_result.json。


# Slice verification map

Plan `@PROJECTS@/rtl2lean-verify/llptw/merge/plan_functions.md`
Model `@PROJECTS@/rtl2lean-verify/llptw/merge/model`
Timebase `global_timestep`
Lean exit `0` · Verification exit `0`

Mapped **1/1** · Goal checkpoints resolved **1/1** · Environment only **0** (excluded from proof counts)

| Checkpoint | Plan line | Status | Goal · status · source |
| --- | ---: | --- | --- |
| `FG-CORE/FC-BEHAVIOR/CK-DUP-MERGE` | 7 | resolved | `p0_goal_join` (assert) · proven · `@PROJECTS@/rtl2lean-verify/llptw/merge/checks/check_slice.sv:16`<br>Matching read fire requests waiting before enqueue priority. |

## Lean files

| File | Purpose | Goal | Compilation | Matched evidence |
| --- | --- | --- | --- | --- |
| `proof_goal_join.lean` | Universal combinational slice check: goal_join | `p0_goal_join` | compiled | `RTL2LeanProofs.p0_goal_join` · accepted |
