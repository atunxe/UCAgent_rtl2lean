# pmp_checker · 断言与证明

[总览](README.md) · [整模结果](../mmu-proof.rtl2lean/reports/pmp_checker/module_result.json) · [锁定规格](../mmu-proof.rtl2lean/reports/pmp_checker/spec.md)

## 规格检查项

|检查项|类型|要求|审计结论|阻塞原因|
|---|---|---|---|---|
|[CK-API-INPUT](../mmu-proof.rtl2lean/reports/pmp_checker/spec.md#L356)|assume|采样时输入稳定且不含 X|environment|—|
|[CK-PMP-HIT](../mmu-proof.rtl2lean/reports/pmp_checker/spec.md#L357)|assert|逐条 PMP 命中与参考模型一致|counterexample|原文134行对10编码自相矛盾，140行全1掩码描述与掩码公式冲突，两例均回放复现。|
|[CK-PMA-HIT](../mmu-proof.rtl2lean/reports/pmp_checker/spec.md#L358)|assert|逐条 PMA 命中与参考模型一致|partial|—|
|[CK-PMP-VERDICT](../mmu-proof.rtl2lean/reports/pmp_checker/spec.md#L359)|assert|最低索引 PMP 权限与锁定旁路正确|partial|—|
|[CK-PMA-ATTR](../mmu-proof.rtl2lean/reports/pmp_checker/spec.md#L360)|assert|最低索引 PMA 属性与无命中默认正确|partial|—|
|[CK-CMD-CLASS](../mmu-proof.rtl2lean/reports/pmp_checker/spec.md#L361)|assert|命令类别译码与参考模型一致|partial|—|
|[CK-FAULT](../mmu-proof.rtl2lean/reports/pmp_checker/spec.md#L362)|assert|三类违例公式与极性正确|conflict|224行原子条件措辞与262行及CASE-ATOMIC需统一；按独立拒绝项验证。|
|[CK-MMIO](../mmu-proof.rtl2lean/reports/pmp_checker/spec.md#L363)|assert|MMIO 等于所选可缓存位取反|partial|—|
|[CK-ATOMIC](../mmu-proof.rtl2lean/reports/pmp_checker/spec.md#L364)|assert|原子许可与原子命令违例关系正确|partial|—|
|[CK-CLINT-WINDOW](../mmu-proof.rtl2lean/reports/pmp_checker/spec.md#L365)|cover|窗口内外与 debug 组合可达|partial|—|
|[CK-PRIORITY](../mmu-proof.rtl2lean/reports/pmp_checker/spec.md#L366)|cover|重叠命中组合可达|partial|—|
|[CK-COVER-BOUNDARY](../mmu-proof.rtl2lean/reports/pmp_checker/spec.md#L367)|cover|地址与编码边界可达|partial|—|
|[CK-STATELESS](../mmu-proof.rtl2lean/reports/pmp_checker/spec.md#L368)|assert|输出不依赖历史输入|partial|—|

## vectors · slice

[原生结果](../mmu-proof.rtl2lean/certificates/pmp_checker/vectors/result_proof.json) · [证书源码](../mmu-proof.rtl2lean/certificates/pmp_checker/vectors/Certificates.lean) · [模型入口](../mmu-proof.rtl2lean/model/pmp_checker/vectors/Model.lean) · [文件清单](../mmu-proof.rtl2lean/sources/filelists/pmp_checker/vectors.f) · [验证计划](../mmu-proof.rtl2lean/reports/pmp_checker/vectors/plan.md)

|检查项|性质与类型|断言或命题|结果|证明或见证|
|---|---|---|---|---|
|CK-PMP-HIT|p0_goal_strict0 (assert)|goal_strict0: assert (s!=0 \|\| cmd!=0 \|\| io_resp_ld)|counterexample|[Lean](../mmu-proof.rtl2lean/evidence/pmp_checker/vectors/proofs/proof_p0_goal_strict0.lean) RTL2LeanProofs.p0_goal_strict0_counterexample; certified_p0_goal_strict0|
|CK-PMP-HIT|p1_goal_strict1 (assert)|goal_strict1: assert (s!=1 \|\| cmd!=0 \|\| io_resp_ld)|counterexample|[Lean](../mmu-proof.rtl2lean/evidence/pmp_checker/vectors/proofs/proof_p1_goal_strict1.lean) RTL2LeanProofs.p1_goal_strict1_counterexample; certified_p1_goal_strict1|
|CK-CLINT-WINDOW|p2_goal_window2 (cover)|goal_window2: cover (s==2 && cmd==0 && response==5'd18)|covered|[Lean](../mmu-proof.rtl2lean/evidence/pmp_checker/vectors/proofs/proof_p2_goal_window2.lean) RTL2LeanProofs.p2_goal_window2_witness; certified_p2_goal_window2|
|CK-CLINT-WINDOW|p3_goal_window3 (cover)|goal_window3: cover (s==3 && cmd==0 && response==5'd1)|covered|[Lean](../mmu-proof.rtl2lean/evidence/pmp_checker/vectors/proofs/proof_p3_goal_window3.lean) RTL2LeanProofs.p3_goal_window3_witness; certified_p3_goal_window3|
|CK-CLINT-WINDOW|p4_goal_window4 (cover)|goal_window4: cover (s==4 && cmd==0 && response==5'd1)|covered|[Lean](../mmu-proof.rtl2lean/evidence/pmp_checker/vectors/proofs/proof_p4_goal_window4.lean) RTL2LeanProofs.p4_goal_window4_witness; certified_p4_goal_window4|
|CK-CLINT-WINDOW|p5_goal_window5 (cover)|goal_window5: cover (s==5 && cmd==0 && response==5'd1)|covered|[Lean](../mmu-proof.rtl2lean/evidence/pmp_checker/vectors/proofs/proof_p5_goal_window5.lean) RTL2LeanProofs.p5_goal_window5_witness; certified_p5_goal_window5|
|CK-PRIORITY|p6_goal_priority (cover)|goal_priority: cover (s==6 && cmd==7 && response==5'd1)|covered|[Lean](../mmu-proof.rtl2lean/evidence/pmp_checker/vectors/proofs/proof_p6_goal_priority.lean) RTL2LeanProofs.p6_goal_priority_witness; certified_p6_goal_priority|
|CK-COVER-BOUNDARY|p7_goal_edge7 (cover)|goal_edge7: cover (s==7 && response==5'd1)|covered|[Lean](../mmu-proof.rtl2lean/evidence/pmp_checker/vectors/proofs/proof_p7_goal_edge7.lean) RTL2LeanProofs.p7_goal_edge7_witness; certified_p7_goal_edge7|
|CK-COVER-BOUNDARY|p8_goal_edge8 (cover)|goal_edge8: cover (s==8 && response=={(cmd==0 \|\| cmd==4 \|\| cmd==7),(cmd==1 \|\| cmd==5),(cmd==2 \|\| cmd==6 \|\| cmd==7),2'b10})|covered|[Lean](../mmu-proof.rtl2lean/evidence/pmp_checker/vectors/proofs/proof_p8_goal_edge8.lean) RTL2LeanProofs.p8_goal_edge8_witness; certified_p8_goal_edge8|
|CK-COVER-BOUNDARY|p9_goal_edge9 (cover)|goal_edge9: cover (s==9 && response==5'd1)|covered|[Lean](../mmu-proof.rtl2lean/evidence/pmp_checker/vectors/proofs/proof_p9_goal_edge9.lean) RTL2LeanProofs.p9_goal_edge9_witness; certified_p9_goal_edge9|
|CK-COVER-BOUNDARY|p10_goal_edge10 (cover)|goal_edge10: cover (s==10 && response==5'd1)|covered|[Lean](../mmu-proof.rtl2lean/evidence/pmp_checker/vectors/proofs/proof_p10_goal_edge10.lean) RTL2LeanProofs.p10_goal_edge10_witness; certified_p10_goal_edge10|
|CK-COVER-BOUNDARY|p11_goal_edge11 (cover)|goal_edge11: cover (s==11 && response=={(cmd==0 \|\| cmd==4 \|\| cmd==7),(cmd==1 \|\| cmd==5),(cmd==2 \|\| cmd==6 \|\| cmd==7),2'b10})|covered|[Lean](../mmu-proof.rtl2lean/evidence/pmp_checker/vectors/proofs/proof_p11_goal_edge11.lean) RTL2LeanProofs.p11_goal_edge11_witness; certified_p11_goal_edge11|

## permissions · slice

[原生结果](../mmu-proof.rtl2lean/certificates/pmp_checker/permissions/result_proof.json) · [模型入口](../mmu-proof.rtl2lean/model/pmp_checker/permissions/Model.lean) · [文件清单](../mmu-proof.rtl2lean/sources/filelists/pmp_checker/permissions.f) · [验证计划](../mmu-proof.rtl2lean/reports/pmp_checker/permissions/plan.md)

|检查项|性质与类型|断言或命题|结果|证明或见证|
|---|---|---|---|---|
|CK-FAULT|p0_goal_fault0 (assert)|goal_fault0: assert (io_resp_ld == ((u[2:0]==0 \|\| u[2:0]==4 \|\| u[2:0]==7) && !(((u[14] && (u[6] \|\| (u[4] && !u[5]))) \|\| (!u[14] && (u[15] \|\| u[4]))) && ((u[16] && u[9]) \|\| (!u[16] && u[17])) && (u[2:0]!=4 \|\| ((u[16] && u[12]) \|\| (!u[16] && u[17]))))))|proven|[Lean](../mmu-proof.rtl2lean/evidence/pmp_checker/permissions/proofs/proof_p0_goal_fault0.lean) RTL2LeanProofs.p0_goal_fault0|
|CK-FAULT|p1_goal_fault1 (assert)|goal_fault1: assert (io_resp_st == ((u[2:0]==1 \|\| u[2:0]==5) && !(((u[14] && (u[7] \|\| (u[4] && !u[5]))) \|\| (!u[14] && (u[15] \|\| u[4]))) && ((u[16] && u[10]) \|\| (!u[16] && u[17])) && (u[2:0]!=5 \|\| ((u[16] && u[12]) \|\| (!u[16] && u[17]))))))|proven|[Lean](../mmu-proof.rtl2lean/evidence/pmp_checker/permissions/proofs/proof_p1_goal_fault1.lean) RTL2LeanProofs.p1_goal_fault1|
|CK-FAULT|p2_goal_fault2 (assert)|goal_fault2: assert (io_resp_instr == ((u[2:0]==2 \|\| u[2:0]==6 \|\| u[2:0]==7) && !(((u[14] && (u[8] \|\| (u[4] && !u[5]))) \|\| (!u[14] && (u[15] \|\| u[4]))) && ((u[16] && u[11]) \|\| (!u[16] && u[17])))))|proven|[Lean](../mmu-proof.rtl2lean/evidence/pmp_checker/permissions/proofs/proof_p2_goal_fault2.lean) RTL2LeanProofs.p2_goal_fault2|
|CK-CMD-CLASS|p3_goal_class0 (assert)|goal_class0: assert ((u[17:16]!=0 \|\| io_resp_ld==(u[2:0]==0 \|\| u[2:0]==4 \|\| u[2:0]==7)) && (!io_resp_ld \|\| (u[2:0]==0 \|\| u[2:0]==4 \|\| u[2:0]==7)))|proven|[Lean](../mmu-proof.rtl2lean/evidence/pmp_checker/permissions/proofs/proof_p3_goal_class0.lean) RTL2LeanProofs.p3_goal_class0|
|CK-CMD-CLASS|p4_goal_class1 (assert)|goal_class1: assert ((u[17:16]!=0 \|\| io_resp_st==(u[2:0]==1 \|\| u[2:0]==5)) && (!io_resp_st \|\| (u[2:0]==1 \|\| u[2:0]==5)))|proven|[Lean](../mmu-proof.rtl2lean/evidence/pmp_checker/permissions/proofs/proof_p4_goal_class1.lean) RTL2LeanProofs.p4_goal_class1|
|CK-CMD-CLASS|p5_goal_class2 (assert)|goal_class2: assert ((u[17:16]!=0 \|\| io_resp_instr==(u[2:0]==2 \|\| u[2:0]==6 \|\| u[2:0]==7)) && (!io_resp_instr \|\| (u[2:0]==2 \|\| u[2:0]==6 \|\| u[2:0]==7)))|proven|[Lean](../mmu-proof.rtl2lean/evidence/pmp_checker/permissions/proofs/proof_p5_goal_class2.lean) RTL2LeanProofs.p5_goal_class2|
|CK-PMP-VERDICT|p6_goal_pmp0 (assert)|goal_pmp0: assert (u[2:0]!=0 \|\| !((u[16] && u[9]) \|\| (!u[16] && u[17])) \|\| io_resp_ld==!((u[14] && (u[6] \|\| (u[4] && !u[5]))) \|\| (!u[14] && (u[15] \|\| u[4]))))|proven|[Lean](../mmu-proof.rtl2lean/evidence/pmp_checker/permissions/proofs/proof_p6_goal_pmp0.lean) RTL2LeanProofs.p6_goal_pmp0|
|CK-PMP-VERDICT|p7_goal_pmp1 (assert)|goal_pmp1: assert (u[2:0]!=1 \|\| !((u[16] && u[10]) \|\| (!u[16] && u[17])) \|\| io_resp_st==!((u[14] && (u[7] \|\| (u[4] && !u[5]))) \|\| (!u[14] && (u[15] \|\| u[4]))))|proven|[Lean](../mmu-proof.rtl2lean/evidence/pmp_checker/permissions/proofs/proof_p7_goal_pmp1.lean) RTL2LeanProofs.p7_goal_pmp1|
|CK-PMP-VERDICT|p8_goal_pmp2 (assert)|goal_pmp2: assert (u[2:0]!=2 \|\| !((u[16] && u[11]) \|\| (!u[16] && u[17])) \|\| io_resp_instr==!((u[14] && (u[8] \|\| (u[4] && !u[5]))) \|\| (!u[14] && (u[15] \|\| u[4]))))|proven|[Lean](../mmu-proof.rtl2lean/evidence/pmp_checker/permissions/proofs/proof_p8_goal_pmp2.lean) RTL2LeanProofs.p8_goal_pmp2|
|CK-PMA-ATTR|p9_goal_pma0 (assert)|goal_pma0: assert (u[2:0]!=0 \|\| !((u[14] && (u[6] \|\| (u[4] && !u[5]))) \|\| (!u[14] && (u[15] \|\| u[4]))) \|\| io_resp_ld==!((u[16] && u[9]) \|\| (!u[16] && u[17])))|proven|[Lean](../mmu-proof.rtl2lean/evidence/pmp_checker/permissions/proofs/proof_p9_goal_pma0.lean) RTL2LeanProofs.p9_goal_pma0|
|CK-PMA-ATTR|p10_goal_pma1 (assert)|goal_pma1: assert (u[2:0]!=1 \|\| !((u[14] && (u[7] \|\| (u[4] && !u[5]))) \|\| (!u[14] && (u[15] \|\| u[4]))) \|\| io_resp_st==!((u[16] && u[10]) \|\| (!u[16] && u[17])))|proven|[Lean](../mmu-proof.rtl2lean/evidence/pmp_checker/permissions/proofs/proof_p10_goal_pma1.lean) RTL2LeanProofs.p10_goal_pma1|
|CK-PMA-ATTR|p11_goal_pma2 (assert)|goal_pma2: assert (u[2:0]!=2 \|\| !((u[14] && (u[8] \|\| (u[4] && !u[5]))) \|\| (!u[14] && (u[15] \|\| u[4]))) \|\| io_resp_instr==!((u[16] && u[11]) \|\| (!u[16] && u[17])))|proven|[Lean](../mmu-proof.rtl2lean/evidence/pmp_checker/permissions/proofs/proof_p11_goal_pma2.lean) RTL2LeanProofs.p11_goal_pma2|
|CK-MMIO|p12_goal_cache (assert)|goal_cache: assert (io_resp_mmio==!((u[16] && u[13]) \|\| (!u[16] && u[17])))|proven|[Lean](../mmu-proof.rtl2lean/evidence/pmp_checker/permissions/proofs/proof_p12_goal_cache.lean) RTL2LeanProofs.p12_goal_cache|
|CK-ATOMIC|p13_goal_atom (assert)|goal_atom: assert (io_resp_atomic==((u[16] && u[12]) \|\| (!u[16] && u[17])) && (io_resp_atomic \|\| ((u[2:0]!=4 \|\| io_resp_ld) && (u[2:0]!=5 \|\| io_resp_st))))|proven|[Lean](../mmu-proof.rtl2lean/evidence/pmp_checker/permissions/proofs/proof_p13_goal_atom.lean) RTL2LeanProofs.p13_goal_atom|
|CK-PMA-HIT|p14_goal_match (assert)|goal_match: assert (!u[13] \|\| !u[12] \|\| (io_resp_atomic && !io_resp_mmio)==(\|u[17:16]))|proven|[Lean](../mmu-proof.rtl2lean/evidence/pmp_checker/permissions/proofs/proof_p14_goal_match.lean) RTL2LeanProofs.p14_goal_match|

## indexed · slice

[原生结果](../mmu-proof.rtl2lean/certificates/pmp_checker/indexed/result_proof.json) · [模型入口](../mmu-proof.rtl2lean/model/pmp_checker/indexed/Model.lean) · [文件清单](../mmu-proof.rtl2lean/sources/filelists/pmp_checker/indexed.f) · [验证计划](../mmu-proof.rtl2lean/reports/pmp_checker/indexed/plan.md)

|检查项|性质与类型|断言或命题|结果|证明或见证|
|---|---|---|---|---|
|CK-PMP-HIT|p0_goal_pmpindex (assert)|goal_pmpindex: assert (u[9]!=0 \|\| response=={(!((u[7:5]==1 \|\| (u[7:5]==3 && u[4:0]==0) \|\| u[7:5]==4 \|\| (u[7:5]==6 && u[8]) \|\| u[7:5]==7) && (u[7:5]!=6 \|\| u[8])) && (u[12:10]==0 \|\| u[12:10]==4 \|\| u[12:10]==7)),(!((u[7:5]==1 \|\| (u[7:5]==3 && u[4:0]==0) \|\| u[7:5]==4 \|\| (u[7:5]==6 && u[8]) \|\| u[7:5]==7) && (u[7:5]!=6 \|\| u[8])) && (u[12:10]==1 \|\| u[12:10]==5)),(!((u[7:5]==1 \|\| (u[7:5]==3 && u[4:0]==0) \|\| u[7:5]==4 \|\| (u[7:5]==6 && u[8]) \|\| u[7:5]==7) && (u[7:5]!=6 \|\| u[8])) && (u[12:10]==2 \|\| u[12:10]==6 \|\| u[12:10]==7)),!(u[9] ? (u[7:5]==1 \|\| (u[7:5]==3 && u[4:0]==0) \|\| u[7:5]==4 \|\| (u[7:5]==6 && u[8]) \|\| u[7:5]==7) : (u[7:5]!=6 \|\| u[8])),(u[9] ? (u[7:5]==1 \|\| (u[7:5]==3 && u[4:0]==0) \|\| u[7:5]==4 \|\| (u[7:5]==6 && u[8]) \|\| u[7:5]==7) : (u[7:5]!=6 \|\| u[8]))})|proven|[Lean](../mmu-proof.rtl2lean/evidence/pmp_checker/indexed/proofs/proof_p0_goal_pmpindex.lean) RTL2LeanProofs.p0_goal_pmpindex|
|CK-PMA-HIT|p1_goal_pmaindex (assert)|goal_pmaindex: assert (u[9]!=1 \|\| response=={(!((u[7:5]==1 \|\| (u[7:5]==3 && u[4:0]==0) \|\| u[7:5]==4 \|\| (u[7:5]==6 && u[8]) \|\| u[7:5]==7) && (u[7:5]!=6 \|\| u[8])) && (u[12:10]==0 \|\| u[12:10]==4 \|\| u[12:10]==7)),(!((u[7:5]==1 \|\| (u[7:5]==3 && u[4:0]==0) \|\| u[7:5]==4 \|\| (u[7:5]==6 && u[8]) \|\| u[7:5]==7) && (u[7:5]!=6 \|\| u[8])) && (u[12:10]==1 \|\| u[12:10]==5)),(!((u[7:5]==1 \|\| (u[7:5]==3 && u[4:0]==0) \|\| u[7:5]==4 \|\| (u[7:5]==6 && u[8]) \|\| u[7:5]==7) && (u[7:5]!=6 \|\| u[8])) && (u[12:10]==2 \|\| u[12:10]==6 \|\| u[12:10]==7)),!(u[9] ? (u[7:5]==1 \|\| (u[7:5]==3 && u[4:0]==0) \|\| u[7:5]==4 \|\| (u[7:5]==6 && u[8]) \|\| u[7:5]==7) : (u[7:5]!=6 \|\| u[8])),(u[9] ? (u[7:5]==1 \|\| (u[7:5]==3 && u[4:0]==0) \|\| u[7:5]==4 \|\| (u[7:5]==6 && u[8]) \|\| u[7:5]==7) : (u[7:5]!=6 \|\| u[8]))})|proven|[Lean](../mmu-proof.rtl2lean/evidence/pmp_checker/indexed/proofs/proof_p1_goal_pmaindex.lean) RTL2LeanProofs.p1_goal_pmaindex|

## packed · slice

[原生结果](../mmu-proof.rtl2lean/certificates/pmp_checker/packed/result_proof.json) · [模型入口](../mmu-proof.rtl2lean/model/pmp_checker/packed/Model.lean) · [文件清单](../mmu-proof.rtl2lean/sources/filelists/pmp_checker/packed.f) · [验证计划](../mmu-proof.rtl2lean/reports/pmp_checker/packed/plan.md)

|检查项|性质与类型|断言或命题|结果|证明或见证|
|---|---|---|---|---|
|CK-STATELESS|lean_goal_history (custom)|∀ (a b : Model.State) (i : Model.Inputs), (Model.step a i).snd.outputs = (Model.step b i).snd.outputs|proven|[Lean](../mmu-proof.rtl2lean/evidence/pmp_checker/packed/proofs/proof_lean_goal_history.lean) RTL2LeanProofs.lean_goal_history|
