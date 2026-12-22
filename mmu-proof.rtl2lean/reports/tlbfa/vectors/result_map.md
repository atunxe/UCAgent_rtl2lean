> 仅检查锁定的局部计划。整模块状态见 verify-spec 的 module_result.json。


# TLBFA verification map

Plan `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/tlbfa/attempt-zb24gvnp/plan_functions.md`
Model `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/tlbfa/attempt-zb24gvnp/build/full`
Timebase `rising_edge`
Lean exit `0` · Verification exit `3`

Mapped **3/6** · Goal checkpoints resolved **3/6** · Environment only **0** (excluded from proof counts)

| Checkpoint | Plan line | Status | Goal · status · source |
| --- | ---: | --- | --- |
| `FG-API/FC-INPUT-CONTRACT/CK-API-INPUT` | 9 | missing | — |
| `FG-CORE/FC-BEHAVIOR/CK-EVENT-RESULT` | 17 | resolved | `lean_goal_modes` (lean · custom) · proven · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/tlbfa/attempt-zb24gvnp/build/full/LeanGoals.lean:49`<br>CASE-NORMAL: four representative leaf translations and mismatched category misses from a zero seed. |
| `FG-CORE/FC-BEHAVIOR/CK-REFILL-VISIBLE` | 21 | resolved | `lean_goal_selectors` (lean · custom) · proven · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/tlbfa/attempt-zb24gvnp/build/full/LeanGoals.lean:51`<br>CASE-BOUNDARY: sweep 64 selectors with fixed leaf, replacement, simultaneous read and readback from a zero seed. |
| `FG-CORE/FC-BEHAVIOR/CK-COVER-BOUNDARY` | 25 | missing | — |
| `FG-RECOVERY/FC-RECOVERY/CK-RECOVERY` | 33 | resolved | `lean_goal_fences` (lean · custom) · proven · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/tlbfa/attempt-zb24gvnp/build/full/LeanGoals.lean:53`<br>CASE-RECOVERY: three whole-space fences with and without a colliding fill from a zero seed. |
| `FG-RECOVERY/FC-RECOVERY/CK-RESET` | 37 | missing | — |

## Lean files

| File | Purpose | Goal | Compilation | Matched evidence |
| --- | --- | --- | --- | --- |
| `LeanGoals.lean` | Staged custom propositions and shared transaction definitions | `helper` | compiled | — |
| `proof_modes.lean` | Four modes plus diagnostic reset continuation | `lean_goal_modes` | compiled | `RTL2LeanProofs.lean_goal_modes` · accepted |
| `proof_selectors.lean` | 64 selector directed sweep | `lean_goal_selectors` | compiled | `RTL2LeanProofs.lean_goal_selectors` · accepted |
| `proof_fences.lean` | Six directed fence sequences | `lean_goal_fences` | compiled | `RTL2LeanProofs.lean_goal_fences` · accepted |
