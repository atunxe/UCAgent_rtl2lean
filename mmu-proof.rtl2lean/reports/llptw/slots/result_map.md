> 仅检查锁定的局部计划。整模块状态见 verify-spec 的 module_result.json。


# Slice verification map

Plan `@PROJECTS@/rtl2lean-verify/llptw/slots/plan_functions.md`
Model `@PROJECTS@/rtl2lean-verify/llptw/slots/model`
Timebase `global_timestep`
Lean exit `0` · Verification exit `0`

Mapped **3/3** · Goal checkpoints resolved **3/3** · Environment only **0** (excluded from proof counts)

| Checkpoint | Plan line | Status | Goal · status · source |
| --- | ---: | --- | --- |
| `FG-API/FC-INPUT-CONTRACT/CK-BACKPRESSURE` | 7 | resolved | `p0_goal_full` (assert) · proven · `@PROJECTS@/rtl2lean-verify/llptw/slots/checks/check_slice.sv:35`<br>Ready iff a slot is free. |
| `FG-CORE/FC-BEHAVIOR/CK-OUT-HANDSHAKE` | 15 | resolved | `p1_goal_presence` (assert) · proven · `@PROJECTS@/rtl2lean-verify/llptw/slots/checks/check_slice.sv:37`<br>Result presence only. |
| `FG-CORE/FC-BEHAVIOR/CK-CACHE` | 19 | resolved | `p2_goal_notice` (assert) · proven · `@PROJECTS@/rtl2lean-verify/llptw/slots/checks/check_slice.sv:39`<br>Notification presence only. |

## Lean files

| File | Purpose | Goal | Compilation | Matched evidence |
| --- | --- | --- | --- | --- |
| `proof_goal_full.lean` | Universal combinational slice check: goal_full | `p0_goal_full` | compiled | `RTL2LeanProofs.p0_goal_full` · accepted |
| `proof_goal_presence.lean` | Universal combinational slice check: goal_presence | `p1_goal_presence` | compiled | `RTL2LeanProofs.p1_goal_presence` · accepted |
| `proof_goal_notice.lean` | Universal combinational slice check: goal_notice | `p2_goal_notice` | compiled | `RTL2LeanProofs.p2_goal_notice` · accepted |
