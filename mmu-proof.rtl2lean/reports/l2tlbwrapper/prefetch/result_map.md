> 仅检查锁定的局部计划。整模块状态见 verify-spec 的 module_result.json。


# Prefetch verification map

Plan `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/l2tlbwrapper/attempt-507i_34n/prefetch/plan_functions.md`
Model `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/l2tlbwrapper/attempt-507i_34n/build/prefetch`
Timebase `rising_edge`
Lean exit `1` · Verification exit `1`

Mapped **1/1** · Goal checkpoints resolved **0/1** · Environment only **0** (excluded from proof counts)

| Checkpoint | Plan line | Status | Goal · status · source |
| --- | ---: | --- | --- |
| `FG-RECOVERY/FC-CONFIG/CK-PREFETCH-HISTORY` | 7 | counterexample | `p0_goal_unique` (assert) · counterexample at cycle 6 · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/l2tlbwrapper/attempt-507i_34n/checks/prefetch.sv:13`<br>Accepted line differs from the previous four transfers.<br>`p1_goal_fill` (cover) · covered at cycle 8 · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/l2tlbwrapper/attempt-507i_34n/checks/prefetch.sv:15`<br>Accept a fourth distinct line. |

## Lean files

| File | Purpose | Goal | Compilation | Matched evidence |
| --- | --- | --- | --- | --- |
| `proof_unique.lean` | 相邻输入指向同一下一行 | `p0_goal_unique` | compiled | `RTL2LeanProofs.p0_goal_unique_counterexample` · accepted |
| `proof_fill.lean` | 四个不同下一行 | `p1_goal_fill` | compiled | `RTL2LeanProofs.p1_goal_fill_witness` · accepted |
