> 仅检查锁定的局部计划。整模块状态见 verify-spec 的 module_result.json。


# PortCheck verification map

Plan `@PROJECTS@/rtl2lean-verify/dtlb_prefetch/ports/plan_functions.md`
Model `@PROJECTS@/rtl2lean-verify/dtlb_prefetch/ports/model`
Timebase `rising_edge`
Lean exit `0` · Verification exit `0`

Mapped **3/3** · Goal checkpoints resolved **3/3** · Environment only **0** (excluded from proof counts)

| Checkpoint | Plan line | Status | Goal · status · source |
| --- | ---: | --- | --- |
| `FG-CORE/FC-RESP-CONTRACT/CK-RESP-VALID` | 9 | resolved | `p0_goal_latency` (assert) · proven · `@PROJECTS@/rtl2lean-verify/dtlb_prefetch/ports/checks/top_ports.sv:168`<br>Each lane returns exactly the preceding sampled request outside reset. |
| `FG-CORE/FC-RESET/CK-RESET` | 15 | resolved | `p1_goal_clear` (assert) · proven · `@PROJECTS@/rtl2lean-verify/dtlb_prefetch/ports/checks/top_ports.sv:170`<br>Reset clears all response valid bits including the first released sample. |
| `FG-CORE/FC-PMP/CK-PMP` | 21 | resolved | `p2_goal_mirror` (assert) · proven · `@PROJECTS@/rtl2lean-verify/dtlb_prefetch/ports/checks/top_ports.sv:172`<br>PMP tracks all response addresses and valids and the two-edge delayed mode. |

## Lean files

| File | Purpose | Goal | Compilation | Matched evidence |
| --- | --- | --- | --- | --- |
| `support_eval.lean` | Definitional equality for private evaluation function | `helper` | compiled | — |
| `support_history.lean` | Inductive relation between sampled history and packed registers | `helper` | compiled | — |
| `proof_latency.lean` | Three lane response timing | `p0_goal_latency` | compiled | `RTL2LeanProofs.p0_goal_latency` · accepted |
| `proof_clear.lean` | Response reset | `p1_goal_clear` | compiled | `RTL2LeanProofs.p1_goal_clear` · accepted |
| `proof_mirror.lean` | PMP address valid and mode | `p2_goal_mirror` | compiled | `RTL2LeanProofs.p2_goal_mirror` · accepted |
