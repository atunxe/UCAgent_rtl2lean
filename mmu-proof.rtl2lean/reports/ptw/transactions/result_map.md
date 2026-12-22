> 仅检查锁定的局部计划。整模块状态见 verify-spec 的 module_result.json。


# PackedWalk verification map

Plan `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/ptw/attempt-nv51gkaw/checks/plan_functions.md`
Model `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/ptw/attempt-nv51gkaw/build/wide`
Timebase `rising_edge`
Lean exit `1` · Verification exit `1`

Mapped **13/13** · Goal checkpoints resolved **2/12** · Environment only **1** (excluded from proof counts)

| Checkpoint | Plan line | Status | Goal · status · source |
| --- | ---: | --- | --- |
| `FG-API/FC-REQUEST-CONTRACT/CK-API-INPUT` | 9 | environment | `p0_env_payload` (assume) · assumption · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/ptw/attempt-nv51gkaw/checks/check_packed_walk.sv:476`<br>Continuing stalled request keeps its payload. |
| `FG-API/FC-REQUEST-CONTRACT/CK-REQ-ACCEPT` | 13 | open | `p1_goal_owner` (assert) · unresolved (`search_disabled`) · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/ptw/attempt-nv51gkaw/checks/check_packed_walk.sv:478`<br>No outgoing transaction without an accepted live request. |
| `FG-CORE/FC-STAGE1/CK-S1-WALK` | 21 | counterexample | `p4_goal_leaf` (assert) · counterexample at cycle 6 · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/ptw/attempt-nv51gkaw/checks/check_packed_walk.sv:484`<br>Aligned readable leaf returns the recorded PPN and read permission without page fault. |
| `FG-CORE/FC-STAGE1/CK-S1-HIT` | 25 | open | `p3_goal_entries` (assert) · unresolved (`search_disabled`) · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/ptw/attempt-nv51gkaw/checks/check_packed_walk.sv:482`<br>All bypass fields and indices match the accepted entries. |
| `FG-CORE/FC-STAGE1/CK-COVER-BOUNDARY` | 29 | resolved | `p12_goal_level0` (cover) · covered at cycle 4 · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/ptw/attempt-nv51gkaw/checks/check_packed_walk.sv:500`<br>Active response backpressure at entry zero level 0.<br>`p13_goal_level1` (cover) · covered at cycle 4 · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/ptw/attempt-nv51gkaw/checks/check_packed_walk.sv:502`<br>Active response backpressure at entry zero level 1.<br>`p14_goal_level2` (cover) · covered at cycle 4 · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/ptw/attempt-nv51gkaw/checks/check_packed_walk.sv:504`<br>Active response backpressure at entry zero level 2.<br>`p15_goal_level3` (cover) · covered at cycle 4 · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/ptw/attempt-nv51gkaw/checks/check_packed_walk.sv:506`<br>Active response backpressure at entry zero level 3. |
| `FG-CORE/FC-STAGE2/CK-GWALK` | 35 | open | `p5_goal_guest` (assert) · unresolved (`search_disabled`) · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/ptw/attempt-nv51gkaw/checks/check_packed_walk.sv:486`<br>A recorded guest page fault reaches the response. |
| `FG-CORE/FC-LLPTW/CK-LLPTW` | 41 | open | `p6_goal_lower` (assert) · unresolved (`search_disabled`) · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/ptw/attempt-nv51gkaw/checks/check_packed_walk.sv:488`<br>Handoff requires a live level one request with matching identity. |
| `FG-CORE/FC-BITMAP/CK-BITMAP` | 47 | open | `p7_goal_bitmap` (assert) · unresolved (`search_disabled`) · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/ptw/attempt-nv51gkaw/checks/check_packed_walk.sv:490`<br>Recorded bitmap failure reaches an ordinary response. |
| `FG-CORE/FC-PMP/CK-PMP` | 53 | open | `p8_goal_denied` (assert) · unresolved (`search_disabled`) · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/ptw/attempt-nv51gkaw/checks/check_packed_walk.sv:492`<br>Denied first ordinary read reports access fault before any PTE return. |
| `FG-CORE/FC-RESPONSE/CK-RESP-RESULT` | 59 | counterexample | `p9_goal_hold` (assert) · counterexample at cycle 7 · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/ptw/attempt-nv51gkaw/checks/check_packed_walk.sv:494`<br>A stalled response remains valid and stable until handshake or cancellation takes effect. |
| `FG-CORE/FC-REFILL/CK-REFILL` | 65 | counterexample | `p2_goal_context` (assert) · counterexample at cycle 5 · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/ptw/attempt-nv51gkaw/checks/check_packed_walk.sv:480`<br>Refill identity matches the accepted request until retirement. |
| `FG-RECOVERY/FC-RECOVERY/CK-FLUSH` | 73 | open | `p10_goal_recover` (assert) · unresolved (`search_disabled`) · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/ptw/attempt-nv51gkaw/checks/check_packed_walk.sv:496`<br>After cancellation the next sample is ready with no old response.<br>`p11_goal_restart` (cover) · covered at cycle 4 · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/ptw/attempt-nv51gkaw/checks/check_packed_walk.sv:498`<br>Request accepted immediately after cancellation. |
| `FG-OBSERVE/FC-PERF/CK-PERF` | 81 | resolved | `p16_goal_perf0` (cover) · covered at cycle 3 · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/ptw/attempt-nv51gkaw/checks/check_packed_walk.sv:508`<br>Performance output 0 pulses after pipeline warmup.<br>`p17_goal_perf1` (cover) · covered at cycle 4 · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/ptw/attempt-nv51gkaw/checks/check_packed_walk.sv:510`<br>Performance output 1 pulses after pipeline warmup.<br>`p18_goal_perf2` (cover) · covered at cycle 3 · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/ptw/attempt-nv51gkaw/checks/check_packed_walk.sv:512`<br>Performance output 2 pulses after pipeline warmup.<br>`p19_goal_perf3` (cover) · covered at cycle 8 · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/ptw/attempt-nv51gkaw/checks/check_packed_walk.sv:514`<br>Performance output 3 pulses after pipeline warmup.<br>`p20_goal_perf4` (cover) · covered at cycle 6 · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/ptw/attempt-nv51gkaw/checks/check_packed_walk.sv:516`<br>Performance output 4 pulses after pipeline warmup.<br>`p21_goal_perf5` (cover) · covered at cycle 7 · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/ptw/attempt-nv51gkaw/checks/check_packed_walk.sv:518`<br>Performance output 5 pulses after pipeline warmup.<br>`p22_goal_perf6` (cover) · covered at cycle 5 · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/ptw/attempt-nv51gkaw/checks/check_packed_walk.sv:520`<br>Performance output 6 pulses after pipeline warmup. |

## Lean files

| File | Purpose | Goal | Compilation | Matched evidence |
| --- | --- | --- | --- | --- |
| `proof_goal_context.lean` | context through 5: [FG-CORE/FC-REFILL/CK-REFILL] Refill identity matches the accepted request until retirement. | `p2_goal_context` | compiled | `RTL2LeanProofs.p2_goal_context_counterexample` · accepted |
| `proof_goal_leaf.lean` | swap through 6: [FG-CORE/FC-STAGE1/CK-S1-WALK] Aligned readable leaf returns the recorded PPN and read permission without page fault. | `p4_goal_leaf` | compiled | `RTL2LeanProofs.p4_goal_leaf_counterexample` · accepted |
| `proof_goal_hold.lean` | change through 7: [FG-CORE/FC-RESPONSE/CK-RESP-RESULT] A stalled response remains valid and stable until handshake or cancellation takes effect. | `p9_goal_hold` | compiled | `RTL2LeanProofs.p9_goal_hold_counterexample` · accepted |
| `proof_goal_restart.lean` | flush through 4: [FG-RECOVERY/FC-RECOVERY/CK-FLUSH] Request accepted immediately after cancellation. | `p11_goal_restart` | compiled | `RTL2LeanProofs.p11_goal_restart_witness` · accepted |
| `proof_goal_level0.lean` | hit0 through 4: [FG-CORE/FC-STAGE1/CK-COVER-BOUNDARY] Active response backpressure at entry zero level 0. | `p12_goal_level0` | compiled | `RTL2LeanProofs.p12_goal_level0_witness` · accepted |
| `proof_goal_level1.lean` | hit1 through 4: [FG-CORE/FC-STAGE1/CK-COVER-BOUNDARY] Active response backpressure at entry zero level 1. | `p13_goal_level1` | compiled | `RTL2LeanProofs.p13_goal_level1_witness` · accepted |
| `proof_goal_level2.lean` | hit2 through 4: [FG-CORE/FC-STAGE1/CK-COVER-BOUNDARY] Active response backpressure at entry zero level 2. | `p14_goal_level2` | compiled | `RTL2LeanProofs.p14_goal_level2_witness` · accepted |
| `proof_goal_level3.lean` | hit3 through 4: [FG-CORE/FC-STAGE1/CK-COVER-BOUNDARY] Active response backpressure at entry zero level 3. | `p15_goal_level3` | compiled | `RTL2LeanProofs.p15_goal_level3_witness` · accepted |
| `proof_goal_perf0.lean` | normal through 3: [FG-OBSERVE/FC-PERF/CK-PERF] Performance output 0 pulses after pipeline warmup. | `p16_goal_perf0` | compiled | `RTL2LeanProofs.p16_goal_perf0_witness` · accepted |
| `proof_goal_perf1.lean` | normal through 4: [FG-OBSERVE/FC-PERF/CK-PERF] Performance output 1 pulses after pipeline warmup. | `p17_goal_perf1` | compiled | `RTL2LeanProofs.p17_goal_perf1_witness` · accepted |
| `proof_goal_perf2.lean` | normal through 3: [FG-OBSERVE/FC-PERF/CK-PERF] Performance output 2 pulses after pipeline warmup. | `p18_goal_perf2` | compiled | `RTL2LeanProofs.p18_goal_perf2_witness` · accepted |
| `proof_goal_perf3.lean` | normal through 8: [FG-OBSERVE/FC-PERF/CK-PERF] Performance output 3 pulses after pipeline warmup. | `p19_goal_perf3` | compiled | `RTL2LeanProofs.p19_goal_perf3_witness` · accepted |
| `proof_goal_perf4.lean` | normal through 6: [FG-OBSERVE/FC-PERF/CK-PERF] Performance output 4 pulses after pipeline warmup. | `p20_goal_perf4` | compiled | `RTL2LeanProofs.p20_goal_perf4_witness` · accepted |
| `proof_goal_perf5.lean` | normal through 7: [FG-OBSERVE/FC-PERF/CK-PERF] Performance output 5 pulses after pipeline warmup. | `p21_goal_perf5` | compiled | `RTL2LeanProofs.p21_goal_perf5_witness` · accepted |
| `proof_goal_perf6.lean` | normal through 5: [FG-OBSERVE/FC-PERF/CK-PERF] Performance output 6 pulses after pipeline warmup. | `p22_goal_perf6` | compiled | `RTL2LeanProofs.p22_goal_perf6_witness` · accepted |

## Environment

- `p0_env_payload` (assume) · [FG-API/FC-REQUEST-CONTRACT/CK-API-INPUT] Continuing stalled request keeps its payload. · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/ptw/attempt-nv51gkaw/checks/check_packed_walk.sv:476`
