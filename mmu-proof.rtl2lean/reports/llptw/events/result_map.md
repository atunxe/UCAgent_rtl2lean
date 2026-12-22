> 仅检查锁定的局部计划。整模块状态见 verify-spec 的 module_result.json。


# Slice verification map

Plan `@PROJECTS@/rtl2lean-verify/llptw/events/plan_functions.md`
Model `@PROJECTS@/rtl2lean-verify/llptw/events/model`
Timebase `rising_edge`
Lean exit `0` · Verification exit `0`

Mapped **2/2** · Goal checkpoints resolved **2/2** · Environment only **0** (excluded from proof counts)

| Checkpoint | Plan line | Status | Goal · status · source |
| --- | ---: | --- | --- |
| `FG-CORE/FC-BEHAVIOR/CK-COVER-BOUNDARY` | 7 | resolved | `p0_goal_blocked` (cover) · covered at cycle 0 · `@PROJECTS@/rtl2lean-verify/llptw/events/checks/check_slice.sv:49`<br>Full slots and mask during valid wait.<br>`p1_goal_overlap` (cover) · covered at cycle 0 · `@PROJECTS@/rtl2lean-verify/llptw/events/checks/check_slice.sv:51`<br>Concurrent enqueue and result consumption. |
| `FG-CONFIG/FC-CONFIG/CK-PERF-OBS` | 17 | resolved | `p2_goal_perf0` (cover) · covered at cycle 2 · `@PROJECTS@/rtl2lean-verify/llptw/events/checks/check_slice.sv:53`<br>Performance event 0 after two edges.<br>`p3_goal_perf1` (cover) · covered at cycle 2 · `@PROJECTS@/rtl2lean-verify/llptw/events/checks/check_slice.sv:55`<br>Performance event 1 after two edges.<br>`p4_goal_perf2` (cover) · covered at cycle 2 · `@PROJECTS@/rtl2lean-verify/llptw/events/checks/check_slice.sv:57`<br>Performance event 2 after two edges.<br>`p5_goal_perf3` (cover) · covered at cycle 2 · `@PROJECTS@/rtl2lean-verify/llptw/events/checks/check_slice.sv:59`<br>Performance event 3 after two edges. |

## Lean files

| File | Purpose | Goal | Compilation | Matched evidence |
| --- | --- | --- | --- | --- |
| `proof_p0_goal_blocked.lean` | Slice trace p0_goal_blocked | `p0_goal_blocked` | compiled | `RTL2LeanProofs.p0_goal_blocked_witness` · accepted |
| `proof_p1_goal_overlap.lean` | Slice trace p1_goal_overlap | `p1_goal_overlap` | compiled | `RTL2LeanProofs.p1_goal_overlap_witness` · accepted |
| `proof_p2_goal_perf0.lean` | Slice trace p2_goal_perf0 | `p2_goal_perf0` | compiled | `RTL2LeanProofs.p2_goal_perf0_witness` · accepted |
| `proof_p3_goal_perf1.lean` | Slice trace p3_goal_perf1 | `p3_goal_perf1` | compiled | `RTL2LeanProofs.p3_goal_perf1_witness` · accepted |
| `proof_p4_goal_perf2.lean` | Slice trace p4_goal_perf2 | `p4_goal_perf2` | compiled | `RTL2LeanProofs.p4_goal_perf2_witness` · accepted |
| `proof_p5_goal_perf3.lean` | Slice trace p5_goal_perf3 | `p5_goal_perf3` | compiled | `RTL2LeanProofs.p5_goal_perf3_witness` · accepted |
