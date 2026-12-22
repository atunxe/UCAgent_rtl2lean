# ptwfilter · 断言与证明

[总览](README.md) · [整模结果](../mmu-proof.rtl2lean/reports/ptwfilter/module_result.json) · [锁定规格](../mmu-proof.rtl2lean/reports/ptwfilter/spec.md)

## 规格检查项

|检查项|类型|要求|审计结论|阻塞原因|
|---|---|---|---|---|
|[CK-API-INPUT](../mmu-proof.rtl2lean/reports/ptwfilter/spec.md#L330)|assume|输入协议与 payload 稳定|environment|—|
|[CK-ACCEPT-READY](../mmu-proof.rtl2lean/reports/ptwfilter/spec.md#L331)|assert|ready 与占用/valid 关系|partial|—|
|[CK-ENQ-PAYLOAD](../mmu-proof.rtl2lean/reports/ptwfilter/spec.md#L332)|assert|入队 payload 与请求一致|counterexample|连续第九笔接受后队列已满，需确认丢单及重新提交策略|
|[CK-DUP-FILTER](../mmu-proof.rtl2lean/reports/ptwfilter/spec.md#L333)|assert|重复请求不入队|partial|—|
|[CK-ISSUE-VALID](../mmu-proof.rtl2lean/reports/ptwfilter/spec.md#L334)|assert|发请求条件与 payload=head|counterexample|背压中的 valid 在 flush 后撤销，严格保持冲突|
|[CK-INFLIGHT-COUNT](../mmu-proof.rtl2lean/reports/ptwfilter/spec.md#L335)|assert|在途计数正确且不超 8|counterexample|flush 后旧返回引发下溢，需确认上游取消协议|
|[CK-RESP-VALID](../mmu-proof.rtl2lean/reports/ptwfilter/spec.md#L336)|assert|响应 valid 与匹配等价|conflict|匹配向量尚需独立全模式地址参考模型|
|[CK-RESP-DATA](../mmu-proof.rtl2lean/reports/ptwfilter/spec.md#L337)|assert|响应数据和清除正确|partial|—|
|[CK-GETGPA](../mmu-proof.rtl2lean/reports/ptwfilter/spec.md#L338)|assert|getGpa 来自命中槽|partial|—|
|[CK-FLUSH](../mmu-proof.rtl2lean/reports/ptwfilter/spec.md#L339)|assert|flush 清空且抑制响应|counterexample|生效沿与匹配返回重叠，下一拍出现残留响应|
|[CK-RESET](../mmu-proof.rtl2lean/reports/ptwfilter/spec.md#L340)|assert|复位清空状态|partial|—|
|[CK-CFG-LIVE](../mmu-proof.rtl2lean/reports/ptwfilter/spec.md#L341)|assert|实时上下文匹配|conflict|混合模式 VMID 来源及 CSR 高位语义待确认|
|[CK-COVER-BOUNDARY](../mmu-proof.rtl2lean/reports/ptwfilter/spec.md#L342)|cover|容量边界可达|conflict|满时同拍接受与 ready 定义冲突；另已覆盖到达满态|
|[CK-COVER-BACKPRESSURE](../mmu-proof.rtl2lean/reports/ptwfilter/spec.md#L343)|cover|背压等待可达|partial|—|
|[CK-COVER-FILTER](../mmu-proof.rtl2lean/reports/ptwfilter/spec.md#L344)|cover|过滤分箱可达|partial|—|
|[CK-COVER-RECOVERY](../mmu-proof.rtl2lean/reports/ptwfilter/spec.md#L345)|cover|恢复分箱可达|partial|—|

## original · full

[原生结果](../mmu-proof.rtl2lean/certificates/ptwfilter/original/result_proof.json) · [模型入口](../mmu-proof.rtl2lean/model/ptwfilter/original/Model.lean) · [文件清单](../mmu-proof.rtl2lean/sources/filelists/ptwfilter/original.f) · [验证计划](../mmu-proof.rtl2lean/reports/ptwfilter/original/plan.md)

|检查项|性质与类型|断言或命题|结果|证明或见证|
|---|---|---|---|---|
|CK-ACCEPT-READY|lean_goal_ready (custom)|∀ (s : Model.State) (u : Model.Inputs),   u.reset = 0 →     ((Model.step s u).snd.outputs.io_tlb_req_0_ready = 1 ↔       BitVec.zeroExtend 5 (BitVec.extractLsb' 647 4 s.regs) + BitVec.zeroExtend 5 u.io_tlb_req_0_valid < 9)|proven|[Lean](../mmu-proof.rtl2lean/evidence/ptwfilter/original/proofs/proof_ready.lean) RTL2LeanProofs.lean_goal_ready|

## burst · slice

[原生结果](../mmu-proof.rtl2lean/certificates/ptwfilter/burst/result_proof.json) · [证书源码](../mmu-proof.rtl2lean/certificates/ptwfilter/burst/Certificates.lean) · [模型入口](../mmu-proof.rtl2lean/model/ptwfilter/burst/Model.lean) · [文件清单](../mmu-proof.rtl2lean/sources/filelists/ptwfilter/burst.f) · [验证计划](../mmu-proof.rtl2lean/reports/ptwfilter/burst/plan.md)

|检查项|性质与类型|断言或命题|结果|证明或见证|
|---|---|---|---|---|
|CK-ENQ-PAYLOAD|p0_goal_ninth (assert)|goal_ninth: assert property (phase!=12 \|\| !clean \|\| foundNinth)|counterexample|[Lean](../mmu-proof.rtl2lean/evidence/ptwfilter/burst/proofs/proof_p0_goal_ninth_counterexample.lean) RTL2LeanProofs.p0_goal_ninth_counterexample; certified_p0_goal_ninth|
|CK-ENQ-PAYLOAD|p1_goal_nine (cover)|goal_nine: cover property (phase==12 && clean)|covered|[Lean](../mmu-proof.rtl2lean/evidence/ptwfilter/burst/proofs/proof_p1_goal_nine_witness.lean) RTL2LeanProofs.p1_goal_nine_witness; certified_p1_goal_nine|

## monitor · slice

[原生结果](../mmu-proof.rtl2lean/certificates/ptwfilter/monitor/result_proof.json) · [证书源码](../mmu-proof.rtl2lean/certificates/ptwfilter/monitor/Certificates.lean) · [模型入口](../mmu-proof.rtl2lean/model/ptwfilter/monitor/Model.lean) · [文件清单](../mmu-proof.rtl2lean/sources/filelists/ptwfilter/monitor.f) · [验证计划](../mmu-proof.rtl2lean/reports/ptwfilter/monitor/plan.md)

|检查项|性质与类型|断言或命题|结果|证明或见证|
|---|---|---|---|---|
|CK-API-INPUT|p0_env_hold (assume)|env_hold: assume property (!stalled \|\| reset \|\| (io_tlb_req_0_valid && incoming==saved))|assumption|constrains admissible input prefixes|
|CK-ACCEPT-READY|p1_goal_credit (assert)|goal_credit: assert property (io_tlb_req_0_ready == (counter<=7 \|\| (counter==8 && !io_tlb_req_0_valid)))|unresolved|no verified evidence and automatic search is disabled|
|CK-ENQ-PAYLOAD|p2_goal_payload (assert)|goal_payload: assert property (!run \|\| !wrote \|\| stored==queued)|unresolved|no verified evidence and automatic search is disabled|
|CK-DUP-FILTER|p3_goal_no_duplicate (assert)|goal_no_duplicate: assert property (!run \|\| !dup \|\| !do_enq)|unresolved|no verified evidence and automatic search is disabled|
|CK-ISSUE-VALID|p4_goal_head (assert)|goal_head: assert property (!run \|\| (io_ptw_req_0_valid == (vv[issPtr] && (issPtr!=enqPtr \|\| mayFullIss) && inflight_counter!=8 && !issue_filtered) && (!io_ptw_req_0_valid \|\| sent==front)))|unresolved|no verified evidence and automatic search is disabled|
|CK-ISSUE-VALID|p5_goal_strict_wait (assert)|goal_strict_wait: assert property (!run \|\| !waitReq \|\| (io_ptw_req_0_valid && sent==blocked))|counterexample|[Lean](../mmu-proof.rtl2lean/evidence/ptwfilter/monitor/proofs/proof_strict_wait.lean) RTL2LeanProofs.p5_goal_strict_wait_counterexample; certified_p5_goal_strict_wait|
|CK-INFLIGHT-COUNT|p6_goal_balance (assert)|goal_balance: assert property (!run \|\| {1'b0,inflight_counter}==expected)|counterexample|[Lean](../mmu-proof.rtl2lean/evidence/ptwfilter/monitor/proofs/proof_balance.lean) RTL2LeanProofs.p6_goal_balance_counterexample; certified_p6_goal_balance|
|CK-INFLIGHT-COUNT|p7_goal_limit (assert)|goal_limit: assert property (!run \|\| inflight_counter<=8)|counterexample|[Lean](../mmu-proof.rtl2lean/evidence/ptwfilter/monitor/proofs/proof_limit.lean) RTL2LeanProofs.p7_goal_limit_counterexample; certified_p7_goal_limit|
|CK-RESP-VALID|p8_goal_forward (assert)|goal_forward: assert property (!run \|\| io_tlb_resp_valid==(hadHit && !d2))|unresolved|no verified evidence and automatic search is disabled|
|CK-RESP-DATA|p9_goal_data (assert)|goal_data: assert property (!run \|\| !io_tlb_resp_valid \|\| prior=={io_tlb_resp_bits_data_s2xlate,io_tlb_resp_bits_data_s1_entry_tag,io_tlb_resp_bits_data_s1_entry_asid,io_tlb_resp_bits_data_s1_entry_vmid,io_tlb_resp_bits_data_s1_entry_n,io_tlb_resp_bits_data_s1_entry_pbmt,io_tlb_resp_bits_data_s1_entry_perm_d,io_tlb_resp_bits_data_s1_entry_perm_a,io_tlb_resp_bits_data_s1_entry_perm_g,io_tlb_resp_bits_data_s1_entry_perm_u,io_tlb_resp_bits_data_s1_entry_perm_x,io_tlb_resp_bits_data_s1_entry_perm_w,io_tlb_resp_bits_data_s1_entry_perm_r,io_tlb_resp_bits_data_s1_entry_level,io_tlb_resp_bits_data_s1_entry_v,io_tlb_resp_bits_data_s1_entry_ppn,io_tlb_resp_bits_data_s1_addr_low,io_tlb_resp_bits_data_s1_ppn_low_0,io_tlb_resp_bits_data_s1_ppn_low_1,io_tlb_resp_bits_data_s1_ppn_low_2,io_tlb_resp_bits_data_s1_ppn_low_3,io_tlb_resp_bits_data_s1_ppn_low_4,io_tlb_resp_bits_data_s1_ppn_low_5,io_tlb_resp_bits_data_s1_ppn_low_6,io_tlb_resp_bits_data_s1_ppn_low_7,io_tlb_resp_bits_data_s1_valididx_0,io_tlb_resp_bits_data_s1_valididx_1,io_tlb_resp_bits_data_s1_valididx_2,io_tlb_resp_bits_data_s1_valididx_3,io_tlb_resp_bits_data_s1_valididx_4,io_tlb_resp_bits_data_s1_valididx_5,io_tlb_resp_bits_data_s1_valididx_6,io_tlb_resp_bits_data_s1_valididx_7,io_tlb_resp_bits_data_s1_pteidx_0,io_tlb_resp_bits_data_s1_pteidx_1,io_tlb_resp_bits_data_s1_pteidx_2,io_tlb_resp_bits_data_s1_pteidx_3,io_tlb_resp_bits_data_s1_pteidx_4,io_tlb_resp_bits_data_s1_pteidx_5,io_tlb_resp_bits_data_s1_pteidx_6,io_tlb_resp_bits_data_s1_pteidx_7,io_tlb_resp_bits_data_s1_pf,io_tlb_resp_bits_data_s1_af,io_tlb_resp_bits_data_s2_entry_tag,io_tlb_resp_bits_data_s2_entry_vmid,io_tlb_resp_bits_data_s2_entry_n,io_tlb_resp_bits_data_s2_entry_pbmt,io_tlb_resp_bits_data_s2_entry_ppn,io_tlb_resp_bits_data_s2_entry_perm_d,io_tlb_resp_bits_data_s2_entry_perm_a,io_tlb_resp_bits_data_s2_entry_perm_x,io_tlb_resp_bits_data_s2_entry_perm_w,io_tlb_resp_bits_data_s2_entry_perm_r,io_tlb_resp_bits_data_s2_entry_level,io_tlb_resp_bits_data_s2_gpf,io_tlb_resp_bits_data_s2_gaf})|unresolved|no verified evidence and automatic search is disabled|
|CK-RESP-DATA|p10_goal_clear (assert)|goal_clear: assert property (!run \|\| !(\|(vv & cleared)))|unresolved|no verified evidence and automatic search is disabled|
|CK-GETGPA|p11_goal_priority (assert)|goal_priority: assert property (!run \|\| !io_tlb_resp_valid \|\| io_tlb_resp_bits_data_getGpa==gpa)|unresolved|no verified evidence and automatic search is disabled|
|CK-FLUSH|p12_goal_timing (assert)|goal_timing: assert property (!run \|\| (flushNow==d2 && (!d2 \|\| !io_tlb_resp_valid)))|unresolved|no verified evidence and automatic search is disabled|
|CK-FLUSH|p13_goal_purge (assert)|goal_purge: assert property (!cancelled \|\| emptyState)|unresolved|no verified evidence and automatic search is disabled|
|CK-FLUSH|p14_goal_no_stale (assert)|goal_no_stale: assert property (!cancelled \|\| !io_tlb_resp_valid)|counterexample|[Lean](../mmu-proof.rtl2lean/evidence/ptwfilter/monitor/proofs/proof_no_stale.lean) RTL2LeanProofs.p14_goal_no_stale_counterexample; certified_p14_goal_no_stale|
|CK-RESET|p15_goal_reset_state (assert)|goal_reset_state: assert property (!wasReset \|\| (emptyState && !io_tlb_resp_valid))|unresolved|no verified evidence and automatic search is disabled|
|CK-CFG-LIVE|p16_goal_context0 (assert)|goal_context0: assert property (!run \|\| !io_ptw_resp_valid \|\| !hits[0] \|\|  (io_ptw_resp_bits_s2xlate==0 ? (io_ptw_resp_bits_s1_entry_perm_g \|\| io_ptw_resp_bits_s1_entry_asid==io_csr_satp_asid) :  io_ptw_resp_bits_s2xlate==2 ? io_ptw_resp_bits_s2_entry_vmid==io_csr_hgatp_vmid :  ((io_ptw_resp_bits_s1_entry_perm_g \|\| io_ptw_resp_bits_s1_entry_asid==io_csr_vsatp_asid) && io_ptw_resp_bits_s1_entry_vmid==io_csr_hgatp_vmid)))|unresolved|no verified evidence and automatic search is disabled|
|CK-CFG-LIVE|p17_goal_context1 (assert)|goal_context1: assert property (!run \|\| !io_ptw_resp_valid \|\| !hits[1] \|\|  (io_ptw_resp_bits_s2xlate==0 ? (io_ptw_resp_bits_s1_entry_perm_g \|\| io_ptw_resp_bits_s1_entry_asid==io_csr_satp_asid) :  io_ptw_resp_bits_s2xlate==2 ? io_ptw_resp_bits_s2_entry_vmid==io_csr_hgatp_vmid :  ((io_ptw_resp_bits_s1_entry_perm_g \|\| io_ptw_resp_bits_s1_entry_asid==io_csr_vsatp_asid) && io_ptw_resp_bits_s1_entry_vmid==io_csr_hgatp_vmid)))|unresolved|no verified evidence and automatic search is disabled|
|CK-CFG-LIVE|p18_goal_context2 (assert)|goal_context2: assert property (!run \|\| !io_ptw_resp_valid \|\| !hits[2] \|\|  (io_ptw_resp_bits_s2xlate==0 ? (io_ptw_resp_bits_s1_entry_perm_g \|\| io_ptw_resp_bits_s1_entry_asid==io_csr_satp_asid) :  io_ptw_resp_bits_s2xlate==2 ? io_ptw_resp_bits_s2_entry_vmid==io_csr_hgatp_vmid :  ((io_ptw_resp_bits_s1_entry_perm_g \|\| io_ptw_resp_bits_s1_entry_asid==io_csr_vsatp_asid) && io_ptw_resp_bits_s1_entry_vmid==io_csr_hgatp_vmid)))|unresolved|no verified evidence and automatic search is disabled|
|CK-CFG-LIVE|p19_goal_context3 (assert)|goal_context3: assert property (!run \|\| !io_ptw_resp_valid \|\| !hits[3] \|\|  (io_ptw_resp_bits_s2xlate==0 ? (io_ptw_resp_bits_s1_entry_perm_g \|\| io_ptw_resp_bits_s1_entry_asid==io_csr_satp_asid) :  io_ptw_resp_bits_s2xlate==2 ? io_ptw_resp_bits_s2_entry_vmid==io_csr_hgatp_vmid :  ((io_ptw_resp_bits_s1_entry_perm_g \|\| io_ptw_resp_bits_s1_entry_asid==io_csr_vsatp_asid) && io_ptw_resp_bits_s1_entry_vmid==io_csr_hgatp_vmid)))|unresolved|no verified evidence and automatic search is disabled|
|CK-CFG-LIVE|p20_goal_context4 (assert)|goal_context4: assert property (!run \|\| !io_ptw_resp_valid \|\| !hits[4] \|\|  (io_ptw_resp_bits_s2xlate==0 ? (io_ptw_resp_bits_s1_entry_perm_g \|\| io_ptw_resp_bits_s1_entry_asid==io_csr_satp_asid) :  io_ptw_resp_bits_s2xlate==2 ? io_ptw_resp_bits_s2_entry_vmid==io_csr_hgatp_vmid :  ((io_ptw_resp_bits_s1_entry_perm_g \|\| io_ptw_resp_bits_s1_entry_asid==io_csr_vsatp_asid) && io_ptw_resp_bits_s1_entry_vmid==io_csr_hgatp_vmid)))|unresolved|no verified evidence and automatic search is disabled|
|CK-CFG-LIVE|p21_goal_context5 (assert)|goal_context5: assert property (!run \|\| !io_ptw_resp_valid \|\| !hits[5] \|\|  (io_ptw_resp_bits_s2xlate==0 ? (io_ptw_resp_bits_s1_entry_perm_g \|\| io_ptw_resp_bits_s1_entry_asid==io_csr_satp_asid) :  io_ptw_resp_bits_s2xlate==2 ? io_ptw_resp_bits_s2_entry_vmid==io_csr_hgatp_vmid :  ((io_ptw_resp_bits_s1_entry_perm_g \|\| io_ptw_resp_bits_s1_entry_asid==io_csr_vsatp_asid) && io_ptw_resp_bits_s1_entry_vmid==io_csr_hgatp_vmid)))|unresolved|no verified evidence and automatic search is disabled|
|CK-CFG-LIVE|p22_goal_context6 (assert)|goal_context6: assert property (!run \|\| !io_ptw_resp_valid \|\| !hits[6] \|\|  (io_ptw_resp_bits_s2xlate==0 ? (io_ptw_resp_bits_s1_entry_perm_g \|\| io_ptw_resp_bits_s1_entry_asid==io_csr_satp_asid) :  io_ptw_resp_bits_s2xlate==2 ? io_ptw_resp_bits_s2_entry_vmid==io_csr_hgatp_vmid :  ((io_ptw_resp_bits_s1_entry_perm_g \|\| io_ptw_resp_bits_s1_entry_asid==io_csr_vsatp_asid) && io_ptw_resp_bits_s1_entry_vmid==io_csr_hgatp_vmid)))|unresolved|no verified evidence and automatic search is disabled|
|CK-CFG-LIVE|p23_goal_context7 (assert)|goal_context7: assert property (!run \|\| !io_ptw_resp_valid \|\| !hits[7] \|\|  (io_ptw_resp_bits_s2xlate==0 ? (io_ptw_resp_bits_s1_entry_perm_g \|\| io_ptw_resp_bits_s1_entry_asid==io_csr_satp_asid) :  io_ptw_resp_bits_s2xlate==2 ? io_ptw_resp_bits_s2_entry_vmid==io_csr_hgatp_vmid :  ((io_ptw_resp_bits_s1_entry_perm_g \|\| io_ptw_resp_bits_s1_entry_asid==io_csr_vsatp_asid) && io_ptw_resp_bits_s1_entry_vmid==io_csr_hgatp_vmid)))|unresolved|no verified evidence and automatic search is disabled|
|CK-COVER-BOUNDARY|p24_goal_empty (cover)|goal_empty: cover property (run && accept && counter==0)|covered|[Lean](../mmu-proof.rtl2lean/evidence/ptwfilter/monitor/proofs/proof_empty.lean) RTL2LeanProofs.p24_goal_empty_witness; certified_p24_goal_empty|
|CK-COVER-BOUNDARY|p25_goal_near (cover)|goal_near: cover property (run && accept && counter==7)|covered|[Lean](../mmu-proof.rtl2lean/evidence/ptwfilter/monitor/proofs/proof_near_v2.lean) RTL2LeanProofs.p25_goal_near_witness; certified_p25_goal_near|
|CK-COVER-BOUNDARY|p26_goal_full (cover)|goal_full: cover property (run && counter==8 && wrote)|covered|[Lean](../mmu-proof.rtl2lean/evidence/ptwfilter/monitor/proofs/proof_full.lean) RTL2LeanProofs.p26_goal_full_witness; certified_p26_goal_full|
|CK-COVER-BOUNDARY|p27_goal_full_accept (cover)|goal_full_accept: cover property (run && accept && counter==8)|unresolved|no verified evidence and automatic search is disabled|
|CK-COVER-BACKPRESSURE|p28_goal_wait (cover)|goal_wait: cover property (run && io_ptw_req_0_valid && !io_ptw_req_0_ready)|covered|[Lean](../mmu-proof.rtl2lean/evidence/ptwfilter/monitor/proofs/proof_wait.lean) RTL2LeanProofs.p28_goal_wait_witness; certified_p28_goal_wait|
|CK-COVER-FILTER|p29_goal_queue (cover)|goal_queue: cover property (run && dup && !do_enq)|covered|[Lean](../mmu-proof.rtl2lean/evidence/ptwfilter/monitor/proofs/proof_queue.lean) RTL2LeanProofs.p29_goal_queue_witness; certified_p29_goal_queue|
|CK-COVER-FILTER|p30_goal_recent (cover)|goal_recent: cover property (run && accept && io_tlb_resp_valid && io_tlb_req_0_bits_vpn==0 && io_tlb_req_0_bits_s2xlate==0 && io_tlb_resp_bits_data_s2xlate==0 && io_tlb_resp_bits_data_s1_entry_tag==0 && io_tlb_resp_bits_data_s1_valididx_0 && (io_tlb_resp_bits_data_s1_entry_perm_g \|\| io_tlb_resp_bits_data_s1_entry_asid==io_csr_satp_asid))|covered|[Lean](../mmu-proof.rtl2lean/evidence/ptwfilter/monitor/proofs/proof_recent.lean) RTL2LeanProofs.p30_goal_recent_witness; certified_p30_goal_recent|
|CK-COVER-FILTER|p31_goal_pass (cover)|goal_pass: cover property (run && accepted && do_enq)|covered|[Lean](../mmu-proof.rtl2lean/evidence/ptwfilter/monitor/proofs/proof_pass.lean) RTL2LeanProofs.p31_goal_pass_witness; certified_p31_goal_pass|
|CK-COVER-RECOVERY|p32_goal_flush0 (cover)|goal_flush0: cover property (run && d2 && flushNow && inflight_counter==0)|covered|[Lean](../mmu-proof.rtl2lean/evidence/ptwfilter/monitor/proofs/proof_flush0.lean) RTL2LeanProofs.p32_goal_flush0_witness; certified_p32_goal_flush0|
|CK-COVER-RECOVERY|p33_goal_flush1 (cover)|goal_flush1: cover property (run && d2 && flushNow && inflight_counter==1)|covered|[Lean](../mmu-proof.rtl2lean/evidence/ptwfilter/monitor/proofs/proof_flush1.lean) RTL2LeanProofs.p33_goal_flush1_witness; certified_p33_goal_flush1|
|CK-COVER-RECOVERY|p34_goal_flush8 (cover)|goal_flush8: cover property (run && d2 && flushNow && inflight_counter==8)|covered|[Lean](../mmu-proof.rtl2lean/evidence/ptwfilter/monitor/proofs/proof_flush8.lean) RTL2LeanProofs.p34_goal_flush8_witness; certified_p34_goal_flush8|
|CK-FLUSH|p35_goal_collision (cover)|goal_collision: cover property (run && d2 && io_ptw_resp_valid && \|hits)|covered|[Lean](../mmu-proof.rtl2lean/evidence/ptwfilter/monitor/proofs/proof_collision.lean) RTL2LeanProofs.p35_goal_collision_witness; certified_p35_goal_collision|
|CK-GETGPA|p36_goal_gpa_hit (cover)|goal_gpa_hit: cover property (run && io_tlb_resp_valid && io_tlb_resp_bits_data_getGpa)|covered|[Lean](../mmu-proof.rtl2lean/evidence/ptwfilter/monitor/proofs/proof_gpa_hit.lean) RTL2LeanProofs.p36_goal_gpa_hit_witness; certified_p36_goal_gpa_hit|
|CK-RESP-VALID|p37_goal_miss (cover)|goal_miss: cover property (run && io_ptw_resp_valid && !(\|hits) && \|vv)|covered|[Lean](../mmu-proof.rtl2lean/evidence/ptwfilter/monitor/proofs/proof_miss.lean) RTL2LeanProofs.p37_goal_miss_witness; certified_p37_goal_miss|
|CK-INFLIGHT-COUNT|p38_goal_both (cover)|goal_both: cover property (run && issue && io_ptw_resp_valid)|covered|[Lean](../mmu-proof.rtl2lean/evidence/ptwfilter/monitor/proofs/proof_both.lean) RTL2LeanProofs.p38_goal_both_witness; certified_p38_goal_both|
|CK-CFG-LIVE|p39_goal_global (cover)|goal_global: cover property (run && io_ptw_resp_valid && \|hits && io_ptw_resp_bits_s1_entry_perm_g && io_ptw_resp_bits_s1_entry_asid!=io_csr_satp_asid)|covered|[Lean](../mmu-proof.rtl2lean/evidence/ptwfilter/monitor/proofs/proof_global.lean) RTL2LeanProofs.p39_goal_global_witness; certified_p39_goal_global|

## credit · cone

[原生结果](../mmu-proof.rtl2lean/certificates/ptwfilter/credit/result_proof.json) · [模型入口](../mmu-proof.rtl2lean/model/ptwfilter/credit/Model.lean) · [文件清单](../mmu-proof.rtl2lean/sources/filelists/ptwfilter/credit.f) · [验证计划](../mmu-proof.rtl2lean/reports/ptwfilter/credit/plan.md)

|检查项|性质与类型|断言或命题|结果|证明或见证|
|---|---|---|---|---|
|CK-ACCEPT-READY|p0_goal_ready (assert)|goal_ready: assert property (io_tlb_req_0_ready == (counter < 8 \|\| (counter == 8 && !io_tlb_req_0_valid)))|proven|[Lean](../mmu-proof.rtl2lean/evidence/ptwfilter/credit/proofs/proof_ready.lean) RTL2LeanProofs.p0_goal_ready|
