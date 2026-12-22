# dtlb_prefetch · 断言与证明

[总览](README.md) · [整模结果](../mmu-proof.rtl2lean/reports/dtlb_prefetch/module_result.json) · [锁定规格](../mmu-proof.rtl2lean/reports/dtlb_prefetch/spec.md)

## 规格检查项

|检查项|类型|要求|审计结论|阻塞原因|
|---|---|---|---|---|
|[CK-REQ-ACCEPT](../mmu-proof.rtl2lean/reports/dtlb_prefetch/spec.md#L345)|assume|入口有效与地址稳定|environment|—|
|[CK-RESP-VALID](../mmu-proof.rtl2lean/reports/dtlb_prefetch/spec.md#L346)|assert|响应有效等于上一拍请求有效|partial|—|
|[CK-LOOKUP-PADDR](../mmu-proof.rtl2lean/reports/dtlb_prefetch/spec.md#L347)|assert|翻译使能时 paddr 为 PPN 与低 12 位拼接|missing|—|
|[CK-MISS-DECIDE](../mmu-proof.rtl2lean/reports/dtlb_prefetch/spec.md#L348)|assert|miss 与命中/翻译使能/异常条件一致|missing|—|
|[CK-PTW-REQ](../mmu-proof.rtl2lean/reports/dtlb_prefetch/spec.md#L349)|assert|未命中未被满足时发出字段正确的请求|missing|—|
|[CK-PTW-BYPASS-REFILL](../mmu-proof.rtl2lean/reports/dtlb_prefetch/spec.md#L350)|assert|旁路命中抑制重复请求，回填受失效阻止|missing|—|
|[CK-ACCESS-FAULT](../mmu-proof.rtl2lean/reports/dtlb_prefetch/spec.md#L351)|assert|异常输出与权限参考一致|conflict|已证明 load 权限单元，未证明顶层选择及异常合并。|
|[CK-PBMT](../mmu-proof.rtl2lean/reports/dtlb_prefetch/spec.md#L352)|assert|pbmt 按 S2 优先、否则 S1 选择|counterexample|S1=1 S2=2 时双阶段输出 1，规格要求 S2 优先。Lean 切片反例，原 RTL 顶层旁路和回填命中均复现。|
|[CK-SFENCE](../mmu-proof.rtl2lean/reports/dtlb_prefetch/spec.md#L353)|assert|失效后匹配项不再命中，全局项保留|missing|—|
|[CK-REDIRECT](../mmu-proof.rtl2lean/reports/dtlb_prefetch/spec.md#L354)|assert|重定向后过期 GPA 请求被清除或重放|missing|—|
|[CK-RESET](../mmu-proof.rtl2lean/reports/dtlb_prefetch/spec.md#L355)|assert|复位后响应有效与表项有效清零|conflict|响应有效清零已证，48 项有效位尚未全证。|
|[CK-PMP](../mmu-proof.rtl2lean/reports/dtlb_prefetch/spec.md#L356)|assert|pmp 观察口镜像响应地址与 dmode|partial|—|
|[CK-COVER-WAIT](../mmu-proof.rtl2lean/reports/dtlb_prefetch/spec.md#L357)|cover|PTW 等待条件可达|partial|—|
|[CK-COVER-CONFIG](../mmu-proof.rtl2lean/reports/dtlb_prefetch/spec.md#L358)|cover|翻译使能与 s2xlate 配置可达|partial|—|

## ports · cone

[原生结果](../mmu-proof.rtl2lean/certificates/dtlb_prefetch/ports/result_proof.json) · [模型入口](../mmu-proof.rtl2lean/model/dtlb_prefetch/ports/Model.lean) · [文件清单](../mmu-proof.rtl2lean/sources/filelists/dtlb_prefetch/ports.f) · [验证计划](../mmu-proof.rtl2lean/reports/dtlb_prefetch/ports/plan.md)

|检查项|性质与类型|断言或命题|结果|证明或见证|
|---|---|---|---|---|
|CK-RESP-VALID|p0_goal_latency (assert)|goal_latency: assert (!past \|\| reset \|\| was_reset \|\| resp==req)|proven|[Lean](../mmu-proof.rtl2lean/evidence/dtlb_prefetch/ports/proofs/proof_latency.lean) RTL2LeanProofs.p0_goal_latency|
|CK-RESET|p1_goal_clear (assert)|goal_clear: assert (!(reset \|\| (past && was_reset)) \|\| resp==0)|proven|[Lean](../mmu-proof.rtl2lean/evidence/dtlb_prefetch/ports/proofs/proof_clear.lean) RTL2LeanProofs.p1_goal_clear|
|CK-PMP|p2_goal_mirror (assert)|goal_mirror: assert (!warm \|\| ((io_pmp_0_valid==resp[0] && io_pmp_0_bits_addr==io_requestor_0_resp_bits_paddr_0 && io_pmpMode_0==m2) && (io_pmp_1_valid==resp[1] && io_pmp_1_bits_addr==io_requestor_1_resp_bits_paddr_0 && io_pmpMode_1==m2) && (io_pmp_2_valid==resp[2] && io_pmp_2_bits_addr==io_requestor_2_resp_bits_paddr_0 && io_pmpMode_2==m2)))|proven|[Lean](../mmu-proof.rtl2lean/evidence/dtlb_prefetch/ports/proofs/proof_mirror.lean) RTL2LeanProofs.p2_goal_mirror|

## access · slice

[原生结果](../mmu-proof.rtl2lean/certificates/dtlb_prefetch/access/result_proof.json) · [证书源码](../mmu-proof.rtl2lean/certificates/dtlb_prefetch/access/Certificates.lean) · [模型入口](../mmu-proof.rtl2lean/model/dtlb_prefetch/access/Model.lean) · [文件清单](../mmu-proof.rtl2lean/sources/filelists/dtlb_prefetch/access.f) · [验证计划](../mmu-proof.rtl2lean/reports/dtlb_prefetch/access/plan.md)

|检查项|性质与类型|断言或命题|结果|证明或见证|
|---|---|---|---|---|
|CK-ACCESS-FAULT|p0_goal_fault (assert)|goal_fault: assert ({io_out_excp_af_ld,io_out_excp_pf_ld,io_out_excp_gpf_ld}==fault)|proven|[Lean](../mmu-proof.rtl2lean/evidence/dtlb_prefetch/access/proofs/proof_fault.lean) RTL2LeanProofs.p0_goal_fault|
|CK-PBMT|p1_goal_pbmt (assert)|goal_pbmt: assert (io_out_pbmt==expected)|counterexample|[Lean](../mmu-proof.rtl2lean/evidence/dtlb_prefetch/access/proofs/proof_pbmt.lean) RTL2LeanProofs.p1_goal_pbmt_counterexample; certified_p1_goal_pbmt|

## reach · slice

[原生结果](../mmu-proof.rtl2lean/certificates/dtlb_prefetch/reach/result_proof.json) · [证书源码](../mmu-proof.rtl2lean/certificates/dtlb_prefetch/reach/Certificates.lean) · [模型入口](../mmu-proof.rtl2lean/model/dtlb_prefetch/reach/Model.lean) · [文件清单](../mmu-proof.rtl2lean/sources/filelists/dtlb_prefetch/reach.f) · [验证计划](../mmu-proof.rtl2lean/reports/dtlb_prefetch/reach/plan.md)

|检查项|性质与类型|断言或命题|结果|证明或见证|
|---|---|---|---|---|
|CK-COVER-WAIT|p0_goal_wait_req (cover)|goal_wait_req: cover (t==5 && resp && miss && walk && vpn==18 && cfg==1)|covered|[Lean](../mmu-proof.rtl2lean/evidence/dtlb_prefetch/reach/proofs/proof_goal_wait_req.lean) RTL2LeanProofs.p0_goal_wait_req_witness; certified_p0_goal_wait_req|
|CK-COVER-CONFIG|p1_goal_config0 (cover)|goal_config0: cover (t==5 && resp && cfg==0 && !miss && !walk && pa==48'h12345)|covered|[Lean](../mmu-proof.rtl2lean/evidence/dtlb_prefetch/reach/proofs/proof_goal_config0.lean) RTL2LeanProofs.p1_goal_config0_witness; certified_p1_goal_config0|
|CK-COVER-CONFIG|p2_goal_config1 (cover)|goal_config1: cover (t==5 && resp && cfg==1 && walk && miss && stage==0)|covered|[Lean](../mmu-proof.rtl2lean/evidence/dtlb_prefetch/reach/proofs/proof_goal_config1.lean) RTL2LeanProofs.p2_goal_config1_witness; certified_p2_goal_config1|
|CK-COVER-CONFIG|p3_goal_config2 (cover)|goal_config2: cover (t==5 && resp && cfg==2 && walk && miss && stage==1)|covered|[Lean](../mmu-proof.rtl2lean/evidence/dtlb_prefetch/reach/proofs/proof_goal_config2.lean) RTL2LeanProofs.p3_goal_config2_witness; certified_p3_goal_config2|
|CK-COVER-CONFIG|p4_goal_config3 (cover)|goal_config3: cover (t==5 && resp && cfg==3 && walk && miss && stage==2)|covered|[Lean](../mmu-proof.rtl2lean/evidence/dtlb_prefetch/reach/proofs/proof_goal_config3.lean) RTL2LeanProofs.p4_goal_config3_witness; certified_p4_goal_config3|
|CK-COVER-CONFIG|p5_goal_config4 (cover)|goal_config4: cover (t==5 && resp && cfg==4 && walk && miss && stage==3)|covered|[Lean](../mmu-proof.rtl2lean/evidence/dtlb_prefetch/reach/proofs/proof_goal_config4.lean) RTL2LeanProofs.p5_goal_config4_witness; certified_p5_goal_config4|
