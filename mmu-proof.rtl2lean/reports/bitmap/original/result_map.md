> 仅检查锁定的局部计划。整模块状态见 verify-spec 的 module_result.json。


# Bitmap verification map

Plan `@PROJECTS@/rtl2lean-verify/bitmap/plan_functions.md`
Model `@PROJECTS@/rtl2lean-verify/bitmap/build/original`
Timebase `rising_edge`
Lean exit `0` · Verification exit `0`

Mapped **16/16** · Goal checkpoints resolved **16/16** · Environment only **0** (excluded from proof counts)

| Checkpoint | Plan line | Status | Goal · status · source |
| --- | ---: | --- | --- |
| `FG-API/FC-CONFIG/CK-CFG-BMA` | 7 | resolved | `lean_goal_cfg_bma` (lean · custom) · proven · `@PROJECTS@/rtl2lean-verify/bitmap/build/original/LeanGoals.lean:2905`<br>有限场景 3 组：配置实时性 |
| `FG-API/FC-PMP/CK-PMP-FAULT` | 10 | resolved | `lean_goal_pmp_fault` (lean · custom) · proven · `@PROJECTS@/rtl2lean-verify/bitmap/build/original/LeanGoals.lean:2907`<br>有限场景 4 组：访问错误写回 |
| `FG-API/FC-REQ-CONTRACT/CK-REQ-READY` | 13 | resolved | `lean_goal_req_ready` (lean · custom) · proven · `@PROJECTS@/rtl2lean-verify/bitmap/build/original/LeanGoals.lean:2909`<br>有限场景 1 组：ready 与空闲槽一致 |
| `FG-API/FC-REQ-CONTRACT/CK-REQ-ACCEPT` | 15 | resolved | `lean_goal_req_accept` (lean · custom) · proven · `@PROJECTS@/rtl2lean-verify/bitmap/build/original/LeanGoals.lean:2911`<br>有限场景 8 组：接受字段正确 |
| `FG-CORE/FC-CACHE/CK-CACHE-HIT` | 19 | resolved | `lean_goal_cache_hit` (lean · custom) · proven · `@PROJECTS@/rtl2lean-verify/bitmap/build/original/LeanGoals.lean:2913`<br>有限场景 1 组：命中形成结果 |
| `FG-CORE/FC-CACHE/CK-CACHE-MISS` | 21 | resolved | `lean_goal_cache_miss` (lean · custom) · proven · `@PROJECTS@/rtl2lean-verify/bitmap/build/original/LeanGoals.lean:2915`<br>有限场景 1 组：未命中转入内存读 |
| `FG-CORE/FC-DUP/CK-DUP-MERGE` | 24 | resolved | `lean_goal_dup_merge` (lean · custom) · proven · `@PROJECTS@/rtl2lean-verify/bitmap/build/original/LeanGoals.lean:2917`<br>有限场景 3 组：合并共享一次读 |
| `FG-CORE/FC-MEM/CK-MEM-ADDR-ID` | 27 | resolved | `lean_goal_mem_addr_id` (lean · custom) · proven · `@PROJECTS@/rtl2lean-verify/bitmap/build/original/LeanGoals.lean:2919`<br>有限场景 16 组：地址与编号正确 |
| `FG-CORE/FC-MEM/CK-MEM-RESP-DATA` | 29 | resolved | `lean_goal_mem_resp_data` (lean · custom) · proven · `@PROJECTS@/rtl2lean-verify/bitmap/build/original/LeanGoals.lean:2921`<br>有限场景 8 组：数据提取正确 |
| `FG-CORE/FC-RESP/CK-RESP-ORDER` | 32 | resolved | `lean_goal_resp_order` (lean · custom) · proven · `@PROJECTS@/rtl2lean-verify/bitmap/build/original/LeanGoals.lean:2923`<br>有限场景 1 组：输出顺序 |
| `FG-CORE/FC-RESP/CK-RESP-PAYLOAD` | 34 | resolved | `lean_goal_resp_payload` (lean · custom) · proven · `@PROJECTS@/rtl2lean-verify/bitmap/build/original/LeanGoals.lean:2925`<br>有限场景 1 组：背压保持 |
| `FG-CORE/FC-RESP/CK-REFILL` | 36 | resolved | `lean_goal_refill` (lean · custom) · proven · `@PROJECTS@/rtl2lean-verify/bitmap/build/original/LeanGoals.lean:2927`<br>有限场景 9 组：refill 与未命中一致 |
| `FG-CORE/FC-WAKEUP/CK-WAKEUP-QUALIFY` | 39 | resolved | `lean_goal_wakeup_qualify` (lean · custom) · proven · `@PROJECTS@/rtl2lean-verify/bitmap/build/original/LeanGoals.lean:2929`<br>有限场景 4 组：唤醒资格 |
| `FG-CORE/FC-WAKEUP/CK-WAKEUP-HOLD` | 41 | resolved | `lean_goal_wakeup_hold` (lean · custom) · proven · `@PROJECTS@/rtl2lean-verify/bitmap/build/original/LeanGoals.lean:2931`<br>有限场景 2 组：唤醒保持与结果抑制 |
| `FG-RECOVERY/FC-RECOVERY/CK-FLUSH-CLEAR` | 45 | resolved | `lean_goal_flush_clear` (lean · custom) · proven · `@PROJECTS@/rtl2lean-verify/bitmap/build/original/LeanGoals.lean:2933`<br>有限场景 27 组：flush 清理 |
| `FG-RECOVERY/FC-RECOVERY/CK-RESET-CLEAR` | 47 | resolved | `lean_goal_reset_clear` (lean · custom) · proven · `@PROJECTS@/rtl2lean-verify/bitmap/build/original/LeanGoals.lean:2935`<br>有限场景 11 组：复位清理 |

## Lean files

| File | Purpose | Goal | Compilation | Matched evidence |
| --- | --- | --- | --- | --- |
| `LeanGoals.lean` | Original model finite scenarios | `helper` | compiled | — |
| `proof_lean_goal_cfg_bma.lean` | [FG-API/FC-CONFIG/CK-CFG-BMA] 有限场景 3 组：配置实时性 | `lean_goal_cfg_bma` | compiled | `RTL2LeanProofs.lean_goal_cfg_bma` · accepted |
| `proof_lean_goal_pmp_fault.lean` | [FG-API/FC-PMP/CK-PMP-FAULT] 有限场景 4 组：访问错误写回 | `lean_goal_pmp_fault` | compiled | `RTL2LeanProofs.lean_goal_pmp_fault` · accepted |
| `proof_lean_goal_req_ready.lean` | [FG-API/FC-REQ-CONTRACT/CK-REQ-READY] 有限场景 1 组：ready 与空闲槽一致 | `lean_goal_req_ready` | compiled | `RTL2LeanProofs.lean_goal_req_ready` · accepted |
| `proof_lean_goal_req_accept.lean` | [FG-API/FC-REQ-CONTRACT/CK-REQ-ACCEPT] 有限场景 8 组：接受字段正确 | `lean_goal_req_accept` | compiled | `RTL2LeanProofs.lean_goal_req_accept` · accepted |
| `proof_lean_goal_cache_hit.lean` | [FG-CORE/FC-CACHE/CK-CACHE-HIT] 有限场景 1 组：命中形成结果 | `lean_goal_cache_hit` | compiled | `RTL2LeanProofs.lean_goal_cache_hit` · accepted |
| `proof_lean_goal_cache_miss.lean` | [FG-CORE/FC-CACHE/CK-CACHE-MISS] 有限场景 1 组：未命中转入内存读 | `lean_goal_cache_miss` | compiled | `RTL2LeanProofs.lean_goal_cache_miss` · accepted |
| `proof_lean_goal_dup_merge.lean` | [FG-CORE/FC-DUP/CK-DUP-MERGE] 有限场景 3 组：合并共享一次读 | `lean_goal_dup_merge` | compiled | `RTL2LeanProofs.lean_goal_dup_merge` · accepted |
| `proof_lean_goal_mem_addr_id.lean` | [FG-CORE/FC-MEM/CK-MEM-ADDR-ID] 有限场景 16 组：地址与编号正确 | `lean_goal_mem_addr_id` | compiled | `RTL2LeanProofs.lean_goal_mem_addr_id` · accepted |
| `proof_lean_goal_mem_resp_data.lean` | [FG-CORE/FC-MEM/CK-MEM-RESP-DATA] 有限场景 8 组：数据提取正确 | `lean_goal_mem_resp_data` | compiled | `RTL2LeanProofs.lean_goal_mem_resp_data` · accepted |
| `proof_lean_goal_resp_order.lean` | [FG-CORE/FC-RESP/CK-RESP-ORDER] 有限场景 1 组：输出顺序 | `lean_goal_resp_order` | compiled | `RTL2LeanProofs.lean_goal_resp_order` · accepted |
| `proof_lean_goal_resp_payload.lean` | [FG-CORE/FC-RESP/CK-RESP-PAYLOAD] 有限场景 1 组：背压保持 | `lean_goal_resp_payload` | compiled | `RTL2LeanProofs.lean_goal_resp_payload` · accepted |
| `proof_lean_goal_refill.lean` | [FG-CORE/FC-RESP/CK-REFILL] 有限场景 9 组：refill 与未命中一致 | `lean_goal_refill` | compiled | `RTL2LeanProofs.lean_goal_refill` · accepted |
| `proof_lean_goal_wakeup_qualify.lean` | [FG-CORE/FC-WAKEUP/CK-WAKEUP-QUALIFY] 有限场景 4 组：唤醒资格 | `lean_goal_wakeup_qualify` | compiled | `RTL2LeanProofs.lean_goal_wakeup_qualify` · accepted |
| `proof_lean_goal_wakeup_hold.lean` | [FG-CORE/FC-WAKEUP/CK-WAKEUP-HOLD] 有限场景 2 组：唤醒保持与结果抑制 | `lean_goal_wakeup_hold` | compiled | `RTL2LeanProofs.lean_goal_wakeup_hold` · accepted |
| `proof_lean_goal_flush_clear.lean` | [FG-RECOVERY/FC-RECOVERY/CK-FLUSH-CLEAR] 有限场景 27 组：flush 清理 | `lean_goal_flush_clear` | compiled | `RTL2LeanProofs.lean_goal_flush_clear` · accepted |
| `proof_lean_goal_reset_clear.lean` | [FG-RECOVERY/FC-RECOVERY/CK-RESET-CLEAR] 有限场景 11 组：复位清理 | `lean_goal_reset_clear` | compiled | `RTL2LeanProofs.lean_goal_reset_clear` · accepted |
