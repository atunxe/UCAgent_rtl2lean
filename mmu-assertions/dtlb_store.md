# dtlb_store · 断言与证明

[总览](README.md) · [整模结果](../mmu-proof.rtl2lean/reports/dtlb_store/module_result.json) · [锁定规格](../mmu-proof.rtl2lean/reports/dtlb_store/spec.md)

## 规格检查项

|检查项|类型|要求|审计结论|阻塞原因|
|---|---|---|---|---|
|[CK-API-INPUT](../mmu-proof.rtl2lean/reports/dtlb_store/spec.md#L407)|assume|valid 期间 payload 稳定、无 ready 依赖|environment|—|
|[CK-EVENT-TRANSLATE](../mmu-proof.rtl2lean/reports/dtlb_store/spec.md#L408)|assert|resp_valid 对应上一拍请求，地址与 miss 正确|conflict|仅有效时序已证，地址、旁路与 miss 未全证。|
|[CK-MISS-PTW](../mmu-proof.rtl2lean/reports/dtlb_store/spec.md#L409)|assert|未命中且未 kill 时请求 PTW，且不重复|counterexample|请求拍 kill 脉冲未阻止响应拍 PTW，需确认 kill 采样协议。|
|[CK-REFILL](../mmu-proof.rtl2lean/reports/dtlb_store/spec.md#L410)|assert|回填仅在门控成立时写入|missing|—|
|[CK-PERM](../mmu-proof.rtl2lean/reports/dtlb_store/spec.md#L411)|assert|异常集合与命令/权限一致|missing|—|
|[CK-GPA](../mmu-proof.rtl2lean/reports/dtlb_store/spec.md#L412)|assert|GPA 匹配时 gpaddr 正确或要求重放|missing|—|
|[CK-FLUSH](../mmu-proof.rtl2lean/reports/dtlb_store/spec.md#L413)|assert|失效范围内项不再命中|missing|—|
|[CK-RESET](../mmu-proof.rtl2lean/reports/dtlb_store/spec.md#L414)|assert|复位清除有效状态且不产生响应|conflict|已证响应抑制；存储及 GPA 清除未全证，另见 kill、计数冲突。|
|[CK-PMP](../mmu-proof.rtl2lean/reports/dtlb_store/spec.md#L415)|assert|pmp 输出与响应同拍一致|conflict|有效、地址、命令已证；模式选择待证。|
|[CK-COVER-BOUNDARY](../mmu-proof.rtl2lean/reports/dtlb_store/spec.md#L416)|cover|边界与同拍竞争可达|missing|—|
|[CK-PERF](../mmu-proof.rtl2lean/reports/dtlb_store/spec.md#L852)|assert|计数与事件一致|counterexample|严格复位清零反例；已证高位为零不代表事件计数正确。|

## outputs · cone

[原生结果](../mmu-proof.rtl2lean/certificates/dtlb_store/outputs/result_proof.json) · [模型入口](../mmu-proof.rtl2lean/model/dtlb_store/outputs/Model.lean) · [文件清单](../mmu-proof.rtl2lean/sources/filelists/dtlb_store/outputs.f) · [验证计划](../mmu-proof.rtl2lean/reports/dtlb_store/outputs/plan.md)

|检查项|性质与类型|断言或命题|结果|证明或见证|
|---|---|---|---|---|
|CK-EVENT-TRANSLATE|p0_goal_latency (assert)|goal_latency: assert (!seen \|\| reset \|\| {io_requestor_1_resp_valid,io_requestor_0_resp_valid} == accepted)|proven|[Lean](../mmu-proof.rtl2lean/evidence/dtlb_store/outputs/proofs/proof_p0_goal_latency.lean) RTL2LeanProofs.p0_goal_latency|
|CK-RESET|p1_goal_reset (assert)|goal_reset: assert (!reset \|\| !(io_requestor_0_resp_valid \|\| io_requestor_1_resp_valid))|proven|[Lean](../mmu-proof.rtl2lean/evidence/dtlb_store/outputs/proofs/proof_p1_goal_reset.lean) RTL2LeanProofs.p1_goal_reset|
|CK-PMP|p2_goal_mirror (assert)|goal_mirror: assert ({io_pmp_0_valid,io_pmp_1_valid,io_pmp_0_bits_addr,io_pmp_1_bits_addr} == {io_requestor_0_resp_valid,io_requestor_1_resp_valid,io_requestor_0_resp_bits_paddr_0,io_requestor_1_resp_bits_paddr_0})|proven|[Lean](../mmu-proof.rtl2lean/evidence/dtlb_store/outputs/proofs/proof_p2_goal_mirror.lean) RTL2LeanProofs.p2_goal_mirror|
|CK-PMP|p3_goal_commands (assert)|goal_commands: assert (!seen \|\| (!io_pmp_0_valid \|\| io_pmp_0_bits_cmd == commands[2:0]) && (!io_pmp_1_valid \|\| io_pmp_1_bits_cmd == commands[5:3]))|proven|[Lean](../mmu-proof.rtl2lean/evidence/dtlb_store/outputs/proofs/proof_p3_goal_commands.lean) RTL2LeanProofs.p3_goal_commands|
|CK-PERF|p4_goal_width (assert)|goal_width: assert (io_perf_0_value < 4 && io_perf_1_value < 4)|proven|[Lean](../mmu-proof.rtl2lean/evidence/dtlb_store/outputs/proofs/proof_p4_goal_width.lean) RTL2LeanProofs.p4_goal_width|

## strict · slice

[原生结果](../mmu-proof.rtl2lean/certificates/dtlb_store/strict/result_proof.json) · [证书源码](../mmu-proof.rtl2lean/certificates/dtlb_store/strict/Certificates.lean) · [模型入口](../mmu-proof.rtl2lean/model/dtlb_store/strict/Model.lean) · [文件清单](../mmu-proof.rtl2lean/sources/filelists/dtlb_store/strict.f) · [验证计划](../mmu-proof.rtl2lean/reports/dtlb_store/strict/plan.md)

|检查项|性质与类型|断言或命题|结果|证明或见证|
|---|---|---|---|---|
|CK-MISS-PTW|p0_goal_kill (assert)|goal_kill: assert (!aligned \|\| phase!=7 \|\| !io_ptw_req_0_valid)|counterexample|[Lean](../mmu-proof.rtl2lean/evidence/dtlb_store/strict/proofs/witness_kill.lean) RTL2LeanProofs.p0_goal_kill_counterexample; certified_p0_goal_kill|
|CK-PERF|p1_goal_clear (assert)|goal_clear: assert (!aligned \|\| phase!=12 \|\| !(\|io_perf_0_value) && !(\|io_perf_1_value))|counterexample|[Lean](../mmu-proof.rtl2lean/evidence/dtlb_store/strict/proofs/witness_clear.lean) RTL2LeanProofs.p1_goal_clear_counterexample; certified_p1_goal_clear|
