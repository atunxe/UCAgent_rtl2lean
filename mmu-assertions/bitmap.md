# bitmap · 断言与证明

[总览](README.md) · [整模结果](../mmu-proof.rtl2lean/reports/bitmap/module_result.json) · [锁定规格](../mmu-proof.rtl2lean/reports/bitmap/spec.md)

## 规格检查项

|检查项|类型|要求|审计结论|阻塞原因|
|---|---|---|---|---|
|[CK-REQ-READY](../mmu-proof.rtl2lean/reports/bitmap/spec.md#L397)|assume|`req.ready` 与空闲槽存在性一致|conflict|任意槽状态的组合等价已在切片证明，整模仅检查从空到满。|
|[CK-REQ-ACCEPT](../mmu-proof.rtl2lean/reports/bitmap/spec.md#L398)|assert|接受记录字段等于输入组合|conflict|按可观察地址、标签和结果检查，未逐字段证明任意分配槽。|
|[CK-PMP-FAULT](../mmu-proof.rtl2lean/reports/bitmap/spec.md#L399)|assert|访问错误写回对应记录|conflict|三类访问错误及跨槽同时命中为定向场景；尚未证明所有竞争。|
|[CK-CACHE-HIT](../mmu-proof.rtl2lean/reports/bitmap/spec.md#L400)|assert|命中响应形成对应结果|conflict|八槽逆序返回为定向场景，未覆盖任意乱序和数据组合。|
|[CK-CACHE-MISS](../mmu-proof.rtl2lean/reports/bitmap/spec.md#L401)|assert|未命中转入内存读|conflict|单笔定向，未证明任意并发未命中。|
|[CK-MEM-ADDR-ID](../mmu-proof.rtl2lean/reports/bitmap/spec.md#L402)|assert|内存地址与编号符合公式|conflict|八个 ID 与两种基址为样本，未证明任意地址。|
|[CK-MEM-RESP-DATA](../mmu-proof.rtl2lean/reports/bitmap/spec.md#L403)|assert|响应提取符合 PPN 低位|conflict|八个字及字节索引为定向样本，非任意 512 位数据。|
|[CK-DUP-MERGE](../mmu-proof.rtl2lean/reports/bitmap/spec.md#L404)|assert|合并请求共享一次内存读|conflict|发出、等待、返回三种合并时机，未证明任意多路合并。|
|[CK-RESP-ORDER](../mmu-proof.rtl2lean/reports/bitmap/spec.md#L405)|assert|结果按记录序号输出|conflict|组合选择器切片已证；整模按拍重选与背压保持冲突。|
|[CK-RESP-PAYLOAD](../mmu-proof.rtl2lean/reports/bitmap/spec.md#L406)|assert|背压期间负载保持|counterexample|已核验反例：第5拍唤醒阻塞导致 valid 撤销；第8拍低序号抢占导致 ID 6 变 3。均无 flush。|
|[CK-REFILL](../mmu-proof.rtl2lean/reports/bitmap/spec.md#L407)|assert|refill 与未命中结果同拍一致|conflict|仅检查定向命中、未命中；PMP 错误也会伴随 refill，需明确预期。|
|[CK-WAKEUP-QUALIFY](../mmu-proof.rtl2lean/reports/bitmap/spec.md#L408)|assert|仅合格请求产生唤醒|conflict|只检查代表性属性组合及负载。|
|[CK-WAKEUP-HOLD](../mmu-proof.rtl2lean/reports/bitmap/spec.md#L409)|assert|未接受唤醒保持并抑制结果|conflict|保持与恢复为定向检查，需裁定与响应严格保持的冲突。|
|[CK-FLUSH-CLEAR](../mmu-proof.rtl2lean/reports/bitmap/spec.md#L410)|assert|flush 后请求输出无效且记录清空|conflict|五类 flush 定向检查；挂起唤醒跨 flush 保留，同编号复用待核对。|
|[CK-RESET-CLEAR](../mmu-proof.rtl2lean/reports/bitmap/spec.md#L411)|assert|复位后全空闲且输出无效|conflict|只检查采样沿复位后恢复，没有任意异步相位证明。|
|[CK-CFG-BMA](../mmu-proof.rtl2lean/reports/bitmap/spec.md#L412)|assert|地址与 mask 随配置实时变化|conflict|有稳定基址样本和超出稳定约束的变化测试，未证明任意 mask 仲裁。|
|[CK-COVER-FULL](../mmu-proof.rtl2lean/reports/bitmap/spec.md#L413)|cover|8 槽全占用可达|partial|—|

## original · full

[原生结果](../mmu-proof.rtl2lean/certificates/bitmap/original/result_proof.json) · [模型入口](../mmu-proof.rtl2lean/model/bitmap/original/Model.lean) · [文件清单](../mmu-proof.rtl2lean/sources/filelists/bitmap/original.f) · [验证计划](../mmu-proof.rtl2lean/reports/bitmap/original/plan.md)

|检查项|性质与类型|断言或命题|结果|证明或见证|
|---|---|---|---|---|
|CK-CFG-BMA|lean_goal_cfg_bma (custom)|BitmapChecks.cases_cfg_bma.all id = true|proven|[Lean](../mmu-proof.rtl2lean/evidence/bitmap/original/proofs/proof_lean_goal_cfg_bma.lean) RTL2LeanProofs.lean_goal_cfg_bma|
|CK-PMP-FAULT|lean_goal_pmp_fault (custom)|BitmapChecks.cases_pmp_fault.all id = true|proven|[Lean](../mmu-proof.rtl2lean/evidence/bitmap/original/proofs/proof_lean_goal_pmp_fault.lean) RTL2LeanProofs.lean_goal_pmp_fault|
|CK-REQ-READY|lean_goal_req_ready (custom)|BitmapChecks.cases_req_ready.all id = true|proven|[Lean](../mmu-proof.rtl2lean/evidence/bitmap/original/proofs/proof_lean_goal_req_ready.lean) RTL2LeanProofs.lean_goal_req_ready|
|CK-REQ-ACCEPT|lean_goal_req_accept (custom)|BitmapChecks.cases_req_accept.all id = true|proven|[Lean](../mmu-proof.rtl2lean/evidence/bitmap/original/proofs/proof_lean_goal_req_accept.lean) RTL2LeanProofs.lean_goal_req_accept|
|CK-CACHE-HIT|lean_goal_cache_hit (custom)|BitmapChecks.cases_cache_hit.all id = true|proven|[Lean](../mmu-proof.rtl2lean/evidence/bitmap/original/proofs/proof_lean_goal_cache_hit.lean) RTL2LeanProofs.lean_goal_cache_hit|
|CK-CACHE-MISS|lean_goal_cache_miss (custom)|BitmapChecks.cases_cache_miss.all id = true|proven|[Lean](../mmu-proof.rtl2lean/evidence/bitmap/original/proofs/proof_lean_goal_cache_miss.lean) RTL2LeanProofs.lean_goal_cache_miss|
|CK-DUP-MERGE|lean_goal_dup_merge (custom)|BitmapChecks.cases_dup_merge.all id = true|proven|[Lean](../mmu-proof.rtl2lean/evidence/bitmap/original/proofs/proof_lean_goal_dup_merge.lean) RTL2LeanProofs.lean_goal_dup_merge|
|CK-MEM-ADDR-ID|lean_goal_mem_addr_id (custom)|BitmapChecks.cases_mem_addr_id.all id = true|proven|[Lean](../mmu-proof.rtl2lean/evidence/bitmap/original/proofs/proof_lean_goal_mem_addr_id.lean) RTL2LeanProofs.lean_goal_mem_addr_id|
|CK-MEM-RESP-DATA|lean_goal_mem_resp_data (custom)|BitmapChecks.cases_mem_resp_data.all id = true|proven|[Lean](../mmu-proof.rtl2lean/evidence/bitmap/original/proofs/proof_lean_goal_mem_resp_data.lean) RTL2LeanProofs.lean_goal_mem_resp_data|
|CK-RESP-ORDER|lean_goal_resp_order (custom)|BitmapChecks.cases_resp_order.all id = true|proven|[Lean](../mmu-proof.rtl2lean/evidence/bitmap/original/proofs/proof_lean_goal_resp_order.lean) RTL2LeanProofs.lean_goal_resp_order|
|CK-RESP-PAYLOAD|lean_goal_resp_payload (custom)|BitmapChecks.cases_resp_payload.all id = true|proven|[Lean](../mmu-proof.rtl2lean/evidence/bitmap/original/proofs/proof_lean_goal_resp_payload.lean) RTL2LeanProofs.lean_goal_resp_payload|
|CK-REFILL|lean_goal_refill (custom)|BitmapChecks.cases_refill.all id = true|proven|[Lean](../mmu-proof.rtl2lean/evidence/bitmap/original/proofs/proof_lean_goal_refill.lean) RTL2LeanProofs.lean_goal_refill|
|CK-WAKEUP-QUALIFY|lean_goal_wakeup_qualify (custom)|BitmapChecks.cases_wakeup_qualify.all id = true|proven|[Lean](../mmu-proof.rtl2lean/evidence/bitmap/original/proofs/proof_lean_goal_wakeup_qualify.lean) RTL2LeanProofs.lean_goal_wakeup_qualify|
|CK-WAKEUP-HOLD|lean_goal_wakeup_hold (custom)|BitmapChecks.cases_wakeup_hold.all id = true|proven|[Lean](../mmu-proof.rtl2lean/evidence/bitmap/original/proofs/proof_lean_goal_wakeup_hold.lean) RTL2LeanProofs.lean_goal_wakeup_hold|
|CK-FLUSH-CLEAR|lean_goal_flush_clear (custom)|BitmapChecks.cases_flush_clear.all id = true|proven|[Lean](../mmu-proof.rtl2lean/evidence/bitmap/original/proofs/proof_lean_goal_flush_clear.lean) RTL2LeanProofs.lean_goal_flush_clear|
|CK-RESET-CLEAR|lean_goal_reset_clear (custom)|BitmapChecks.cases_reset_clear.all id = true|proven|[Lean](../mmu-proof.rtl2lean/evidence/bitmap/original/proofs/proof_lean_goal_reset_clear.lean) RTL2LeanProofs.lean_goal_reset_clear|

## selection · slice

[原生结果](../mmu-proof.rtl2lean/certificates/bitmap/selection/result_proof.json) · [模型入口](../mmu-proof.rtl2lean/model/bitmap/selection/Model.lean) · [文件清单](../mmu-proof.rtl2lean/sources/filelists/bitmap/selection.f) · [验证计划](../mmu-proof.rtl2lean/reports/bitmap/selection/plan.md)

|检查项|性质与类型|断言或命题|结果|证明或见证|
|---|---|---|---|---|
|CK-REQ-READY|lean_goal_ready (custom)|∀ (s : Model.State) (u : Model.Inputs),   (Model.step s u).snd.outputs.io_req_ready = 1 ↔     u.state_0 = 0 ∨       u.state_1 = 0 ∨ u.state_2 = 0 ∨ u.state_3 = 0 ∨ u.state_4 = 0 ∨ u.state_5 = 0 ∨ u.state_6 = 0 ∨ u.state_7 = 0|proven|[Lean](../mmu-proof.rtl2lean/evidence/bitmap/selection/proofs/proof_select_ready.lean) RTL2LeanProofs.lean_goal_ready|
|CK-RESP-ORDER|lean_goal_order (custom)|∀ (s : Model.State) (u : Model.Inputs),   let o := (Model.step s u).snd.outputs;   if u.state_0 = 6 then o.selected = 0 ∧ (o.io_resp_valid = 1 ↔ u.wakeup_stall = 0)   else     if u.state_1 = 6 then o.selected = 1 ∧ (o.io_resp_valid = 1 ↔ u.wakeup_stall = 0)     else       if u.state_2 = 6 then o.selected = 2 ∧ (o.io_resp_valid = 1 ↔ u.wakeup_stall = 0)       else         if u.state_3 = 6 then o.selected = 3 ∧ (o.io_resp_valid = 1 ↔ u.wakeup_stall = 0)         else           if u.state_4 = 6 then o.selected = 4 ∧ (o.io_resp_valid = 1 ↔ u.wakeup_stall = 0)           else             if u.state_5 = 6 then o.selected = 5 ∧ (o.io_resp_valid = 1 ↔ u.wakeup_stall = 0)             else               if u.state_6 = 6 then o.selected = 6 ∧ (o.io_resp_valid = 1 ↔ u.wakeup_stall = 0)               else                 if u.state_7 = 6 then o.selected = 7 ∧ (o.io_resp_valid = 1 ↔ u.wakeup_stall = 0)                 else o.io_resp_valid = 0|proven|[Lean](../mmu-proof.rtl2lean/evidence/bitmap/selection/proofs/proof_select_order.lean) RTL2LeanProofs.lean_goal_order|

## monitor · slice

[原生结果](../mmu-proof.rtl2lean/certificates/bitmap/monitor/result_proof.json) · [证书源码](../mmu-proof.rtl2lean/certificates/bitmap/monitor/Certificates.lean) · [模型入口](../mmu-proof.rtl2lean/model/bitmap/monitor/Model.lean) · [文件清单](../mmu-proof.rtl2lean/sources/filelists/bitmap/monitor.f) · [验证计划](../mmu-proof.rtl2lean/reports/bitmap/monitor/plan.md)

|检查项|性质与类型|断言或命题|结果|证明或见证|
|---|---|---|---|---|
|CK-RESP-PAYLOAD|p0_goal_keep_valid (assert)|goal_keep_valid: assert property (cancel \|\| !stalled \|\| io_resp_valid)|counterexample|[Lean](../mmu-proof.rtl2lean/evidence/bitmap/monitor/proofs/proof_goal_keep_valid.lean) RTL2LeanProofs.p0_goal_keep_valid_counterexample; certified_p0_goal_keep_valid|
|CK-RESP-PAYLOAD|p1_goal_keep_bits (assert)|goal_keep_bits: assert property (cancel \|\| !stalled \|\| !io_resp_valid \|\| saved==payload)|counterexample|[Lean](../mmu-proof.rtl2lean/evidence/bitmap/monitor/proofs/proof_goal_keep_bits.lean) RTL2LeanProofs.p1_goal_keep_bits_counterexample; certified_p1_goal_keep_bits|
|CK-COVER-FULL|p2_goal_full (cover)|goal_full: cover property (from_reset && !cancel && accepted==8 && io_req_valid && !io_req_ready)|covered|[Lean](../mmu-proof.rtl2lean/evidence/bitmap/monitor/proofs/proof_goal_full.lean) RTL2LeanProofs.p2_goal_full_witness; certified_p2_goal_full|
