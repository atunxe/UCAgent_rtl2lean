> 仅检查锁定的局部计划。整模块状态见 verify-spec 的 module_result.json。


# BitmapSelect verification map

Plan `@PROJECTS@/rtl2lean-verify/bitmap/select_plan.md`
Model `@PROJECTS@/rtl2lean-verify/bitmap/build/select`
Timebase `rising_edge`
Lean exit `0` · Verification exit `0`

Mapped **2/2** · Goal checkpoints resolved **2/2** · Environment only **0** (excluded from proof counts)

| Checkpoint | Plan line | Status | Goal · status · source |
| --- | ---: | --- | --- |
| `FG-API/FC-REQ-CONTRACT/CK-REQ-READY` | 5 | resolved | `lean_goal_ready` (lean · custom) · proven · `@PROJECTS@/rtl2lean-verify/bitmap/build/select/LeanGoals.lean:5`<br>All states: ready iff an empty slot exists. |
| `FG-CORE/FC-RESP/CK-RESP-ORDER` | 9 | resolved | `lean_goal_order` (lean · custom) · proven · `@PROJECTS@/rtl2lean-verify/bitmap/build/select/LeanGoals.lean:8`<br>All states: an unstalled completed slot wins in ascending order. |

## Lean files

| File | Purpose | Goal | Compilation | Matched evidence |
| --- | --- | --- | --- | --- |
| `LeanGoals.lean` | Selection goals | `helper` | compiled | — |
| `proof_select_ready.lean` | All states: ready iff an empty slot exists. | `lean_goal_ready` | compiled | `RTL2LeanProofs.lean_goal_ready` · accepted |
| `proof_select_order.lean` | All states: an unstalled completed slot wins in ascending order. | `lean_goal_order` | compiled | `RTL2LeanProofs.lean_goal_order` · accepted |
