> 仅检查锁定的局部计划。整模块状态见 verify-spec 的 module_result.json。


# positions verification map

Plan `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/l2mq/attempt-eyg14r8o/plan_functions.md`
Model `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/l2mq/attempt-eyg14r8o/build/positions`
Timebase `rising_edge`
Lean exit `0` · Verification exit `3`

Mapped **4/7** · Goal checkpoints resolved **4/7** · Environment only **0** (excluded from proof counts)

| Checkpoint | Plan line | Status | Goal · status · source |
| --- | ---: | --- | --- |
| `FG-API/FC-INPUT-CONTRACT/CK-API-INPUT` | 9 | missing | — |
| `FG-CORE/FC-BEHAVIOR/CK-ENQ-STORE` | 17 | resolved | `lean_goal_store` (lean · custom) · proven · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/l2mq/attempt-eyg14r8o/build/positions/LeanGoals.lean:35`<br>Write position, capacity and conservation on every normal transfer from legal positions. |
| `FG-CORE/FC-BEHAVIOR/CK-FIFO-ORDER` | 21 | resolved | `lean_goal_order` (lean · custom) · proven · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/l2mq/attempt-eyg14r8o/build/positions/LeanGoals.lean:37`<br>Head advances in cyclic order exactly on consumption in normal operation. |
| `FG-CORE/FC-PAYLOAD/CK-EGRESS-PAYLOAD` | 27 | missing | — |
| `FG-CORE/FC-CAPACITY/CK-BOUNDARY` | 33 | missing | — |
| `FG-RECOVERY/FC-RECOVERY/CK-FLUSH` | 41 | resolved | `lean_goal_clear` (lean · custom) · proven · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/l2mq/attempt-eyg14r8o/build/positions/LeanGoals.lean:39`<br>Any synchronous flush clears all occupancy and positions after pre-edge presentation. |
| `FG-RECOVERY/FC-RECOVERY/CK-RESET` | 45 | resolved | `lean_goal_reset` (lean · custom) · proven · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/l2mq/attempt-eyg14r8o/build/positions/LeanGoals.lean:41`<br>Asynchronous reset clears positions and exposes empty and ready regardless of other controls. |

## Lean files

| File | Purpose | Goal | Compilation | Matched evidence |
| --- | --- | --- | --- | --- |
| `LeanGoals.lean` | Shared control contracts and occupancy decoder | `helper` | compiled | — |
| `proof_store.lean` | Exhaustive control transition: store | `lean_goal_store` | compiled | `RTL2LeanProofs.lean_goal_store` · accepted |
| `proof_order.lean` | Exhaustive control transition: order | `lean_goal_order` | compiled | `RTL2LeanProofs.lean_goal_order` · accepted |
| `proof_clear.lean` | Exhaustive control transition: clear | `lean_goal_clear` | compiled | `RTL2LeanProofs.lean_goal_clear` · accepted |
| `proof_reset.lean` | Exhaustive control transition: reset | `lean_goal_reset` | compiled | `RTL2LeanProofs.lean_goal_reset` · accepted |
