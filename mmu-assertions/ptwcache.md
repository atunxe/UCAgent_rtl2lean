# ptwcache · 断言与证明

[总览](README.md) · [整模结果](../mmu-proof.rtl2lean/reports/ptwcache/module_result.json) · [锁定规格](../mmu-proof.rtl2lean/reports/ptwcache/spec.md)

## 规格检查项

|检查项|类型|要求|审计结论|阻塞原因|
|---|---|---|---|---|
|[CK-API-REQ](../mmu-proof.rtl2lean/reports/ptwcache/spec.md#L386)|assume|未接受请求载荷保持；`resp` 不与接受同拍有效|counterexample|严格同拍互斥被旧响应反驳；输入保持和本请求时延待核。|
|[CK-API-REFILL](../mmu-proof.rtl2lean/reports/ptwcache/spec.md#L387)|assume|`levelOH_*` 单热；回填单拍一层|conflict|只证回填阻塞入口；同拍可查与阻塞表述冲突，单层写与复制一致性未核。|
|[CK-API-BITMAP](../mmu-proof.rtl2lean/reports/ptwcache/spec.md#L388)|assume|唤醒与回填同拍时 `ready=0`|conflict|只证冲突双阻塞；唤醒保持和标签协议未核。|
|[CK-HIT-PRIO](../mmu-proof.rtl2lean/reports/ptwcache/spec.md#L389)|assert|命中层级与 ppn 按 L0→SP→L1→L2→L3 选择|missing|—|
|[CK-REFILL-EFFECT](../mmu-proof.rtl2lean/reports/ptwcache/spec.md#L390)|assert|回填后同 VPN 查询命中并返回写入字段|missing|—|
|[CK-BYPASS-FLAG](../mmu-proof.rtl2lean/reports/ptwcache/spec.md#L391)|assert|同 VPN 回填时 `bypassed` 置起且 `hit` 不变|missing|—|
|[CK-BITMAP-CHECK](../mmu-proof.rtl2lean/reports/ptwcache/spec.md#L392)|assert|核查命中时返回 8 PTE 与正确 hitway/SPlevel|missing|—|
|[CK-PERF-COUNT](../mmu-proof.rtl2lean/reports/ptwcache/spec.md#L393)|assert|`perf` 等于两拍前事件计数|counterexample|通道 6 为事件脉冲，累计计数契约有反例。|
|[CK-COVER-BOUNDARY](../mmu-proof.rtl2lean/reports/ptwcache/spec.md#L394)|cover|背压、回填和唤醒冲突可达|conflict|三项等待见证不包含同拍旁路、全未命中与完整协议检查。|
|[CK-FLUSH-EFFECT](../mmu-proof.rtl2lean/reports/ptwcache/spec.md#L395)|assert|冲刷后在途无 `resp` 且失效项不再命中|counterexample|sfence 同拍响应和入口握手反例；失效与 CSR 路径未核。|
|[CK-RESET-RECOVERY](../mmu-proof.rtl2lean/reports/ptwcache/spec.md#L396)|assert|复位期间 `resp.valid=0`，释放后无伪命中|conflict|只证响应有效位，未证明重新回填前无伪命中。|
|[CK-DFT-BYPASS](../mmu-proof.rtl2lean/reports/ptwcache/spec.md#L397)|assume|DFT 端口无效时不影响功能路径|conflict|功能模式固定输入不能证明 DFT 隔离；门控 SRAM 整模转换受阻。|

## control · slice

[原生结果](../mmu-proof.rtl2lean/certificates/ptwcache/control/result_proof.json) · [证书源码](../mmu-proof.rtl2lean/certificates/ptwcache/control/Certificates.lean) · [模型入口](../mmu-proof.rtl2lean/model/ptwcache/control/Model.lean) · [文件清单](../mmu-proof.rtl2lean/sources/filelists/ptwcache/control.f) · [验证计划](../mmu-proof.rtl2lean/reports/ptwcache/control/plan.md)

|检查项|性质与类型|断言或命题|结果|证明或见证|
|---|---|---|---|---|
|CK-API-BITMAP|p0_goal_conflict (assert)|goal_conflict: assert (!(fill && wake && (awake \|\| ready)))|proven|[Lean](../mmu-proof.rtl2lean/evidence/ptwcache/control/proofs/proof_conflict.lean) RTL2LeanProofs.p0_goal_conflict|
|CK-API-REFILL|p1_goal_block (assert)|goal_block: assert (!(fill && req && ready))|proven|[Lean](../mmu-proof.rtl2lean/evidence/ptwcache/control/proofs/proof_block.lean) RTL2LeanProofs.p1_goal_block|
|CK-API-REQ|p2_goal_overlap (assert)|goal_overlap: assert (!(started && !reset && req && ready && resp))|counterexample|[Lean](../mmu-proof.rtl2lean/evidence/ptwcache/control/proofs/proof_overlap.lean) RTL2LeanProofs.p2_goal_overlap_counterexample; certified_p2_goal_overlap|
|CK-RESET-RECOVERY|p3_goal_reset (assert)|goal_reset: assert (!((reset \|\| prevReset) && resp))|proven|[Lean](../mmu-proof.rtl2lean/evidence/ptwcache/control/proofs/proof_reset.lean) RTL2LeanProofs.p3_goal_reset|
|CK-FLUSH-EFFECT|p4_goal_cancel (assert)|goal_cancel: assert (!(started && !reset && fence && resp))|counterexample|[Lean](../mmu-proof.rtl2lean/evidence/ptwcache/control/proofs/proof_cancel.lean) RTL2LeanProofs.p4_goal_cancel_counterexample; certified_p4_goal_cancel|
|CK-FLUSH-EFFECT|p5_goal_admit (assert)|goal_admit: assert (!(started && !reset && fence && req && ready))|counterexample|[Lean](../mmu-proof.rtl2lean/evidence/ptwcache/control/proofs/proof_admit.lean) RTL2LeanProofs.p5_goal_admit_counterexample; certified_p5_goal_admit|
|CK-FLUSH-EFFECT|p6_goal_clear (assert)|goal_clear: assert (!(prevFence && resp))|proven|[Lean](../mmu-proof.rtl2lean/evidence/ptwcache/control/proofs/proof_clear.lean) RTL2LeanProofs.p6_goal_clear|
|CK-PERF-COUNT|p7_goal_count (assert)|goal_count: assert (!compare \|\| reset \|\| stalls == expected)|counterexample|[Lean](../mmu-proof.rtl2lean/evidence/ptwcache/control/proofs/proof_count.lean) RTL2LeanProofs.p7_goal_count_counterexample; certified_p7_goal_count|
|CK-COVER-BOUNDARY|p8_goal_full (cover)|goal_full: cover (started && !reset && !fence && req && !fill && !wake && !ready && resp && !take)|covered|[Lean](../mmu-proof.rtl2lean/evidence/ptwcache/control/proofs/proof_full.lean) RTL2LeanProofs.p8_goal_full_witness; certified_p8_goal_full|
|CK-COVER-BOUNDARY|p9_goal_empty (cover)|goal_empty: cover (prevReset && !reset && !fence && req && fill && !wake && !ready)|covered|[Lean](../mmu-proof.rtl2lean/evidence/ptwcache/control/proofs/proof_empty.lean) RTL2LeanProofs.p9_goal_empty_witness; certified_p9_goal_empty|
|CK-COVER-BOUNDARY|p10_goal_wait (cover)|goal_wait: cover (started && !reset && !fence && req && wake && fill && !ready && !awake)|covered|[Lean](../mmu-proof.rtl2lean/evidence/ptwcache/control/proofs/proof_wait.lean) RTL2LeanProofs.p10_goal_wait_witness; certified_p10_goal_wait|
