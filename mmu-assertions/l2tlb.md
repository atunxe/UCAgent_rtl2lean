# l2tlb · 断言与证明

[总览](README.md) · [整模结果](../mmu-proof.rtl2lean/reports/l2tlb/module_result.json) · [锁定规格](../mmu-proof.rtl2lean/reports/l2tlb/spec.md)

## 规格检查项

|检查项|类型|要求|审计结论|阻塞原因|
|---|---|---|---|---|
|[CK-API-REQ](../mmu-proof.rtl2lean/reports/l2tlb/spec.md#L406)|assume|接受时 payload 稳定且无 X|environment|—|
|[CK-API-RESP-READY](../mmu-proof.rtl2lean/reports/l2tlb/spec.md#L407)|assume|端口 0 反压时 valid/payload 保持|conflict|严格端口0背压保持与flush撤销冲突，run3第24、run4第33拍；未获豁免。|
|[CK-ADMIT-COUNT](../mmu-proof.rtl2lean/reports/l2tlb/spec.md#L408)|assert|`tlbCounter` 等于接受减消费且不超过 40|missing|—|
|[CK-LOOKUP-HIT](../mmu-proof.rtl2lean/reports/l2tlb/spec.md#L409)|assert|命中扇区与参考模型一致|missing|—|
|[CK-LOOKUP-MISS](../mmu-proof.rtl2lean/reports/l2tlb/spec.md#L410)|assert|未命中不被当作稳定命中|missing|—|
|[CK-MISS-DISPATCH](../mmu-proof.rtl2lean/reports/l2tlb/spec.md#L411)|assert|未命中进入预期遍历器|missing|—|
|[CK-MEM-REQ-FORMAT](../mmu-proof.rtl2lean/reports/l2tlb/spec.md#L412)|assert|`mem.a` 地址 64 字节对齐且源 ID 合法|counterexample|正文A严格保持与WFI门控冲突，Gate第3拍及run1第21拍；地址对齐和ID透传本身未失败。|
|[CK-MEM-RESP-ASSEMBLE](../mmu-proof.rtl2lean/reports/l2tlb/spec.md#L413)|assert|两拍数据按序拼成 512 位扇区|missing|—|
|[CK-RESP-COMPLETE](../mmu-proof.rtl2lean/reports/l2tlb/spec.md#L414)|assert|每事务在正确端口完成一次|missing|—|
|[CK-FLUSH-DRAIN](../mmu-proof.rtl2lean/reports/l2tlb/spec.md#L415)|assert|flush 后旧响应不写回|conflict|只证回填选择，未闭合标记历史至SRAM写入；sfence到内部flush实测两拍，正文写一拍。|
|[CK-WFI-SAFE](../mmu-proof.rtl2lean/reports/l2tlb/spec.md#L416)|assert|无在途响应后两拍内 wfiSafe|partial|—|
|[CK-CSR-PERM](../mmu-proof.rtl2lean/reports/l2tlb/spec.md#L417)|assert|权限与异常标志与配置一致|missing|—|
|[CK-PERF-COUNTER](../mmu-proof.rtl2lean/reports/l2tlb/spec.md#L418)|cover|19 个计数可达非零|missing|—|
|[CK-DFT-PASS](../mmu-proof.rtl2lean/reports/l2tlb/spec.md#L419)|cover|三个 bore 通道可达|missing|—|
|[CK-COVER-BOUNDARY](../mmu-proof.rtl2lean/reports/l2tlb/spec.md#L420)|cover|旁路、满队列、端口阻塞可达|missing|—|
|[CK-COVER-RECOVERY](../mmu-proof.rtl2lean/reports/l2tlb/spec.md#L421)|cover|flush/WFI 恢复路径可达|missing|—|

## gate · slice

[原生结果](../mmu-proof.rtl2lean/certificates/l2tlb/gate/result_proof.json) · [证书源码](../mmu-proof.rtl2lean/certificates/l2tlb/gate/Certificates.lean) · [模型入口](../mmu-proof.rtl2lean/model/l2tlb/gate/Model.lean) · [文件清单](../mmu-proof.rtl2lean/sources/filelists/l2tlb/gate.f) · [验证计划](../mmu-proof.rtl2lean/reports/l2tlb/gate/plan.md)

|检查项|性质与类型|断言或命题|结果|证明或见证|
|---|---|---|---|---|
|CK-MEM-REQ-FORMAT|p0_goal_format (assert)|goal_format: assert (!auto_out_a_valid \|\| (auto_out_a_bits_address[5:0]==0 && auto_out_a_bits_source==_mem_arb_io_out_bits_id))|proven|[Lean](../mmu-proof.rtl2lean/evidence/l2tlb/gate/proofs/proof_format.lean) RTL2LeanProofs.p0_goal_format|
|CK-MEM-REQ-FORMAT|p1_goal_hold (assert)|goal_hold: assert (!stalled \|\| (auto_out_a_valid && payload=={auto_out_a_bits_source,auto_out_a_bits_address}))|counterexample|[Lean](../mmu-proof.rtl2lean/evidence/l2tlb/gate/proofs/proof_hold.lean) RTL2LeanProofs.p1_goal_hold_counterexample; certified_p1_goal_hold|
|CK-MEM-REQ-FORMAT|p2_goal_resume (cover)|goal_resume: cover (withdrawn && auto_out_a_valid && auto_out_a_ready)|covered|[Lean](../mmu-proof.rtl2lean/evidence/l2tlb/gate/proofs/proof_resume.lean) RTL2LeanProofs.p2_goal_resume_witness; certified_p2_goal_resume|
|CK-WFI-SAFE|p3_goal_safe (assert)|goal_safe: assert ((!asked \|\| !auto_out_a_valid) && (!due \|\| io_wfi_wfiSafe))|proven|[Lean](../mmu-proof.rtl2lean/evidence/l2tlb/gate/proofs/proof_safe.lean) RTL2LeanProofs.p3_goal_safe|
|CK-WFI-SAFE|p4_goal_idle (cover)|goal_idle: cover (due && io_wfi_wfiSafe)|covered|[Lean](../mmu-proof.rtl2lean/evidence/l2tlb/gate/proofs/proof_idle.lean) RTL2LeanProofs.p4_goal_idle_witness; certified_p4_goal_idle|

## drain · slice

[原生结果](../mmu-proof.rtl2lean/certificates/l2tlb/drain/result_proof.json) · [证书源码](../mmu-proof.rtl2lean/certificates/l2tlb/drain/Certificates.lean) · [模型入口](../mmu-proof.rtl2lean/model/l2tlb/drain/Model.lean) · [文件清单](../mmu-proof.rtl2lean/sources/filelists/l2tlb/drain.f) · [验证计划](../mmu-proof.rtl2lean/reports/l2tlb/drain/plan.md)

|检查项|性质与类型|断言或命题|结果|证明或见证|
|---|---|---|---|---|
|CK-FLUSH-DRAIN|p0_goal_drop (assert)|goal_drop: assert (!write \|\| (!flush && !(\|(destination & stale))))|proven|[Lean](../mmu-proof.rtl2lean/evidence/l2tlb/drain/proofs/proof_drop.lean) RTL2LeanProofs.p0_goal_drop|
|CK-FLUSH-DRAIN|p1_goal_fresh (cover)|goal_fresh: cover (auto_out_d_bits_source==6 && refill_helper_3 && write)|covered|[Lean](../mmu-proof.rtl2lean/evidence/l2tlb/drain/proofs/proof_fresh.lean) RTL2LeanProofs.p1_goal_fresh_witness; certified_p1_goal_fresh|
|CK-FLUSH-DRAIN|p2_goal_stale (cover)|goal_stale: cover (auto_out_d_bits_source==6 && refill_helper_3 && !flush && stale[6] && !write)|covered|[Lean](../mmu-proof.rtl2lean/evidence/l2tlb/drain/proofs/proof_stale.lean) RTL2LeanProofs.p2_goal_stale_witness; certified_p2_goal_stale|
