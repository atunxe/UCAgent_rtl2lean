# bitmapcache · 断言与证明

[总览](README.md) · [整模结果](../mmu-proof.rtl2lean/reports/bitmapcache/module_result.json) · [锁定规格](../mmu-proof.rtl2lean/reports/bitmapcache/spec.md)

## 规格检查项

|检查项|类型|要求|审计结论|阻塞原因|
|---|---|---|---|---|
|[CK-API-INPUT](../mmu-proof.rtl2lean/reports/bitmapcache/spec.md#L371)|assume|`req.valid` 时载荷稳定，且 `flush` 不与需完成请求同周期|environment|—|
|[CK-REQ-ACCEPT](../mmu-proof.rtl2lean/reports/bitmapcache/spec.md#L372)|assert|`refill.valid` 或响应未消费时 `req.ready` 为低；接受后请求不被静默丢弃|partial|—|
|[CK-HIT-RESP](../mmu-proof.rtl2lean/reports/bitmapcache/spec.md#L373)|assert|响应与参考模型的 `hit`/`cfs`/`order` 一致且顺序保持|partial|—|
|[CK-REFILL-EVICT](../mmu-proof.rtl2lean/reports/bitmapcache/spec.md#L374)|assert|重填只写受害路，位图与替换状态按规则更新|conflict|RTL t=137 flush 同拍门控关闭而位图仍置位，t=139 已清除旧行再次命中|
|[CK-BCLEAR](../mmu-proof.rtl2lean/reports/bitmapcache/spec.md#L375)|assert|清除后至下一次重填前查询均未命中|partial|—|
|[CK-FLUSH](../mmu-proof.rtl2lean/reports/bitmapcache/spec.md#L376)|assert|`flush` 后在途事务不产生完成，响应有效撤销|partial|—|
|[CK-RESET](../mmu-proof.rtl2lean/reports/bitmapcache/spec.md#L377)|assert|复位后位图与替换状态为初值，首查询未命中|partial|—|
|[CK-MBIST](../mmu-proof.rtl2lean/reports/bitmapcache/spec.md#L378)|assert|MBIST 访问不改变功能响应的正确性|conflict|RTL t=161：测试写后原功能数据 88 变为 34，恢复协议待确认|
|[CK-CLOCKGATE](../mmu-proof.rtl2lean/reports/bitmapcache/spec.md#L379)|assert|SRAM 时钟使能等于“功能读接受或非 `flush` 重填或 MBIST 请求或测试使能”|partial|—|
|[CK-COVER-BOUNDARY](../mmu-proof.rtl2lean/reports/bitmapcache/spec.md#L380)|cover|空组、满组、反压三类边界可达|missing|—|

## control · slice

[原生结果](../mmu-proof.rtl2lean/certificates/bitmapcache/control/result_proof.json) · [模型入口](../mmu-proof.rtl2lean/model/bitmapcache/control/Model.lean) · [文件清单](../mmu-proof.rtl2lean/sources/filelists/bitmapcache/control.f) · [验证计划](../mmu-proof.rtl2lean/reports/bitmapcache/control/plan.md)

|检查项|性质与类型|断言或命题|结果|证明或见证|
|---|---|---|---|---|
|CK-REQ-ACCEPT|lean_goal_accept (custom)|∀ (s : Model.State) (u : Model.Inputs),   let o := (Model.step s u).snd.outputs;   (o.ready = 0 ↔ u.io_refill_valid = 1 ∨ u.valid_1 = 1 ∧ u.io_resp_ready = 0) ∧     (u.reset = 0 →       ¬(u.io_sfence_valid = 1 ∨             u.io_csr_satp_changed = 1 ∨               u.io_csr_vsatp_changed = 1 ∨ u.io_csr_hgatp_changed = 1 ∨ u.io_csr_priv_virt_changed = 1) →         (u.valid_1 = 1 ∧ u.io_resp_ready = 0 → o.first = u.valid ∧ o.second = 1) ∧           (¬(u.valid_1 = 1 ∧ u.io_resp_ready = 0) →             o.second = u.valid ∧ (o.first = 1 ↔ o.ready = 1 ∧ u.io_req_valid = 1)))|proven|[Lean](../mmu-proof.rtl2lean/evidence/bitmapcache/control/proofs/proof_accept.lean) RTL2LeanProofs.lean_goal_accept|
|CK-HIT-RESP|lean_goal_hit (custom)|∀ (s : Model.State) (u : Model.Inputs),   let o := (Model.step s u).snd.outputs;   (o.found = 0 ↔ u.hitVec_0 = 0 ∧ u.hitVec_1 = 0 ∧ u.hitVec_2 = 0 ∧ u.hitVec_3 = 0) ∧     (o.found = 1 → o.way = if u.hitVec_0 = 1 then 0 else if u.hitVec_1 = 1 then 1 else if u.hitVec_2 = 1 then 2 else 3)|proven|[Lean](../mmu-proof.rtl2lean/evidence/bitmapcache/control/proofs/proof_hit.lean) RTL2LeanProofs.lean_goal_hit|
|CK-REFILL-EVICT|lean_goal_victim (custom)|∀ (s : Model.State) (u : Model.Inputs),   let o := (Model.step s u).snd.outputs;   o.victim =     if u._GEN_4 &&& 1 = 0 then 0     else       if u._GEN_4 &&& 2 = 0 then 1       else         if u._GEN_4 &&& 4 = 0 then 2         else           if u._GEN_4 ≠ 15 then 3           else if u._GEN_3 < 4 then if u._GEN_3 &&& 1 = 0 then 0 else 1 else if u._GEN_3 < 6 then 2 else 3|proven|[Lean](../mmu-proof.rtl2lean/evidence/bitmapcache/control/proofs/proof_victim.lean) RTL2LeanProofs.lean_goal_victim|
|CK-BCLEAR|lean_goal_clear (custom)|∀ (s : Model.State) (u : Model.Inputs),   let o := (Model.step s u).snd.outputs;   u.io_csr_mbmc_BCLEAR = 1 → o.occupied = 0|proven|[Lean](../mmu-proof.rtl2lean/evidence/bitmapcache/control/proofs/proof_clear.lean) RTL2LeanProofs.lean_goal_clear|
|CK-FLUSH|lean_goal_flush (custom)|∀ (s : Model.State) (u : Model.Inputs),   let o := (Model.step s u).snd.outputs;   u.io_sfence_valid = 1 ∨       u.io_csr_satp_changed = 1 ∨         u.io_csr_vsatp_changed = 1 ∨ u.io_csr_hgatp_changed = 1 ∨ u.io_csr_priv_virt_changed = 1 →     o.first = 0 ∧ o.second = 0|proven|[Lean](../mmu-proof.rtl2lean/evidence/bitmapcache/control/proofs/proof_flush.lean) RTL2LeanProofs.lean_goal_flush|
|CK-RESET|lean_goal_reset (custom)|∀ (s : Model.State) (u : Model.Inputs),   let o := (Model.step s u).snd.outputs;   u.reset = 1 → o.first = 0 ∧ o.second = 0 ∧ o.occupied = 0|proven|[Lean](../mmu-proof.rtl2lean/evidence/bitmapcache/control/proofs/proof_reset.lean) RTL2LeanProofs.lean_goal_reset|
|CK-MBIST|lean_goal_mbist (custom)|∀ (s : Model.State) (u : Model.Inputs),   let o := (Model.step s u).snd.outputs;   u.mbistBd_ack = 1 → o.read_en = u.mbistBd_re ∧ (o.write_en = 1 ↔ u.mbistBd_we = 1 ∧ u.io_broadcast_ram_hold = 0)|proven|[Lean](../mmu-proof.rtl2lean/evidence/bitmapcache/control/proofs/proof_mbist.lean) RTL2LeanProofs.lean_goal_mbist|
|CK-CLOCKGATE|lean_goal_gate (custom)|∀ (s : Model.State) (u : Model.Inputs),   let o := (Model.step s u).snd.outputs;   o.enable = 1 ↔     u.te_cgen = 1 ∨       u.bd_req = 1 ∨         u.io_refill_valid = 1 ∧             ¬(u.io_sfence_valid = 1 ∨                 u.io_csr_satp_changed = 1 ∨                   u.io_csr_vsatp_changed = 1 ∨ u.io_csr_hgatp_changed = 1 ∨ u.io_csr_priv_virt_changed = 1) ∨           u.io_req_valid = 1 ∧ u.io_refill_valid = 0 ∧ ¬(u.valid_1 = 1 ∧ u.io_resp_ready = 0)|proven|[Lean](../mmu-proof.rtl2lean/evidence/bitmapcache/control/proofs/proof_gate.lean) RTL2LeanProofs.lean_goal_gate|
