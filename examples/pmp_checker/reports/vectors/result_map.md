> 仅检查锁定的局部计划。整模块状态见 verify-spec 的 module_result.json。


# Monitor verification map

Plan `@PROJECTS@/rtl2lean-verify/pmp_checker/vectors/plan_functions.md`
Model `@PROJECTS@/rtl2lean-verify/pmp_checker/vectors/model`
Timebase `global_timestep`
Lean exit `1` · Verification exit `1`

Mapped **4/4** · Goal checkpoints resolved **3/4** · Environment only **0** (excluded from proof counts)

| Checkpoint | Plan line | Status | Goal · status · source |
| --- | ---: | --- | --- |
| `FG-CORE/FC-PMP-MATCH/CK-PMP-HIT` | 4 | counterexample | `p0_goal_strict0` (assert) · counterexample at cycle 0 · `@PROJECTS@/rtl2lean-verify/pmp_checker/vectors/checks/Monitor.sv:496`<br>P134 mode 10 must miss with non-M read<br>`p1_goal_strict1` (assert) · counterexample at cycle 0 · `@PROJECTS@/rtl2lean-verify/pmp_checker/vectors/checks/Monitor.sv:498`<br>P140 all ones must miss unequal base with non-M read |
| `FG-CORE/FC-PMP-MATCH/CK-CLINT-WINDOW` | 7 | resolved | `p2_goal_window2` (cover) · covered at cycle 0 · `@PROJECTS@/rtl2lean-verify/pmp_checker/vectors/checks/Monitor.sv:500`<br>Window sample 2 with cache and read scoreboard<br>`p3_goal_window3` (cover) · covered at cycle 0 · `@PROJECTS@/rtl2lean-verify/pmp_checker/vectors/checks/Monitor.sv:502`<br>Window sample 3 with cache and read scoreboard<br>`p4_goal_window4` (cover) · covered at cycle 0 · `@PROJECTS@/rtl2lean-verify/pmp_checker/vectors/checks/Monitor.sv:504`<br>Window sample 4 with cache and read scoreboard<br>`p5_goal_window5` (cover) · covered at cycle 0 · `@PROJECTS@/rtl2lean-verify/pmp_checker/vectors/checks/Monitor.sv:506`<br>Window sample 5 with cache and read scoreboard |
| `FG-CORE/FC-PMP-VERDICT/CK-PRIORITY` | 13 | resolved | `p6_goal_priority` (cover) · covered at cycle 0 · `@PROJECTS@/rtl2lean-verify/pmp_checker/vectors/checks/Monitor.sv:508`<br>Both banks overlap, entry zero permits read and execution, cache and atomic |
| `FG-CORE/FC-FAULT/CK-COVER-BOUNDARY` | 16 | resolved | `p7_goal_edge7` (cover) · covered at cycle 0 · `@PROJECTS@/rtl2lean-verify/pmp_checker/vectors/checks/Monitor.sv:510`<br>Boundary 7 with response scoreboard<br>`p8_goal_edge8` (cover) · covered at cycle 0 · `@PROJECTS@/rtl2lean-verify/pmp_checker/vectors/checks/Monitor.sv:512`<br>Boundary 8 with response scoreboard<br>`p9_goal_edge9` (cover) · covered at cycle 0 · `@PROJECTS@/rtl2lean-verify/pmp_checker/vectors/checks/Monitor.sv:514`<br>Boundary 9 with response scoreboard<br>`p10_goal_edge10` (cover) · covered at cycle 0 · `@PROJECTS@/rtl2lean-verify/pmp_checker/vectors/checks/Monitor.sv:516`<br>Boundary 10 with response scoreboard<br>`p11_goal_edge11` (cover) · covered at cycle 0 · `@PROJECTS@/rtl2lean-verify/pmp_checker/vectors/checks/Monitor.sv:518`<br>Boundary 11 with response scoreboard |

## Lean files

| File | Purpose | Goal | Compilation | Matched evidence |
| --- | --- | --- | --- | --- |
| `proof_p0_goal_strict0.lean` | [FG-CORE/FC-PMP-MATCH/CK-PMP-HIT] P134 mode 10 must miss with non-M read | `p0_goal_strict0` | compiled | `RTL2LeanProofs.p0_goal_strict0_counterexample` · accepted |
| `proof_p1_goal_strict1.lean` | [FG-CORE/FC-PMP-MATCH/CK-PMP-HIT] P140 all ones must miss unequal base with non-M read | `p1_goal_strict1` | compiled | `RTL2LeanProofs.p1_goal_strict1_counterexample` · accepted |
| `proof_p2_goal_window2.lean` | [FG-CORE/FC-PMP-MATCH/CK-CLINT-WINDOW] Window sample 2 with cache and read scoreboard | `p2_goal_window2` | compiled | `RTL2LeanProofs.p2_goal_window2_witness` · accepted |
| `proof_p3_goal_window3.lean` | [FG-CORE/FC-PMP-MATCH/CK-CLINT-WINDOW] Window sample 3 with cache and read scoreboard | `p3_goal_window3` | compiled | `RTL2LeanProofs.p3_goal_window3_witness` · accepted |
| `proof_p4_goal_window4.lean` | [FG-CORE/FC-PMP-MATCH/CK-CLINT-WINDOW] Window sample 4 with cache and read scoreboard | `p4_goal_window4` | compiled | `RTL2LeanProofs.p4_goal_window4_witness` · accepted |
| `proof_p5_goal_window5.lean` | [FG-CORE/FC-PMP-MATCH/CK-CLINT-WINDOW] Window sample 5 with cache and read scoreboard | `p5_goal_window5` | compiled | `RTL2LeanProofs.p5_goal_window5_witness` · accepted |
| `proof_p6_goal_priority.lean` | [FG-CORE/FC-PMP-VERDICT/CK-PRIORITY] Both banks overlap, entry zero permits read and execution, cache and atomic | `p6_goal_priority` | compiled | `RTL2LeanProofs.p6_goal_priority_witness` · accepted |
| `proof_p7_goal_edge7.lean` | [FG-CORE/FC-FAULT/CK-COVER-BOUNDARY] Boundary 7 with response scoreboard | `p7_goal_edge7` | compiled | `RTL2LeanProofs.p7_goal_edge7_witness` · accepted |
| `proof_p8_goal_edge8.lean` | [FG-CORE/FC-FAULT/CK-COVER-BOUNDARY] Boundary 8 with response scoreboard | `p8_goal_edge8` | compiled | `RTL2LeanProofs.p8_goal_edge8_witness` · accepted |
| `proof_p9_goal_edge9.lean` | [FG-CORE/FC-FAULT/CK-COVER-BOUNDARY] Boundary 9 with response scoreboard | `p9_goal_edge9` | compiled | `RTL2LeanProofs.p9_goal_edge9_witness` · accepted |
| `proof_p10_goal_edge10.lean` | [FG-CORE/FC-FAULT/CK-COVER-BOUNDARY] Boundary 10 with response scoreboard | `p10_goal_edge10` | compiled | `RTL2LeanProofs.p10_goal_edge10_witness` · accepted |
| `proof_p11_goal_edge11.lean` | [FG-CORE/FC-FAULT/CK-COVER-BOUNDARY] Boundary 11 with response scoreboard | `p11_goal_edge11` | compiled | `RTL2LeanProofs.p11_goal_edge11_witness` · accepted |
