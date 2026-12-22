> 仅检查锁定的局部计划。整模块状态见 verify-spec 的 module_result.json。


# Monitor verification map

Plan `@PROJECTS@/rtl2lean-verify/pmp_checker/indexed/plan_functions.md`
Model `@PROJECTS@/rtl2lean-verify/pmp_checker/indexed/model`
Timebase `global_timestep`
Lean exit `0` · Verification exit `0`

Mapped **2/2** · Goal checkpoints resolved **2/2** · Environment only **0** (excluded from proof counts)

| Checkpoint | Plan line | Status | Goal · status · source |
| --- | ---: | --- | --- |
| `FG-CORE/FC-PMP-MATCH/CK-PMP-HIT` | 4 | resolved | `p0_goal_pmpindex` (assert) · proven · `@PROJECTS@/rtl2lean-verify/pmp_checker/indexed/checks/Monitor.sv:496`<br>PMP all 32 indices OFF TOR NAPOT debug and overlap output checks |
| `FG-CORE/FC-PMA-MATCH/CK-PMA-HIT` | 7 | resolved | `p1_goal_pmaindex` (assert) · proven · `@PROJECTS@/rtl2lean-verify/pmp_checker/indexed/checks/Monitor.sv:498`<br>PMA all 32 indices OFF TOR NAPOT debug and overlap output checks |

## Lean files

| File | Purpose | Goal | Compilation | Matched evidence |
| --- | --- | --- | --- | --- |
| `support_all.lean` | Exhaustive slice input proof | `helper` | compiled | — |
| `proof_p0_goal_pmpindex.lean` | [FG-CORE/FC-PMP-MATCH/CK-PMP-HIT] PMP all 32 indices OFF TOR NAPOT debug and overlap output checks | `p0_goal_pmpindex` | compiled | `RTL2LeanProofs.p0_goal_pmpindex` · accepted |
| `proof_p1_goal_pmaindex.lean` | [FG-CORE/FC-PMA-MATCH/CK-PMA-HIT] PMA all 32 indices OFF TOR NAPOT debug and overlap output checks | `p1_goal_pmaindex` | compiled | `RTL2LeanProofs.p1_goal_pmaindex` · accepted |
