# l2pf · 断言与证明

[总览](README.md) · [整模结果](../mmu-proof.rtl2lean/reports/l2pf/module_result.json) · [锁定规格](../mmu-proof.rtl2lean/reports/l2pf/spec.md)

## 规格检查项

|检查项|类型|要求|审计结论|阻塞原因|
|---|---|---|---|---|
|[CK-API-INPUT](../mmu-proof.rtl2lean/reports/l2pf/spec.md#L280)|assume|输入有效时页号稳定且无 X|conflict|二态输入无法检查采样沿稳定时间和 X/Z；原始无宏 initial 无法转换，采用 SYNTHESIS，环境需集成确认。|
|[CK-CANDIDATE](../mmu-proof.rtl2lean/reports/l2pf/spec.md#L281)|assert|下一拍输出载荷等于候选公式|partial|—|
|[CK-DEDUP](../mmu-proof.rtl2lean/reports/l2pf/spec.md#L282)|assert|历史命中不产生新有效请求|partial|—|
|[CK-OUTPUT-HANDSHAKE](../mmu-proof.rtl2lean/reports/l2pf/spec.md#L283)|assert|消费后历史写入与指针轮转正确|partial|—|
|[CK-S2XLATE](../mmu-proof.rtl2lean/reports/l2pf/spec.md#L284)|assert|输出模式等于实时配置编码|partial|—|
|[CK-FLUSH](../mmu-proof.rtl2lean/reports/l2pf/spec.md#L285)|assert|flush 后输出有效与历史有效位为 0|counterexample|P-FLUSH 第196行要求指针保持且不写入。握手与 flush 同拍时，指针和历史数据确实更新，尽管有效位清零。两条反例均已回放。|
|[CK-RESET](../mmu-proof.rtl2lean/reports/l2pf/spec.md#L286)|assert|复位期间输出有效与历史有效位为 0|partial|—|
|[CK-COVER-BOUNDARY](../mmu-proof.rtl2lean/reports/l2pf/spec.md#L287)|cover|背压、写满与回绕可达|partial|—|

## full · full

[原生结果](../mmu-proof.rtl2lean/certificates/l2pf/full/result_proof.json) · [模型入口](../mmu-proof.rtl2lean/model/l2pf/full/Model.lean) · [文件清单](../mmu-proof.rtl2lean/sources/filelists/l2pf/full.f) · [验证计划](../mmu-proof.rtl2lean/reports/l2pf/full/plan.md)

|检查项|性质与类型|断言或命题|结果|证明或见证|
|---|---|---|---|---|
|CK-CANDIDATE|lean_goal_payload (custom)|∀ (s : Model.State) (i : Model.Inputs),   (Model.step s i).snd.outputs.io_out_bits_req_info_vpn = BitVec.extractLsb' 0 38 s.regs|proven|[Lean](../mmu-proof.rtl2lean/evidence/l2pf/full/proofs/proof_payload.lean) RTL2LeanProofs.lean_goal_payload|
|CK-CANDIDATE|lean_goal_candidate (custom)|∀ (s : Model.State) (i : Model.Inputs),   BitVec.extractLsb' 0 38 (Model.step s i).fst.regs =     if i.io_in_valid = 1 then i.io_in_bits_vpn + 8 &&& 274877906936 else BitVec.extractLsb' 0 38 s.regs|proven|[Lean](../mmu-proof.rtl2lean/evidence/l2pf/full/proofs/proof_candidate.lean) RTL2LeanProofs.lean_goal_candidate|
|CK-DEDUP|lean_goal_dedup (custom)|∀ (s : Model.State) (i : Model.Inputs),   BitVec.extractLsb' 184 1 (Model.step s i).fst.regs =     if i.reset = 1 ∨ PF.cancel i then 0     else       if           (s.regs.getLsbD 184 && !i.io_out_ready.getLsbD 0 \|\|               i.io_in_valid.getLsbD 0 && !(PF.hit s i 0 \|\| PF.hit s i 1 \|\| PF.hit s i 2 \|\| PF.hit s i 3)) =             true then         1       else 0|proven|[Lean](../mmu-proof.rtl2lean/evidence/l2pf/full/proofs/proof_dedup.lean) RTL2LeanProofs.lean_goal_dedup|
|CK-OUTPUT-HANDSHAKE|lean_goal_valid (custom)|∀ (s : Model.State) (i : Model.Inputs),   (Model.step s i).snd.outputs.io_out_valid = if i.reset = 1 then 0 else BitVec.extractLsb' 184 1 s.regs|proven|[Lean](../mmu-proof.rtl2lean/evidence/l2pf/full/proofs/proof_valid.lean) RTL2LeanProofs.lean_goal_valid|
|CK-OUTPUT-HANDSHAKE|lean_goal_pointer (custom)|∀ (s : Model.State) (i : Model.Inputs),   ¬PF.cancel i →     BitVec.extractLsb' 178 2 (Model.step s i).fst.regs =       if i.reset = 1 then 0 else BitVec.extractLsb' 178 2 s.regs + if PF.fire s i = true then 1 else 0|proven|[Lean](../mmu-proof.rtl2lean/evidence/l2pf/full/proofs/proof_pointer.lean) RTL2LeanProofs.lean_goal_pointer|
|CK-OUTPUT-HANDSHAKE|lean_goal_slots (custom)|∀ (s : Model.State) (i : Model.Inputs), ¬PF.cancel i → PF.slot s i 0 ∧ PF.slot s i 1 ∧ PF.slot s i 2 ∧ PF.slot s i 3|proven|[Lean](../mmu-proof.rtl2lean/evidence/l2pf/full/proofs/proof_slots.lean) RTL2LeanProofs.lean_goal_slots|
|CK-OUTPUT-HANDSHAKE|lean_goal_history (custom)|∀ (s : Model.State) (i : Model.Inputs),   BitVec.extractLsb' 180 4 (Model.step s i).fst.regs =     if i.reset = 1 ∨ PF.cancel i then 0     else BitVec.extractLsb' 180 4 s.regs \|\|\| if PF.fire s i = true then 8#4 >>> BitVec.extractLsb' 178 2 s.regs else 0|proven|[Lean](../mmu-proof.rtl2lean/evidence/l2pf/full/proofs/proof_history.lean) RTL2LeanProofs.lean_goal_history|
|CK-S2XLATE|lean_goal_mode (custom)|∀ (s : Model.State) (i : Model.Inputs),   (Model.step s i).snd.outputs.io_out_bits_req_info_s2xlate =     if i.io_csr_priv_virt = 0 then 0     else (if i.io_csr_vsatp_mode = 0 then 0 else 1) + if i.io_csr_hgatp_mode = 0 then 0 else 2|proven|[Lean](../mmu-proof.rtl2lean/evidence/l2pf/full/proofs/proof_mode.lean) RTL2LeanProofs.lean_goal_mode|
|CK-FLUSH|lean_goal_flush (custom)|∀ (s : Model.State) (i : Model.Inputs), PF.cancel i → BitVec.extractLsb' 180 5 (Model.step s i).fst.regs = 0|proven|[Lean](../mmu-proof.rtl2lean/evidence/l2pf/full/proofs/proof_flush.lean) RTL2LeanProofs.lean_goal_flush|
|CK-RESET|lean_goal_reset (custom)|∀ (s : Model.State) (i : Model.Inputs), i.reset = 1 → BitVec.extractLsb' 178 7 (Model.settle s i).fst.regs = 0|proven|[Lean](../mmu-proof.rtl2lean/evidence/l2pf/full/proofs/proof_reset.lean) RTL2LeanProofs.lean_goal_reset|

## monitor · slice

[原生结果](../mmu-proof.rtl2lean/certificates/l2pf/monitor/result_proof.json) · [证书源码](../mmu-proof.rtl2lean/certificates/l2pf/monitor/Certificates.lean) · [模型入口](../mmu-proof.rtl2lean/model/l2pf/monitor/Model.lean) · [文件清单](../mmu-proof.rtl2lean/sources/filelists/l2pf/monitor.f) · [验证计划](../mmu-proof.rtl2lean/reports/l2pf/monitor/plan.md)

|检查项|性质与类型|断言或命题|结果|证明或见证|
|---|---|---|---|---|
|CK-COVER-BOUNDARY|p0_goal_stall (cover)|goal_stall: cover (stall && !reset && !flush && io_out_valid && !io_out_ready)|covered|[Lean](../mmu-proof.rtl2lean/evidence/l2pf/monitor/proofs/proof_stall.lean) RTL2LeanProofs.p0_goal_stall_witness; certified_p0_goal_stall|
|CK-COVER-BOUNDARY|p1_goal_full (cover)|goal_full: cover (started && !reset && old_v_0 && old_v_1 && old_v_2 && old_v_3)|covered|[Lean](../mmu-proof.rtl2lean/evidence/l2pf/monitor/proofs/proof_full.lean) RTL2LeanProofs.p1_goal_full_witness; certified_p1_goal_full|
|CK-COVER-BOUNDARY|p2_goal_wrap (cover)|goal_wrap: cover (wrap && !reset && io_out_valid && io_out_bits_req_info_vpn == 0)|covered|[Lean](../mmu-proof.rtl2lean/evidence/l2pf/monitor/proofs/proof_wrap.lean) RTL2LeanProofs.p2_goal_wrap_witness; certified_p2_goal_wrap|
|CK-COVER-BOUNDARY|p3_goal_duplicate (cover)|goal_duplicate: cover (duplicate && !reset && !io_out_valid)|covered|[Lean](../mmu-proof.rtl2lean/evidence/l2pf/monitor/proofs/proof_duplicate.lean) RTL2LeanProofs.p3_goal_duplicate_witness; certified_p3_goal_duplicate|
|CK-FLUSH|p4_goal_flush_pointer (assert)|goal_flush_pointer: assert (!conflict \|\| reset \|\| previous == old_index)|counterexample|[Lean](../mmu-proof.rtl2lean/evidence/l2pf/monitor/proofs/proof_flush_pointer.lean) RTL2LeanProofs.p4_goal_flush_pointer_counterexample; certified_p4_goal_flush_pointer|
|CK-FLUSH|p5_goal_flush_storage (assert)|goal_flush_storage: assert (!conflict \|\| reset \|\| saved == groups)|counterexample|[Lean](../mmu-proof.rtl2lean/evidence/l2pf/monitor/proofs/proof_flush_storage.lean) RTL2LeanProofs.p5_goal_flush_storage_counterexample; certified_p5_goal_flush_storage|
