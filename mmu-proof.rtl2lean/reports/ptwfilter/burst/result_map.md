> 仅检查锁定的局部计划。整模块状态见 verify-spec 的 module_result.json。


# PTWFilter verification map

Plan `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/ptwfilter/attempt-2wowhac8/burst/plan_functions.md`
Model `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/ptwfilter/attempt-2wowhac8/build/burst`
Timebase `rising_edge`
Lean exit `1` · Verification exit `1`

Mapped **1/1** · Goal checkpoints resolved **0/1** · Environment only **0** (excluded from proof counts)

| Checkpoint | Plan line | Status | Goal · status · source |
| --- | ---: | --- | --- |
| `FG-CORE/FC-ACCEPT/CK-ENQ-PAYLOAD` | 4 | counterexample | `p0_goal_ninth` (assert) · counterexample at cycle 14 · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/ptwfilter/attempt-2wowhac8/burst/checked.sv:1792`<br>Distinct ninth accepted transaction is present two cycles later<br>`p1_goal_nine` (cover) · covered at cycle 14 · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/ptwfilter/attempt-2wowhac8/burst/checked.sv:1794`<br>All nine distinct handshakes happened before the check |

## Lean files

| File | Purpose | Goal | Compilation | Matched evidence |
| --- | --- | --- | --- | --- |
| `proof_p0_goal_ninth_counterexample.lean` | Check ninth accepted VPN 8 at cycle 14 | `p0_goal_ninth` | compiled | `RTL2LeanProofs.p0_goal_ninth_counterexample` · accepted |
| `proof_p1_goal_nine_witness.lean` | Reach the nine accept guard at cycle 14 | `p1_goal_nine` | compiled | `RTL2LeanProofs.p1_goal_nine_witness` · accepted |
