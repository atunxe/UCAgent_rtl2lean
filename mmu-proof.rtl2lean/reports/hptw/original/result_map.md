> 仅检查锁定的局部计划。整模块状态见 verify-spec 的 module_result.json。


# HPTW verification map

Plan `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/hptw/attempt-w2rs7ahi/plan_functions.md`
Model `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/hptw/attempt-w2rs7ahi/build/full`
Timebase `rising_edge`
Lean exit `0` · Verification exit `3`

Mapped **12/13** · Goal checkpoints resolved **12/13** · Environment only **0** (excluded from proof counts)

| Checkpoint | Plan line | Status | Goal · status · source |
| --- | ---: | --- | --- |
| `FG-API/FC-INPUT-CONTRACT/CK-API-INPUT` | 9 | missing | — |
| `FG-API/FC-REQUEST/CK-ACCEPT` | 15 | resolved | `lean_goal_accept` (lean · custom) · proven · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/hptw/attempt-w2rs7ahi/build/full/LeanGoals.lean:95`<br>Directed: Three-level acceptance, source and final identity<br>`lean_goal_identity` (lean · custom) · proven · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/hptw/attempt-w2rs7ahi/build/full/LeanGoals.lean:134`<br>All states and inputs: Response tag matches refill VPN |
| `FG-WALK/FC-WALK/CK-WALK-ADDR` | 23 | resolved | `lean_goal_walk` (lean · custom) · proven · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/hptw/attempt-w2rs7ahi/build/full/LeanGoals.lean:98`<br>Directed: Three addresses, bad superpage, L1 hint and wide root<br>`lean_goal_bus` (lean · custom) · proven · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/hptw/attempt-w2rs7ahi/build/full/LeanGoals.lean:131`<br>All states and inputs: PMP and memory address agree in the same sample |
| `FG-WALK/FC-WALK/CK-COVER-BOUNDARY` | 27 | resolved | `lean_goal_boundary` (lean · custom) · proven · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/hptw/attempt-w2rs7ahi/build/full/LeanGoals.lean:122`<br>Directed: Levels 3 and 0, aligned and misaligned, three stalls |
| `FG-MEM/FC-MEM/CK-MEM-HS` | 35 | resolved | `lean_goal_mask` (lean · custom) · proven · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/hptw/attempt-w2rs7ahi/build/full/LeanGoals.lean:101`<br>Directed: Stall before mask, suppression and retry |
| `FG-MEM/FC-MEM/CK-PMP-FAULT` | 39 | resolved | `lean_goal_deny` (lean · custom) · proven · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/hptw/attempt-w2rs7ahi/build/full/LeanGoals.lean:104`<br>Directed: LD and MMIO refusal through GAF consumption |
| `FG-BITMAP/FC-BITMAP/CK-BITMAP` | 47 | resolved | `lean_goal_bitmap` (lean · custom) · proven · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/hptw/attempt-w2rs7ahi/build/full/LeanGoals.lean:107`<br>Directed: Leaf bitmap stall, success and failure<br>`lean_goal_vpn` (lean · custom) · proven · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/hptw/attempt-w2rs7ahi/build/full/LeanGoals.lean:137`<br>All states and inputs: Bitmap VPN matches response context |
| `FG-BITMAP/FC-JMP/CK-JMP` | 53 | resolved | `lean_goal_jump` (lean · custom) · proven · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/hptw/attempt-w2rs7ahi/build/full/LeanGoals.lean:110`<br>Directed: Eight lane indices and SP selection |
| `FG-RESP/FC-RESPONSE/CK-RESP` | 61 | resolved | `lean_goal_response` (lean · custom) · proven · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/hptw/attempt-w2rs7ahi/build/full/LeanGoals.lean:113`<br>Directed: Superpage stall, NAPOT and fault cleanup |
| `FG-RECOVERY/FC-RECOVERY/CK-FLUSH` | 69 | resolved | `lean_goal_flush` (lean · custom) · proven · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/hptw/attempt-w2rs7ahi/build/full/LeanGoals.lean:116`<br>Directed: Five causes during overlapping transactions and restart |
| `FG-RECOVERY/FC-RECOVERY/CK-RESET` | 73 | resolved | `lean_goal_reset` (lean · custom) · proven · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/hptw/attempt-w2rs7ahi/build/full/LeanGoals.lean:119`<br>Directed: Reset and first regular request from two initial states |
| `FG-RECOVERY/FC-RECOVERY/CK-COVER-RECOVERY` | 77 | resolved | `lean_goal_recovery` (lean · custom) · proven · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/hptw/attempt-w2rs7ahi/build/full/LeanGoals.lean:128`<br>Directed: Reset, refusal, bitmap failure and cancellation scenarios |
| `FG-CONFIG/FC-CONFIG/CK-COVER-CONFIG` | 85 | resolved | `lean_goal_config` (lean · custom) · proven · `@PROJECTS@/rtl2lean-retest-runs/20261221-194438-29neofac/hptw/attempt-w2rs7ahi/build/full/LeanGoals.lean:125`<br>Directed: 64 configuration bins, cached and normal traffic |

## Lean files

| File | Purpose | Goal | Compilation | Matched evidence |
| --- | --- | --- | --- | --- |
| `LeanGoals.lean` | 共享原顶层定向检查器与自定义命题 | `helper` | compiled | — |
| `proof_accept.lean` | Directed: Three-level acceptance, source and final identity | `lean_goal_accept` | compiled | `RTL2LeanProofs.lean_goal_accept` · accepted |
| `proof_walk.lean` | Directed: Three addresses, bad superpage, L1 hint and wide root | `lean_goal_walk` | compiled | `RTL2LeanProofs.lean_goal_walk` · accepted |
| `proof_mask.lean` | Directed: Stall before mask, suppression and retry | `lean_goal_mask` | compiled | `RTL2LeanProofs.lean_goal_mask` · accepted |
| `proof_deny.lean` | Directed: LD and MMIO refusal through GAF consumption | `lean_goal_deny` | compiled | `RTL2LeanProofs.lean_goal_deny` · accepted |
| `proof_bitmap.lean` | Directed: Leaf bitmap stall, success and failure | `lean_goal_bitmap` | compiled | `RTL2LeanProofs.lean_goal_bitmap` · accepted |
| `proof_jump.lean` | Directed: Eight lane indices and SP selection | `lean_goal_jump` | compiled | `RTL2LeanProofs.lean_goal_jump` · accepted |
| `proof_response.lean` | Directed: Superpage stall, NAPOT and fault cleanup | `lean_goal_response` | compiled | `RTL2LeanProofs.lean_goal_response` · accepted |
| `proof_flush.lean` | Directed: Five causes during overlapping transactions and restart | `lean_goal_flush` | compiled | `RTL2LeanProofs.lean_goal_flush` · accepted |
| `proof_reset.lean` | Directed: Reset and first regular request from two initial states | `lean_goal_reset` | compiled | `RTL2LeanProofs.lean_goal_reset` · accepted |
| `proof_boundary.lean` | Directed: Levels 3 and 0, aligned and misaligned, three stalls | `lean_goal_boundary` | compiled | `RTL2LeanProofs.lean_goal_boundary` · accepted |
| `proof_config.lean` | Directed: 64 configuration bins, cached and normal traffic | `lean_goal_config` | compiled | `RTL2LeanProofs.lean_goal_config` · accepted |
| `proof_recovery.lean` | Directed: Reset, refusal, bitmap failure and cancellation scenarios | `lean_goal_recovery` | compiled | `RTL2LeanProofs.lean_goal_recovery` · accepted |
| `proof_bus.lean` | All states and inputs: PMP and memory address agree in the same sample | `lean_goal_bus` | compiled | `RTL2LeanProofs.lean_goal_bus` · accepted |
| `proof_identity.lean` | All states and inputs: Response tag matches refill VPN | `lean_goal_identity` | compiled | `RTL2LeanProofs.lean_goal_identity` · accepted |
| `proof_vpn.lean` | All states and inputs: Bitmap VPN matches response context | `lean_goal_vpn` | compiled | `RTL2LeanProofs.lean_goal_vpn` · accepted |
