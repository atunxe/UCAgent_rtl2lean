> 仅检查锁定的局部计划。整模块状态见 verify-spec 的 module_result.json。


# L2TlbMissQueue verification map

Plan `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/l2mq/attempt-eyg14r8o/plan_functions.md`
Model `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/l2mq/attempt-eyg14r8o/build/data`
Timebase `rising_edge`
Lean exit `3` · Verification exit `3`

Mapped **5/7** · Goal checkpoints resolved **4/7** · Environment only **0** (excluded from proof counts)

| Checkpoint | Plan line | Status | Goal · status · source |
| --- | ---: | --- | --- |
| `FG-API/FC-INPUT-CONTRACT/CK-API-INPUT` | 9 | missing | — |
| `FG-CORE/FC-BEHAVIOR/CK-ENQ-STORE` | 17 | resolved | `lean_goal_fills` (lean · custom) · proven · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/l2mq/attempt-eyg14r8o/build/data/LeanGoals.lean:44`<br>Directed fill lengths 1 through 40 and complete ordered drain at both initial patterns. |
| `FG-CORE/FC-BEHAVIOR/CK-FIFO-ORDER` | 21 | resolved | `lean_goal_mixed` (lean · custom) · proven · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/l2mq/attempt-eyg14r8o/build/data/LeanGoals.lean:46`<br>Fixed mixed stream plus continued full stall and wrap with independent data scoreboard. |
| `FG-CORE/FC-PAYLOAD/CK-EGRESS-PAYLOAD` | 27 | open | `lean_goal_corners` (lean · custom) · proven · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/l2mq/attempt-eyg14r8o/build/data/LeanGoals.lean:42`<br>CASE-PAYLOAD: all 64 field corners at both initial patterns, with drain.<br>`lean_goal_all_histories` (lean · custom) · unresolved (`lean_evidence_required`) · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/l2mq/attempt-eyg14r8o/build/data/LeanGoals.lean:52`<br>Arbitrary reset-started finite histories: exact queue presentation, data, cancellation and capacity. |
| `FG-CORE/FC-CAPACITY/CK-BOUNDARY` | 33 | missing | — |
| `FG-RECOVERY/FC-RECOVERY/CK-FLUSH` | 41 | resolved | `lean_goal_masks` (lean · custom) · proven · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/l2mq/attempt-eyg14r8o/build/data/LeanGoals.lean:48`<br>Directed recovery for 31 masks including simultaneous traffic and reset overlaps at four occupancies. |
| `FG-RECOVERY/FC-RECOVERY/CK-RESET` | 45 | resolved | `lean_goal_restart` (lean · custom) · proven · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/l2mq/attempt-eyg14r8o/build/data/LeanGoals.lean:50`<br>Directed nonempty reset and first new transaction at every fill depth. |

## Lean files

| File | Purpose | Goal | Compilation | Matched evidence |
| --- | --- | --- | --- | --- |
| `LeanGoals.lean` | Shared independent queue and contracts | `helper` | compiled | — |
| `proof_corners.lean` | Fixed scoreboard campaign: corners | `lean_goal_corners` | compiled | `RTL2LeanProofs.lean_goal_corners` · accepted |
| `proof_fills.lean` | Fixed scoreboard campaign: fills | `lean_goal_fills` | compiled | `RTL2LeanProofs.lean_goal_fills` · accepted |
| `proof_mixed.lean` | Fixed scoreboard campaign: mixed | `lean_goal_mixed` | compiled | `RTL2LeanProofs.lean_goal_mixed` · accepted |
| `proof_masks.lean` | Fixed scoreboard campaign: masks | `lean_goal_masks` | compiled | `RTL2LeanProofs.lean_goal_masks` · accepted |
| `proof_restart.lean` | Fixed scoreboard campaign: restart | `lean_goal_restart` | compiled | `RTL2LeanProofs.lean_goal_restart` · accepted |
