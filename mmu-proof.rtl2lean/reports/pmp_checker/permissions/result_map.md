> 仅检查锁定的局部计划。整模块状态见 verify-spec 的 module_result.json。


# Monitor verification map

Plan `@PROJECTS@/rtl2lean-verify/pmp_checker/permissions/plan_functions.md`
Model `@PROJECTS@/rtl2lean-verify/pmp_checker/permissions/model`
Timebase `global_timestep`
Lean exit `0` · Verification exit `0`

Mapped **7/7** · Goal checkpoints resolved **7/7** · Environment only **0** (excluded from proof counts)

| Checkpoint | Plan line | Status | Goal · status · source |
| --- | ---: | --- | --- |
| `FG-CORE/FC-FAULT/CK-FAULT` | 4 | resolved | `p0_goal_fault0` (assert) · proven · `@PROJECTS@/rtl2lean-verify/pmp_checker/permissions/checks/Monitor.sv:496`<br>Fault channel 0 equals denial of joint grant for active opcodes<br>`p1_goal_fault1` (assert) · proven · `@PROJECTS@/rtl2lean-verify/pmp_checker/permissions/checks/Monitor.sv:498`<br>Fault channel 1 equals denial of joint grant for active opcodes<br>`p2_goal_fault2` (assert) · proven · `@PROJECTS@/rtl2lean-verify/pmp_checker/permissions/checks/Monitor.sv:500`<br>Fault channel 2 equals denial of joint grant for active opcodes |
| `FG-CORE/FC-CMD-DECODE/CK-CMD-CLASS` | 9 | resolved | `p3_goal_class0` (assert) · proven · `@PROJECTS@/rtl2lean-verify/pmp_checker/permissions/checks/Monitor.sv:502`<br>Class 0 observable on PMA miss and exclusive gating<br>`p4_goal_class1` (assert) · proven · `@PROJECTS@/rtl2lean-verify/pmp_checker/permissions/checks/Monitor.sv:504`<br>Class 1 observable on PMA miss and exclusive gating<br>`p5_goal_class2` (assert) · proven · `@PROJECTS@/rtl2lean-verify/pmp_checker/permissions/checks/Monitor.sv:506`<br>Class 2 observable on PMA miss and exclusive gating |
| `FG-CORE/FC-PMP-VERDICT/CK-PMP-VERDICT` | 14 | resolved | `p6_goal_pmp0` (assert) · proven · `@PROJECTS@/rtl2lean-verify/pmp_checker/permissions/checks/Monitor.sv:508`<br>Expose PMP permission 0 under PMA grant<br>`p7_goal_pmp1` (assert) · proven · `@PROJECTS@/rtl2lean-verify/pmp_checker/permissions/checks/Monitor.sv:510`<br>Expose PMP permission 1 under PMA grant<br>`p8_goal_pmp2` (assert) · proven · `@PROJECTS@/rtl2lean-verify/pmp_checker/permissions/checks/Monitor.sv:512`<br>Expose PMP permission 2 under PMA grant |
| `FG-CORE/FC-PMA-ATTR/CK-PMA-ATTR` | 19 | resolved | `p9_goal_pma0` (assert) · proven · `@PROJECTS@/rtl2lean-verify/pmp_checker/permissions/checks/Monitor.sv:514`<br>Expose PMA attribute 0 under PMP grant<br>`p10_goal_pma1` (assert) · proven · `@PROJECTS@/rtl2lean-verify/pmp_checker/permissions/checks/Monitor.sv:516`<br>Expose PMA attribute 1 under PMP grant<br>`p11_goal_pma2` (assert) · proven · `@PROJECTS@/rtl2lean-verify/pmp_checker/permissions/checks/Monitor.sv:518`<br>Expose PMA attribute 2 under PMP grant |
| `FG-CORE/FC-MMIO/CK-MMIO` | 24 | resolved | `p12_goal_cache` (assert) · proven · `@PROJECTS@/rtl2lean-verify/pmp_checker/permissions/checks/Monitor.sv:520`<br>Cache inverse with no-match fallback |
| `FG-CORE/FC-ATOMIC/CK-ATOMIC` | 27 | resolved | `p13_goal_atom` (assert) · proven · `@PROJECTS@/rtl2lean-verify/pmp_checker/permissions/checks/Monitor.sv:522`<br>Atomic output and faults on disabled atomic commands |
| `FG-CORE/FC-PMA-MATCH/CK-PMA-HIT` | 30 | resolved | `p14_goal_match` (assert) · proven · `@PROJECTS@/rtl2lean-verify/pmp_checker/permissions/checks/Monitor.sv:524`<br>Zero address equal base PMA matches visible through cache and atomic |

## Lean files

| File | Purpose | Goal | Compilation | Matched evidence |
| --- | --- | --- | --- | --- |
| `support_all.lean` | Exhaustive 18 bit input proof | `helper` | compiled | — |
| `proof_p0_goal_fault0.lean` | [FG-CORE/FC-FAULT/CK-FAULT] Fault channel 0 equals denial of joint grant for active opcodes | `p0_goal_fault0` | compiled | `RTL2LeanProofs.p0_goal_fault0` · accepted |
| `proof_p1_goal_fault1.lean` | [FG-CORE/FC-FAULT/CK-FAULT] Fault channel 1 equals denial of joint grant for active opcodes | `p1_goal_fault1` | compiled | `RTL2LeanProofs.p1_goal_fault1` · accepted |
| `proof_p2_goal_fault2.lean` | [FG-CORE/FC-FAULT/CK-FAULT] Fault channel 2 equals denial of joint grant for active opcodes | `p2_goal_fault2` | compiled | `RTL2LeanProofs.p2_goal_fault2` · accepted |
| `proof_p3_goal_class0.lean` | [FG-CORE/FC-CMD-DECODE/CK-CMD-CLASS] Class 0 observable on PMA miss and exclusive gating | `p3_goal_class0` | compiled | `RTL2LeanProofs.p3_goal_class0` · accepted |
| `proof_p4_goal_class1.lean` | [FG-CORE/FC-CMD-DECODE/CK-CMD-CLASS] Class 1 observable on PMA miss and exclusive gating | `p4_goal_class1` | compiled | `RTL2LeanProofs.p4_goal_class1` · accepted |
| `proof_p5_goal_class2.lean` | [FG-CORE/FC-CMD-DECODE/CK-CMD-CLASS] Class 2 observable on PMA miss and exclusive gating | `p5_goal_class2` | compiled | `RTL2LeanProofs.p5_goal_class2` · accepted |
| `proof_p6_goal_pmp0.lean` | [FG-CORE/FC-PMP-VERDICT/CK-PMP-VERDICT] Expose PMP permission 0 under PMA grant | `p6_goal_pmp0` | compiled | `RTL2LeanProofs.p6_goal_pmp0` · accepted |
| `proof_p7_goal_pmp1.lean` | [FG-CORE/FC-PMP-VERDICT/CK-PMP-VERDICT] Expose PMP permission 1 under PMA grant | `p7_goal_pmp1` | compiled | `RTL2LeanProofs.p7_goal_pmp1` · accepted |
| `proof_p8_goal_pmp2.lean` | [FG-CORE/FC-PMP-VERDICT/CK-PMP-VERDICT] Expose PMP permission 2 under PMA grant | `p8_goal_pmp2` | compiled | `RTL2LeanProofs.p8_goal_pmp2` · accepted |
| `proof_p9_goal_pma0.lean` | [FG-CORE/FC-PMA-ATTR/CK-PMA-ATTR] Expose PMA attribute 0 under PMP grant | `p9_goal_pma0` | compiled | `RTL2LeanProofs.p9_goal_pma0` · accepted |
| `proof_p10_goal_pma1.lean` | [FG-CORE/FC-PMA-ATTR/CK-PMA-ATTR] Expose PMA attribute 1 under PMP grant | `p10_goal_pma1` | compiled | `RTL2LeanProofs.p10_goal_pma1` · accepted |
| `proof_p11_goal_pma2.lean` | [FG-CORE/FC-PMA-ATTR/CK-PMA-ATTR] Expose PMA attribute 2 under PMP grant | `p11_goal_pma2` | compiled | `RTL2LeanProofs.p11_goal_pma2` · accepted |
| `proof_p12_goal_cache.lean` | [FG-CORE/FC-MMIO/CK-MMIO] Cache inverse with no-match fallback | `p12_goal_cache` | compiled | `RTL2LeanProofs.p12_goal_cache` · accepted |
| `proof_p13_goal_atom.lean` | [FG-CORE/FC-ATOMIC/CK-ATOMIC] Atomic output and faults on disabled atomic commands | `p13_goal_atom` | compiled | `RTL2LeanProofs.p13_goal_atom` · accepted |
| `proof_p14_goal_match.lean` | [FG-CORE/FC-PMA-MATCH/CK-PMA-HIT] Zero address equal base PMA matches visible through cache and atomic | `p14_goal_match` | compiled | `RTL2LeanProofs.p14_goal_match` · accepted |
