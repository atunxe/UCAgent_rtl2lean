> 仅检查锁定的局部计划。整模块状态见 verify-spec 的 module_result.json。


# TLB verification map

Plan `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/tlb/attempt-ee2cxqo0/plan_functions.md`
Model `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/tlb/attempt-ee2cxqo0/build/full`
Timebase `rising_edge`
Lean exit `0` · Verification exit `3`

Mapped **10/12** · Goal checkpoints resolved **10/12** · Environment only **0** (excluded from proof counts)

| Checkpoint | Plan line | Status | Goal · status · source |
| --- | ---: | --- | --- |
| `FG-API/FC-INPUT-CONTRACT/CK-API-INPUT` | 7 | missing | — |
| `FG-API/FC-INPUT-CONTRACT/CK-API-PTW` | 9 | missing | — |
| `FG-CORE/FC-LOOKUP/CK-LOOKUP-HIT` | 14 | resolved | `lean_goal_lookup` (lean · custom) · proven · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/tlb/attempt-ee2cxqo0/build/full/LeanGoals.lean:68`<br>Directed host 4K cold, refill, indexed hit, invalid sibling and tag miss. |
| `FG-CORE/FC-LOOKUP/CK-PREFAULT` | 16 | resolved | `lean_goal_priority` (lean · custom) · proven · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/tlb/attempt-ee2cxqo0/build/full/LeanGoals.lean:72`<br>Directed next-cycle PF, GPF, AF priority and legal boundary. |
| `FG-CORE/FC-LOOKUP/CK-RESP-STEER` | 18 | resolved | `lean_goal_steer` (lean · custom) · proven · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/tlb/attempt-ee2cxqo0/build/full/LeanGoals.lean:78`<br>Directed bare back-to-back addresses, guest-only translation, page offset and PBMT. |
| `FG-CORE/FC-LOOKUP/CK-COVER-CONFIG` | 20 | resolved | `lean_goal_modes` (lean · custom) · proven · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/tlb/attempt-ee2cxqo0/build/full/LeanGoals.lean:110`<br>Concrete accepted requests for 2 host, 2 VS, 2 G and 4 combined modes. |
| `FG-CORE/FC-FAULT/CK-FAULT` | 23 | resolved | `lean_goal_permissions` (lean · custom) · proven · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/tlb/attempt-ee2cxqo0/build/full/LeanGoals.lean:85`<br>Directed leaf, U page, no accessed bit, AF, fake and nonleaf at bypass and storage. |
| `FG-CORE/FC-PTW/CK-PTW-BYPASS` | 26 | resolved | `lean_goal_bypass` (lean · custom) · proven · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/tlb/attempt-ee2cxqo0/build/full/LeanGoals.lean:90`<br>Directed registered bypass, stored address and suppressed-write expiry. |
| `FG-CORE/FC-PTW/CK-COVER-BOUNDARY` | 28 | resolved | `lean_goal_wait` (lean · custom) · proven · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/tlb/attempt-ee2cxqo0/build/full/LeanGoals.lean:114`<br>Directed repeated misses with 1, 2, 5 cycle PTW delays and simultaneous flush.<br>`lean_goal_capacity` (lean · custom) · proven · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/tlb/attempt-ee2cxqo0/build/full/LeanGoals.lean:117`<br>Directed 64 distinct cold refills, then 48 distinct resident translations with individual PPN comparison. |
| `FG-CORE/FC-REFILL/CK-REFILL-SFENCE` | 31 | resolved | `lean_goal_invalidate` (lean · custom) · proven · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/tlb/attempt-ee2cxqo0/build/full/LeanGoals.lean:92`<br>Directed host global invalidate after hit and two-cycle delayed CSR/fence write collisions.<br>`lean_goal_virtual` (lean · custom) · proven · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/tlb/attempt-ee2cxqo0/build/full/LeanGoals.lean:119`<br>Directed non-global combined translation: VMID and ASID match, mismatch and wildcard. |
| `FG-CORE/FC-REFILL/CK-GPA` | 33 | resolved | `lean_goal_gpa` (lean · custom) · proven · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/tlb/attempt-ee2cxqo0/build/full/LeanGoals.lean:98`<br>Directed two-stage leaf GPF, stored hit requesting GPA and matching getGpa return. |
| `FG-RECOVERY/FC-RECOVERY/CK-RECOVERY` | 37 | resolved | `lean_goal_recover` (lean · custom) · proven · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/tlb/attempt-ee2cxqo0/build/full/LeanGoals.lean:106`<br>Directed idle, simultaneous cancellation, preserved entry, reset interruption and first fresh walk. |

## Lean files

| File | Purpose | Goal | Compilation | Matched evidence |
| --- | --- | --- | --- | --- |
| `LeanGoals.lean` | Model-specific custom proposition definitions | `helper` | compiled | — |
| `proof_goal_lookup.lean` | [FG-CORE/FC-LOOKUP/CK-LOOKUP-HIT] Directed host 4K cold, refill, indexed hit, invalid sibling and tag miss. | `lean_goal_lookup` | compiled | `RTL2LeanProofs.lean_goal_lookup` · accepted |
| `proof_goal_priority.lean` | [FG-CORE/FC-LOOKUP/CK-PREFAULT] Directed next-cycle PF, GPF, AF priority and legal boundary. | `lean_goal_priority` | compiled | `RTL2LeanProofs.lean_goal_priority` · accepted |
| `proof_goal_steer.lean` | [FG-CORE/FC-LOOKUP/CK-RESP-STEER] Directed bare back-to-back addresses, guest-only translation, page offset and PBMT. | `lean_goal_steer` | compiled | `RTL2LeanProofs.lean_goal_steer` · accepted |
| `proof_goal_permissions.lean` | [FG-CORE/FC-FAULT/CK-FAULT] Directed leaf, U page, no accessed bit, AF, fake and nonleaf at bypass and storage. | `lean_goal_permissions` | compiled | `RTL2LeanProofs.lean_goal_permissions` · accepted |
| `proof_goal_bypass.lean` | [FG-CORE/FC-PTW/CK-PTW-BYPASS] Directed registered bypass, stored address and suppressed-write expiry. | `lean_goal_bypass` | compiled | `RTL2LeanProofs.lean_goal_bypass` · accepted |
| `proof_goal_invalidate.lean` | [FG-CORE/FC-REFILL/CK-REFILL-SFENCE] Directed host global invalidate after hit and two-cycle delayed CSR/fence write collisions. | `lean_goal_invalidate` | compiled | `RTL2LeanProofs.lean_goal_invalidate` · accepted |
| `proof_goal_gpa.lean` | [FG-CORE/FC-REFILL/CK-GPA] Directed two-stage leaf GPF, stored hit requesting GPA and matching getGpa return. | `lean_goal_gpa` | compiled | `RTL2LeanProofs.lean_goal_gpa` · accepted |
| `proof_goal_recover.lean` | [FG-RECOVERY/FC-RECOVERY/CK-RECOVERY] Directed idle, simultaneous cancellation, preserved entry, reset interruption and first fresh walk. | `lean_goal_recover` | compiled | `RTL2LeanProofs.lean_goal_recover` · accepted |
| `proof_goal_modes.lean` | [FG-CORE/FC-LOOKUP/CK-COVER-CONFIG] Concrete accepted requests for 2 host, 2 VS, 2 G and 4 combined modes. | `lean_goal_modes` | compiled | `RTL2LeanProofs.lean_goal_modes` · accepted |
| `proof_goal_wait.lean` | [FG-CORE/FC-PTW/CK-COVER-BOUNDARY] Directed repeated misses with 1, 2, 5 cycle PTW delays and simultaneous flush. | `lean_goal_wait` | compiled | `RTL2LeanProofs.lean_goal_wait` · accepted |
| `proof_goal_capacity.lean` | [FG-CORE/FC-PTW/CK-COVER-BOUNDARY] Directed 64 distinct cold refills, then 48 distinct resident translations with individual PPN comparison. | `lean_goal_capacity` | compiled | `RTL2LeanProofs.lean_goal_capacity` · accepted |
| `proof_goal_virtual.lean` | [FG-CORE/FC-REFILL/CK-REFILL-SFENCE] Directed non-global combined translation: VMID and ASID match, mismatch and wildcard. | `lean_goal_virtual` | compiled | `RTL2LeanProofs.lean_goal_virtual` · accepted |
