> 仅检查锁定的局部计划。整模块状态见 verify-spec 的 module_result.json。


# Protocol verification map

Plan `@PROJECTS@/rtl2lean-verify/ptwrepeater/api/plan_functions.md`
Model `@PROJECTS@/rtl2lean-verify/ptwrepeater/api/model`
Timebase `rising_edge`
Lean exit `0` · Verification exit `0`

Mapped **3/3** · Goal checkpoints resolved **2/2** · Environment only **1** (excluded from proof counts)

| Checkpoint | Plan line | Status | Goal · status · source |
| --- | ---: | --- | --- |
| `FG-API/FC-INPUT-CONTRACT/CK-API-REQ` | 8 | environment | `p0_env_req` (assume) · assumption · `@PROJECTS@/rtl2lean-verify/ptwrepeater/api/checks/check_protocol.sv:146`<br>Keep stalled request input until cancellation or acceptance.<br>`p1_env_resp` (assume) · assumption · `@PROJECTS@/rtl2lean-verify/ptwrepeater/api/checks/check_protocol.sv:148`<br>Keep stalled response input until cancellation or acceptance. |
| `FG-BOUNDARY/FC-BOUNDARY/CK-COVER-BOUNDARY` | 16 | resolved | `p3_goal_wait` (cover) · covered at cycle 8 · `@PROJECTS@/rtl2lean-verify/ptwrepeater/api/checks/check_protocol.sv:161`<br>Both input guards active during dual stall. |
| `FG-RECOVERY/FC-RECOVERY/CK-COVER-FLUSH` | 24 | resolved | `p2_goal_late` (cover) · covered at cycle 8 · `@PROJECTS@/rtl2lean-verify/ptwrepeater/api/checks/check_protocol.sv:159`<br>Response after clear concurrent with a new request. |

## Lean files

| File | Purpose | Goal | Compilation | Matched evidence |
| --- | --- | --- | --- | --- |
| `proof_goal_late.lean` | [FG-RECOVERY/FC-RECOVERY/CK-COVER-FLUSH] Response after clear concurrent with a new request. | `p2_goal_late` | compiled | `RTL2LeanProofs.p2_goal_late_witness` · accepted |
| `proof_goal_wait.lean` | [FG-BOUNDARY/FC-BOUNDARY/CK-COVER-BOUNDARY] Both input guards active during dual stall. | `p3_goal_wait` | compiled | `RTL2LeanProofs.p3_goal_wait_witness` · accepted |

## Environment

- `p0_env_req` (assume) · [FG-API/FC-INPUT-CONTRACT/CK-API-REQ] Keep stalled request input until cancellation or acceptance. · `@PROJECTS@/rtl2lean-verify/ptwrepeater/api/checks/check_protocol.sv:146`
- `p1_env_resp` (assume) · [FG-API/FC-INPUT-CONTRACT/CK-API-REQ] Keep stalled response input until cancellation or acceptance. · `@PROJECTS@/rtl2lean-verify/ptwrepeater/api/checks/check_protocol.sv:148`
