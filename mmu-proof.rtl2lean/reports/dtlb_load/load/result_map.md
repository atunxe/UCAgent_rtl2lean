> 仅检查锁定的局部计划。整模块状态见 verify-spec 的 module_result.json。


# top_slots verification map

Plan `@PROJECTS@/rtl2lean-verify/dtlb_load/load/plan_functions.md`
Model `@PROJECTS@/rtl2lean-verify/dtlb_load/load/compact`
Timebase `rising_edge`
Lean exit `0` · Verification exit `0`

Mapped **2/2** · Goal checkpoints resolved **2/2** · Environment only **0** (excluded from proof counts)

| Checkpoint | Plan line | Status | Goal · status · source |
| --- | ---: | --- | --- |
| `FG-LOAD/FC-LOOKUP/CK-EVENT-HIT` | 8 | resolved | `p0_goal_slots` (assert) · proven · `@PROJECTS@/rtl2lean-verify/dtlb_load/load/checks/slots.sv:173`<br>Response slots match the previous four accepted transactions including kills. |
| `FG-LOAD/FC-RECOVERY/CK-RESET` | 14 | resolved | `p1_goal_reset` (assert) · proven · `@PROJECTS@/rtl2lean-verify/dtlb_load/load/checks/slots.sv:175`<br>Reset empties all four response slots. |

## Lean files

| File | Purpose | Goal | Compilation | Matched evidence |
| --- | --- | --- | --- | --- |
| `Bridge.lean` | Shared state or combinational projection | `helper` | compiled | — |
| `p0_goal_slots.lean` | Prove Model.p0_goal_slots_safe | `p0_goal_slots` | compiled | `RTL2LeanProofs.p0_goal_slots` · accepted |
| `p1_goal_reset.lean` | Prove Model.p1_goal_reset_safe | `p1_goal_reset` | compiled | `RTL2LeanProofs.p1_goal_reset` · accepted |
