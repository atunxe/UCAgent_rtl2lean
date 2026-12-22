> 仅检查锁定的局部计划。整模块状态见 verify-spec 的 module_result.json。


# Control verification map

Plan `@PROJECTS@/rtl2lean-verify/bitmapcache/plan_functions.md`
Model `@PROJECTS@/rtl2lean-verify/bitmapcache/build/control`
Timebase `rising_edge`
Lean exit `0` · Verification exit `0`

Mapped **8/8** · Goal checkpoints resolved **8/8** · Environment only **0** (excluded from proof counts)

| Checkpoint | Plan line | Status | Goal · status · source |
| --- | ---: | --- | --- |
| `FG-API/FC-INPUT-CONTRACT/CK-REQ-ACCEPT` | 5 | resolved | `lean_goal_accept` (lean · custom) · proven · `@PROJECTS@/rtl2lean-verify/bitmapcache/build/control/LeanGoals.lean:5`<br>入口互斥、无取消时接收、推进和停顿保持 |
| `FG-CORE/FC-LOOKUP-RESPONSE/CK-HIT-RESP` | 9 | resolved | `lean_goal_hit` (lean · custom) · proven · `@PROJECTS@/rtl2lean-verify/bitmapcache/build/control/LeanGoals.lean:11`<br>任意命中向量的命中标志与最低路优先 |
| `FG-CORE/FC-REFILL-REPLACE/CK-REFILL-EVICT` | 12 | resolved | `lean_goal_victim` (lean · custom) · proven · `@PROJECTS@/rtl2lean-verify/bitmapcache/build/control/LeanGoals.lean:16`<br>任意占用向量最低空路，满组按树历史选择 |
| `FG-CORE/FC-CONFIG-CLEAR/CK-BCLEAR` | 15 | resolved | `lean_goal_clear` (lean · custom) · proven · `@PROJECTS@/rtl2lean-verify/bitmapcache/build/control/LeanGoals.lean:20`<br>位图写回单比特投影，清除优先于任意合并结果 |
| `FG-RECOVERY/FC-FLUSH-RESET/CK-FLUSH` | 19 | resolved | `lean_goal_flush` (lean · custom) · proven · `@PROJECTS@/rtl2lean-verify/bitmapcache/build/control/LeanGoals.lean:24`<br>五类取消源均清空两级有效位 |
| `FG-RECOVERY/FC-FLUSH-RESET/CK-RESET` | 21 | resolved | `lean_goal_reset` (lean · custom) · proven · `@PROJECTS@/rtl2lean-verify/bitmapcache/build/control/LeanGoals.lean:28`<br>复位清空两级有效位和位图位 |
| `FG-MBIST/FC-MBIST/CK-MBIST` | 25 | resolved | `lean_goal_mbist` (lean · custom) · proven · `@PROJECTS@/rtl2lean-verify/bitmapcache/build/control/LeanGoals.lean:32`<br>SRAM 确认时屏蔽功能读写，hold 禁写 |
| `FG-CLOCK/FC-CLOCK-GATING/CK-CLOCKGATE` | 29 | resolved | `lean_goal_gate` (lean · custom) · proven · `@PROJECTS@/rtl2lean-verify/bitmapcache/build/control/LeanGoals.lean:36`<br>门控锁存器输入四类使能 |

## Lean files

| File | Purpose | Goal | Compilation | Matched evidence |
| --- | --- | --- | --- | --- |
| `LeanGoals.lean` | Control slice goals | `helper` | compiled | — |
| `proof_accept.lean` | 入口互斥、无取消时接收、推进和停顿保持 | `lean_goal_accept` | compiled | `RTL2LeanProofs.lean_goal_accept` · accepted |
| `proof_hit.lean` | 任意命中向量的命中标志与最低路优先 | `lean_goal_hit` | compiled | `RTL2LeanProofs.lean_goal_hit` · accepted |
| `proof_victim.lean` | 任意占用向量最低空路，满组按树历史选择 | `lean_goal_victim` | compiled | `RTL2LeanProofs.lean_goal_victim` · accepted |
| `proof_clear.lean` | 位图写回单比特投影，清除优先于任意合并结果 | `lean_goal_clear` | compiled | `RTL2LeanProofs.lean_goal_clear` · accepted |
| `proof_flush.lean` | 五类取消源均清空两级有效位 | `lean_goal_flush` | compiled | `RTL2LeanProofs.lean_goal_flush` · accepted |
| `proof_reset.lean` | 复位清空两级有效位和位图位 | `lean_goal_reset` | compiled | `RTL2LeanProofs.lean_goal_reset` · accepted |
| `proof_mbist.lean` | SRAM 确认时屏蔽功能读写，hold 禁写 | `lean_goal_mbist` | compiled | `RTL2LeanProofs.lean_goal_mbist` · accepted |
| `proof_gate.lean` | 门控锁存器输入四类使能 | `lean_goal_gate` | compiled | `RTL2LeanProofs.lean_goal_gate` · accepted |
