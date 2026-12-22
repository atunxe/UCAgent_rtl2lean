> 仅检查锁定的局部计划。整模块状态见 verify-spec 的 module_result.json。


# Pipeline verification map

Plan `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/l2tlbwrapper/attempt-507i_34n/pipeline/plan_functions.md`
Model `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/l2tlbwrapper/attempt-507i_34n/build/pipe`
Timebase `rising_edge`
Lean exit `0` · Verification exit `0`

Mapped **2/2** · Goal checkpoints resolved **2/2** · Environment only **0** (excluded from proof counts)

| Checkpoint | Plan line | Status | Goal · status · source |
| --- | ---: | --- | --- |
| `FG-CORE/FC-BEHAVIOR/CK-PERF-PIPE` | 9 | resolved | `lean_goal_perf` (lean · custom) · proven · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/l2tlbwrapper/attempt-507i_34n/build/pipe/LeanGoals.lean:4`<br>All channels preserve the input from two rising edges ago. |
| `FG-CORE/FC-MEMORY/CK-WFI-SAFE` | 15 | resolved | `lean_goal_safe` (lean · custom) · proven · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/l2tlbwrapper/attempt-507i_34n/build/pipe/LeanGoals.lean:25`<br>Safe reflects the request and absence of outstanding responses one sample later. |

## Lean files

| File | Purpose | Goal | Compilation | Matched evidence |
| --- | --- | --- | --- | --- |
| `LeanGoals.lean` | 锁定自定义目标定义 | `helper` | compiled | — |
| `Support.lean` | 寄存位投影 | `helper` | compiled | — |
| `proof_perf.lean` | 全 19 路二拍 | `lean_goal_perf` | compiled | `RTL2LeanProofs.lean_goal_perf` · accepted |
| `proof_safe.lean` | WFI 时序 | `lean_goal_safe` | compiled | `RTL2LeanProofs.lean_goal_safe` · accepted |
