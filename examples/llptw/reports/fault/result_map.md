> 仅检查锁定的局部计划。整模块状态见 verify-spec 的 module_result.json。


# Slice verification map

Plan `@PROJECTS@/rtl2lean-verify/llptw/fault/plan_functions.md`
Model `@PROJECTS@/rtl2lean-verify/llptw/fault/model`
Timebase `global_timestep`
Lean exit `0` · Verification exit `0`

Mapped **2/2** · Goal checkpoints resolved **2/2** · Environment only **0** (excluded from proof counts)

| Checkpoint | Plan line | Status | Goal · status · source |
| --- | ---: | --- | --- |
| `FG-CORE/FC-BEHAVIOR/CK-PMP-FAULT` | 7 | resolved | `p0_goal_pmp` (assert) · proven · `@PROJECTS@/rtl2lean-verify/llptw/fault/checks/check_slice.sv:12`<br>Both PMP branch targets: result on fault and read on success. |
| `FG-CORE/FC-BEHAVIOR/CK-HPTW-RESP` | 11 | resolved | `p1_goal_permission` (assert) · proven · `@PROJECTS@/rtl2lean-verify/llptw/fault/checks/check_slice.sv:14`<br>First response permission and fault classification. |

## Lean files

| File | Purpose | Goal | Compilation | Matched evidence |
| --- | --- | --- | --- | --- |
| `proof_goal_pmp.lean` | Universal combinational slice check: goal_pmp | `p0_goal_pmp` | compiled | `RTL2LeanProofs.p0_goal_pmp` · accepted |
| `proof_goal_permission.lean` | Universal combinational slice check: goal_permission | `p1_goal_permission` | compiled | `RTL2LeanProofs.p1_goal_permission` · accepted |
