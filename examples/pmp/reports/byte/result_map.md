> 仅检查锁定的局部计划。整模块状态见 verify-spec 的 module_result.json。


# ByteCheck verification map

Plan `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/pmp/attempt-gyckgv4i/byte/plan_functions.md`
Model `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/pmp/attempt-gyckgv4i/build/byte2`
Timebase `rising_edge`
Lean exit `0` · Verification exit `0`

Mapped **6/6** · Goal checkpoints resolved **6/6** · Environment only **0** (excluded from proof counts)

| Checkpoint | Plan line | Status | Goal · status · source |
| --- | ---: | --- | --- |
| `FG-API/FC-CSR-CONTRACT/CK-CSR-CAPTURE` | 9 | resolved | `lean_goal_capture` (lean · custom) · proven · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/pmp/attempt-gyckgv4i/build/byte2/LeanGoals.lean:15`<br>Entry zero: capture CSR strobe and payload. |
| `FG-API/FC-CSR-CONTRACT/CK-NO-EFFECT` | 13 | resolved | `lean_goal_hold` (lean · custom) · proven · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/pmp/attempt-gyckgv4i/build/byte2/LeanGoals.lean:23`<br>Entry zero: no pending selection holds. |
| `FG-API/FC-OUTPUT-MAP/CK-OUTPUT-MAP` | 19 | resolved | `lean_goal_view` (lean · custom) · proven · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/pmp/attempt-gyckgv4i/build/byte2/LeanGoals.lean:30`<br>Entry zero: all visible configuration bits. |
| `FG-CORE/FC-PMP-CONFIG/CK-PMP-CFG` | 27 | resolved | `lean_goal_normal` (lean · custom) · proven · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/pmp/attempt-gyckgv4i/build/byte2/LeanGoals.lean:20`<br>Entry zero: commit normalized configuration. |
| `FG-LOCK/FC-LOCK-IMMUTABILITY/CK-PMP-LOCK` | 35 | resolved | `lean_goal_lock` (lean · custom) · proven · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/pmp/attempt-gyckgv4i/build/byte2/LeanGoals.lean:25`<br>Entry zero: lock persists with all permissions. |
| `FG-RECOVERY/FC-RESET-RECOVERY/CK-RESET` | 43 | resolved | `lean_goal_clear` (lean · custom) · proven · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/pmp/attempt-gyckgv4i/build/byte2/LeanGoals.lean:27`<br>Entry zero: reset cancels and clears even without an edge. |

## Lean files

| File | Purpose | Goal | Compilation | Matched evidence |
| --- | --- | --- | --- | --- |
| `LeanGoals.lean` | Model custom goal definitions | `helper` | compiled | — |
| `support_byte.lean` | Definitional projection of the generated step and settle; verified bit packing | `helper` | compiled | — |
| `proof_capture.lean` | PMP entry 0 capture | `lean_goal_capture` | compiled | `RTL2LeanProofs.lean_goal_capture` · accepted |
| `proof_normal.lean` | PMP entry 0 normal | `lean_goal_normal` | compiled | `RTL2LeanProofs.lean_goal_normal` · accepted |
| `proof_hold.lean` | PMP entry 0 hold | `lean_goal_hold` | compiled | `RTL2LeanProofs.lean_goal_hold` · accepted |
| `proof_lock.lean` | PMP entry 0 lock | `lean_goal_lock` | compiled | `RTL2LeanProofs.lean_goal_lock` · accepted |
| `proof_clear.lean` | PMP entry 0 clear | `lean_goal_clear` | compiled | `RTL2LeanProofs.lean_goal_clear` · accepted |
| `proof_view.lean` | PMP entry 0 view | `lean_goal_view` | compiled | `RTL2LeanProofs.lean_goal_view` · accepted |

## Diagnostics

- `lean_warning` unused variable `n22`
note: this linter can be disabled with `set_option linter.unusedVariables false` · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/pmp/attempt-gyckgv4i/byte/checks/support_byte.lean`
- `lean_warning` unused variable `n23`
note: this linter can be disabled with `set_option linter.unusedVariables false` · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/pmp/attempt-gyckgv4i/byte/checks/support_byte.lean`
- `lean_warning` unused variable `n25`
note: this linter can be disabled with `set_option linter.unusedVariables false` · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/pmp/attempt-gyckgv4i/byte/checks/support_byte.lean`
- `lean_warning` unused variable `n26`
note: this linter can be disabled with `set_option linter.unusedVariables false` · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/pmp/attempt-gyckgv4i/byte/checks/support_byte.lean`
- `lean_warning` unused variable `n27`
note: this linter can be disabled with `set_option linter.unusedVariables false` · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/pmp/attempt-gyckgv4i/byte/checks/support_byte.lean`
- `lean_warning` unused variable `n28`
note: this linter can be disabled with `set_option linter.unusedVariables false` · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/pmp/attempt-gyckgv4i/byte/checks/support_byte.lean`
- `lean_warning` unused variable `n29`
note: this linter can be disabled with `set_option linter.unusedVariables false` · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/pmp/attempt-gyckgv4i/byte/checks/support_byte.lean`
- `lean_warning` unused variable `n30`
note: this linter can be disabled with `set_option linter.unusedVariables false` · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/pmp/attempt-gyckgv4i/byte/checks/support_byte.lean`
- `lean_warning` unused variable `n31`
note: this linter can be disabled with `set_option linter.unusedVariables false` · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/pmp/attempt-gyckgv4i/byte/checks/support_byte.lean`
- `lean_warning` unused variable `n32`
note: this linter can be disabled with `set_option linter.unusedVariables false` · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/pmp/attempt-gyckgv4i/byte/checks/support_byte.lean`
- `lean_warning` unused variable `n33`
note: this linter can be disabled with `set_option linter.unusedVariables false` · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/pmp/attempt-gyckgv4i/byte/checks/support_byte.lean`
- `lean_warning` unused variable `n34`
note: this linter can be disabled with `set_option linter.unusedVariables false` · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/pmp/attempt-gyckgv4i/byte/checks/support_byte.lean`
- `lean_warning` unused variable `n35`
note: this linter can be disabled with `set_option linter.unusedVariables false` · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/pmp/attempt-gyckgv4i/byte/checks/support_byte.lean`
- `lean_warning` unused variable `n36`
note: this linter can be disabled with `set_option linter.unusedVariables false` · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/pmp/attempt-gyckgv4i/byte/checks/support_byte.lean`
- `lean_warning` unused variable `n37`
note: this linter can be disabled with `set_option linter.unusedVariables false` · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/pmp/attempt-gyckgv4i/byte/checks/support_byte.lean`
- `lean_warning` unused variable `n38`
note: this linter can be disabled with `set_option linter.unusedVariables false` · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/pmp/attempt-gyckgv4i/byte/checks/support_byte.lean`
- `lean_warning` unused variable `n39`
note: this linter can be disabled with `set_option linter.unusedVariables false` · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/pmp/attempt-gyckgv4i/byte/checks/support_byte.lean`
- `lean_warning` unused variable `n40`
note: this linter can be disabled with `set_option linter.unusedVariables false` · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/pmp/attempt-gyckgv4i/byte/checks/support_byte.lean`
- `lean_warning` unused variable `n41`
note: this linter can be disabled with `set_option linter.unusedVariables false` · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/pmp/attempt-gyckgv4i/byte/checks/support_byte.lean`
- `lean_warning` unused variable `n42`
note: this linter can be disabled with `set_option linter.unusedVariables false` · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/pmp/attempt-gyckgv4i/byte/checks/support_byte.lean`
- `lean_warning` unused variable `n43`
note: this linter can be disabled with `set_option linter.unusedVariables false` · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/pmp/attempt-gyckgv4i/byte/checks/support_byte.lean`
- `lean_warning` unused variable `n44`
note: this linter can be disabled with `set_option linter.unusedVariables false` · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/pmp/attempt-gyckgv4i/byte/checks/support_byte.lean`
- `lean_warning` unused variable `n45`
note: this linter can be disabled with `set_option linter.unusedVariables false` · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/pmp/attempt-gyckgv4i/byte/checks/support_byte.lean`
- `lean_warning` unused variable `n46`
note: this linter can be disabled with `set_option linter.unusedVariables false` · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/pmp/attempt-gyckgv4i/byte/checks/support_byte.lean`
- `lean_warning` unused variable `n47`
note: this linter can be disabled with `set_option linter.unusedVariables false` · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/pmp/attempt-gyckgv4i/byte/checks/support_byte.lean`
- `lean_warning` unused variable `n48`
note: this linter can be disabled with `set_option linter.unusedVariables false` · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/pmp/attempt-gyckgv4i/byte/checks/support_byte.lean`
- `lean_warning` unused variable `n49`
note: this linter can be disabled with `set_option linter.unusedVariables false` · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/pmp/attempt-gyckgv4i/byte/checks/support_byte.lean`
- `lean_warning` unused variable `n50`
note: this linter can be disabled with `set_option linter.unusedVariables false` · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/pmp/attempt-gyckgv4i/byte/checks/support_byte.lean`
- `lean_warning` unused variable `n51`
note: this linter can be disabled with `set_option linter.unusedVariables false` · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/pmp/attempt-gyckgv4i/byte/checks/support_byte.lean`
- `lean_warning` unused variable `n52`
note: this linter can be disabled with `set_option linter.unusedVariables false` · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/pmp/attempt-gyckgv4i/byte/checks/support_byte.lean`
- `lean_warning` unused variable `n53`
note: this linter can be disabled with `set_option linter.unusedVariables false` · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/pmp/attempt-gyckgv4i/byte/checks/support_byte.lean`
- `lean_warning` unused variable `n54`
note: this linter can be disabled with `set_option linter.unusedVariables false` · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/pmp/attempt-gyckgv4i/byte/checks/support_byte.lean`
- `lean_warning` unused variable `n55`
note: this linter can be disabled with `set_option linter.unusedVariables false` · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/pmp/attempt-gyckgv4i/byte/checks/support_byte.lean`
- `lean_warning` unused variable `n56`
note: this linter can be disabled with `set_option linter.unusedVariables false` · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/pmp/attempt-gyckgv4i/byte/checks/support_byte.lean`
- `lean_warning` unused variable `n57`
note: this linter can be disabled with `set_option linter.unusedVariables false` · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/pmp/attempt-gyckgv4i/byte/checks/support_byte.lean`
- `lean_warning` unused variable `n58`
note: this linter can be disabled with `set_option linter.unusedVariables false` · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/pmp/attempt-gyckgv4i/byte/checks/support_byte.lean`
- `lean_warning` unused variable `n59`
note: this linter can be disabled with `set_option linter.unusedVariables false` · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/pmp/attempt-gyckgv4i/byte/checks/support_byte.lean`
- `lean_warning` unused variable `n60`
note: this linter can be disabled with `set_option linter.unusedVariables false` · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/pmp/attempt-gyckgv4i/byte/checks/support_byte.lean`
- `lean_warning` unused variable `n61`
note: this linter can be disabled with `set_option linter.unusedVariables false` · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/pmp/attempt-gyckgv4i/byte/checks/support_byte.lean`
- `lean_warning` unused variable `n62`
note: this linter can be disabled with `set_option linter.unusedVariables false` · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/pmp/attempt-gyckgv4i/byte/checks/support_byte.lean`
- `lean_warning` unused variable `n63`
note: this linter can be disabled with `set_option linter.unusedVariables false` · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/pmp/attempt-gyckgv4i/byte/checks/support_byte.lean`
- `lean_warning` unused variable `n64`
note: this linter can be disabled with `set_option linter.unusedVariables false` · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/pmp/attempt-gyckgv4i/byte/checks/support_byte.lean`
- `lean_warning` unused variable `n65`
note: this linter can be disabled with `set_option linter.unusedVariables false` · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/pmp/attempt-gyckgv4i/byte/checks/support_byte.lean`
- `lean_warning` unused variable `n66`
note: this linter can be disabled with `set_option linter.unusedVariables false` · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/pmp/attempt-gyckgv4i/byte/checks/support_byte.lean`
- `lean_warning` unused variable `n67`
note: this linter can be disabled with `set_option linter.unusedVariables false` · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/pmp/attempt-gyckgv4i/byte/checks/support_byte.lean`
- `lean_warning` unused variable `n68`
note: this linter can be disabled with `set_option linter.unusedVariables false` · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/pmp/attempt-gyckgv4i/byte/checks/support_byte.lean`
- `lean_warning` unused variable `n69`
note: this linter can be disabled with `set_option linter.unusedVariables false` · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/pmp/attempt-gyckgv4i/byte/checks/support_byte.lean`
- `lean_warning` unused variable `n70`
note: this linter can be disabled with `set_option linter.unusedVariables false` · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/pmp/attempt-gyckgv4i/byte/checks/support_byte.lean`
- `lean_warning` unused variable `n71`
note: this linter can be disabled with `set_option linter.unusedVariables false` · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/pmp/attempt-gyckgv4i/byte/checks/support_byte.lean`
- `lean_warning` unused variable `n72`
note: this linter can be disabled with `set_option linter.unusedVariables false` · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/pmp/attempt-gyckgv4i/byte/checks/support_byte.lean`
- `lean_warning` unused variable `n73`
note: this linter can be disabled with `set_option linter.unusedVariables false` · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/pmp/attempt-gyckgv4i/byte/checks/support_byte.lean`
- `lean_warning` unused variable `n74`
note: this linter can be disabled with `set_option linter.unusedVariables false` · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/pmp/attempt-gyckgv4i/byte/checks/support_byte.lean`
- `lean_warning` unused variable `n75`
note: this linter can be disabled with `set_option linter.unusedVariables false` · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/pmp/attempt-gyckgv4i/byte/checks/support_byte.lean`
- `lean_warning` unused variable `n76`
note: this linter can be disabled with `set_option linter.unusedVariables false` · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/pmp/attempt-gyckgv4i/byte/checks/support_byte.lean`
- `lean_warning` unused variable `n77`
note: this linter can be disabled with `set_option linter.unusedVariables false` · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/pmp/attempt-gyckgv4i/byte/checks/support_byte.lean`
- `lean_warning` unused variable `n78`
note: this linter can be disabled with `set_option linter.unusedVariables false` · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/pmp/attempt-gyckgv4i/byte/checks/support_byte.lean`
- `lean_warning` unused variable `n79`
note: this linter can be disabled with `set_option linter.unusedVariables false` · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/pmp/attempt-gyckgv4i/byte/checks/support_byte.lean`
- `lean_warning` unused variable `n80`
note: this linter can be disabled with `set_option linter.unusedVariables false` · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/pmp/attempt-gyckgv4i/byte/checks/support_byte.lean`
