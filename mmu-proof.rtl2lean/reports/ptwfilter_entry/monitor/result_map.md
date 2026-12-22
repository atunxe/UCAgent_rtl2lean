> 仅检查锁定的局部计划。整模块状态见 verify-spec 的 module_result.json。


# EntryCheck verification map

Plan `@PROJECTS@/rtl2lean-verify/ptwfilter_entry/plan_functions.md`
Model `@PROJECTS@/rtl2lean-verify/ptwfilter_entry/mon`
Timebase `rising_edge`
Lean exit `1` · Verification exit `1`

Mapped **9/9** · Goal checkpoints resolved **3/8** · Environment only **1** (excluded from proof counts)

| Checkpoint | Plan line | Status | Goal · status · source |
| --- | ---: | --- | --- |
| `FG-API/FC-INPUT-CONTRACT/CK-API-INPUT` | 5 | environment | `p0_env_response_mode` (assume) · assumption · `@PROJECTS@/rtl2lean-verify/ptwfilter_entry/checks/check_entry.sv:87`<br>response mode |
| `FG-CORE/FC-ISSUE/CK-ISSUE` | 9 | counterexample | `p1_goal_stall_hold` (assert) · counterexample at cycle 4 · `@PROJECTS@/rtl2lean-verify/ptwfilter_entry/checks/check_entry.sv:89`<br>stall hold |
| `FG-CORE/FC-BEHAVIOR/CK-ACCEPT` | 12 | counterexample | `p3_goal_fine_page_accept` (assert) · counterexample at cycle 3 · `@PROJECTS@/rtl2lean-verify/ptwfilter_entry/checks/check_entry.sv:93`<br>fine page accept |
| `FG-CORE/FC-BEHAVIOR/CK-REFILL` | 14 | counterexample | `p2_goal_gpa_needs_hit` (assert) · counterexample at cycle 15 · `@PROJECTS@/rtl2lean-verify/ptwfilter_entry/checks/check_entry.sv:91`<br>gpa needs hit |
| `FG-CORE/FC-BEHAVIOR/CK-SUPPRESS` | 16 | resolved | `p7_goal_covered_zero` (assert) · proven · `@PROJECTS@/rtl2lean-verify/ptwfilter_entry/checks/check_entry.sv:101`<br>covered zero |
| `FG-CORE/FC-BEHAVIOR/CK-HINT` | 18 | counterexample | `p4_goal_fine_page_hint` (assert) · counterexample at cycle 2 · `@PROJECTS@/rtl2lean-verify/ptwfilter_entry/checks/check_entry.sv:95`<br>fine page hint |
| `FG-CORE/FC-BEHAVIOR/CK-FAST` | 20 | resolved | `p6_goal_fast_requires_previous` (assert) · proven · `@PROJECTS@/rtl2lean-verify/ptwfilter_entry/checks/check_entry.sv:99`<br>fast requires previous |
| `FG-CORE/FC-BEHAVIOR/CK-COVER-BOUNDARY` | 22 | resolved | `p8_goal_bank_full` (cover) · covered at cycle 10 · `@PROJECTS@/rtl2lean-verify/ptwfilter_entry/checks/check_entry.sv:103`<br>bank full<br>`p9_goal_four_issue_candidates` (cover) · covered at cycle 2 · `@PROJECTS@/rtl2lean-verify/ptwfilter_entry/checks/check_entry.sv:105`<br>four issue candidates<br>`p10_goal_multi` (cover) · covered at cycle 4 · `@PROJECTS@/rtl2lean-verify/ptwfilter_entry/checks/check_entry.sv:107`<br>multi<br>`p11_goal_suppressed` (cover) · covered at cycle 3 · `@PROJECTS@/rtl2lean-verify/ptwfilter_entry/checks/check_entry.sv:109`<br>suppressed |
| `FG-RECOVERY/FC-RECOVERY/CK-FLUSH` | 26 | counterexample | `p5_goal_no_stale_completion` (assert) · counterexample at cycle 15 · `@PROJECTS@/rtl2lean-verify/ptwfilter_entry/checks/check_entry.sv:97`<br>no stale completion |

## Lean files

| File | Purpose | Goal | Compilation | Matched evidence |
| --- | --- | --- | --- | --- |
| `proof_goal_stall_hold.lean` | [FG-CORE/FC-ISSUE/CK-ISSUE] stall hold | `p1_goal_stall_hold` | compiled | `RTL2LeanProofs.p1_goal_stall_hold_counterexample` · accepted |
| `proof_goal_gpa_needs_hit.lean` | [FG-CORE/FC-BEHAVIOR/CK-REFILL] gpa needs hit | `p2_goal_gpa_needs_hit` | compiled | `RTL2LeanProofs.p2_goal_gpa_needs_hit_counterexample` · accepted |
| `proof_goal_fine_page_accept.lean` | [FG-CORE/FC-BEHAVIOR/CK-ACCEPT] fine page accept | `p3_goal_fine_page_accept` | compiled | `RTL2LeanProofs.p3_goal_fine_page_accept_counterexample` · accepted |
| `proof_goal_fine_page_hint.lean` | [FG-CORE/FC-BEHAVIOR/CK-HINT] fine page hint | `p4_goal_fine_page_hint` | compiled | `RTL2LeanProofs.p4_goal_fine_page_hint_counterexample` · accepted |
| `proof_goal_no_stale_completion.lean` | [FG-RECOVERY/FC-RECOVERY/CK-FLUSH] no stale completion | `p5_goal_no_stale_completion` | compiled | `RTL2LeanProofs.p5_goal_no_stale_completion_counterexample` · accepted |
| `proof_goal_bank_full.lean` | [FG-CORE/FC-BEHAVIOR/CK-COVER-BOUNDARY] bank full | `p8_goal_bank_full` | compiled | `RTL2LeanProofs.p8_goal_bank_full_witness` · accepted |
| `proof_goal_four_issue_candidates.lean` | [FG-CORE/FC-BEHAVIOR/CK-COVER-BOUNDARY] four issue candidates | `p9_goal_four_issue_candidates` | compiled | `RTL2LeanProofs.p9_goal_four_issue_candidates_witness` · accepted |
| `proof_goal_multi.lean` | [FG-CORE/FC-BEHAVIOR/CK-COVER-BOUNDARY] multi | `p10_goal_multi` | compiled | `RTL2LeanProofs.p10_goal_multi_witness` · accepted |
| `proof_goal_suppressed.lean` | [FG-CORE/FC-BEHAVIOR/CK-COVER-BOUNDARY] suppressed | `p11_goal_suppressed` | compiled | `RTL2LeanProofs.p11_goal_suppressed_witness` · accepted |
| `support_bridge.lean` | Packed state and checked gate projection: bridge | `helper` | compiled | — |
| `support_gates.lean` | Packed state and checked gate projection: gates | `helper` | compiled | — |
| `proof_p6_goal_fast_requires_previous.lean` | Unbounded invariant on actual transition: p6_goal_fast_requires_previous | `p6_goal_fast_requires_previous` | compiled | `RTL2LeanProofs.p6_goal_fast_requires_previous` · accepted |
| `proof_p7_goal_covered_zero.lean` | Unbounded invariant on actual transition: p7_goal_covered_zero | `p7_goal_covered_zero` | compiled | `RTL2LeanProofs.p7_goal_covered_zero` · accepted |

## Environment

- `p0_env_response_mode` (assume) · [FG-API/FC-INPUT-CONTRACT/CK-API-INPUT] response mode · `@PROJECTS@/rtl2lean-verify/ptwfilter_entry/checks/check_entry.sv:87`
