> 仅检查锁定的局部计划。整模块状态见 verify-spec 的 module_result.json。


# Packed verification map

Plan `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/ptw/attempt-nv51gkaw/cone/plan_functions.md`
Model `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/ptw/attempt-nv51gkaw/build/packed`
Timebase `rising_edge`
Lean exit `3` · Verification exit `3`

Mapped **7/7** · Goal checkpoints resolved **0/7** · Environment only **0** (excluded from proof counts)

| Checkpoint | Plan line | Status | Goal · status · source |
| --- | ---: | --- | --- |
| `FG-API/FC-REQUEST-CONTRACT/CK-REQ-ACCEPT` | 9 | open | `p0_goal_owner` (assert) · unresolved (`search_disabled`) · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/ptw/attempt-nv51gkaw/cone/check_packed.sv:473`<br>No outgoing transaction without an accepted live request.<br>`p1_goal_seen_owner` (cover) · covered at cycle 1 · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/ptw/attempt-nv51gkaw/cone/check_packed.sv:475`<br>Reach the owner transaction branch. |
| `FG-CORE/FC-STAGE1/CK-S1-HIT` | 17 | open | `p2_goal_entries` (assert) · unresolved (`search_disabled`) · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/ptw/attempt-nv51gkaw/cone/check_packed.sv:477`<br>Selected entry zero fields and index match the accepted entries.<br>`p3_goal_seen_entries` (cover) · covered at cycle 4 · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/ptw/attempt-nv51gkaw/cone/check_packed.sv:479`<br>Reach the entries transaction branch. |
| `FG-CORE/FC-STAGE2/CK-GWALK` | 23 | open | `p4_goal_guest` (assert) · unresolved (`search_disabled`) · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/ptw/attempt-nv51gkaw/cone/check_packed.sv:481`<br>A recorded guest page fault reaches the response.<br>`p5_goal_seen_guest` (cover) · covered at cycle 4 · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/ptw/attempt-nv51gkaw/cone/check_packed.sv:483`<br>Reach the guest transaction branch. |
| `FG-CORE/FC-LLPTW/CK-LLPTW` | 29 | open | `p6_goal_lower` (assert) · unresolved (`search_disabled`) · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/ptw/attempt-nv51gkaw/cone/check_packed.sv:485`<br>Handoff requires a live level one request with matching identity.<br>`p7_goal_seen_lower` (cover) · covered at cycle 6 · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/ptw/attempt-nv51gkaw/cone/check_packed.sv:487`<br>Reach the lower transaction branch. |
| `FG-CORE/FC-BITMAP/CK-BITMAP` | 35 | open | `p8_goal_bitmap` (assert) · unresolved (`search_disabled`) · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/ptw/attempt-nv51gkaw/cone/check_packed.sv:489`<br>Recorded bitmap failure reaches an ordinary response.<br>`p9_goal_seen_bitmap` (cover) · covered at cycle 9 · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/ptw/attempt-nv51gkaw/cone/check_packed.sv:491`<br>Reach the bitmap transaction branch. |
| `FG-CORE/FC-PMP/CK-PMP` | 41 | open | `p10_goal_denied` (assert) · unresolved (`search_disabled`) · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/ptw/attempt-nv51gkaw/cone/check_packed.sv:493`<br>Denied first ordinary read reports access fault before any PTE return.<br>`p11_goal_seen_denied` (cover) · covered at cycle 4 · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/ptw/attempt-nv51gkaw/cone/check_packed.sv:495`<br>Reach the denied transaction branch. |
| `FG-RECOVERY/FC-RECOVERY/CK-FLUSH` | 49 | open | `p12_goal_recover` (assert) · unresolved (`search_disabled`) · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/ptw/attempt-nv51gkaw/cone/check_packed.sv:497`<br>After cancellation the next sample is ready with no old response.<br>`p13_goal_seen_recover` (cover) · covered at cycle 4 · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/ptw/attempt-nv51gkaw/cone/check_packed.sv:499`<br>Reach the recover transaction branch. |

## Lean files

| File | Purpose | Goal | Compilation | Matched evidence |
| --- | --- | --- | --- | --- |
| `proof_goal_seen_owner.lean` | normal through 1: [FG-API/FC-REQUEST-CONTRACT/CK-REQ-ACCEPT] Reach the owner transaction branch. | `p1_goal_seen_owner` | compiled | `RTL2LeanProofs.p1_goal_seen_owner_witness` · accepted |
| `proof_goal_seen_entries.lean` | hit0 through 4: [FG-CORE/FC-STAGE1/CK-S1-HIT] Reach the entries transaction branch. | `p3_goal_seen_entries` | compiled | `RTL2LeanProofs.p3_goal_seen_entries_witness` · accepted |
| `proof_goal_seen_guest.lean` | guest through 4: [FG-CORE/FC-STAGE2/CK-GWALK] Reach the guest transaction branch. | `p5_goal_seen_guest` | compiled | `RTL2LeanProofs.p5_goal_seen_guest_witness` · accepted |
| `proof_goal_seen_lower.lean` | lower through 6: [FG-CORE/FC-LLPTW/CK-LLPTW] Reach the lower transaction branch. | `p7_goal_seen_lower` | compiled | `RTL2LeanProofs.p7_goal_seen_lower_witness` · accepted |
| `proof_goal_seen_bitmap.lean` | bitmap through 9: [FG-CORE/FC-BITMAP/CK-BITMAP] Reach the bitmap transaction branch. | `p9_goal_seen_bitmap` | compiled | `RTL2LeanProofs.p9_goal_seen_bitmap_witness` · accepted |
| `proof_goal_seen_denied.lean` | deny through 4: [FG-CORE/FC-PMP/CK-PMP] Reach the denied transaction branch. | `p11_goal_seen_denied` | compiled | `RTL2LeanProofs.p11_goal_seen_denied_witness` · accepted |
| `proof_goal_seen_recover.lean` | satp through 4: [FG-RECOVERY/FC-RECOVERY/CK-FLUSH] Reach the recover transaction branch. | `p13_goal_seen_recover` | compiled | `RTL2LeanProofs.p13_goal_seen_recover_witness` · accepted |
