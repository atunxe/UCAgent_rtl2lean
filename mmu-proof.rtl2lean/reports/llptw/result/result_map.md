> 仅检查锁定的局部计划。整模块状态见 verify-spec 的 module_result.json。


# Slice verification map

Plan `@PROJECTS@/rtl2lean-verify/llptw/result/plan_functions.md`
Model `@PROJECTS@/rtl2lean-verify/llptw/result/model`
Timebase `global_timestep`
Lean exit `0` · Verification exit `0`

Mapped **1/1** · Goal checkpoints resolved **1/1** · Environment only **0** (excluded from proof counts)

| Checkpoint | Plan line | Status | Goal · status · source |
| --- | ---: | --- | --- |
| `FG-CORE/FC-BEHAVIOR/CK-EVENT-RESULT` | 7 | resolved | `p0_goal_af` (assert) · proven · `@PROJECTS@/rtl2lean-verify/llptw/result/checks/check_slice.sv:37`<br>AF of first completed slot from indexed fault and current bitmap policy. |

## Lean files

| File | Purpose | Goal | Compilation | Matched evidence |
| --- | --- | --- | --- | --- |
| `proof_goal_af.lean` | Universal combinational slice check: goal_af | `p0_goal_af` | compiled | `RTL2LeanProofs.p0_goal_af` · accepted |
