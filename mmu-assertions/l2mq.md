# l2mq · 断言与证明

[总览](README.md) · [整模结果](../mmu-proof.rtl2lean/reports/l2mq/module_result.json) · [锁定规格](../mmu-proof.rtl2lean/reports/l2mq/spec.md)

## 规格检查项

|检查项|类型|要求|审计结论|阻塞原因|
|---|---|---|---|---|
|[CK-API-INPUT](../mmu-proof.rtl2lean/reports/l2mq/spec.md#L279)|assume|valid 未 ready 时载荷保持|environment|—|
|[CK-ENQ-STORE](../mmu-proof.rtl2lean/reports/l2mq/spec.md#L280)|assert|接受项按序进入且不丢失|conflict|控制锥已检查占用；任意历史实际写入与只消费一次仍待证。|
|[CK-FIFO-ORDER](../mmu-proof.rtl2lean/reports/l2mq/spec.md#L281)|assert|出口顺序等于入队顺序|conflict|混合流为定向对照；任意历史队列精化未证明。|
|[CK-EGRESS-PAYLOAD](../mmu-proof.rtl2lean/reports/l2mq/spec.md#L282)|assert|出口字段等于该次入队载荷，固定 0 字段保持 0|conflict|原顶层未定义位独立性检查失败；切片仅定向检查，任意历史待证。|
|[CK-BOUNDARY](../mmu-proof.rtl2lean/reports/l2mq/spec.md#L283)|cover|满/空/同拍/回绕可达|partial|—|
|[CK-FLUSH](../mmu-proof.rtl2lean/reports/l2mq/spec.md#L284)|assert|刷新后无旧项可被消费|conflict|当拍握手可发生，保留效果被取消；系统容忍性及任意历史无旧数据待核。|
|[CK-RESET](../mmu-proof.rtl2lean/reports/l2mq/spec.md#L285)|assert|复位后为空且可接受|conflict|已核对控制清空，首项数据为定向检查。|

## boundary · cone

[原生结果](../mmu-proof.rtl2lean/certificates/l2mq/boundary/result_proof.json) · [证书源码](../mmu-proof.rtl2lean/certificates/l2mq/boundary/Certificates.lean) · [模型入口](../mmu-proof.rtl2lean/model/l2mq/boundary/Model.lean) · [文件清单](../mmu-proof.rtl2lean/sources/filelists/l2mq/boundary.f) · [验证计划](../mmu-proof.rtl2lean/reports/l2mq/boundary/plan.md)

|检查项|性质与类型|断言或命题|结果|证明或见证|
|---|---|---|---|---|
|CK-API-INPUT|p0_env_stable (assume)|env_stable: assume (!stalled \|\| reset \|\| !push \|\| payload==prev_data)|assumption|constrains admissible input prefixes|
|CK-BOUNDARY|p1_goal_roundtrip (cover)|goal_roundtrip: cover (!reset && !flush && phase==84 && ready && !valid)|covered|[Lean](../mmu-proof.rtl2lean/evidence/l2mq/boundary/proofs/proof_roundtrip.lean) RTL2LeanProofs.p1_goal_roundtrip_witness; certified_p1_goal_roundtrip|

## positions · cone

[原生结果](../mmu-proof.rtl2lean/certificates/l2mq/positions/result_proof.json) · [模型入口](../mmu-proof.rtl2lean/model/l2mq/positions/Model.lean) · [文件清单](../mmu-proof.rtl2lean/sources/filelists/l2mq/positions.f) · [验证计划](../mmu-proof.rtl2lean/reports/l2mq/positions/plan.md)

|检查项|性质与类型|断言或命题|结果|证明或见证|
|---|---|---|---|---|
|CK-ENQ-STORE|lean_goal_store (custom)|∀ (s : Model.State) (c : BitVec 8) (p : BitVec 43), Ring.store s c p = true|proven|[Lean](../mmu-proof.rtl2lean/evidence/l2mq/positions/proofs/proof_store.lean) RTL2LeanProofs.lean_goal_store|
|CK-FIFO-ORDER|lean_goal_order (custom)|∀ (s : Model.State) (c : BitVec 8) (p : BitVec 43), Ring.order s c p = true|proven|[Lean](../mmu-proof.rtl2lean/evidence/l2mq/positions/proofs/proof_order.lean) RTL2LeanProofs.lean_goal_order|
|CK-FLUSH|lean_goal_clear (custom)|∀ (s : Model.State) (c : BitVec 8) (p : BitVec 43), Ring.clear s c p = true|proven|[Lean](../mmu-proof.rtl2lean/evidence/l2mq/positions/proofs/proof_clear.lean) RTL2LeanProofs.lean_goal_clear|
|CK-RESET|lean_goal_reset (custom)|∀ (s : Model.State) (c : BitVec 8) (p : BitVec 43), Ring.reset s c p = true|proven|[Lean](../mmu-proof.rtl2lean/evidence/l2mq/positions/proofs/proof_reset.lean) RTL2LeanProofs.lean_goal_reset|

## data · slice

[原生结果](../mmu-proof.rtl2lean/certificates/l2mq/data/result_proof.json) · [模型入口](../mmu-proof.rtl2lean/model/l2mq/data/Model.lean) · [文件清单](../mmu-proof.rtl2lean/sources/filelists/l2mq/data.f) · [验证计划](../mmu-proof.rtl2lean/reports/l2mq/data/plan.md)

|检查项|性质与类型|断言或命题|结果|证明或见证|
|---|---|---|---|---|
|CK-EGRESS-PAYLOAD|lean_goal_corners (custom)|Score.run Score.corners = true|proven|[Lean](../mmu-proof.rtl2lean/evidence/l2mq/data/proofs/proof_corners.lean) RTL2LeanProofs.lean_goal_corners|
|CK-ENQ-STORE|lean_goal_fills (custom)|((List.range 40).all fun j => Score.run (Score.fill (j + 1))) = true|proven|[Lean](../mmu-proof.rtl2lean/evidence/l2mq/data/proofs/proof_fills.lean) RTL2LeanProofs.lean_goal_fills|
|CK-FIFO-ORDER|lean_goal_mixed (custom)|Score.run     (Score.fill 40 ++ [Score.drive 104 1 0, Score.drive 104 1 1, Score.drive 104 1 1] ++         List.replicate 10 Score.drain ++       Score.mixed) =   true|proven|[Lean](../mmu-proof.rtl2lean/evidence/l2mq/data/proofs/proof_mixed.lean) RTL2LeanProofs.lean_goal_mixed|
|CK-FLUSH|lean_goal_masks (custom)|((List.range 31).all fun j => [0, 1, 39, 40].all fun k => Score.run (Score.recover (j + 1) k)) = true|proven|[Lean](../mmu-proof.rtl2lean/evidence/l2mq/data/proofs/proof_masks.lean) RTL2LeanProofs.lean_goal_masks|
|CK-RESET|lean_goal_restart (custom)|((List.range 40).all fun j => Score.run (Score.fill (j + 1) ++ [Score.start, Score.drive 700 1 0, Score.drain])) = true|proven|[Lean](../mmu-proof.rtl2lean/evidence/l2mq/data/proofs/proof_restart.lean) RTL2LeanProofs.lean_goal_restart|
|CK-EGRESS-PAYLOAD|lean_goal_all_histories (custom)|∀ (s : Model.State) (i : Model.Inputs) (xs : List Model.Inputs),   Model.init s → i.reset = 1 → Score.check s [] (i :: xs) = true|unresolved|supply a Lean theorem for this proposition using --proof|
