> 仅检查锁定的局部计划。整模块状态见 verify-spec 的 module_result.json。


# L2TlbPrefetch verification map

Plan `@PROJECTS@/rtl2lean-verify/l2pf/monitor/plan_reviewed.md`
Model `@PROJECTS@/rtl2lean-verify/l2pf/monitor/build/observed`
Timebase `rising_edge`
Lean exit `1` · Verification exit `1`

Mapped **2/2** · Goal checkpoints resolved **1/2** · Environment only **0** (excluded from proof counts)

| Checkpoint | Plan line | Status | Goal · status · source |
| --- | ---: | --- | --- |
| `FG-L2PF/FC-BEHAVIOR/CK-COVER-BOUNDARY` | 5 | resolved | `p0_goal_stall` (cover) · covered at cycle 3 · `@PROJECTS@/rtl2lean-verify/l2pf/monitor/check_instrumented.sv:182`<br>Consecutive stalls.<br>`p1_goal_full` (cover) · covered at cycle 8 · `@PROJECTS@/rtl2lean-verify/l2pf/monitor/check_instrumented.sv:184`<br>Four valid slots after reset.<br>`p2_goal_wrap` (cover) · covered at cycle 2 · `@PROJECTS@/rtl2lean-verify/l2pf/monitor/check_instrumented.sv:186`<br>Last group wraps to zero.<br>`p3_goal_duplicate` (cover) · covered at cycle 9 · `@PROJECTS@/rtl2lean-verify/l2pf/monitor/check_instrumented.sv:188`<br>A repeated consumed group is suppressed. |
| `FG-L2PF/FC-RECOVERY/CK-FLUSH` | 8 | counterexample | `p4_goal_flush_pointer` (assert) · counterexample at cycle 11 · `@PROJECTS@/rtl2lean-verify/l2pf/monitor/check_instrumented.sv:190`<br>Flush with acceptance must freeze the pointer per P-FLUSH.<br>`p5_goal_flush_storage` (assert) · counterexample at cycle 11 · `@PROJECTS@/rtl2lean-verify/l2pf/monitor/check_instrumented.sv:192`<br>Flush must prevent physical history writes per P-HISTORY. |

## Lean files

| File | Purpose | Goal | Compilation | Matched evidence |
| --- | --- | --- | --- | --- |
| `support_trace.lean` | Reset to full history and concurrent flush | `helper` | compiled | — |
| `proof_stall.lean` | stall frame 3 | `p0_goal_stall` | compiled | `RTL2LeanProofs.p0_goal_stall_witness` · accepted |
| `proof_full.lean` | full frame 8 | `p1_goal_full` | compiled | `RTL2LeanProofs.p1_goal_full_witness` · accepted |
| `proof_wrap.lean` | wrap frame 2 | `p2_goal_wrap` | compiled | `RTL2LeanProofs.p2_goal_wrap_witness` · accepted |
| `proof_duplicate.lean` | duplicate frame 9 | `p3_goal_duplicate` | compiled | `RTL2LeanProofs.p3_goal_duplicate_witness` · accepted |
| `proof_flush_pointer.lean` | flush_pointer frame 11 | `p4_goal_flush_pointer` | compiled | `RTL2LeanProofs.p4_goal_flush_pointer_counterexample` · accepted |
| `proof_flush_storage.lean` | flush_storage frame 11 | `p5_goal_flush_storage` | compiled | `RTL2LeanProofs.p5_goal_flush_storage_counterexample` · accepted |
