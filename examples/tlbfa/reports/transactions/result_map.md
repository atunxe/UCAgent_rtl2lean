> 仅检查锁定的局部计划。整模块状态见 verify-spec 的 module_result.json。


# Check verification map

Plan `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/tlbfa/attempt-zb24gvnp/plan_functions.md`
Model `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/tlbfa/attempt-zb24gvnp/build/check`
Timebase `rising_edge`
Lean exit `1` · Verification exit `1`

Mapped **5/6** · Goal checkpoints resolved **1/6** · Environment only **0** (excluded from proof counts)

| Checkpoint | Plan line | Status | Goal · status · source |
| --- | ---: | --- | --- |
| `FG-API/FC-INPUT-CONTRACT/CK-API-INPUT` | 9 | missing | — |
| `FG-CORE/FC-BEHAVIOR/CK-EVENT-RESULT` | 17 | open | `p1_goal_result` (assert) · unresolved (`search_disabled`) · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/tlbfa/attempt-zb24gvnp/checks/top.sv:152`<br>Compare registered lookup against independent transaction data including misses. |
| `FG-CORE/FC-BEHAVIOR/CK-REFILL-VISIBLE` | 21 | open | `p2_goal_write` (assert) · unresolved (`search_disabled`) · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/tlbfa/attempt-zb24gvnp/checks/top.sv:154`<br>Check overwrite exclusion, delayed visibility and touch priority.<br>`p10_goal_mask` (cover) · covered at cycle 4 · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/tlbfa/attempt-zb24gvnp/checks/top.sv:170`<br>A hit is masked by replacement. |
| `FG-CORE/FC-BEHAVIOR/CK-COVER-BOUNDARY` | 25 | resolved | `p4_goal_zero` (cover) · covered at cycle 3 · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/tlbfa/attempt-zb24gvnp/checks/top.sv:158`<br>Read back line zero.<br>`p5_goal_last` (cover) · covered at cycle 3 · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/tlbfa/attempt-zb24gvnp/checks/top.sv:160`<br>Read back line 47.<br>`p6_goal_out` (cover) · covered at cycle 4 · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/tlbfa/attempt-zb24gvnp/checks/top.sv:162`<br>Write 48 during a hit and confirm subsequent original data.<br>`p7_goal_merge` (cover) · covered at cycle 4 · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/tlbfa/attempt-zb24gvnp/checks/top.sv:164`<br>Distinct payloads at duplicate tags merge including touch.<br>`p8_goal_cross` (cover) · covered at cycle 3 · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/tlbfa/attempt-zb24gvnp/checks/top.sv:166`<br>Guest-stage query misses a resident S1 mapping. |
| `FG-RECOVERY/FC-RECOVERY/CK-RECOVERY` | 33 | open | `p3_goal_clear` (assert) · unresolved (`search_disabled`) · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/tlbfa/attempt-zb24gvnp/checks/top.sv:156`<br>A matching global invalidation dominates even a simultaneous same-slot write.<br>`p9_goal_collision` (cover) · covered at cycle 5 · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/tlbfa/attempt-zb24gvnp/checks/top.sv:168`<br>Invalidation beats collision in a populated slot. |
| `FG-RECOVERY/FC-RECOVERY/CK-RESET` | 37 | counterexample | `p0_goal_reset` (assert) · counterexample at cycle 4 · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/tlbfa/attempt-zb24gvnp/checks/top.sv:149`<br>Reset and empty release must suppress even a previously registered response. |

## Lean files

| File | Purpose | Goal | Compilation | Matched evidence |
| --- | --- | --- | --- | --- |
| `proof_p0_goal_reset.lean` | Reset-prefixed directed sequence R W Q I R | `p0_goal_reset` | compiled | `RTL2LeanProofs.p0_goal_reset_counterexample` · accepted |
| `proof_p4_goal_zero.lean` | Reset-prefixed directed sequence R W Q I | `p4_goal_zero` | compiled | `RTL2LeanProofs.p4_goal_zero_witness` · accepted |
| `proof_p5_goal_last.lean` | Reset-prefixed directed sequence R L G I | `p5_goal_last` | compiled | `RTL2LeanProofs.p5_goal_last_witness` · accepted |
| `proof_p6_goal_out.lean` | Reset-prefixed directed sequence R W O Q I | `p6_goal_out` | compiled | `RTL2LeanProofs.p6_goal_out_witness` · accepted |
| `proof_p7_goal_merge.lean` | Reset-prefixed directed sequence R W B Q I | `p7_goal_merge` | compiled | `RTL2LeanProofs.p7_goal_merge_witness` · accepted |
| `proof_p8_goal_cross.lean` | Reset-prefixed directed sequence R W G I | `p8_goal_cross` | compiled | `RTL2LeanProofs.p8_goal_cross_witness` · accepted |
| `proof_p9_goal_collision.lean` | Reset-prefixed directed sequence R W Q F Q I | `p9_goal_collision` | compiled | `RTL2LeanProofs.p9_goal_collision_witness` · accepted |
| `proof_p10_goal_mask.lean` | Reset-prefixed directed sequence R W Q M I | `p10_goal_mask` | compiled | `RTL2LeanProofs.p10_goal_mask_witness` · accepted |
