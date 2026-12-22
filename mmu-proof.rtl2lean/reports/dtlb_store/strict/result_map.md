> 仅检查锁定的局部计划。整模块状态见 verify-spec 的 module_result.json。


# top_repro verification map

Plan `@PROJECTS@/rtl2lean-verify/dtlb_store/plan_repro.md`
Model `@PROJECTS@/rtl2lean-verify/dtlb_store/build/repro2`
Timebase `rising_edge`
Lean exit `1` · Verification exit `1`

Mapped **2/2** · Goal checkpoints resolved **0/2** · Environment only **0** (excluded from proof counts)

| Checkpoint | Plan line | Status | Goal · status · source |
| --- | ---: | --- | --- |
| `FG-CORE/FC-MISS-PTW/CK-MISS-PTW` | 9 | counterexample | `p0_goal_kill` (assert) · counterexample at cycle 7 · `@PROJECTS@/rtl2lean-verify/dtlb_store/checks/top_repro.sv:182`<br>A kill pulse at request acceptance prevents a PTW request on the response cycle. |
| `FG-CORE/FC-PERF/CK-PERF` | 15 | counterexample | `p1_goal_clear` (assert) · counterexample at cycle 12 · `@PROJECTS@/rtl2lean-verify/dtlb_store/checks/top_repro.sv:184`<br>After the first warm reset edge both performance outputs are cleared. |

## Lean files

| File | Purpose | Goal | Compilation | Matched evidence |
| --- | --- | --- | --- | --- |
| `witness_kill.lean` | Request-cycle kill pulse then release on response | `p0_goal_kill` | compiled | `RTL2LeanProofs.p0_goal_kill_counterexample` · accepted |
| `witness_clear.lean` | Warm reset with two in-flight event samples | `p1_goal_clear` | compiled | `RTL2LeanProofs.p1_goal_clear_counterexample` · accepted |
