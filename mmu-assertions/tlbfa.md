# tlbfa · 断言与证明

[总览](README.md) · [整模结果](../mmu-proof.rtl2lean/reports/tlbfa/module_result.json) · [锁定规格](../mmu-proof.rtl2lean/reports/tlbfa/spec.md)

## 规格检查项

|检查项|类型|要求|审计结论|阻塞原因|
|---|---|---|---|---|
|[CK-API-INPUT](../mmu-proof.rtl2lean/reports/tlbfa/spec.md#L287)|assume|`csr.ctx`/请求在采样沿稳定|conflict|沿稳定与无 X/Z 为外部要求，未取得独立时序证据。|
|[CK-EVENT-RESULT](../mmu-proof.rtl2lean/reports/tlbfa/spec.md#L288)|assert|命中表项字段等于响应|conflict|定向叶项向量不覆盖全输入，事务断言未证。|
|[CK-REFILL-VISIBLE](../mmu-proof.rtl2lean/reports/tlbfa/spec.md#L289)|assert|重填下一拍可见且同拍屏蔽该路|conflict|路号扫描为固定载荷，任意历史写与 touch 尚未证明。|
|[CK-RECOVERY](../mmu-proof.rtl2lean/reports/tlbfa/spec.md#L290)|assert|fence 清除匹配项且优先于同路重填|conflict|只检查整空间失效场景，地址、标识符与非匹配保持未闭合。|
|[CK-RESET](../mmu-proof.rtl2lean/reports/tlbfa/spec.md#L291)|assert|复位后无命中|counterexample|已命中后无请求复位仍保留旧 hit 和 PPN，Verilator 复现。|
|[CK-COVER-BOUNDARY](../mmu-proof.rtl2lean/reports/tlbfa/spec.md#L292)|cover|路号与多命中边界可达|partial|—|

## transactions · slice

[原生结果](../mmu-proof.rtl2lean/certificates/tlbfa/transactions/result_proof.json) · [证书源码](../mmu-proof.rtl2lean/certificates/tlbfa/transactions/Certificates.lean) · [模型入口](../mmu-proof.rtl2lean/model/tlbfa/transactions/Model.lean) · [文件清单](../mmu-proof.rtl2lean/sources/filelists/tlbfa/transactions.f) · [验证计划](../mmu-proof.rtl2lean/reports/tlbfa/transactions/plan.md)

|检查项|性质与类型|断言或命题|结果|证明或见证|
|---|---|---|---|---|
|CK-RESET|p0_goal_reset (assert)|goal_reset: assert (!(reset \|\| empty_reset) \|\| resp==0)|counterexample|[Lean](../mmu-proof.rtl2lean/evidence/tlbfa/transactions/proofs/proof_p0_goal_reset.lean) RTL2LeanProofs.p0_goal_reset_counterexample; certified_p0_goal_reset|
|CK-EVENT-RESULT|p1_goal_result (assert)|goal_result: assert (!check_resp \|\| resp==expected)|unresolved|no verified evidence and automatic search is disabled|
|CK-REFILL-VISIBLE|p2_goal_write (assert)|goal_write: assert (!(mask \|\| visible \|\| overrun \|\| check_touch) \|\| correct)|unresolved|no verified evidence and automatic search is disabled|
|CK-RECOVERY|p3_goal_clear (assert)|goal_clear: assert (!gone \|\| !io_r_resp_0_bits_hit)|unresolved|no verified evidence and automatic search is disabled|
|CK-COVER-BOUNDARY|p4_goal_zero (cover)|goal_zero: cover (visible && route==0 && correct)|covered|[Lean](../mmu-proof.rtl2lean/evidence/tlbfa/transactions/proofs/proof_p4_goal_zero.lean) RTL2LeanProofs.p4_goal_zero_witness; certified_p4_goal_zero|
|CK-COVER-BOUNDARY|p5_goal_last (cover)|goal_last: cover (visible && route==47 && correct)|covered|[Lean](../mmu-proof.rtl2lean/evidence/tlbfa/transactions/proofs/proof_p5_goal_last.lean) RTL2LeanProofs.p5_goal_last_witness; certified_p5_goal_last|
|CK-COVER-BOUNDARY|p6_goal_out (cover)|goal_out: cover (overrun && correct)|covered|[Lean](../mmu-proof.rtl2lean/evidence/tlbfa/transactions/proofs/proof_p6_goal_out.lean) RTL2LeanProofs.p6_goal_out_witness; certified_p6_goal_out|
|CK-COVER-BOUNDARY|p7_goal_merge (cover)|goal_merge: cover (multi && correct)|covered|[Lean](../mmu-proof.rtl2lean/evidence/tlbfa/transactions/proofs/proof_p7_goal_merge.lean) RTL2LeanProofs.p7_goal_merge_witness; certified_p7_goal_merge|
|CK-COVER-BOUNDARY|p8_goal_cross (cover)|goal_cross: cover (cross_mode && correct)|covered|[Lean](../mmu-proof.rtl2lean/evidence/tlbfa/transactions/proofs/proof_p8_goal_cross.lean) RTL2LeanProofs.p8_goal_cross_witness; certified_p8_goal_cross|
|CK-RECOVERY|p9_goal_collision (cover)|goal_collision: cover (gone && resp==0)|covered|[Lean](../mmu-proof.rtl2lean/evidence/tlbfa/transactions/proofs/proof_p9_goal_collision.lean) RTL2LeanProofs.p9_goal_collision_witness; certified_p9_goal_collision|
|CK-REFILL-VISIBLE|p10_goal_mask (cover)|goal_mask: cover (mask && correct)|covered|[Lean](../mmu-proof.rtl2lean/evidence/tlbfa/transactions/proofs/proof_p10_goal_mask.lean) RTL2LeanProofs.p10_goal_mask_witness; certified_p10_goal_mask|

## vectors · full

[原生结果](../mmu-proof.rtl2lean/certificates/tlbfa/vectors/result_proof.json) · [模型入口](../mmu-proof.rtl2lean/model/tlbfa/vectors/Model.lean) · [文件清单](../mmu-proof.rtl2lean/sources/filelists/tlbfa/vectors.f) · [验证计划](../mmu-proof.rtl2lean/reports/tlbfa/vectors/plan.md)

|检查项|性质与类型|断言或命题|结果|证明或见证|
|---|---|---|---|---|
|CK-EVENT-RESULT|lean_goal_modes (custom)|(List.range 4).all Cases.modes = true|proven|[Lean](../mmu-proof.rtl2lean/evidence/tlbfa/vectors/proofs/proof_modes.lean) RTL2LeanProofs.lean_goal_modes|
|CK-REFILL-VISIBLE|lean_goal_selectors (custom)|(List.range 64).all Cases.wayCase = true|proven|[Lean](../mmu-proof.rtl2lean/evidence/tlbfa/vectors/proofs/proof_selectors.lean) RTL2LeanProofs.lean_goal_selectors|
|CK-RECOVERY|lean_goal_fences (custom)|((List.range 3).all fun n => Cases.invalidate n false && Cases.invalidate n true) = true|proven|[Lean](../mmu-proof.rtl2lean/evidence/tlbfa/vectors/proofs/proof_fences.lean) RTL2LeanProofs.lean_goal_fences|
