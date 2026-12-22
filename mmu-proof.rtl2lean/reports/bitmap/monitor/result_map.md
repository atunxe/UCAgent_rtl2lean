> 仅检查锁定的局部计划。整模块状态见 verify-spec 的 module_result.json。


# BitmapMonitor verification map

Plan `@PROJECTS@/rtl2lean-verify/bitmap/monitor_plan.md`
Model `@PROJECTS@/rtl2lean-verify/bitmap/build/monitor`
Timebase `rising_edge`
Lean exit `1` · Verification exit `1`

Mapped **2/2** · Goal checkpoints resolved **1/2** · Environment only **0** (excluded from proof counts)

| Checkpoint | Plan line | Status | Goal · status · source |
| --- | ---: | --- | --- |
| `FG-CORE/FC-RESP/CK-RESP-PAYLOAD` | 5 | counterexample | `p0_goal_keep_valid` (assert) · counterexample at cycle 5 · `@PROJECTS@/rtl2lean-verify/bitmap/checks/check_monitor.sv:93`<br>A stalled response stays valid until acceptance or cancellation<br>`p1_goal_keep_bits` (assert) · counterexample at cycle 8 · `@PROJECTS@/rtl2lean-verify/bitmap/checks/check_monitor.sv:95`<br>Consecutive valid beats under stall retain id and fault payload |
| `FG-API/FC-REQ-CONTRACT/CK-COVER-FULL` | 9 | resolved | `p2_goal_full` (cover) · covered at cycle 10 · `@PROJECTS@/rtl2lean-verify/bitmap/checks/check_monitor.sv:97`<br>Eight outstanding after reset with the ninth request blocked |

## Lean files

| File | Purpose | Goal | Compilation | Matched evidence |
| --- | --- | --- | --- | --- |
| `proof_goal_keep_valid.lean` | keep_valid counterexample | `p0_goal_keep_valid` | compiled | `RTL2LeanProofs.p0_goal_keep_valid_counterexample` · accepted |
| `proof_goal_keep_bits.lean` | keep_bits counterexample | `p1_goal_keep_bits` | compiled | `RTL2LeanProofs.p1_goal_keep_bits_counterexample` · accepted |
| `proof_goal_full.lean` | full witness | `p2_goal_full` | compiled | `RTL2LeanProofs.p2_goal_full_witness` · accepted |
