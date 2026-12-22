# hptw · 断言与证明

[总览](README.md) · [整模结果](../mmu-proof.rtl2lean/reports/hptw/module_result.json) · [锁定规格](../mmu-proof.rtl2lean/reports/hptw/spec.md)

## 规格检查项

|检查项|类型|要求|审计结论|阻塞原因|
|---|---|---|---|---|
|[CK-API-INPUT](../mmu-proof.rtl2lean/reports/hptw/spec.md#L393)|assume|请求、PMP、内存、位图和 way_info 在采样拍稳定；响应最终返回|conflict|输入稳定、响应唯一与最终返回未获系统级保证；未作为假设施加。|
|[CK-ACCEPT](../mmu-proof.rtl2lean/reports/hptw/spec.md#L394)|assert|接受后下一拍 `req.ready=0`，响应 tag/id/level 对应本请求|conflict|仅定向事务与同拍身份关系；接受与 flush 同拍时下一拍仍 ready，严格表述需裁定。|
|[CK-WALK-ADDR](../mmu-proof.rtl2lean/reports/hptw/spec.md#L395)|assert|PTE 地址、层级、命中提示和页错误与参考模型一致|conflict|尚无全 PTE 参考等价证明；中间级 PMP 跨拍错址。|
|[CK-MEM-HS](../mmu-proof.rtl2lean/reports/hptw/spec.md#L396)|assert|`mem.req.valid` 在 ready 前保持，地址稳定，mask 抑制，响应只消费一次|counterexample|背压期间升 mask 撤销 valid；单次消费未全证。|
|[CK-PMP-FAULT](../mmu-proof.rtl2lean/reports/hptw/spec.md#L397)|assert|PMP 拒绝拍不发出内存请求，最终 GAF 且 GPF=0|counterexample|中间层授权地址 0x2008，实读 0x2010；直接拒绝仅定向检查。|
|[CK-BITMAP](../mmu-proof.rtl2lean/reports/hptw/spec.md#L398)|assert|位图请求字段正确，`cf` 在位图使能时产生 GAF|conflict|未对所有载荷、背压时长、way 和异常优先级证明。|
|[CK-JMP](../mmu-proof.rtl2lean/reports/hptw/spec.md#L399)|assert|缓存 PTE 路径无内存请求，选择/层级正确|conflict|拒绝后复位首笔旁路可继承 GAF，所有缓存编码未全证。|
|[CK-RESP](../mmu-proof.rtl2lean/reports/hptw/spec.md#L400)|assert|响应在消费前保持，GAF/GPF 互斥，GAF 清零 PPN/PBMT/权限|conflict|未对任意等待、取消及全部响应字段证明。|
|[CK-FLUSH](../mmu-proof.rtl2lean/reports/hptw/spec.md#L401)|assert|flush 后下一拍可接受，旧事务无后续请求或响应|conflict|未证明所有延迟旧返回与新请求交错。|
|[CK-RESET](../mmu-proof.rtl2lean/reports/hptw/spec.md#L402)|assert|reset 期间/释放后 `req.ready=1`、`resp.valid=0`|conflict|accessFault 无异步复位；首笔旁路继承错误已命中，任意初态未全证。|
|[CK-COVER-BOUNDARY](../mmu-proof.rtl2lean/reports/hptw/spec.md#L403)|cover|层级 3/0、超级页、mask、背压、响应等待可达|conflict|等待已命中，严格保持失败，边界验收未闭合。|
|[CK-COVER-CONFIG](../mmu-proof.rtl2lean/reports/hptw/spec.md#L404)|cover|mode9、l3Hit、BME/CMODE、mPBMTE、fromSP 分箱可达|conflict|64 组合定向样例，尚未核对全部配置对应的结果编码。|
|[CK-COVER-RECOVERY](../mmu-proof.rtl2lean/reports/hptw/spec.md#L405)|cover|flush 各阶段、reset、PMP/位图失败恢复可达|conflict|首笔旁路继承错误，恢复分箱尚未全部通过。|

## original · full

[原生结果](../mmu-proof.rtl2lean/certificates/hptw/original/result_proof.json) · [模型入口](../mmu-proof.rtl2lean/model/hptw/original/Model.lean) · [文件清单](../mmu-proof.rtl2lean/sources/filelists/hptw/original.f) · [验证计划](../mmu-proof.rtl2lean/reports/hptw/original/plan.md)

|检查项|性质与类型|断言或命题|结果|证明或见证|
|---|---|---|---|---|
|CK-ACCEPT|lean_goal_accept (custom)|Cases.accept = true|proven|[Lean](../mmu-proof.rtl2lean/evidence/hptw/original/proofs/proof_accept.lean) RTL2LeanProofs.lean_goal_accept|
|CK-WALK-ADDR|lean_goal_walk (custom)|Cases.walk = true|proven|[Lean](../mmu-proof.rtl2lean/evidence/hptw/original/proofs/proof_walk.lean) RTL2LeanProofs.lean_goal_walk|
|CK-MEM-HS|lean_goal_mask (custom)|Cases.memCheck = true|proven|[Lean](../mmu-proof.rtl2lean/evidence/hptw/original/proofs/proof_mask.lean) RTL2LeanProofs.lean_goal_mask|
|CK-PMP-FAULT|lean_goal_deny (custom)|Cases.denied = true|proven|[Lean](../mmu-proof.rtl2lean/evidence/hptw/original/proofs/proof_deny.lean) RTL2LeanProofs.lean_goal_deny|
|CK-BITMAP|lean_goal_bitmap (custom)|Cases.bitmap = true|proven|[Lean](../mmu-proof.rtl2lean/evidence/hptw/original/proofs/proof_bitmap.lean) RTL2LeanProofs.lean_goal_bitmap|
|CK-JMP|lean_goal_jump (custom)|Cases.jump = true|proven|[Lean](../mmu-proof.rtl2lean/evidence/hptw/original/proofs/proof_jump.lean) RTL2LeanProofs.lean_goal_jump|
|CK-RESP|lean_goal_response (custom)|Cases.resp = true|proven|[Lean](../mmu-proof.rtl2lean/evidence/hptw/original/proofs/proof_response.lean) RTL2LeanProofs.lean_goal_response|
|CK-FLUSH|lean_goal_flush (custom)|Cases.flushes = true|proven|[Lean](../mmu-proof.rtl2lean/evidence/hptw/original/proofs/proof_flush.lean) RTL2LeanProofs.lean_goal_flush|
|CK-RESET|lean_goal_reset (custom)|Cases.resets = true|proven|[Lean](../mmu-proof.rtl2lean/evidence/hptw/original/proofs/proof_reset.lean) RTL2LeanProofs.lean_goal_reset|
|CK-COVER-BOUNDARY|lean_goal_boundary (custom)|(Cases.walk && Cases.memCheck && Cases.bitmap && Cases.resp) = true|proven|[Lean](../mmu-proof.rtl2lean/evidence/hptw/original/proofs/proof_boundary.lean) RTL2LeanProofs.lean_goal_boundary|
|CK-COVER-CONFIG|lean_goal_config (custom)|Cases.config = true|proven|[Lean](../mmu-proof.rtl2lean/evidence/hptw/original/proofs/proof_config.lean) RTL2LeanProofs.lean_goal_config|
|CK-COVER-RECOVERY|lean_goal_recovery (custom)|(Cases.resets && Cases.denied && Cases.bitmap && Cases.flushes) = true|proven|[Lean](../mmu-proof.rtl2lean/evidence/hptw/original/proofs/proof_recovery.lean) RTL2LeanProofs.lean_goal_recovery|
|CK-WALK-ADDR|lean_goal_bus (custom)|∀ (s : Model.State) (i : Model.Inputs),   (Model.step s i).snd.outputs.io_pmp_req_bits_addr = (Model.step s i).snd.outputs.io_mem_req_bits_addr|proven|[Lean](../mmu-proof.rtl2lean/evidence/hptw/original/proofs/proof_bus.lean) RTL2LeanProofs.lean_goal_bus|
|CK-ACCEPT|lean_goal_identity (custom)|∀ (s : Model.State) (i : Model.Inputs),   (Model.step s i).snd.outputs.io_resp_bits_resp_entry_tag = (Model.step s i).snd.outputs.io_refill_req_info_vpn|proven|[Lean](../mmu-proof.rtl2lean/evidence/hptw/original/proofs/proof_identity.lean) RTL2LeanProofs.lean_goal_identity|
|CK-BITMAP|lean_goal_vpn (custom)|∀ (s : Model.State) (i : Model.Inputs),   (Model.step s i).snd.outputs.io_bitmap_req_bits_vpn = (Model.step s i).snd.outputs.io_resp_bits_resp_entry_tag|proven|[Lean](../mmu-proof.rtl2lean/evidence/hptw/original/proofs/proof_vpn.lean) RTL2LeanProofs.lean_goal_vpn|

## stall · slice

[原生结果](../mmu-proof.rtl2lean/certificates/hptw/stall/result_proof.json) · [证书源码](../mmu-proof.rtl2lean/certificates/hptw/stall/Certificates.lean) · [模型入口](../mmu-proof.rtl2lean/model/hptw/stall/Model.lean) · [文件清单](../mmu-proof.rtl2lean/sources/filelists/hptw/stall.f) · [验证计划](../mmu-proof.rtl2lean/reports/hptw/stall/plan.md)

|检查项|性质与类型|断言或命题|结果|证明或见证|
|---|---|---|---|---|
|CK-MEM-HS|p0_goal_hold (assert)|goal_hold: assert(io_mem_req_valid && io_mem_req_bits_addr==prev_addr)|counterexample|[Lean](../mmu-proof.rtl2lean/evidence/hptw/stall/proofs/aligned_hold.lean) RTL2LeanProofs.p0_goal_hold_counterexample; certified_p0_goal_hold|
|CK-COVER-BOUNDARY|p1_goal_retry (cover)|goal_retry: cover(!reset && withdrawn && io_mem_req_valid && io_mem_req_ready)|covered|[Lean](../mmu-proof.rtl2lean/evidence/hptw/stall/proofs/aligned_retry.lean) RTL2LeanProofs.p1_goal_retry_witness; certified_p1_goal_retry|

## timing · slice

[原生结果](../mmu-proof.rtl2lean/certificates/hptw/timing/result_proof.json) · [证书源码](../mmu-proof.rtl2lean/certificates/hptw/timing/Certificates.lean) · [模型入口](../mmu-proof.rtl2lean/model/hptw/timing/Model.lean) · [文件清单](../mmu-proof.rtl2lean/sources/filelists/hptw/timing.f) · [验证计划](../mmu-proof.rtl2lean/reports/hptw/timing/plan.md)

|检查项|性质与类型|断言或命题|结果|证明或见证|
|---|---|---|---|---|
|CK-PMP-FAULT|p0_goal_pmp_address (assert)|goal_pmp_address: assert(io_mem_req_bits_addr == sampled)|counterexample|[Lean](../mmu-proof.rtl2lean/evidence/hptw/timing/proofs/proof_pmp_address.lean) RTL2LeanProofs.p0_goal_pmp_address_counterexample; certified_p0_goal_pmp_address|
|CK-COVER-RECOVERY|p1_goal_inherit (cover)|goal_inherit: cover(!reset && waiting && io_resp_valid && io_resp_bits_resp_gaf && !io_bitmap_resp_valid)|covered|[Lean](../mmu-proof.rtl2lean/evidence/hptw/timing/proofs/proof_inherit.lean) RTL2LeanProofs.p1_goal_inherit_witness; certified_p1_goal_inherit|
|CK-COVER-RECOVERY|p2_goal_overlap (cover)|goal_overlap: cover(!reset && simultaneous && io_req_ready && !io_mem_req_valid && !io_resp_valid && !io_bitmap_req_valid)|covered|[Lean](../mmu-proof.rtl2lean/evidence/hptw/timing/proofs/proof_overlap.lean) RTL2LeanProofs.p2_goal_overlap_witness; certified_p2_goal_overlap|
