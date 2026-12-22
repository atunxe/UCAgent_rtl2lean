> 仅检查锁定的局部计划。整模块状态见 verify-spec 的 module_result.json。


# L2TlbPrefetch verification map

Plan `@PROJECTS@/rtl2lean-verify/l2pf/plan_reviewed.md`
Model `@PROJECTS@/rtl2lean-verify/l2pf/build/full`
Timebase `rising_edge`
Lean exit `0` · Verification exit `0`

Mapped **6/6** · Goal checkpoints resolved **6/6** · Environment only **0** (excluded from proof counts)

| Checkpoint | Plan line | Status | Goal · status · source |
| --- | ---: | --- | --- |
| `FG-L2PF/FC-BEHAVIOR/CK-CANDIDATE` | 6 | resolved | `lean_goal_payload` (lean · custom) · proven · `@PROJECTS@/rtl2lean-verify/l2pf/build/full/LeanGoals.lean:16`<br>Output is the pending register for every input.<br>`lean_goal_candidate` (lean · custom) · proven · `@PROJECTS@/rtl2lean-verify/l2pf/build/full/LeanGoals.lean:18`<br>Sample on valid including wrap; otherwise retain. |
| `FG-L2PF/FC-BEHAVIOR/CK-DEDUP` | 8 | resolved | `lean_goal_dedup` (lean · custom) · proven · `@PROJECTS@/rtl2lean-verify/l2pf/build/full/LeanGoals.lean:20`<br>Only an unconsumed request or a fresh miss survives. |
| `FG-L2PF/FC-BEHAVIOR/CK-OUTPUT-HANDSHAKE` | 10 | resolved | `lean_goal_valid` (lean · custom) · proven · `@PROJECTS@/rtl2lean-verify/l2pf/build/full/LeanGoals.lean:23`<br>Pre-edge valid with asynchronous clear.<br>`lean_goal_pointer` (lean · custom) · proven · `@PROJECTS@/rtl2lean-verify/l2pf/build/full/LeanGoals.lean:25`<br>Pointer rotates on ordinary acceptance.<br>`lean_goal_slots` (lean · custom) · proven · `@PROJECTS@/rtl2lean-verify/l2pf/build/full/LeanGoals.lean:27`<br>The selected group is written; others remain.<br>`lean_goal_history` (lean · custom) · proven · `@PROJECTS@/rtl2lean-verify/l2pf/build/full/LeanGoals.lean:29`<br>Valid history extends by one selected entry. |
| `FG-L2PF/FC-BEHAVIOR/CK-S2XLATE` | 12 | resolved | `lean_goal_mode` (lean · custom) · proven · `@PROJECTS@/rtl2lean-verify/l2pf/build/full/LeanGoals.lean:31`<br>Independently gate each nonzero translation mode. |
| `FG-L2PF/FC-RECOVERY/CK-FLUSH` | 15 | resolved | `lean_goal_flush` (lean · custom) · proven · `@PROJECTS@/rtl2lean-verify/l2pf/build/full/LeanGoals.lean:33`<br>All five validity flags cleared on any flush. |
| `FG-L2PF/FC-RECOVERY/CK-RESET` | 17 | resolved | `lean_goal_reset` (lean · custom) · proven · `@PROJECTS@/rtl2lean-verify/l2pf/build/full/LeanGoals.lean:35`<br>Even without an edge reset clears pointer and all validity flags. |

## Lean files

| File | Purpose | Goal | Compilation | Matched evidence |
| --- | --- | --- | --- | --- |
| `LeanGoals.lean` | Original definitions of all ten goals | `helper` | compiled | — |
| `support_pack.lean` | Prove projection through packed registers | `helper` | compiled | — |
| `proof_mode.lean` | Check goal_mode | `lean_goal_mode` | compiled | `RTL2LeanProofs.lean_goal_mode` · accepted |
| `proof_payload.lean` | Check goal_payload | `lean_goal_payload` | compiled | `RTL2LeanProofs.lean_goal_payload` · accepted |
| `proof_valid.lean` | Check goal_valid | `lean_goal_valid` | compiled | `RTL2LeanProofs.lean_goal_valid` · accepted |
| `proof_pointer.lean` | Check goal_pointer | `lean_goal_pointer` | compiled | `RTL2LeanProofs.lean_goal_pointer` · accepted |
| `proof_history.lean` | Check goal_history | `lean_goal_history` | compiled | `RTL2LeanProofs.lean_goal_history` · accepted |
| `proof_reset.lean` | Check goal_reset | `lean_goal_reset` | compiled | `RTL2LeanProofs.lean_goal_reset` · accepted |
| `proof_flush.lean` | Check goal_flush | `lean_goal_flush` | compiled | `RTL2LeanProofs.lean_goal_flush` · accepted |
| `proof_candidate.lean` | Check goal_candidate | `lean_goal_candidate` | compiled | `RTL2LeanProofs.lean_goal_candidate` · accepted |
| `proof_slots.lean` | Check goal_slots | `lean_goal_slots` | compiled | `RTL2LeanProofs.lean_goal_slots` · accepted |
| `proof_dedup.lean` | Check goal_dedup | `lean_goal_dedup` | compiled | `RTL2LeanProofs.lean_goal_dedup` · accepted |
