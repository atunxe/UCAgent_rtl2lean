# pmp · 断言与证明

[总览](README.md) · [整模结果](../mmu-proof.rtl2lean/reports/pmp/module_result.json) · [锁定规格](../mmu-proof.rtl2lean/reports/pmp/spec.md)

## 规格检查项

|检查项|类型|要求|审计结论|阻塞原因|
|---|---|---|---|---|
|[CK-CSR-ACCEPT](../mmu-proof.rtl2lean/reports/pmp/spec.md#L374)|assume|写有效拍 addr/data 稳定且已知|environment|—|
|[CK-CSR-CAPTURE](../mmu-proof.rtl2lean/reports/pmp/spec.md#L375)|assert|写有效且地址匹配后 2 周期目标输出等于写入模型|partial|—|
|[CK-PMP-CFG](../mmu-proof.rtl2lean/reports/pmp/spec.md#L376)|assert|未锁条目配置字节等于规范化后的写数据|partial|—|
|[CK-PMP-ADDR](../mmu-proof.rtl2lean/reports/pmp/spec.md#L377)|assert|未锁地址等于写数据低 46 位|partial|—|
|[CK-PMP-MASK](../mmu-proof.rtl2lean/reports/pmp/spec.md#L378)|assert|掩码等于规定公式结果|conflict|第165行的未解锁和 TOR 与第169、173、934行不一致；按未锁且新 A[1]=1 解释，待规格确认。|
|[CK-PMP-LOCK](../mmu-proof.rtl2lean/reports/pmp/spec.md#L379)|assert|L=1 后条目输出不随写变化|partial|—|
|[CK-PMA-CFG](../mmu-proof.rtl2lean/reports/pmp/spec.md#L380)|assert|PMA 属性字节按同规则更新|partial|—|
|[CK-PMA-ADDR](../mmu-proof.rtl2lean/reports/pmp/spec.md#L381)|assert|PMA 地址按锁规则更新|partial|—|
|[CK-PMA-MASK](../mmu-proof.rtl2lean/reports/pmp/spec.md#L382)|assert|PMA 掩码等于规定公式结果|conflict|第219行未解锁与锁定保持冲突，按未锁且新 A[1]=1 检查。|
|[CK-RESET](../mmu-proof.rtl2lean/reports/pmp/spec.md#L383)|assert|复位期间及释放首拍输出等于默认表|conflict|首次回放从高复位起步，周期0 entry32 为 0 而非 0xFFF；显式 0→1 复位后回放匹配，仍需确认平台上电复位协议。|
|[CK-OUTPUT-MAP](../mmu-proof.rtl2lean/reports/pmp/spec.md#L384)|assert|输出与配置寄存器逐位一致|partial|—|
|[CK-NO-EFFECT](../mmu-proof.rtl2lean/reports/pmp/spec.md#L385)|assert|未映射地址写不改变任何输出|partial|—|
|[CK-COVER-BOUNDARY](../mmu-proof.rtl2lean/reports/pmp/spec.md#L386)|cover|边界取值可达且检查通过|partial|—|

## packed · slice

[原生结果](../mmu-proof.rtl2lean/certificates/pmp/packed/result_proof.json) · [证书源码](../mmu-proof.rtl2lean/certificates/pmp/packed/Certificates.lean) · [模型入口](../mmu-proof.rtl2lean/model/pmp/packed/Model.lean) · [文件清单](../mmu-proof.rtl2lean/sources/filelists/pmp/packed.f) · [验证计划](../mmu-proof.rtl2lean/reports/pmp/packed/plan.md)

|检查项|性质与类型|断言或命题|结果|证明或见证|
|---|---|---|---|---|
|CK-COVER-BOUNDARY|p0_goal_locked_ends (cover)|goal_locked_ends: cover (!reset && entry0[101:94]==8'h9f && entry31[101:94]==8'h9f)|covered|[Lean](../mmu-proof.rtl2lean/evidence/pmp/packed/proofs/proof_ends_idle.lean) RTL2LeanProofs.p0_goal_locked_ends_witness; certified_p0_goal_locked_ends|
|CK-CSR-CAPTURE|lean_goal_csr_capture_vectors (custom)|Ref.directed Ref.vec_csr_capture = true|proven|[Lean](../mmu-proof.rtl2lean/evidence/pmp/packed/proofs/proof_csr_capture.lean) RTL2LeanProofs.lean_goal_csr_capture_vectors|
|CK-CSR-CAPTURE|lean_goal_csr_capture_all (custom)|Ref.histories 0|unresolved|supply a Lean theorem for this proposition using --proof|
|CK-OUTPUT-MAP|lean_goal_output_map_vectors (custom)|Ref.directed Ref.vec_output_map = true|proven|[Lean](../mmu-proof.rtl2lean/evidence/pmp/packed/proofs/proof_output_map.lean) RTL2LeanProofs.lean_goal_output_map_vectors|
|CK-OUTPUT-MAP|lean_goal_output_map_all (custom)|∀ (s : Model.State) (x : Model.Inputs),   Ref.agree (if (x.reset == 1) = true then Ref.defaults else Ref.unpack s) (Model.step s x).snd.outputs 0 = true|unresolved|supply a Lean theorem for this proposition using --proof|
|CK-NO-EFFECT|lean_goal_no_effect_vectors (custom)|Ref.directed Ref.vec_no_effect = true|proven|[Lean](../mmu-proof.rtl2lean/evidence/pmp/packed/proofs/proof_no_effect.lean) RTL2LeanProofs.lean_goal_no_effect_vectors|
|CK-NO-EFFECT|lean_goal_no_effect_all (custom)|Ref.histories 0|unresolved|supply a Lean theorem for this proposition using --proof|
|CK-RESET|lean_goal_reset_vectors (custom)|Ref.directed Ref.vec_reset = true|proven|[Lean](../mmu-proof.rtl2lean/evidence/pmp/packed/proofs/proof_reset.lean) RTL2LeanProofs.lean_goal_reset_vectors|
|CK-RESET|lean_goal_reset_all (custom)|Ref.histories 0 ∧   ∀ (s : Model.State) (x : Model.Inputs), x.reset = 1 → Ref.agree Ref.defaults (Model.settle s x).snd 0 = true|unresolved|supply a Lean theorem for this proposition using --proof|
|CK-PMP-LOCK|lean_goal_pmp_lock_vectors (custom)|Ref.directed Ref.vec_pmp_lock = true|proven|[Lean](../mmu-proof.rtl2lean/evidence/pmp/packed/proofs/proof_pmp_lock.lean) RTL2LeanProofs.lean_goal_pmp_lock_vectors|
|CK-PMP-LOCK|lean_goal_pmp_lock_all (custom)|Ref.histories 0|unresolved|supply a Lean theorem for this proposition using --proof|
|CK-PMP-CFG|lean_goal_pmp_cfg_vectors (custom)|Ref.directed Ref.vec_pmp_cfg = true|proven|[Lean](../mmu-proof.rtl2lean/evidence/pmp/packed/proofs/proof_pmp_cfg.lean) RTL2LeanProofs.lean_goal_pmp_cfg_vectors|
|CK-PMP-CFG|lean_goal_pmp_cfg_all (custom)|Ref.histories 1|unresolved|supply a Lean theorem for this proposition using --proof|
|CK-PMP-ADDR|lean_goal_pmp_addr_vectors (custom)|Ref.directed Ref.vec_pmp_addr = true|proven|[Lean](../mmu-proof.rtl2lean/evidence/pmp/packed/proofs/proof_pmp_addr.lean) RTL2LeanProofs.lean_goal_pmp_addr_vectors|
|CK-PMP-ADDR|lean_goal_pmp_addr_all (custom)|Ref.histories 2|unresolved|supply a Lean theorem for this proposition using --proof|
|CK-PMP-MASK|lean_goal_pmp_mask_vectors (custom)|Ref.directed Ref.vec_pmp_mask = true|proven|[Lean](../mmu-proof.rtl2lean/evidence/pmp/packed/proofs/proof_pmp_mask.lean) RTL2LeanProofs.lean_goal_pmp_mask_vectors|
|CK-PMP-MASK|lean_goal_pmp_mask_all (custom)|Ref.histories 3|unresolved|supply a Lean theorem for this proposition using --proof|
|CK-PMA-CFG|lean_goal_pma_cfg_vectors (custom)|Ref.directed Ref.vec_pma_cfg = true|proven|[Lean](../mmu-proof.rtl2lean/evidence/pmp/packed/proofs/proof_pma_cfg.lean) RTL2LeanProofs.lean_goal_pma_cfg_vectors|
|CK-PMA-CFG|lean_goal_pma_cfg_all (custom)|Ref.histories 4|unresolved|supply a Lean theorem for this proposition using --proof|
|CK-PMA-ADDR|lean_goal_pma_addr_vectors (custom)|Ref.directed Ref.vec_pma_addr = true|proven|[Lean](../mmu-proof.rtl2lean/evidence/pmp/packed/proofs/proof_pma_addr.lean) RTL2LeanProofs.lean_goal_pma_addr_vectors|
|CK-PMA-ADDR|lean_goal_pma_addr_all (custom)|Ref.histories 5|unresolved|supply a Lean theorem for this proposition using --proof|
|CK-PMA-MASK|lean_goal_pma_mask_vectors (custom)|Ref.directed Ref.vec_pma_mask = true|proven|[Lean](../mmu-proof.rtl2lean/evidence/pmp/packed/proofs/proof_pma_mask.lean) RTL2LeanProofs.lean_goal_pma_mask_vectors|
|CK-PMA-MASK|lean_goal_pma_mask_all (custom)|Ref.histories 6|unresolved|supply a Lean theorem for this proposition using --proof|
|CK-COVER-BOUNDARY|lean_goal_cover_boundary_vectors (custom)|Ref.directed Ref.vec_cover_boundary = true|proven|[Lean](../mmu-proof.rtl2lean/evidence/pmp/packed/proofs/proof_cover_boundary.lean) RTL2LeanProofs.lean_goal_cover_boundary_vectors|

## byte · cone

[原生结果](../mmu-proof.rtl2lean/certificates/pmp/byte/result_proof.json) · [模型入口](../mmu-proof.rtl2lean/model/pmp/byte/Model.lean) · [文件清单](../mmu-proof.rtl2lean/sources/filelists/pmp/byte.f) · [验证计划](../mmu-proof.rtl2lean/reports/pmp/byte/plan.md)

|检查项|性质与类型|断言或命题|结果|证明或见证|
|---|---|---|---|---|
|CK-CSR-CAPTURE|lean_goal_capture (custom)|∀ (s : Model.State) (x : Model.Inputs),   B.enabled (Model.step s x).fst =       (x.reset == 0 && x.io_distribute_csr_w_valid == 1 && x.io_distribute_csr_w_bits_addr == 928) ∧     (x.io_distribute_csr_w_valid = 1 →       BitVec.extractLsb' 0 6 (Model.step s x).fst.regs =         BitVec.extractLsb' 7 1 x.io_distribute_csr_w_bits_data ++           BitVec.extractLsb' 0 5 x.io_distribute_csr_w_bits_data)|proven|[Lean](../mmu-proof.rtl2lean/evidence/pmp/byte/proofs/proof_capture.lean) RTL2LeanProofs.lean_goal_capture|
|CK-PMP-CFG|lean_goal_normal (custom)|∀ (s : Model.State) (x : Model.Inputs),   x.reset = 0 →     B.enabled s = true → B.lock s = false → B.cfg (Model.step s x).fst = B.norm (BitVec.extractLsb' 0 6 s.regs)|proven|[Lean](../mmu-proof.rtl2lean/evidence/pmp/byte/proofs/proof_normal.lean) RTL2LeanProofs.lean_goal_normal|
|CK-NO-EFFECT|lean_goal_hold (custom)|∀ (s : Model.State) (x : Model.Inputs), x.reset = 0 → B.enabled s = false → B.cfg (Model.step s x).fst = B.cfg s|proven|[Lean](../mmu-proof.rtl2lean/evidence/pmp/byte/proofs/proof_hold.lean) RTL2LeanProofs.lean_goal_hold|
|CK-PMP-LOCK|lean_goal_lock (custom)|∀ (s : Model.State) (x : Model.Inputs), x.reset = 0 → B.lock s = true → B.cfg (Model.step s x).fst = B.cfg s|proven|[Lean](../mmu-proof.rtl2lean/evidence/pmp/byte/proofs/proof_lock.lean) RTL2LeanProofs.lean_goal_lock|
|CK-RESET|lean_goal_clear (custom)|∀ (s : Model.State) (x : Model.Inputs),   x.reset = 1 →     BitVec.extractLsb' 6 7 (Model.step s x).fst.regs = 0 ∧ BitVec.extractLsb' 6 7 (Model.settle s x).fst.regs = 0|proven|[Lean](../mmu-proof.rtl2lean/evidence/pmp/byte/proofs/proof_clear.lean) RTL2LeanProofs.lean_goal_clear|
|CK-OUTPUT-MAP|lean_goal_view (custom)|∀ (s : Model.State) (x : Model.Inputs),   B.visible (Model.step s x).snd.outputs = if (x.reset == 1) = true then 0 else B.cfg s|proven|[Lean](../mmu-proof.rtl2lean/evidence/pmp/byte/proofs/proof_view.lean) RTL2LeanProofs.lean_goal_view|
