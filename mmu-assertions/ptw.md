# ptw · 断言与证明

[总览](README.md) · [整模结果](../mmu-proof.rtl2lean/reports/ptw/module_result.json) · [锁定规格](../mmu-proof.rtl2lean/reports/ptw/spec.md)

## 规格检查项

|检查项|类型|要求|审计结论|阻塞原因|
|---|---|---|---|---|
|[CK-API-INPUT](../mmu-proof.rtl2lean/reports/ptw/spec.md#L422)|assume|`request.valid` 时载荷稳定|conflict|无宏视图初始化无法转换；等待请求稳定只覆盖部分契约，对端返回和无效拍数据保持未确认。Picker 首拍复位采样不一致，显式复位沿的独立 RTL 对照通过。|
|[CK-REQ-ACCEPT](../mmu-proof.rtl2lean/reports/ptw/spec.md#L423)|assert|仅 valid&ready 同拍接受|partial|—|
|[CK-S1-WALK](../mmu-proof.rtl2lean/reports/ptw/spec.md#L424)|assert|叶节点翻译与故障符合参考模型|counterexample|返回后改变无效拍 PTE 数据影响叶 PPN；缺完整页表参考模型。|
|[CK-S1-HIT](../mmu-proof.rtl2lean/reports/ptw/spec.md#L425)|assert|命中旁路条目用于响应|partial|—|
|[CK-GWALK](../mmu-proof.rtl2lean/reports/ptw/spec.md#L426)|assert|G 阶段合并与 `gpf`/`gaf` 正确|partial|—|
|[CK-LLPTW](../mmu-proof.rtl2lean/reports/ptw/spec.md#L427)|assert|`llptw` 仅在条件满足时有效|conflict|交接端口身份一致不能推出层级和无故障条件。|
|[CK-BITMAP](../mmu-proof.rtl2lean/reports/ptw/spec.md#L428)|assert|`cf` 正确合并|partial|—|
|[CK-PMP](../mmu-proof.rtl2lean/reports/ptw/spec.md#L429)|assert|访问故障正确置位|conflict|地址一致不能推出拒绝与 MMIO 故障置位，需对端采样契约。|
|[CK-RESP-RESULT](../mmu-proof.rtl2lean/reports/ptw/spec.md#L430)|assert|响应载荷保持且分类正确|counterexample|背压时实时存储器输入改变响应权限，需确认数据有效期及完整分类。|
|[CK-REFILL](../mmu-proof.rtl2lean/reports/ptw/spec.md#L431)|assert|refill 与上下文一致|counterexample|stage1Hit 旁路可能沿用前一事务 VPN。端口同源不能证明与请求历史一致。|
|[CK-FLUSH](../mmu-proof.rtl2lean/reports/ptw/spec.md#L432)|assert|flush 取消且可恢复|conflict|旧响应跨事务隔离未证；响应背压与取消同拍仍可见，下一拍撤销。严格保持与取消优先级待裁定。|
|[CK-COVER-BOUNDARY](../mmu-proof.rtl2lean/reports/ptw/spec.md#L433)|cover|背压与层级边界可达|conflict|旁路条目 0 的等待分箱不代表各层级实际遍历全部可达。|
|[CK-PERF](../mmu-proof.rtl2lean/reports/ptw/spec.md#L434)|cover|性能事件可达|conflict|索引语义及交叉覆盖仍待确认。|

## interfaces · full

[原生结果](../mmu-proof.rtl2lean/certificates/ptw/interfaces/result_proof.json) · [模型入口](../mmu-proof.rtl2lean/model/ptw/interfaces/Model.lean) · [文件清单](../mmu-proof.rtl2lean/sources/filelists/ptw/interfaces.f) · [验证计划](../mmu-proof.rtl2lean/reports/ptw/interfaces/plan.md)

|检查项|性质与类型|断言或命题|结果|证明或见证|
|---|---|---|---|---|
|CK-PMP|lean_goal_address (custom)|∀ (s : Model.State) (i : Model.Inputs),   (Model.settle s i).snd.io_pmp_req_bits_addr = (Model.settle s i).snd.io_mem_req_bits_addr|proven|[Lean](../mmu-proof.rtl2lean/evidence/ptw/interfaces/proofs/proof_address.lean) RTL2LeanProofs.lean_goal_address|
|CK-REFILL|lean_goal_identity (custom)|∀ (s : Model.State) (i : Model.Inputs),   let o := (Model.settle s i).snd;   o.io_resp_bits_source = o.io_refill_req_info_source ∧ o.io_resp_bits_s2xlate = o.io_refill_req_info_s2xlate|proven|[Lean](../mmu-proof.rtl2lean/evidence/ptw/interfaces/proofs/proof_identity.lean) RTL2LeanProofs.lean_goal_identity|
|CK-LLPTW|lean_goal_handoff (custom)|∀ (s : Model.State) (i : Model.Inputs),   let o := (Model.settle s i).snd;   o.io_llptw_bits_req_info_vpn = o.io_refill_req_info_vpn ∧     o.io_llptw_bits_req_info_source = o.io_refill_req_info_source ∧       o.io_llptw_bits_req_info_s2xlate = o.io_refill_req_info_s2xlate|proven|[Lean](../mmu-proof.rtl2lean/evidence/ptw/interfaces/proofs/proof_handoff.lean) RTL2LeanProofs.lean_goal_handoff|

## transactions · cone

[原生结果](../mmu-proof.rtl2lean/certificates/ptw/transactions/result_proof.json) · [证书源码](../mmu-proof.rtl2lean/certificates/ptw/transactions/Certificates.lean) · [模型入口](../mmu-proof.rtl2lean/model/ptw/transactions/Model.lean) · [文件清单](../mmu-proof.rtl2lean/sources/filelists/ptw/transactions.f) · [验证计划](../mmu-proof.rtl2lean/reports/ptw/transactions/plan.md)

|检查项|性质与类型|断言或命题|结果|证明或见证|
|---|---|---|---|---|
|CK-API-INPUT|p0_env_payload (assume)|env_payload: assume (!blocked\|\|!io_req_valid\|\|oldreq==req)|assumption|constrains admissible input prefixes|
|CK-REQ-ACCEPT|p1_goal_owner (assert)|goal_owner: assert (active\|\|(!io_resp_valid&&!io_llptw_valid&&!io_mem_req_valid&&!io_hptw_req_valid&&!io_bitmap_req_valid))|unresolved|no verified evidence and automatic search is disabled|
|CK-REFILL|p2_goal_context (assert)|goal_context: assert (!active\|\|expected==nowid)|counterexample|[Lean](../mmu-proof.rtl2lean/evidence/ptw/transactions/proofs/proof_goal_context.lean) RTL2LeanProofs.p2_goal_context_counterexample; certified_p2_goal_context|
|CK-S1-HIT|p3_goal_entries (assert)|goal_entries: assert (!(active&&hit&&io_resp_valid)\|\|entries==bypass)|unresolved|no verified evidence and automatic search is disabled|
|CK-S1-WALK|p4_goal_leaf (assert)|goal_leaf: assert (!(active&&ordinary&&havepte&&io_resp_valid&&pte[7:0]==8'hc3&&pte[63:46]==0&&pte[36:10]==0)\|\|({io_resp_bits_resp_entry_0_ppn,io_resp_bits_resp_entry_0_ppn_low}==pte[53:10]&&io_resp_bits_resp_entry_0_perm_r&&!io_resp_bits_resp_entry_0_pf))|counterexample|[Lean](../mmu-proof.rtl2lean/evidence/ptw/transactions/proofs/proof_goal_leaf.lean) RTL2LeanProofs.p4_goal_leaf_counterexample; certified_p4_goal_leaf|
|CK-GWALK|p5_goal_guest (assert)|goal_guest: assert (!(active&&gfail&&io_resp_valid)\|\|io_resp_bits_h_resp_gpf)|unresolved|no verified evidence and automatic search is disabled|
|CK-LLPTW|p6_goal_lower (assert)|goal_lower: assert (!io_llptw_valid\|\|(active&&io_refill_level==1&&{io_llptw_bits_req_info_vpn,io_llptw_bits_req_info_source,io_llptw_bits_req_info_s2xlate}==expected))|unresolved|no verified evidence and automatic search is disabled|
|CK-BITMAP|p7_goal_bitmap (assert)|goal_bitmap: assert (!(active&&ordinary&&cfseen&&io_resp_valid)\|\|io_resp_bits_resp_entry_0_cf)|unresolved|no verified evidence and automatic search is disabled|
|CK-PMP|p8_goal_denied (assert)|goal_denied: assert (!(active&&ordinary&&deny&&!havepte&&io_resp_valid)\|\|io_resp_bits_resp_entry_0_af)|unresolved|no verified evidence and automatic search is disabled|
|CK-RESP-RESULT|p9_goal_hold (assert)|goal_hold: assert (!stall\|\|(io_resp_valid&&oldresp==resp))|counterexample|[Lean](../mmu-proof.rtl2lean/evidence/ptw/transactions/proofs/proof_goal_hold.lean) RTL2LeanProofs.p9_goal_hold_counterexample; certified_p9_goal_hold|
|CK-FLUSH|p10_goal_recover (assert)|goal_recover: assert (!flushed\|\|(io_req_ready&&!io_resp_valid))|unresolved|no verified evidence and automatic search is disabled|
|CK-FLUSH|p11_goal_restart (cover)|goal_restart: cover (flushed&&fire&&!io_resp_valid)|covered|[Lean](../mmu-proof.rtl2lean/evidence/ptw/transactions/proofs/proof_goal_restart.lean) RTL2LeanProofs.p11_goal_restart_witness; certified_p11_goal_restart|
|CK-COVER-BOUNDARY|p12_goal_level0 (cover)|goal_level0: cover (active&&!cancel&&waitresp&&io_resp_bits_resp_entry_0_level==0)|covered|[Lean](../mmu-proof.rtl2lean/evidence/ptw/transactions/proofs/proof_goal_level0.lean) RTL2LeanProofs.p12_goal_level0_witness; certified_p12_goal_level0|
|CK-COVER-BOUNDARY|p13_goal_level1 (cover)|goal_level1: cover (active&&!cancel&&waitresp&&io_resp_bits_resp_entry_0_level==1)|covered|[Lean](../mmu-proof.rtl2lean/evidence/ptw/transactions/proofs/proof_goal_level1.lean) RTL2LeanProofs.p13_goal_level1_witness; certified_p13_goal_level1|
|CK-COVER-BOUNDARY|p14_goal_level2 (cover)|goal_level2: cover (active&&!cancel&&waitresp&&io_resp_bits_resp_entry_0_level==2)|covered|[Lean](../mmu-proof.rtl2lean/evidence/ptw/transactions/proofs/proof_goal_level2.lean) RTL2LeanProofs.p14_goal_level2_witness; certified_p14_goal_level2|
|CK-COVER-BOUNDARY|p15_goal_level3 (cover)|goal_level3: cover (active&&!cancel&&waitresp&&io_resp_bits_resp_entry_0_level==3)|covered|[Lean](../mmu-proof.rtl2lean/evidence/ptw/transactions/proofs/proof_goal_level3.lean) RTL2LeanProofs.p15_goal_level3_witness; certified_p15_goal_level3|
|CK-PERF|p16_goal_perf0 (cover)|goal_perf0: cover (age==3&&io_perf_0_value==1)|covered|[Lean](../mmu-proof.rtl2lean/evidence/ptw/transactions/proofs/proof_goal_perf0.lean) RTL2LeanProofs.p16_goal_perf0_witness; certified_p16_goal_perf0|
|CK-PERF|p17_goal_perf1 (cover)|goal_perf1: cover (age==3&&io_perf_1_value==1)|covered|[Lean](../mmu-proof.rtl2lean/evidence/ptw/transactions/proofs/proof_goal_perf1.lean) RTL2LeanProofs.p17_goal_perf1_witness; certified_p17_goal_perf1|
|CK-PERF|p18_goal_perf2 (cover)|goal_perf2: cover (age==3&&io_perf_2_value==1)|covered|[Lean](../mmu-proof.rtl2lean/evidence/ptw/transactions/proofs/proof_goal_perf2.lean) RTL2LeanProofs.p18_goal_perf2_witness; certified_p18_goal_perf2|
|CK-PERF|p19_goal_perf3 (cover)|goal_perf3: cover (age==3&&io_perf_3_value==1)|covered|[Lean](../mmu-proof.rtl2lean/evidence/ptw/transactions/proofs/proof_goal_perf3.lean) RTL2LeanProofs.p19_goal_perf3_witness; certified_p19_goal_perf3|
|CK-PERF|p20_goal_perf4 (cover)|goal_perf4: cover (age==3&&io_perf_4_value==1)|covered|[Lean](../mmu-proof.rtl2lean/evidence/ptw/transactions/proofs/proof_goal_perf4.lean) RTL2LeanProofs.p20_goal_perf4_witness; certified_p20_goal_perf4|
|CK-PERF|p21_goal_perf5 (cover)|goal_perf5: cover (age==3&&io_perf_5_value==1)|covered|[Lean](../mmu-proof.rtl2lean/evidence/ptw/transactions/proofs/proof_goal_perf5.lean) RTL2LeanProofs.p21_goal_perf5_witness; certified_p21_goal_perf5|
|CK-PERF|p22_goal_perf6 (cover)|goal_perf6: cover (age==3&&io_perf_6_value==1)|covered|[Lean](../mmu-proof.rtl2lean/evidence/ptw/transactions/proofs/proof_goal_perf6.lean) RTL2LeanProofs.p22_goal_perf6_witness; certified_p22_goal_perf6|

## directed · slice

[原生结果](../mmu-proof.rtl2lean/certificates/ptw/directed/result_proof.json) · [证书源码](../mmu-proof.rtl2lean/certificates/ptw/directed/Certificates.lean) · [模型入口](../mmu-proof.rtl2lean/model/ptw/directed/Model.lean) · [文件清单](../mmu-proof.rtl2lean/sources/filelists/ptw/directed.f) · [验证计划](../mmu-proof.rtl2lean/reports/ptw/directed/plan.md)

|检查项|性质与类型|断言或命题|结果|证明或见证|
|---|---|---|---|---|
|CK-API-INPUT|p0_env_payload (assume)|env_payload: assume (!blocked\|\|!io_req_valid\|\|oldreq==req)|assumption|constrains admissible input prefixes|
|CK-REQ-ACCEPT|p1_goal_owner (assert)|goal_owner: assert (active\|\|(!io_resp_valid&&!io_llptw_valid&&!io_mem_req_valid&&!io_hptw_req_valid&&!io_bitmap_req_valid))|unresolved|no verified evidence and automatic search is disabled|
|CK-REFILL|p2_goal_context (assert)|goal_context: assert (!active\|\|expected==nowid)|counterexample|[Lean](../mmu-proof.rtl2lean/evidence/ptw/directed/proofs/proof_goal_context.lean) RTL2LeanProofs.p2_goal_context_counterexample; certified_p2_goal_context|
|CK-S1-HIT|p3_goal_entries (assert)|goal_entries: assert (!(active&&hit&&io_resp_valid)\|\|entries==bypass)|unresolved|no verified evidence and automatic search is disabled|
|CK-S1-WALK|p4_goal_leaf (assert)|goal_leaf: assert (!(active&&ordinary&&havepte&&io_resp_valid&&pte[7:0]==8'hc3&&pte[63:46]==0&&pte[36:10]==0)\|\|({io_resp_bits_resp_entry_0_ppn,io_resp_bits_resp_entry_0_ppn_low}==pte[53:10]&&io_resp_bits_resp_entry_0_perm_r&&!io_resp_bits_resp_entry_0_pf))|counterexample|[Lean](../mmu-proof.rtl2lean/evidence/ptw/directed/proofs/proof_goal_leaf.lean) RTL2LeanProofs.p4_goal_leaf_counterexample; certified_p4_goal_leaf|
|CK-GWALK|p5_goal_guest (assert)|goal_guest: assert (!(active&&gfail&&io_resp_valid)\|\|io_resp_bits_h_resp_gpf)|unresolved|no verified evidence and automatic search is disabled|
|CK-LLPTW|p6_goal_lower (assert)|goal_lower: assert (!io_llptw_valid\|\|(active&&io_refill_level==1&&{io_llptw_bits_req_info_vpn,io_llptw_bits_req_info_source,io_llptw_bits_req_info_s2xlate}==expected))|unresolved|no verified evidence and automatic search is disabled|
|CK-BITMAP|p7_goal_bitmap (assert)|goal_bitmap: assert (!(active&&ordinary&&cfseen&&io_resp_valid)\|\|io_resp_bits_resp_entry_0_cf)|unresolved|no verified evidence and automatic search is disabled|
|CK-PMP|p8_goal_denied (assert)|goal_denied: assert (!(active&&ordinary&&deny&&!havepte&&io_resp_valid)\|\|io_resp_bits_resp_entry_0_af)|unresolved|no verified evidence and automatic search is disabled|
|CK-RESP-RESULT|p9_goal_hold (assert)|goal_hold: assert (!stall\|\|(io_resp_valid&&oldresp==resp))|counterexample|[Lean](../mmu-proof.rtl2lean/evidence/ptw/directed/proofs/proof_goal_hold.lean) RTL2LeanProofs.p9_goal_hold_counterexample; certified_p9_goal_hold|
|CK-FLUSH|p10_goal_recover (assert)|goal_recover: assert (!flushed\|\|(io_req_ready&&!io_resp_valid))|unresolved|no verified evidence and automatic search is disabled|
|CK-FLUSH|p11_goal_restart (cover)|goal_restart: cover (flushed&&fire&&!io_resp_valid)|covered|[Lean](../mmu-proof.rtl2lean/evidence/ptw/directed/proofs/proof_goal_restart.lean) RTL2LeanProofs.p11_goal_restart_witness; certified_p11_goal_restart|
|CK-COVER-BOUNDARY|p12_goal_level0 (cover)|goal_level0: cover (active&&!cancel&&waitresp&&io_resp_bits_resp_entry_0_level==0)|covered|[Lean](../mmu-proof.rtl2lean/evidence/ptw/directed/proofs/proof_goal_level0.lean) RTL2LeanProofs.p12_goal_level0_witness; certified_p12_goal_level0|
|CK-COVER-BOUNDARY|p13_goal_level1 (cover)|goal_level1: cover (active&&!cancel&&waitresp&&io_resp_bits_resp_entry_0_level==1)|covered|[Lean](../mmu-proof.rtl2lean/evidence/ptw/directed/proofs/proof_goal_level1.lean) RTL2LeanProofs.p13_goal_level1_witness; certified_p13_goal_level1|
|CK-COVER-BOUNDARY|p14_goal_level2 (cover)|goal_level2: cover (active&&!cancel&&waitresp&&io_resp_bits_resp_entry_0_level==2)|covered|[Lean](../mmu-proof.rtl2lean/evidence/ptw/directed/proofs/proof_goal_level2.lean) RTL2LeanProofs.p14_goal_level2_witness; certified_p14_goal_level2|
|CK-COVER-BOUNDARY|p15_goal_level3 (cover)|goal_level3: cover (active&&!cancel&&waitresp&&io_resp_bits_resp_entry_0_level==3)|covered|[Lean](../mmu-proof.rtl2lean/evidence/ptw/directed/proofs/proof_goal_level3.lean) RTL2LeanProofs.p15_goal_level3_witness; certified_p15_goal_level3|
|CK-PERF|p16_goal_perf0 (cover)|goal_perf0: cover (age==3&&io_perf_0_value==1)|covered|[Lean](../mmu-proof.rtl2lean/evidence/ptw/directed/proofs/proof_goal_perf0.lean) RTL2LeanProofs.p16_goal_perf0_witness; certified_p16_goal_perf0|
|CK-PERF|p17_goal_perf1 (cover)|goal_perf1: cover (age==3&&io_perf_1_value==1)|covered|[Lean](../mmu-proof.rtl2lean/evidence/ptw/directed/proofs/proof_goal_perf1.lean) RTL2LeanProofs.p17_goal_perf1_witness; certified_p17_goal_perf1|
|CK-PERF|p18_goal_perf2 (cover)|goal_perf2: cover (age==3&&io_perf_2_value==1)|covered|[Lean](../mmu-proof.rtl2lean/evidence/ptw/directed/proofs/proof_goal_perf2.lean) RTL2LeanProofs.p18_goal_perf2_witness; certified_p18_goal_perf2|
|CK-PERF|p19_goal_perf3 (cover)|goal_perf3: cover (age==3&&io_perf_3_value==1)|covered|[Lean](../mmu-proof.rtl2lean/evidence/ptw/directed/proofs/proof_goal_perf3.lean) RTL2LeanProofs.p19_goal_perf3_witness; certified_p19_goal_perf3|
|CK-PERF|p20_goal_perf4 (cover)|goal_perf4: cover (age==3&&io_perf_4_value==1)|covered|[Lean](../mmu-proof.rtl2lean/evidence/ptw/directed/proofs/proof_goal_perf4.lean) RTL2LeanProofs.p20_goal_perf4_witness; certified_p20_goal_perf4|
|CK-PERF|p21_goal_perf5 (cover)|goal_perf5: cover (age==3&&io_perf_5_value==1)|covered|[Lean](../mmu-proof.rtl2lean/evidence/ptw/directed/proofs/proof_goal_perf5.lean) RTL2LeanProofs.p21_goal_perf5_witness; certified_p21_goal_perf5|
|CK-PERF|p22_goal_perf6 (cover)|goal_perf6: cover (age==3&&io_perf_6_value==1)|covered|[Lean](../mmu-proof.rtl2lean/evidence/ptw/directed/proofs/proof_goal_perf6.lean) RTL2LeanProofs.p22_goal_perf6_witness; certified_p22_goal_perf6|

## control · cone

[原生结果](../mmu-proof.rtl2lean/certificates/ptw/control/result_proof.json) · [证书源码](../mmu-proof.rtl2lean/certificates/ptw/control/Certificates.lean) · [模型入口](../mmu-proof.rtl2lean/model/ptw/control/Model.lean) · [文件清单](../mmu-proof.rtl2lean/sources/filelists/ptw/control.f) · [验证计划](../mmu-proof.rtl2lean/reports/ptw/control/plan.md)

|检查项|性质与类型|断言或命题|结果|证明或见证|
|---|---|---|---|---|
|CK-REQ-ACCEPT|p0_goal_owner (assert)|goal_owner: assert (active\|\|(!io_resp_valid&&!io_llptw_valid&&!io_mem_req_valid&&!io_hptw_req_valid&&!io_bitmap_req_valid))|unresolved|no verified evidence and automatic search is disabled|
|CK-REQ-ACCEPT|p1_goal_seen_owner (cover)|goal_seen_owner: cover (fire&&!cancel)|covered|[Lean](../mmu-proof.rtl2lean/evidence/ptw/control/proofs/proof_goal_seen_owner.lean) RTL2LeanProofs.p1_goal_seen_owner_witness; certified_p1_goal_seen_owner|
|CK-S1-HIT|p2_goal_entries (assert)|goal_entries: assert (!(active&&hit&&io_resp_valid)\|\|entries==bypass)|unresolved|no verified evidence and automatic search is disabled|
|CK-S1-HIT|p3_goal_seen_entries (cover)|goal_seen_entries: cover (active&&hit&&io_resp_valid&&entries==bypass)|covered|[Lean](../mmu-proof.rtl2lean/evidence/ptw/control/proofs/proof_goal_seen_entries.lean) RTL2LeanProofs.p3_goal_seen_entries_witness; certified_p3_goal_seen_entries|
|CK-GWALK|p4_goal_guest (assert)|goal_guest: assert (!(active&&gfail&&io_resp_valid)\|\|io_resp_bits_h_resp_gpf)|unresolved|no verified evidence and automatic search is disabled|
|CK-GWALK|p5_goal_seen_guest (cover)|goal_seen_guest: cover (active&&gfail&&io_resp_valid&&io_resp_bits_h_resp_gpf)|covered|[Lean](../mmu-proof.rtl2lean/evidence/ptw/control/proofs/proof_goal_seen_guest.lean) RTL2LeanProofs.p5_goal_seen_guest_witness; certified_p5_goal_seen_guest|
|CK-LLPTW|p6_goal_lower (assert)|goal_lower: assert (!io_llptw_valid\|\|(active&&io_refill_level==1&&{io_llptw_bits_req_info_vpn,io_llptw_bits_req_info_source,io_llptw_bits_req_info_s2xlate}==expected))|unresolved|no verified evidence and automatic search is disabled|
|CK-LLPTW|p7_goal_seen_lower (cover)|goal_seen_lower: cover (active&&io_llptw_valid&&io_llptw_ready)|covered|[Lean](../mmu-proof.rtl2lean/evidence/ptw/control/proofs/proof_goal_seen_lower.lean) RTL2LeanProofs.p7_goal_seen_lower_witness; certified_p7_goal_seen_lower|
|CK-BITMAP|p8_goal_bitmap (assert)|goal_bitmap: assert (!(active&&ordinary&&cfseen&&io_resp_valid)\|\|io_resp_bits_resp_entry_0_cf)|unresolved|no verified evidence and automatic search is disabled|
|CK-BITMAP|p9_goal_seen_bitmap (cover)|goal_seen_bitmap: cover (active&&cfseen&&io_resp_valid&&io_resp_bits_resp_entry_0_cf)|covered|[Lean](../mmu-proof.rtl2lean/evidence/ptw/control/proofs/proof_goal_seen_bitmap.lean) RTL2LeanProofs.p9_goal_seen_bitmap_witness; certified_p9_goal_seen_bitmap|
|CK-PMP|p10_goal_denied (assert)|goal_denied: assert (!(active&&ordinary&&deny&&!havepte&&io_resp_valid)\|\|io_resp_bits_resp_entry_0_af)|unresolved|no verified evidence and automatic search is disabled|
|CK-PMP|p11_goal_seen_denied (cover)|goal_seen_denied: cover (active&&deny&&io_resp_valid&&io_resp_bits_resp_entry_0_af)|covered|[Lean](../mmu-proof.rtl2lean/evidence/ptw/control/proofs/proof_goal_seen_denied.lean) RTL2LeanProofs.p11_goal_seen_denied_witness; certified_p11_goal_seen_denied|
|CK-FLUSH|p12_goal_recover (assert)|goal_recover: assert (!flushed\|\|(io_req_ready&&!io_resp_valid))|unresolved|no verified evidence and automatic search is disabled|
|CK-FLUSH|p13_goal_seen_recover (cover)|goal_seen_recover: cover (flushed&&fire&&!io_resp_valid)|covered|[Lean](../mmu-proof.rtl2lean/evidence/ptw/control/proofs/proof_goal_seen_recover.lean) RTL2LeanProofs.p13_goal_seen_recover_witness; certified_p13_goal_seen_recover|
