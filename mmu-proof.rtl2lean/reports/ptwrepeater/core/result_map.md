> 仅检查锁定的局部计划。整模块状态见 verify-spec 的 module_result.json。


# PTWRepeaterNB verification map

Plan `@PROJECTS@/rtl2lean-verify/ptwrepeater/plan_functions.md`
Model `@PROJECTS@/rtl2lean-verify/ptwrepeater/full`
Timebase `rising_edge`
Lean exit `0` · Verification exit `0`

Mapped **7/7** · Goal checkpoints resolved **7/7** · Environment only **0** (excluded from proof counts)

| Checkpoint | Plan line | Status | Goal · status · source |
| --- | ---: | --- | --- |
| `FG-CORE/FC-REQ-FORWARD/CK-REQ-ACCEPT` | 8 | resolved | `lean_goal_req_accept` (lean · custom) · proven · `@PROJECTS@/rtl2lean-verify/ptwrepeater/full/LeanGoals.lean:22`<br>入口接受后下一周期目标 valid 与载荷正确，接受后释放 |
| `FG-CORE/FC-REQ-FORWARD/CK-REQ-BACKPRESSURE` | 12 | resolved | `lean_goal_req_hold` (lean · custom) · proven · `@PROJECTS@/rtl2lean-verify/ptwrepeater/full/LeanGoals.lean:27`<br>占用期间 ready 为 0 且 valid/载荷保持 |
| `FG-CORE/FC-RESP-FORWARD/CK-RESP-ACCEPT` | 18 | resolved | `lean_goal_resp_accept` (lean · custom) · proven · `@PROJECTS@/rtl2lean-verify/ptwrepeater/full/LeanGoals.lean:32`<br>响应进入后下一周期 TLB valid 与全字段正确，消费后释放 |
| `FG-CORE/FC-RESP-FORWARD/CK-RESP-BACKPRESSURE` | 22 | resolved | `lean_goal_resp_hold` (lean · custom) · proven · `@PROJECTS@/rtl2lean-verify/ptwrepeater/full/LeanGoals.lean:37`<br>缓冲占用期间 ready 为 0 且载荷保持 |
| `FG-RECOVERY/FC-RECOVERY/CK-FLUSH` | 30 | resolved | `lean_goal_flush` (lean · custom) · proven · `@PROJECTS@/rtl2lean-verify/ptwrepeater/full/LeanGoals.lean:45`<br>维护源有效后约 3 周期清除占用，已完成事务不回滚 |
| `FG-RECOVERY/FC-RECOVERY/CK-FLUSH-RACE` | 34 | resolved | `lean_goal_race` (lean · custom) · proven · `@PROJECTS@/rtl2lean-verify/ptwrepeater/full/LeanGoals.lean:48`<br>同拍竞争时清零优先于未完成保持，已握手事务保留 |
| `FG-RECOVERY/FC-RECOVERY/CK-RESET` | 38 | resolved | `lean_goal_reset` (lean · custom) · proven · `@PROJECTS@/rtl2lean-verify/ptwrepeater/full/LeanGoals.lean:42`<br>复位立即 ready=1、valid=0，释放后恢复空闲 |

## Lean files

| File | Purpose | Goal | Compilation | Matched evidence |
| --- | --- | --- | --- | --- |
| `LeanGoals.lean` | Original custom statements | `helper` | compiled | — |
| `support_link.lean` | Checked packing and register projection | `helper` | compiled | — |
| `proof_req_accept.lean` | [FG-CORE/FC-REQ-FORWARD/CK-REQ-ACCEPT] 入口接受后下一周期目标 valid 与载荷正确，接受后释放 | `lean_goal_req_accept` | compiled | `RTL2LeanProofs.lean_goal_req_accept` · accepted |
| `proof_req_hold.lean` | [FG-CORE/FC-REQ-FORWARD/CK-REQ-BACKPRESSURE] 占用期间 ready 为 0 且 valid/载荷保持 | `lean_goal_req_hold` | compiled | `RTL2LeanProofs.lean_goal_req_hold` · accepted |
| `proof_resp_accept.lean` | [FG-CORE/FC-RESP-FORWARD/CK-RESP-ACCEPT] 响应进入后下一周期 TLB valid 与全字段正确，消费后释放 | `lean_goal_resp_accept` | compiled | `RTL2LeanProofs.lean_goal_resp_accept` · accepted |
| `proof_resp_hold.lean` | [FG-CORE/FC-RESP-FORWARD/CK-RESP-BACKPRESSURE] 缓冲占用期间 ready 为 0 且载荷保持 | `lean_goal_resp_hold` | compiled | `RTL2LeanProofs.lean_goal_resp_hold` · accepted |
| `proof_reset.lean` | [FG-RECOVERY/FC-RECOVERY/CK-RESET] 复位立即 ready=1、valid=0，释放后恢复空闲 | `lean_goal_reset` | compiled | `RTL2LeanProofs.lean_goal_reset` · accepted |
| `proof_flush.lean` | [FG-RECOVERY/FC-RECOVERY/CK-FLUSH] 维护源有效后约 3 周期清除占用，已完成事务不回滚 | `lean_goal_flush` | compiled | `RTL2LeanProofs.lean_goal_flush` · accepted |
| `proof_race.lean` | [FG-RECOVERY/FC-RECOVERY/CK-FLUSH-RACE] 同拍竞争时清零优先于未完成保持，已握手事务保留 | `lean_goal_race` | compiled | `RTL2LeanProofs.lean_goal_race` · accepted |
