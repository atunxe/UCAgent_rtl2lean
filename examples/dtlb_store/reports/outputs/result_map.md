> 仅检查锁定的局部计划。整模块状态见 verify-spec 的 module_result.json。


# top_store verification map

Plan `@PROJECTS@/rtl2lean-verify/dtlb_store/plan_functions.md`
Model `@PROJECTS@/rtl2lean-verify/dtlb_store/build/cone`
Timebase `rising_edge`
Lean exit `0` · Verification exit `0`

Mapped **4/4** · Goal checkpoints resolved **4/4** · Environment only **0** (excluded from proof counts)

| Checkpoint | Plan line | Status | Goal · status · source |
| --- | ---: | --- | --- |
| `FG-CORE/FC-TRANSLATE/CK-EVENT-TRANSLATE` | 9 | resolved | `p0_goal_latency` (assert) · proven · `@PROJECTS@/rtl2lean-verify/dtlb_store/checks/top_store.sv:183`<br>Both response valids follow prior requests outside reset. |
| `FG-CORE/FC-PMP/CK-PMP` | 15 | resolved | `p2_goal_mirror` (assert) · proven · `@PROJECTS@/rtl2lean-verify/dtlb_store/checks/top_store.sv:187`<br>Both PMP ports mirror response valid and physical address.<br>`p3_goal_commands` (assert) · proven · `@PROJECTS@/rtl2lean-verify/dtlb_store/checks/top_store.sv:189`<br>Valid PMP commands match the previous input transactions. |
| `FG-CORE/FC-PERF/CK-PERF` | 21 | resolved | `p4_goal_width` (assert) · proven · `@PROJECTS@/rtl2lean-verify/dtlb_store/checks/top_store.sv:191`<br>Both event samples are zero extended from two bits. |
| `FG-RECOVERY/FC-RECOVERY/CK-RESET` | 29 | resolved | `p1_goal_reset` (assert) · proven · `@PROJECTS@/rtl2lean-verify/dtlb_store/checks/top_store.sv:185`<br>Active reset suppresses both response valids. |

## Lean files

| File | Purpose | Goal | Compilation | Matched evidence |
| --- | --- | --- | --- | --- |
| `StoreBridge.lean` | Checked register bridge, initial and step lemmas | `helper` | compiled | — |
| `proof_p0_goal_latency.lean` | Prove p0_goal_latency on every admissible prefix | `p0_goal_latency` | compiled | `RTL2LeanProofs.p0_goal_latency` · accepted |
| `proof_p1_goal_reset.lean` | Prove p1_goal_reset on every admissible prefix | `p1_goal_reset` | compiled | `RTL2LeanProofs.p1_goal_reset` · accepted |
| `proof_p2_goal_mirror.lean` | Prove p2_goal_mirror on every admissible prefix | `p2_goal_mirror` | compiled | `RTL2LeanProofs.p2_goal_mirror` · accepted |
| `proof_p3_goal_commands.lean` | Prove p3_goal_commands on every admissible prefix | `p3_goal_commands` | compiled | `RTL2LeanProofs.p3_goal_commands` · accepted |
| `proof_p4_goal_width.lean` | Prove p4_goal_width on every admissible prefix | `p4_goal_width` | compiled | `RTL2LeanProofs.p4_goal_width` · accepted |
