> 仅检查锁定的局部计划。整模块状态见 verify-spec 的 module_result.json。


# TlbStorageWrapper verification map

Plan `@PROJECTS@/rtl2lean-verify/wrapper/plan_functions.md`
Model `@PROJECTS@/rtl2lean-verify/wrapper/reviewed`
Timebase `rising_edge`
Lean exit `0` · Verification exit `0`

Mapped **9/9** · Goal checkpoints resolved **9/9** · Environment only **0** (excluded from proof counts)

| Checkpoint | Plan line | Status | Goal · status · source |
| --- | ---: | --- | --- |
| `FG-API/FC-INPUT-CONTRACT/CK-API-INPUT` | 9 | resolved | `lean_goal_duplicate` (lean · custom) · proven · `@PROJECTS@/rtl2lean-verify/wrapper/reviewed/LeanGoals.lean:27`<br>Duplicate refills outside single-hit contract merge page bits. |
| `FG-CORE/FC-LOOKUP/CK-LOOKUP-HIT` | 15 | resolved | `lean_goal_lookup` (lean · custom) · proven · `@PROJECTS@/rtl2lean-verify/wrapper/reviewed/LeanGoals.lean:30`<br>Ordinary page positive and negative keys. |
| `FG-CORE/FC-LOOKUP/CK-RESP-PAYLOAD` | 16 | resolved | `lean_goal_payload` (lean · custom) · proven · `@PROJECTS@/rtl2lean-verify/wrapper/reviewed/LeanGoals.lean:32`<br>Selected translation attributes and page number. |
| `FG-CORE/FC-CORE/CK-REFILL-WRITE` | 20 | resolved | `lean_goal_write` (lean · custom) · proven · `@PROJECTS@/rtl2lean-verify/wrapper/reviewed/LeanGoals.lean:37`<br>Next request sees second key. |
| `FG-CORE/FC-CORE/CK-REPLACE-PLRU` | 21 | resolved | `lean_goal_delay` (lean · custom) · proven · `@PROJECTS@/rtl2lean-verify/wrapper/reviewed/LeanGoals.lean:39`<br>Delayed touch observable via first key. |
| `FG-CORE/FC-CORE/CK-COVER-BOUNDARY` | 22 | resolved | `lean_goal_collision` (lean · custom) · proven · `@PROJECTS@/rtl2lean-verify/wrapper/reviewed/LeanGoals.lean:41`<br>Same-way read masked, new key visible. |
| `FG-RECOVERY/FC-RECOVERY/CK-SFENCE` | 28 | resolved | `lean_goal_sfence` (lean · custom) · proven · `@PROJECTS@/rtl2lean-verify/wrapper/reviewed/LeanGoals.lean:44`<br>Selective ASID invalidation.<br>`lean_goal_overlap` (lean · custom) · proven · `@PROJECTS@/rtl2lean-verify/wrapper/reviewed/LeanGoals.lean:53`<br>Concurrent read and fence, next read, delayed flush and reset priority. |
| `FG-RECOVERY/FC-RECOVERY/CK-HFENCE` | 29 | resolved | `lean_goal_hfence` (lean · custom) · proven · `@PROJECTS@/rtl2lean-verify/wrapper/reviewed/LeanGoals.lean:46`<br>Virtual entry flush and ordinary entry retention. |
| `FG-RECOVERY/FC-RESET/CK-RESET` | 33 | resolved | `lean_goal_reset` (lean · custom) · proven · `@PROJECTS@/rtl2lean-verify/wrapper/reviewed/LeanGoals.lean:49`<br>First query after reset cannot hit stale translation.<br>`lean_goal_idle` (lean · custom) · proven · `@PROJECTS@/rtl2lean-verify/wrapper/reviewed/LeanGoals.lean:51`<br>Idle reset retains prior response; reset with active query misses. |

## Lean files

| File | Purpose | Goal | Compilation | Matched evidence |
| --- | --- | --- | --- | --- |
| `LeanGoals.lean` | Scenario definitions and checked propositions | `helper` | compiled | — |
| `proof_goal_duplicate.lean` | [FG-API/FC-INPUT-CONTRACT/CK-API-INPUT] Duplicate refills outside single-hit contract merge page bits. | `lean_goal_duplicate` | compiled | `RTL2LeanProofs.lean_goal_duplicate` · accepted |
| `proof_goal_lookup.lean` | [FG-CORE/FC-LOOKUP/CK-LOOKUP-HIT] Ordinary page positive and negative keys. | `lean_goal_lookup` | compiled | `RTL2LeanProofs.lean_goal_lookup` · accepted |
| `proof_goal_payload.lean` | [FG-CORE/FC-LOOKUP/CK-RESP-PAYLOAD] Selected translation attributes and page number. | `lean_goal_payload` | compiled | `RTL2LeanProofs.lean_goal_payload` · accepted |
| `proof_goal_write.lean` | [FG-CORE/FC-CORE/CK-REFILL-WRITE] Next request sees second key. | `lean_goal_write` | compiled | `RTL2LeanProofs.lean_goal_write` · accepted |
| `proof_goal_delay.lean` | [FG-CORE/FC-CORE/CK-REPLACE-PLRU] Delayed touch observable via first key. | `lean_goal_delay` | compiled | `RTL2LeanProofs.lean_goal_delay` · accepted |
| `proof_goal_collision.lean` | [FG-CORE/FC-CORE/CK-COVER-BOUNDARY] Same-way read masked, new key visible. | `lean_goal_collision` | compiled | `RTL2LeanProofs.lean_goal_collision` · accepted |
| `proof_goal_sfence.lean` | [FG-RECOVERY/FC-RECOVERY/CK-SFENCE] Selective ASID invalidation. | `lean_goal_sfence` | compiled | `RTL2LeanProofs.lean_goal_sfence` · accepted |
| `proof_goal_hfence.lean` | [FG-RECOVERY/FC-RECOVERY/CK-HFENCE] Virtual entry flush and ordinary entry retention. | `lean_goal_hfence` | compiled | `RTL2LeanProofs.lean_goal_hfence` · accepted |
| `proof_goal_reset.lean` | [FG-RECOVERY/FC-RESET/CK-RESET] First query after reset cannot hit stale translation. | `lean_goal_reset` | compiled | `RTL2LeanProofs.lean_goal_reset` · accepted |
| `proof_goal_idle.lean` | [FG-RECOVERY/FC-RESET/CK-RESET] Idle reset retains prior response; reset with active query misses. | `lean_goal_idle` | compiled | `RTL2LeanProofs.lean_goal_idle` · accepted |
| `proof_goal_overlap.lean` | [FG-RECOVERY/FC-RECOVERY/CK-SFENCE] Concurrent read and fence, next read, delayed flush and reset priority. | `lean_goal_overlap` | compiled | `RTL2LeanProofs.lean_goal_overlap` · accepted |
