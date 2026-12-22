> 仅检查锁定的局部计划。整模块状态见 verify-spec 的 module_result.json。


# PTWFilterEntry verification map

Plan `@PROJECTS@/rtl2lean-verify/ptwfilter_entry/full_plan.md`
Model `@PROJECTS@/rtl2lean-verify/ptwfilter_entry/model`
Timebase `rising_edge`
Lean exit `0` · Verification exit `0`

Mapped **7/7** · Goal checkpoints resolved **7/7** · Environment only **0** (excluded from proof counts)

| Checkpoint | Plan line | Status | Goal · status · source |
| --- | ---: | --- | --- |
| `FG-CORE/FC-ISSUE/CK-ISSUE` | 5 | resolved | `lean_goal_drain` (lean · custom) · proven · `@PROJECTS@/rtl2lean-verify/ptwfilter_entry/model/LeanGoals.lean:29`<br>Scenario: issue all sixteen unique VPNs descending exactly once. |
| `FG-CORE/FC-BEHAVIOR/CK-ACCEPT` | 8 | resolved | `lean_goal_duplicate` (lean · custom) · proven · `@PROJECTS@/rtl2lean-verify/ptwfilter_entry/model/LeanGoals.lean:33`<br>Scenario: four identical lookups allocate once in slot three and reuse it. |
| `FG-CORE/FC-BEHAVIOR/CK-REFILL` | 10 | resolved | `lean_goal_large` (lean · custom) · proven · `@PROJECTS@/rtl2lean-verify/ptwfilter_entry/model/LeanGoals.lean:45`<br>Scenario: large page retires sixteen, with a simultaneous issue. |
| `FG-CORE/FC-BEHAVIOR/CK-SUPPRESS` | 12 | resolved | `lean_goal_overlap` (lean · custom) · proven · `@PROJECTS@/rtl2lean-verify/ptwfilter_entry/model/LeanGoals.lean:49`<br>Scenario: one large response suppresses four distinct requests. |
| `FG-CORE/FC-BEHAVIOR/CK-HINT` | 14 | resolved | `lean_goal_valid_equal` (lean · custom) · proven · `@PROJECTS@/rtl2lean-verify/ptwfilter_entry/model/LeanGoals.lean:27`<br>For every state and input the completion valid equals refill. |
| `FG-CORE/FC-BEHAVIOR/CK-FAST` | 16 | resolved | `lean_goal_latency` (lean · custom) · proven · `@PROJECTS@/rtl2lean-verify/ptwfilter_entry/model/LeanGoals.lean:37`<br>Scenario: test each resident slot, a miss, and flush on either frame. |
| `FG-RECOVERY/FC-RECOVERY/CK-FLUSH` | 20 | resolved | `lean_goal_restart` (lean · custom) · proven · `@PROJECTS@/rtl2lean-verify/ptwfilter_entry/model/LeanGoals.lean:53`<br>Scenario: simultaneous flush and hit, reset, and allocation after release. |

## Lean files

| File | Purpose | Goal | Compilation | Matched evidence |
| --- | --- | --- | --- | --- |
| `LeanGoals.lean` | Original model scenarios and statements | `helper` | compiled | — |
| `proof_lean_goal_valid_equal.lean` | [FG-CORE/FC-BEHAVIOR/CK-HINT] For every state and input the completion valid equals refill. | `lean_goal_valid_equal` | compiled | `RTL2LeanProofs.lean_goal_valid_equal` · accepted |
| `proof_lean_goal_drain.lean` | [FG-CORE/FC-ISSUE/CK-ISSUE] Scenario: issue all sixteen unique VPNs descending exactly once. | `lean_goal_drain` | compiled | `RTL2LeanProofs.lean_goal_drain` · accepted |
| `proof_lean_goal_duplicate.lean` | [FG-CORE/FC-BEHAVIOR/CK-ACCEPT] Scenario: four identical lookups allocate once in slot three and reuse it. | `lean_goal_duplicate` | compiled | `RTL2LeanProofs.lean_goal_duplicate` · accepted |
| `proof_lean_goal_latency.lean` | [FG-CORE/FC-BEHAVIOR/CK-FAST] Scenario: test each resident slot, a miss, and flush on either frame. | `lean_goal_latency` | compiled | `RTL2LeanProofs.lean_goal_latency` · accepted |
| `proof_lean_goal_large.lean` | [FG-CORE/FC-BEHAVIOR/CK-REFILL] Scenario: large page retires sixteen, with a simultaneous issue. | `lean_goal_large` | compiled | `RTL2LeanProofs.lean_goal_large` · accepted |
| `proof_lean_goal_overlap.lean` | [FG-CORE/FC-BEHAVIOR/CK-SUPPRESS] Scenario: one large response suppresses four distinct requests. | `lean_goal_overlap` | compiled | `RTL2LeanProofs.lean_goal_overlap` · accepted |
| `proof_lean_goal_restart.lean` | [FG-RECOVERY/FC-RECOVERY/CK-FLUSH] Scenario: simultaneous flush and hit, reset, and allocation after release. | `lean_goal_restart` | compiled | `RTL2LeanProofs.lean_goal_restart` · accepted |
