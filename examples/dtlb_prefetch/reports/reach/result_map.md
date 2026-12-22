> 仅检查锁定的局部计划。整模块状态见 verify-spec 的 module_result.json。


# Reach verification map

Plan `@PROJECTS@/rtl2lean-verify/dtlb_prefetch/reach/plan_functions.md`
Model `@PROJECTS@/rtl2lean-verify/dtlb_prefetch/reach/model`
Timebase `rising_edge`
Lean exit `0` · Verification exit `0`

Mapped **2/2** · Goal checkpoints resolved **2/2** · Environment only **0** (excluded from proof counts)

| Checkpoint | Plan line | Status | Goal · status · source |
| --- | ---: | --- | --- |
| `FG-CORE/FC-PTW/CK-COVER-WAIT` | 9 | resolved | `p0_goal_wait_req` (cover) · covered at cycle 5 · `@PROJECTS@/rtl2lean-verify/dtlb_prefetch/reach/checks/top_reach.sv:125`<br>Cold translated miss launches VPN 0x12 without a matching return. |
| `FG-CORE/FC-CONFIG/CK-COVER-CONFIG` | 15 | resolved | `p1_goal_config0` (cover) · covered at cycle 5 · `@PROJECTS@/rtl2lean-verify/dtlb_prefetch/reach/checks/top_reach.sv:127`<br>Valid response for configuration 0 (bare or stage index plus one).<br>`p2_goal_config1` (cover) · covered at cycle 5 · `@PROJECTS@/rtl2lean-verify/dtlb_prefetch/reach/checks/top_reach.sv:129`<br>Valid response for configuration 1 (bare or stage index plus one).<br>`p3_goal_config2` (cover) · covered at cycle 5 · `@PROJECTS@/rtl2lean-verify/dtlb_prefetch/reach/checks/top_reach.sv:131`<br>Valid response for configuration 2 (bare or stage index plus one).<br>`p4_goal_config3` (cover) · covered at cycle 5 · `@PROJECTS@/rtl2lean-verify/dtlb_prefetch/reach/checks/top_reach.sv:133`<br>Valid response for configuration 3 (bare or stage index plus one).<br>`p5_goal_config4` (cover) · covered at cycle 5 · `@PROJECTS@/rtl2lean-verify/dtlb_prefetch/reach/checks/top_reach.sv:135`<br>Valid response for configuration 4 (bare or stage index plus one). |

## Lean files

| File | Purpose | Goal | Compilation | Matched evidence |
| --- | --- | --- | --- | --- |
| `proof_goal_wait_req.lean` | Cold request with reset and configuration 1 | `p0_goal_wait_req` | compiled | `RTL2LeanProofs.p0_goal_wait_req_witness` · accepted |
| `proof_goal_config0.lean` | Cold request with reset and configuration 0 | `p1_goal_config0` | compiled | `RTL2LeanProofs.p1_goal_config0_witness` · accepted |
| `proof_goal_config1.lean` | Cold request with reset and configuration 1 | `p2_goal_config1` | compiled | `RTL2LeanProofs.p2_goal_config1_witness` · accepted |
| `proof_goal_config2.lean` | Cold request with reset and configuration 2 | `p3_goal_config2` | compiled | `RTL2LeanProofs.p3_goal_config2_witness` · accepted |
| `proof_goal_config3.lean` | Cold request with reset and configuration 3 | `p4_goal_config3` | compiled | `RTL2LeanProofs.p4_goal_config3_witness` · accepted |
| `proof_goal_config4.lean` | Cold request with reset and configuration 4 | `p5_goal_config4` | compiled | `RTL2LeanProofs.p5_goal_config4_witness` · accepted |
