> 仅检查锁定的局部计划。整模块状态见 verify-spec 的 module_result.json。


# PTW verification map

Plan `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/ptw/attempt-nv51gkaw/plan_functions.md`
Model `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/ptw/attempt-nv51gkaw/build/full`
Timebase `rising_edge`
Lean exit `0` · Verification exit `0`

Mapped **3/3** · Goal checkpoints resolved **3/3** · Environment only **0** (excluded from proof counts)

| Checkpoint | Plan line | Status | Goal · status · source |
| --- | ---: | --- | --- |
| `FG-CORE/FC-PMP/CK-PMP` | 8 | resolved | `lean_goal_address` (lean · custom) · proven · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/ptw/attempt-nv51gkaw/build/full/LeanGoals.lean:4`<br>PMP observes the complete memory address in every state. |
| `FG-CORE/FC-REFILL/CK-REFILL` | 14 | resolved | `lean_goal_identity` (lean · custom) · proven · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/ptw/attempt-nv51gkaw/build/full/LeanGoals.lean:6`<br>The response and refill agree on the transaction source and translation mode. |
| `FG-CORE/FC-LLPTW/CK-LLPTW` | 20 | resolved | `lean_goal_handoff` (lean · custom) · proven · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/ptw/attempt-nv51gkaw/build/full/LeanGoals.lean:8`<br>LLPTW and refill expose the same complete request identity. |

## Lean files

| File | Purpose | Goal | Compilation | Matched evidence |
| --- | --- | --- | --- | --- |
| `LeanGoals.lean` | 自定义契约定义，原生 proof_sources 首项 | `helper` | compiled | — |
| `proof_address.lean` | PMP 与内存地址一致 | `lean_goal_address` | compiled | `RTL2LeanProofs.lean_goal_address` · accepted |
| `proof_identity.lean` | 响应与 refill 身份一致 | `lean_goal_identity` | compiled | `RTL2LeanProofs.lean_goal_identity` · accepted |
| `proof_handoff.lean` | 交接与 refill 身份一致 | `lean_goal_handoff` | compiled | `RTL2LeanProofs.lean_goal_handoff` · accepted |
