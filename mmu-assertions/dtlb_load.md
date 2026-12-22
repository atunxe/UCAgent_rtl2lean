# dtlb_load · 断言与证明

[总览](README.md) · [整模结果](../mmu-proof.rtl2lean/reports/dtlb_load/module_result.json) · [锁定规格](../mmu-proof.rtl2lean/reports/dtlb_load/spec.md)

## 规格检查项

|检查项|类型|要求|审计结论|阻塞原因|
|---|---|---|---|---|
|[CK-API-INPUT](../mmu-proof.rtl2lean/reports/dtlb_load/spec.md#L405)|assume|复位后 2 拍稳定配置；valid 无 ready；PTW 单次响应|environment|—|
|[CK-EVENT-HIT](../mmu-proof.rtl2lean/reports/dtlb_load/spec.md#L406)|assert|命中请求下一拍 valid 且 paddr 与参考一致|conflict|控制锥仅含 valid，未证所有地址|
|[CK-EVENT-MISS](../mmu-proof.rtl2lean/reports/dtlb_load/spec.md#L407)|assert|miss 当拍恰发一个 PTW 请求，响应后闭环|missing|—|
|[CK-GPA-WAIT](../mmu-proof.rtl2lean/reports/dtlb_load/spec.md#L408)|assert|至多一个 GPA 事务；异 VPN 时 replay 且不发请求|conflict|load/replay.log t426、428 在返回前相同 VPN/S2 两次发 getGpa；需确认下游合并责任|
|[CK-EXCP](../mmu-proof.rtl2lean/reports/dtlb_load/spec.md#L409)|assert|异常集合等于参考且 af>gpf>pf|conflict|规格 L202 与 L409 对 PF/GPF 顺序不一致，权限切片仿真双故障输出 PF，未证完整参考集合|
|[CK-BYPASS](../mmu-proof.rtl2lean/reports/dtlb_load/spec.md#L410)|assert|旁路命中结果与回填后查找一致|missing|—|
|[CK-REFILL](../mmu-proof.rtl2lean/reports/dtlb_load/spec.md#L411)|assert|写使能条件与 victim 等于参考；同拍屏蔽|missing|—|
|[CK-FLUSH](../mmu-proof.rtl2lean/reports/dtlb_load/spec.md#L412)|assert|失效集合等于参考且同拍不写|missing|—|
|[CK-RESET](../mmu-proof.rtl2lean/reports/dtlb_load/spec.md#L413)|assert|复位清除有效状态；释放后 2 拍恢复|conflict|控制锥不含 48 项有效位与配置恢复|
|[CK-COVER-BOUNDARY](../mmu-proof.rtl2lean/reports/dtlb_load/spec.md#L414)|cover|满项/4 口同拍/victim 边界可达|missing|—|
|[CK-COVER-GPA](../mmu-proof.rtl2lean/reports/dtlb_load/spec.md#L415)|cover|GPA 去重与 replay 可达|conflict|异 VPN replay 已仿真，同 VPN 未观察到接口去重|

## load · cone

[原生结果](../mmu-proof.rtl2lean/certificates/dtlb_load/load/result_proof.json) · [模型入口](../mmu-proof.rtl2lean/model/dtlb_load/load/Model.lean) · [文件清单](../mmu-proof.rtl2lean/sources/filelists/dtlb_load/load.f) · [验证计划](../mmu-proof.rtl2lean/reports/dtlb_load/load/plan.md)

|检查项|性质与类型|断言或命题|结果|证明或见证|
|---|---|---|---|---|
|CK-EVENT-HIT|p0_goal_slots (assert)|goal_slots: assert (!sampled \|\| reset \|\| resp == accepted)|proven|[Lean](../mmu-proof.rtl2lean/evidence/dtlb_load/load/proofs/p0_goal_slots.lean) RTL2LeanProofs.p0_goal_slots|
|CK-RESET|p1_goal_reset (assert)|goal_reset: assert (!reset \|\| !resp)|proven|[Lean](../mmu-proof.rtl2lean/evidence/dtlb_load/load/proofs/p1_goal_reset.lean) RTL2LeanProofs.p1_goal_reset|

## access · slice

[原生结果](../mmu-proof.rtl2lean/certificates/dtlb_load/access/result_proof.json) · [模型入口](../mmu-proof.rtl2lean/model/dtlb_load/access/Model.lean) · [文件清单](../mmu-proof.rtl2lean/sources/filelists/dtlb_load/access.f) · [验证计划](../mmu-proof.rtl2lean/reports/dtlb_load/access/plan.md)

|检查项|性质与类型|断言或命题|结果|证明或见证|
|---|---|---|---|---|
|CK-EXCP|p0_goal_exclusive (assert)|goal_exclusive: assert (!(af && (pf \|\| gpf)) && !(pf && gpf))|proven|[Lean](../mmu-proof.rtl2lean/evidence/dtlb_load/access/proofs/p0_goal_exclusive.lean) RTL2LeanProofs.p0_goal_exclusive|
|CK-EXCP|p1_goal_bare (assert)|goal_bare: assert (io_in_info_translateEnable \|\| !(af \|\| pf \|\| gpf))|proven|[Lean](../mmu-proof.rtl2lean/evidence/dtlb_load/access/proofs/p1_goal_bare.lean) RTL2LeanProofs.p1_goal_bare|
