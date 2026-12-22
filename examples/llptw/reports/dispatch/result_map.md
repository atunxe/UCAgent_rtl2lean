> 仅检查锁定的局部计划。整模块状态见 verify-spec 的 module_result.json。


# Slice verification map

Plan `@PROJECTS@/rtl2lean-verify/llptw/dispatch/plan_functions.md`
Model `@PROJECTS@/rtl2lean-verify/llptw/dispatch/model`
Timebase `global_timestep`
Lean exit `0` · Verification exit `0`

Mapped **2/2** · Goal checkpoints resolved **2/2** · Environment only **0** (excluded from proof counts)

| Checkpoint | Plan line | Status | Goal · status · source |
| --- | ---: | --- | --- |
| `FG-CORE/FC-BEHAVIOR/CK-HPTW-REQ` | 7 | resolved | `p0_goal_handshake` (assert) · proven · `@PROJECTS@/rtl2lean-verify/llptw/dispatch/checks/check_slice.sv:11`<br>No HPTW presentation under backpressure. |
| `FG-RECOVERY/FC-RECOVERY/CK-RECOVERY` | 15 | resolved | `p1_goal_cancel` (assert) · proven · `@PROJECTS@/rtl2lean-verify/llptw/dispatch/checks/check_slice.sv:13`<br>All five flush causes suppress three requests. |

## Lean files

| File | Purpose | Goal | Compilation | Matched evidence |
| --- | --- | --- | --- | --- |
| `proof_goal_handshake.lean` | Universal combinational slice check: goal_handshake | `p0_goal_handshake` | compiled | `RTL2LeanProofs.p0_goal_handshake` · accepted |
| `proof_goal_cancel.lean` | Universal combinational slice check: goal_cancel | `p1_goal_cancel` | compiled | `RTL2LeanProofs.p1_goal_cancel` · accepted |
