# l2tlbwrapper · 断言与证明

[总览](README.md) · [整模结果](../mmu-proof.rtl2lean/reports/l2tlbwrapper/module_result.json) · [锁定规格](../mmu-proof.rtl2lean/reports/l2tlbwrapper/spec.md)

## 规格检查项

|检查项|类型|要求|审计结论|阻塞原因|
|---|---|---|---|---|
|[CK-REQ-HANDSHAKE](../mmu-proof.rtl2lean/reports/l2tlbwrapper/spec.md#L420)|assume|未 ready 时请求 payload 保持稳定|environment|—|
|[CK-REQ-PRIORITY](../mmu-proof.rtl2lean/reports/l2tlbwrapper/spec.md#L421)|assert|端口 0 有效时端口 1 不得获得接受|conflict|摘要及第156行允许双接受，与优先级和实际互斥冲突。|
|[CK-RESP-PORT](../mmu-proof.rtl2lean/reports/l2tlbwrapper/spec.md#L422)|assert|响应来源与请求端口一致|conflict|仍需页表参考模型及端口0背压、flush期间全部响应域保持验证。|
|[CK-RESP-P1-NOREADY](../mmu-proof.rtl2lean/reports/l2tlbwrapper/spec.md#L423)|assert|端口 1 每个有效响应当拍被消费|missing|—|
|[CK-MISS-REPLAY](../mmu-proof.rtl2lean/reports/l2tlbwrapper/spec.md#L424)|assert|每个未命中请求最多一个最终响应|missing|—|
|[CK-MEM-GATE](../mmu-proof.rtl2lean/reports/l2tlbwrapper/spec.md#L425)|assert|flush/WFI 时 `mem.a.valid` 为低|counterexample|原规格第451行要求背压保持，但延迟 WFI 和 flush 在背压中撤销 A.valid。原顶层 pmp1.log 第19拍、pmp2.log 第20拍；不可自动豁免。|
|[CK-MEM-ALIGN](../mmu-proof.rtl2lean/reports/l2tlbwrapper/spec.md#L426)|assert|`mem.a.address[5:0] == 0`|partial|—|
|[CK-D-BITS](../mmu-proof.rtl2lean/reports/l2tlbwrapper/spec.md#L427)|assume|每个 `mem.d` 对应唯一已发源标识|environment|—|
|[CK-FLUSH-DRAIN](../mmu-proof.rtl2lean/reports/l2tlbwrapper/spec.md#L428)|assert|flush 后不形成旧配置的新完成|missing|—|
|[CK-CSR-LATCH](../mmu-proof.rtl2lean/reports/l2tlbwrapper/spec.md#L429)|assert|配置改变后至少两拍才影响新事务|missing|—|
|[CK-PREFETCH-HISTORY](../mmu-proof.rtl2lean/reports/l2tlbwrapper/spec.md#L430)|assert|4 行历史内的下一行不重复预取|counterexample|预取器连续命中同一下一行时，比较旧历史遗漏同拍握手；切片第6拍反例，须核对上层可达性。|
|[CK-WFI-SAFE](../mmu-proof.rtl2lean/reports/l2tlbwrapper/spec.md#L431)|assert|在途响应清零后两拍内 `wfi_safe` 为高|conflict|等待位是切点，仍缺真实在途事务与16位标志的一致性证明。|
|[CK-PERF-PIPE](../mmu-proof.rtl2lean/reports/l2tlbwrapper/spec.md#L432)|assert|`perf` 等于内部值延迟两拍|partial|—|
|[CK-BIST-QUIESCE](../mmu-proof.rtl2lean/reports/l2tlbwrapper/spec.md#L433)|assume|BIST 与功能流量不同时有效|environment|—|
|[CK-COVER-BOUNDARY](../mmu-proof.rtl2lean/reports/l2tlbwrapper/spec.md#L434)|cover|边界分箱可达|missing|—|
|[CK-COVER-RECOVERY](../mmu-proof.rtl2lean/reports/l2tlbwrapper/spec.md#L435)|cover|恢复分箱可达|missing|—|
|[CK-COVER-CONFIG](../mmu-proof.rtl2lean/reports/l2tlbwrapper/spec.md#L436)|cover|配置分箱可达|missing|—|
|[CK-COVER-DFT](../mmu-proof.rtl2lean/reports/l2tlbwrapper/spec.md#L437)|cover|BIST 分箱可达|missing|—|

## control · slice

[原生结果](../mmu-proof.rtl2lean/certificates/l2tlbwrapper/control/result_proof.json) · [证书源码](../mmu-proof.rtl2lean/certificates/l2tlbwrapper/control/Certificates.lean) · [模型入口](../mmu-proof.rtl2lean/model/l2tlbwrapper/control/Model.lean) · [文件清单](../mmu-proof.rtl2lean/sources/filelists/l2tlbwrapper/control.f) · [验证计划](../mmu-proof.rtl2lean/reports/l2tlbwrapper/control/plan.md)

|检查项|性质与类型|断言或命题|结果|证明或见证|
|---|---|---|---|---|
|CK-REQ-PRIORITY|p0_goal_priority (assert)|goal_priority: assert(!(v0 && r1))|proven|[Lean](../mmu-proof.rtl2lean/evidence/l2tlbwrapper/control/proofs/proof_priority.lean) RTL2LeanProofs.p0_goal_priority|
|CK-REQ-PRIORITY|p1_goal_both (cover)|goal_both: cover(!reset && v0 && v1 && r0 && !r1)|covered|[Lean](../mmu-proof.rtl2lean/evidence/l2tlbwrapper/control/proofs/proof_both.lean) RTL2LeanProofs.p1_goal_both_witness; certified_p1_goal_both|
|CK-MEM-ALIGN|p2_goal_align (assert)|goal_align: assert(!auto_out_a_valid \|\| auto_out_a_bits_address[5:0]==0)|proven|[Lean](../mmu-proof.rtl2lean/evidence/l2tlbwrapper/control/proofs/proof_align.lean) RTL2LeanProofs.p2_goal_align|
|CK-MEM-GATE|p3_goal_gate (assert)|goal_gate: assert(!(auto_out_a_valid && (flush \|\| _wfiReq_delay_io_out)))|proven|[Lean](../mmu-proof.rtl2lean/evidence/l2tlbwrapper/control/proofs/proof_gate.lean) RTL2LeanProofs.p3_goal_gate|
|CK-MEM-GATE|p4_goal_hold (assert)|goal_hold: assert(reset \|\| !stalled \|\| (auto_out_a_valid && payload==prev))|counterexample|[Lean](../mmu-proof.rtl2lean/evidence/l2tlbwrapper/control/proofs/proof_hold.lean) RTL2LeanProofs.p4_goal_hold_counterexample; certified_p4_goal_hold|
|CK-MEM-GATE|p5_goal_resume (cover)|goal_resume: cover(!reset && withdrawn && auto_out_a_valid && payload==prev)|covered|[Lean](../mmu-proof.rtl2lean/evidence/l2tlbwrapper/control/proofs/proof_resume.lean) RTL2LeanProofs.p5_goal_resume_witness; certified_p5_goal_resume|

## pipeline · slice

[原生结果](../mmu-proof.rtl2lean/certificates/l2tlbwrapper/pipeline/result_proof.json) · [模型入口](../mmu-proof.rtl2lean/model/l2tlbwrapper/pipeline/Model.lean) · [文件清单](../mmu-proof.rtl2lean/sources/filelists/l2tlbwrapper/pipeline.f) · [验证计划](../mmu-proof.rtl2lean/reports/l2tlbwrapper/pipeline/plan.md)

|检查项|性质与类型|断言或命题|结果|证明或见证|
|---|---|---|---|---|
|CK-PERF-PIPE|lean_goal_perf (custom)|∀ (s : Model.State) (a b c : Model.Inputs),   (Model.step (Model.step (Model.step s a).fst b).fst c).snd.outputs.io_perf_0_value = a._ptw_io_perf_0_value ∧     (Model.step (Model.step (Model.step s a).fst b).fst c).snd.outputs.io_perf_1_value = a._ptw_io_perf_1_value ∧       (Model.step (Model.step (Model.step s a).fst b).fst c).snd.outputs.io_perf_2_value = a._ptw_io_perf_2_value ∧         (Model.step (Model.step (Model.step s a).fst b).fst c).snd.outputs.io_perf_3_value = a._ptw_io_perf_3_value ∧           (Model.step (Model.step (Model.step s a).fst b).fst c).snd.outputs.io_perf_4_value = a._ptw_io_perf_4_value ∧             (Model.step (Model.step (Model.step s a).fst b).fst c).snd.outputs.io_perf_5_value =                 a._ptw_io_perf_5_value ∧               (Model.step (Model.step (Model.step s a).fst b).fst c).snd.outputs.io_perf_6_value =                   a._ptw_io_perf_6_value ∧                 (Model.step (Model.step (Model.step s a).fst b).fst c).snd.outputs.io_perf_7_value =                     a._ptw_io_perf_7_value ∧                   (Model.step (Model.step (Model.step s a).fst b).fst c).snd.outputs.io_perf_8_value =                       a._ptw_io_perf_8_value ∧                     (Model.step (Model.step (Model.step s a).fst b).fst c).snd.outputs.io_perf_9_value =                         a._ptw_io_perf_9_value ∧                       (Model.step (Model.step (Model.step s a).fst b).fst c).snd.outputs.io_perf_10_value =                           a._ptw_io_perf_10_value ∧                         (Model.step (Model.step (Model.step s a).fst b).fst c).snd.outputs.io_perf_11_value =                             a._ptw_io_perf_11_value ∧                           (Model.step (Model.step (Model.step s a).fst b).fst c).snd.outputs.io_perf_12_value =                               a._ptw_io_perf_12_value ∧                             (Model.step (Model.step (Model.step s a).fst b).fst c).snd.outputs.io_perf_13_value =                                 a._ptw_io_perf_13_value ∧                               (Model.step (Model.step (Model.step s a).fst b).fst c).snd.outputs.io_perf_14_value =                                   a._ptw_io_perf_14_value ∧                                 (Model.step (Model.step (Model.step s a).fst b).fst c).snd.outputs.io_perf_15_value =                                     a._ptw_io_perf_15_value ∧                                   (Model.step (Model.step (Model.step s a).fst b).fst c).snd.outputs.io_perf_16_value =                                       a._ptw_io_perf_16_value ∧                                     (Model.step (Model.step (Model.step s a).fst b).fst                                                 c).snd.outputs.io_perf_17_value =                                         a._ptw_io_perf_17_value ∧                                       (Model.step (Model.step (Model.step s a).fst b).fst                                                 c).snd.outputs.io_perf_18_value =                                         a._ptw_io_perf_18_value|proven|[Lean](../mmu-proof.rtl2lean/evidence/l2tlbwrapper/pipeline/proofs/proof_perf.lean) RTL2LeanProofs.lean_goal_perf|
|CK-WFI-SAFE|lean_goal_safe (custom)|∀ (s : Model.State) (a b c : Model.Inputs),   (Model.step (Model.step (Model.step s a).fst b).fst c).snd.outputs.io_wfi_wfiSafe =     if         a.io_wfi_wfiReq = 1 ∧           b.waiting_resp_0 = 0 ∧             b.waiting_resp_1 = 0 ∧               b.waiting_resp_2 = 0 ∧                 b.waiting_resp_3 = 0 ∧                   b.waiting_resp_4 = 0 ∧                     b.waiting_resp_5 = 0 ∧                       b.waiting_resp_6 = 0 ∧                         b.waiting_resp_7 = 0 ∧                           b.waiting_resp_8 = 0 ∧                             b.waiting_resp_9 = 0 ∧                               b.waiting_resp_10 = 0 ∧                                 b.waiting_resp_11 = 0 ∧                                   b.waiting_resp_12 = 0 ∧                                     b.waiting_resp_13 = 0 ∧ b.waiting_resp_14 = 0 ∧ b.waiting_resp_15 = 0 then       1     else 0|proven|[Lean](../mmu-proof.rtl2lean/evidence/l2tlbwrapper/pipeline/proofs/proof_safe.lean) RTL2LeanProofs.lean_goal_safe|

## prefetch · slice

[原生结果](../mmu-proof.rtl2lean/certificates/l2tlbwrapper/prefetch/result_proof.json) · [证书源码](../mmu-proof.rtl2lean/certificates/l2tlbwrapper/prefetch/Certificates.lean) · [模型入口](../mmu-proof.rtl2lean/model/l2tlbwrapper/prefetch/Model.lean) · [文件清单](../mmu-proof.rtl2lean/sources/filelists/l2tlbwrapper/prefetch.f) · [验证计划](../mmu-proof.rtl2lean/reports/l2tlbwrapper/prefetch/plan.md)

|检查项|性质与类型|断言或命题|结果|证明或见证|
|---|---|---|---|---|
|CK-PREFETCH-HISTORY|p0_goal_unique (assert)|goal_unique: assert(!duplicate)|counterexample|[Lean](../mmu-proof.rtl2lean/evidence/l2tlbwrapper/prefetch/proofs/proof_unique.lean) RTL2LeanProofs.p0_goal_unique_counterexample; certified_p0_goal_unique|
|CK-PREFETCH-HISTORY|p1_goal_fill (cover)|goal_fill: cover(used==7 && !duplicate && a!=b && b!=c && a!=c)|covered|[Lean](../mmu-proof.rtl2lean/evidence/l2tlbwrapper/prefetch/proofs/proof_fill.lean) RTL2LeanProofs.p1_goal_fill_witness; certified_p1_goal_fill|
