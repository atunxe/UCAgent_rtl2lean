> 仅检查锁定的局部计划。整模块状态见 verify-spec 的 module_result.json。


# AccessCheck verification map

Plan `@PROJECTS@/rtl2lean-verify/dtlb_prefetch/access/plan_functions.md`
Model `@PROJECTS@/rtl2lean-verify/dtlb_prefetch/access/model`
Timebase `rising_edge`
Lean exit `1` · Verification exit `1`

Mapped **2/2** · Goal checkpoints resolved **1/2** · Environment only **0** (excluded from proof counts)

| Checkpoint | Plan line | Status | Goal · status · source |
| --- | ---: | --- | --- |
| `FG-CORE/FC-PERM/CK-ACCESS-FAULT` | 9 | resolved | `p0_goal_fault` (assert) · proven · `@PROJECTS@/rtl2lean-verify/dtlb_prefetch/access/checks/top_access.sv:52`<br>Load fault priority AF then leaf PF then guest PF with read and accessed permission. |
| `FG-CORE/FC-TYPE/CK-PBMT` | 15 | counterexample | `p1_goal_pbmt` (assert) · counterexample at cycle 0 · `@PROJECTS@/rtl2lean-verify/dtlb_prefetch/access/checks/top_access.sv:54`<br>Nonzero S2 memory type takes priority for two-stage translation. |

## Lean files

| File | Purpose | Goal | Compilation | Matched evidence |
| --- | --- | --- | --- | --- |
| `proof_pbmt.lean` | S1=1 S2=2 dual-stage priority conflict | `p1_goal_pbmt` | compiled | `RTL2LeanProofs.p1_goal_pbmt_counterexample` · accepted |
| `proof_fault.lean` | Load fault truth table | `p0_goal_fault` | compiled | `RTL2LeanProofs.p0_goal_fault` · accepted |
