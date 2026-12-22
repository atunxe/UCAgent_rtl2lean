> 仅检查锁定的局部计划。整模块状态见 verify-spec 的 module_result.json。


# Slice verification map

Plan `@PROJECTS@/rtl2lean-verify/llptw/conflict/plan_functions.md`
Model `@PROJECTS@/rtl2lean-verify/llptw/conflict/model`
Timebase `global_timestep`
Lean exit `1` · Verification exit `1`

Mapped **4/4** · Goal checkpoints resolved **0/4** · Environment only **0** (excluded from proof counts)

| Checkpoint | Plan line | Status | Goal · status · source |
| --- | ---: | --- | --- |
| `FG-CORE/FC-BEHAVIOR/CK-OUT-HANDSHAKE` | 7 | counterexample | `p0_goal_stable_id` (assert) · counterexample at cycle 0 · `@PROJECTS@/rtl2lean-verify/llptw/conflict/checks/check_slice.sv:53`<br>Previous stalled ID supplied from original RTL trace. |
| `FG-CORE/FC-BEHAVIOR/CK-CACHE` | 11 | counterexample | `p1_goal_stable_cache` (assert) · counterexample at cycle 0 · `@PROJECTS@/rtl2lean-verify/llptw/conflict/checks/check_slice.sv:55`<br>Previous stalled VPN supplied from original RTL trace. |
| `FG-RECOVERY/FC-RECOVERY/CK-RECOVERY` | 19 | counterexample | `p2_goal_immediate` (assert) · counterexample at cycle 0 · `@PROJECTS@/rtl2lean-verify/llptw/conflict/checks/check_slice.sv:57`<br>Strict flush sampling before edge. |
| `FG-CONFIG/FC-CONFIG/CK-BITMAP-CFG` | 27 | counterexample | `p3_goal_live` (assert) · counterexample at cycle 0 · `@PROJECTS@/rtl2lean-verify/llptw/conflict/checks/check_slice.sv:59`<br>Current configuration gates visible request. |

## Lean files

| File | Purpose | Goal | Compilation | Matched evidence |
| --- | --- | --- | --- | --- |
| `proof_p0_goal_stable_id.lean` | Slice trace p0_goal_stable_id | `p0_goal_stable_id` | compiled | `RTL2LeanProofs.p0_goal_stable_id_counterexample` · accepted |
| `proof_p1_goal_stable_cache.lean` | Slice trace p1_goal_stable_cache | `p1_goal_stable_cache` | compiled | `RTL2LeanProofs.p1_goal_stable_cache_counterexample` · accepted |
| `proof_p2_goal_immediate.lean` | Slice trace p2_goal_immediate | `p2_goal_immediate` | compiled | `RTL2LeanProofs.p2_goal_immediate_counterexample` · accepted |
| `proof_p3_goal_live.lean` | Slice trace p3_goal_live | `p3_goal_live` | compiled | `RTL2LeanProofs.p3_goal_live_counterexample` · accepted |
