# llptw · 断言与证明

[总览](README.md) · [整模结果](../mmu-proof.rtl2lean/reports/llptw/module_result.json) · [锁定规格](../mmu-proof.rtl2lean/reports/llptw/spec.md)

## 规格检查项

|检查项|类型|要求|审计结论|阻塞原因|
|---|---|---|---|---|
|[CK-API-INPUT](../mmu-proof.rtl2lean/reports/llptw/spec.md#L452)|assume|入口握手与 payload 稳定|environment|—|
|[CK-EVENT-RESULT](../mmu-proof.rtl2lean/reports/llptw/spec.md#L453)|assert|结果字段与参考一致|partial|—|
|[CK-OUT-HANDSHAKE](../mmu-proof.rtl2lean/reports/llptw/spec.md#L454)|assert|结果 valid 保持至 ready|counterexample|t7→8 背压期结果 ID、VPN 和 AF 改变。|
|[CK-RECOVERY](../mmu-proof.rtl2lean/reports/llptw/spec.md#L455)|assert|flush/reset 后无残留有效输出|counterexample|t43 flush 与返回同拍结果和 cache 未撤销；t44 清空。|
|[CK-DUP-MERGE](../mmu-proof.rtl2lean/reports/llptw/spec.md#L456)|assert|合并仅产生一次内存读取|conflict|t64→65 等待合并实际占第二槽，与 P-DUP 不额外占槽冲突。|
|[CK-PMP-FAULT](../mmu-proof.rtl2lean/reports/llptw/spec.md#L457)|assert|访问故障置 `af` 且跳过读取|partial|—|
|[CK-BITMAP-CFG](../mmu-proof.rtl2lean/reports/llptw/spec.md#L458)|assert|位图请求受 BME/CMODE 门控|counterexample|t30 CMODE 置位后仍有位图请求，t31 握手。|
|[CK-BACKPRESSURE](../mmu-proof.rtl2lean/reports/llptw/spec.md#L459)|assert|满槽时 `io_in_ready` 为低|partial|—|
|[CK-COVER-BOUNDARY](../mmu-proof.rtl2lean/reports/llptw/spec.md#L460)|cover|边界组合可达|partial|—|
|[CK-PERF-OBS](../mmu-proof.rtl2lean/reports/llptw/spec.md#L461)|cover|性能事件可达|partial|—|
|[CK-HPTW-REQ](../mmu-proof.rtl2lean/reports/llptw/spec.md#L462)|assert|HPTW 请求不悬空|partial|—|
|[CK-HPTW-RESP](../mmu-proof.rtl2lean/reports/llptw/spec.md#L463)|assert|HPTW 响应字段正确|partial|—|
|[CK-CACHE](../mmu-proof.rtl2lean/reports/llptw/spec.md#L464)|assert|cache 通知保持至 ready|counterexample|t17→18 背压时 VPN 被多槽按位或，握手释放指针也错误。|
|[CK-CSR](../mmu-proof.rtl2lean/reports/llptw/spec.md#L465)|assert|CSR 配置实时生效|conflict|同一位图场景冲突；需确认在途时配置变更协议。|

## dispatch · slice

[原生结果](../mmu-proof.rtl2lean/certificates/llptw/dispatch/result_proof.json) · [模型入口](../mmu-proof.rtl2lean/model/llptw/dispatch/Model.lean) · [文件清单](../mmu-proof.rtl2lean/sources/filelists/llptw/dispatch.f) · [验证计划](../mmu-proof.rtl2lean/reports/llptw/dispatch/plan.md)

|检查项|性质与类型|断言或命题|结果|证明或见证|
|---|---|---|---|---|
|CK-HPTW-REQ|p0_goal_handshake (assert)|goal_handshake: assert (!io_hptw_req_valid \|\| io_hptw_req_ready)|proven|[Lean](../mmu-proof.rtl2lean/evidence/llptw/dispatch/proofs/proof_goal_handshake.lean) RTL2LeanProofs.p0_goal_handshake|
|CK-RECOVERY|p1_goal_cancel (assert)|goal_cancel: assert (!(io_sfence_valid \|\| io_csr_satp_changed \|\| io_csr_vsatp_changed \|\| io_csr_hgatp_changed \|\| io_csr_priv_virt_changed) \|\| !(io_mem_req_valid \|\| io_bitmap_req_valid \|\| io_hptw_req_valid))|proven|[Lean](../mmu-proof.rtl2lean/evidence/llptw/dispatch/proofs/proof_goal_cancel.lean) RTL2LeanProofs.p1_goal_cancel|

## slots · slice

[原生结果](../mmu-proof.rtl2lean/certificates/llptw/slots/result_proof.json) · [模型入口](../mmu-proof.rtl2lean/model/llptw/slots/Model.lean) · [文件清单](../mmu-proof.rtl2lean/sources/filelists/llptw/slots.f) · [验证计划](../mmu-proof.rtl2lean/reports/llptw/slots/plan.md)

|检查项|性质与类型|断言或命题|结果|证明或见证|
|---|---|---|---|---|
|CK-BACKPRESSURE|p0_goal_full (assert)|goal_full: assert (io_in_ready == (state_0 == 0 \|\| state_1 == 0 \|\| state_2 == 0 \|\| state_3 == 0 \|\| state_4 == 0 \|\| state_5 == 0))|proven|[Lean](../mmu-proof.rtl2lean/evidence/llptw/slots/proofs/proof_goal_full.lean) RTL2LeanProofs.p0_goal_full|
|CK-OUT-HANDSHAKE|p1_goal_presence (assert)|goal_presence: assert (io_out_valid == (state_0 == 6 \|\| state_1 == 6 \|\| state_2 == 6 \|\| state_3 == 6 \|\| state_4 == 6 \|\| state_5 == 6))|proven|[Lean](../mmu-proof.rtl2lean/evidence/llptw/slots/proofs/proof_goal_presence.lean) RTL2LeanProofs.p1_goal_presence|
|CK-CACHE|p2_goal_notice (assert)|goal_notice: assert (io_cache_valid == (state_0 == 9 \|\| state_1 == 9 \|\| state_2 == 9 \|\| state_3 == 9 \|\| state_4 == 9 \|\| state_5 == 9))|proven|[Lean](../mmu-proof.rtl2lean/evidence/llptw/slots/proofs/proof_goal_notice.lean) RTL2LeanProofs.p2_goal_notice|

## fault · slice

[原生结果](../mmu-proof.rtl2lean/certificates/llptw/fault/result_proof.json) · [模型入口](../mmu-proof.rtl2lean/model/llptw/fault/Model.lean) · [文件清单](../mmu-proof.rtl2lean/sources/filelists/llptw/fault.f) · [验证计划](../mmu-proof.rtl2lean/reports/llptw/fault/plan.md)

|检查项|性质与类型|断言或命题|结果|证明或见证|
|---|---|---|---|---|
|CK-PMP-FAULT|p0_goal_pmp (assert)|goal_pmp: assert ((_state_T == ((io_pmp_0_resp_ld \|\| io_pmp_0_resp_mmio) ? 4'd6 : 4'd4)) && (_state_T_1 == ((io_pmp_1_resp_ld \|\| io_pmp_1_resp_mmio) ? 4'd6 : 4'd4)))|proven|[Lean](../mmu-proof.rtl2lean/evidence/llptw/fault/proofs/proof_goal_pmp.lean) RTL2LeanProofs.p0_goal_pmp|
|CK-HPTW-RESP|p1_goal_permission (assert)|goal_permission: assert (_GEN_221 == !(io_hptw_resp_bits_h_resp_entry_perm_r && !io_hptw_resp_bits_h_resp_gpf && !io_hptw_resp_bits_h_resp_gaf))|proven|[Lean](../mmu-proof.rtl2lean/evidence/llptw/fault/proofs/proof_goal_permission.lean) RTL2LeanProofs.p1_goal_permission|

## config · slice

[原生结果](../mmu-proof.rtl2lean/certificates/llptw/config/result_proof.json) · [模型入口](../mmu-proof.rtl2lean/model/llptw/config/Model.lean) · [文件清单](../mmu-proof.rtl2lean/sources/filelists/llptw/config.f) · [验证计划](../mmu-proof.rtl2lean/reports/llptw/config/plan.md)

|检查项|性质与类型|断言或命题|结果|证明或见证|
|---|---|---|---|---|
|CK-BITMAP-CFG|p0_goal_entry (assert)|goal_entry: assert (_state_0_T_10 != 10 \|\| (io_csr_mbmc_BME && !io_csr_mbmc_CMODE && !vsStagePf))|proven|[Lean](../mmu-proof.rtl2lean/evidence/llptw/config/proofs/proof_goal_entry.lean) RTL2LeanProofs.p0_goal_entry|
|CK-CSR|p1_goal_stage (assert)|goal_stage: assert (entries_0_req_info_s2xlate != 3 \|\| _state_0_T_10 == ((vsStagePf \|\| gStagePf) ? 6 : 7))|proven|[Lean](../mmu-proof.rtl2lean/evidence/llptw/config/proofs/proof_goal_stage.lean) RTL2LeanProofs.p1_goal_stage|

## merge · slice

[原生结果](../mmu-proof.rtl2lean/certificates/llptw/merge/result_proof.json) · [模型入口](../mmu-proof.rtl2lean/model/llptw/merge/Model.lean) · [文件清单](../mmu-proof.rtl2lean/sources/filelists/llptw/merge.f) · [验证计划](../mmu-proof.rtl2lean/reports/llptw/merge/plan.md)

|检查项|性质与类型|断言或命题|结果|证明或见证|
|---|---|---|---|---|
|CK-DUP-MERGE|p0_goal_join (assert)|goal_join: assert (!(io_mem_req_ready && _mem_arb_io_out_valid && ((io_in_bits_req_info_vpn ^ _mem_arb_io_out_bits_req_info_vpn) < 8) && io_in_bits_req_info_s2xlate == _mem_arb_io_out_bits_req_info_s2xlate) \|\| to_wait)|proven|[Lean](../mmu-proof.rtl2lean/evidence/llptw/merge/proofs/proof_goal_join.lean) RTL2LeanProofs.p0_goal_join|

## result · slice

[原生结果](../mmu-proof.rtl2lean/certificates/llptw/result/result_proof.json) · [模型入口](../mmu-proof.rtl2lean/model/llptw/result/Model.lean) · [文件清单](../mmu-proof.rtl2lean/sources/filelists/llptw/result.f) · [验证计划](../mmu-proof.rtl2lean/reports/llptw/result/plan.md)

|检查项|性质与类型|断言或命题|结果|证明或见证|
|---|---|---|---|---|
|CK-EVENT-RESULT|p0_goal_af (assert)|goal_af: assert ((!(state_0 == 6 ) \|\| io_out_bits_af == (entries_0_af \|\| (entries_0_cf && io_csr_mbmc_BME && !io_csr_mbmc_CMODE))) && (!(state_1 == 6 && state_0 != 6 ) \|\| io_out_bits_af == (entries_1_af \|\| (entries_1_cf && io_csr_mbmc_BME && !io_csr_mbmc_CMODE))) && (!(state_2 == 6 && state_0 != 6 && state_1 != 6 ) \|\| io_out_bits_af == (entries_2_af \|\| (entries_2_cf && io_csr_mbmc_BME && !io_csr_mbmc_CMODE))) && (!(state_3 == 6 && state_0 != 6 && state_1 != 6 && state_2 != 6 ) \|\| io_out_bits_af == (entries_3_af \|\| (entries_3_cf && io_csr_mbmc_BME && !io_csr_mbmc_CMODE))) && (!(state_4 == 6 && state_0 != 6 && state_1 != 6 && state_2 != 6 && state_3 != 6 ) \|\| io_out_bits_af == (entries_4_af \|\| (entries_4_cf && io_csr_mbmc_BME && !io_csr_mbmc_CMODE))) && (!(state_5 == 6 && state_0 != 6 && state_1 != 6 && state_2 != 6 && state_3 != 6 && state_4 != 6 ) \|\| io_out_bits_af == (entries_5_af \|\| (entries_5_cf && io_csr_mbmc_BME && !io_csr_mbmc_CMODE))))|proven|[Lean](../mmu-proof.rtl2lean/evidence/llptw/result/proofs/proof_goal_af.lean) RTL2LeanProofs.p0_goal_af|

## events · slice

[原生结果](../mmu-proof.rtl2lean/certificates/llptw/events/result_proof.json) · [证书源码](../mmu-proof.rtl2lean/certificates/llptw/events/Certificates.lean) · [模型入口](../mmu-proof.rtl2lean/model/llptw/events/Model.lean) · [文件清单](../mmu-proof.rtl2lean/sources/filelists/llptw/events.f) · [验证计划](../mmu-proof.rtl2lean/reports/llptw/events/plan.md)

|检查项|性质与类型|断言或命题|结果|证明或见证|
|---|---|---|---|---|
|CK-COVER-BOUNDARY|p0_goal_blocked (cover)|goal_blocked: cover (io_in_valid && !io_in_ready_0 && io_mem_req_mask_0)|covered|[Lean](../mmu-proof.rtl2lean/evidence/llptw/events/proofs/proof_p0_goal_blocked.lean) RTL2LeanProofs.p0_goal_blocked_witness; certified_p0_goal_blocked|
|CK-COVER-BOUNDARY|p1_goal_overlap (cover)|goal_overlap: cover (perfEvents_0_2 && io_out_valid_0 && io_out_ready)|covered|[Lean](../mmu-proof.rtl2lean/evidence/llptw/events/proofs/proof_p1_goal_overlap.lean) RTL2LeanProofs.p1_goal_overlap_witness; certified_p1_goal_overlap|
|CK-PERF-OBS|p2_goal_perf0 (cover)|goal_perf0: cover (io_perf_0_value == 1)|covered|[Lean](../mmu-proof.rtl2lean/evidence/llptw/events/proofs/proof_p2_goal_perf0.lean) RTL2LeanProofs.p2_goal_perf0_witness; certified_p2_goal_perf0|
|CK-PERF-OBS|p3_goal_perf1 (cover)|goal_perf1: cover (io_perf_1_value == 1)|covered|[Lean](../mmu-proof.rtl2lean/evidence/llptw/events/proofs/proof_p3_goal_perf1.lean) RTL2LeanProofs.p3_goal_perf1_witness; certified_p3_goal_perf1|
|CK-PERF-OBS|p4_goal_perf2 (cover)|goal_perf2: cover (io_perf_2_value == 1)|covered|[Lean](../mmu-proof.rtl2lean/evidence/llptw/events/proofs/proof_p4_goal_perf2.lean) RTL2LeanProofs.p4_goal_perf2_witness; certified_p4_goal_perf2|
|CK-PERF-OBS|p5_goal_perf3 (cover)|goal_perf3: cover (io_perf_3_value == 1)|covered|[Lean](../mmu-proof.rtl2lean/evidence/llptw/events/proofs/proof_p5_goal_perf3.lean) RTL2LeanProofs.p5_goal_perf3_witness; certified_p5_goal_perf3|

## conflict · slice

[原生结果](../mmu-proof.rtl2lean/certificates/llptw/conflict/result_proof.json) · [证书源码](../mmu-proof.rtl2lean/certificates/llptw/conflict/Certificates.lean) · [模型入口](../mmu-proof.rtl2lean/model/llptw/conflict/Model.lean) · [文件清单](../mmu-proof.rtl2lean/sources/filelists/llptw/conflict.f) · [验证计划](../mmu-proof.rtl2lean/reports/llptw/conflict/plan.md)

|检查项|性质与类型|断言或命题|结果|证明或见证|
|---|---|---|---|---|
|CK-OUT-HANDSHAKE|p0_goal_stable_id (assert)|goal_stable_id: assert (flush \|\| !stalled_out \|\| (io_out_valid && io_out_bits_id == prev_id))|counterexample|[Lean](../mmu-proof.rtl2lean/evidence/llptw/conflict/proofs/proof_p0_goal_stable_id.lean) RTL2LeanProofs.p0_goal_stable_id_counterexample; certified_p0_goal_stable_id|
|CK-CACHE|p1_goal_stable_cache (assert)|goal_stable_cache: assert (flush \|\| !stalled_cache \|\| (io_cache_valid && io_cache_bits_vpn == prev_vpn))|counterexample|[Lean](../mmu-proof.rtl2lean/evidence/llptw/conflict/proofs/proof_p1_goal_stable_cache.lean) RTL2LeanProofs.p1_goal_stable_cache_counterexample; certified_p1_goal_stable_cache|
|CK-RECOVERY|p2_goal_immediate (assert)|goal_immediate: assert (!flush \|\| !(io_out_valid \|\| io_cache_valid))|counterexample|[Lean](../mmu-proof.rtl2lean/evidence/llptw/conflict/proofs/proof_p2_goal_immediate.lean) RTL2LeanProofs.p2_goal_immediate_counterexample; certified_p2_goal_immediate|
|CK-BITMAP-CFG|p3_goal_live (assert)|goal_live: assert (!io_bitmap_req_valid \|\| bitmap_enable)|counterexample|[Lean](../mmu-proof.rtl2lean/evidence/llptw/conflict/proofs/proof_p3_goal_live.lean) RTL2LeanProofs.p3_goal_live_counterexample; certified_p3_goal_live|

## observed · slice

[原生结果](../mmu-proof.rtl2lean/certificates/llptw/observed/result_proof.json) · [证书源码](../mmu-proof.rtl2lean/certificates/llptw/observed/Certificates.lean) · [模型入口](../mmu-proof.rtl2lean/model/llptw/observed/Model.lean) · [文件清单](../mmu-proof.rtl2lean/sources/filelists/llptw/observed.f) · [验证计划](../mmu-proof.rtl2lean/reports/llptw/observed/plan.md)

|检查项|性质与类型|断言或命题|结果|证明或见证|
|---|---|---|---|---|
|CK-OUT-HANDSHAKE|p0_goal_stable_id (assert)|goal_stable_id: assert (flush \|\| !stalled_out \|\| (io_out_valid && io_out_bits_id == prev_id))|counterexample|[Lean](../mmu-proof.rtl2lean/evidence/llptw/observed/proofs/proof_p0_goal_stable_id.lean) RTL2LeanProofs.p0_goal_stable_id_counterexample; certified_p0_goal_stable_id|
|CK-CACHE|p1_goal_stable_cache (assert)|goal_stable_cache: assert (flush \|\| !stalled_cache \|\| (io_cache_valid && io_cache_bits_vpn == prev_vpn))|counterexample|[Lean](../mmu-proof.rtl2lean/evidence/llptw/observed/proofs/proof_p1_goal_stable_cache.lean) RTL2LeanProofs.p1_goal_stable_cache_counterexample; certified_p1_goal_stable_cache|
|CK-RECOVERY|p2_goal_immediate (assert)|goal_immediate: assert (!flush \|\| !(io_out_valid \|\| io_cache_valid))|counterexample|[Lean](../mmu-proof.rtl2lean/evidence/llptw/observed/proofs/proof_p2_goal_immediate.lean) RTL2LeanProofs.p2_goal_immediate_counterexample; certified_p2_goal_immediate|
|CK-BITMAP-CFG|p3_goal_live (assert)|goal_live: assert (!io_bitmap_req_valid \|\| bitmap_enable)|counterexample|[Lean](../mmu-proof.rtl2lean/evidence/llptw/observed/proofs/proof_p3_goal_live.lean) RTL2LeanProofs.p3_goal_live_counterexample; certified_p3_goal_live|
