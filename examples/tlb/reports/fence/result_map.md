> 仅检查锁定的局部计划。整模块状态见 verify-spec 的 module_result.json。


# FenceCase verification map

Plan `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/tlb/attempt-ee2cxqo0/checks/fence/plan_functions.md`
Model `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/tlb/attempt-ee2cxqo0/build/fence2`
Timebase `rising_edge`
Lean exit `1` · Verification exit `1`

Mapped **1/1** · Goal checkpoints resolved **0/1** · Environment only **0** (excluded from proof counts)

| Checkpoint | Plan line | Status | Goal · status · source |
| --- | ---: | --- | --- |
| `FG-CORE/FC-REFILL/CK-REFILL-SFENCE` | 4 | counterexample | `p0_goal_global` (assert) · counterexample at cycle 11 · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/tlb/attempt-ee2cxqo0/checks/fence/top_fence.sv:114`<br>Strict P-SFENCE-FLUSH: hfencev clears non-global entries only; an established global translation survives.<br>`p1_goal_control` (cover) · covered at cycle 11 · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/tlb/attempt-ee2cxqo0/checks/fence/top_fence.sv:116`<br>Control without hfencev keeps the translated page. |

## Lean files

| File | Purpose | Goal | Compilation | Matched evidence |
| --- | --- | --- | --- | --- |
| `proof_goal_global.lean` | Test retention of a global VS translation across hfencev. | `p0_goal_global` | compiled | `RTL2LeanProofs.p0_goal_global_counterexample` · accepted |
| `proof_goal_control.lean` | Repeat without invalidation. | `p1_goal_control` | compiled | `RTL2LeanProofs.p1_goal_control_witness` · accepted |
