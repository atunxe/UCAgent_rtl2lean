import Verification
open Model
namespace RTL2LeanGoals
/-- [FG-API/FC-INPUT-CONTRACT/CK-REQ-ACCEPT] 入口互斥、无取消时接收、推进和停顿保持 -/
def goal_accept : Prop := ∀ (s : State) (u : Inputs),
  let o := (step s u).2.outputs
  (o.ready = 0 ↔ u.io_refill_valid = 1 ∨ (u.valid_1 = 1 ∧ u.io_resp_ready = 0)) ∧
  (u.reset = 0 → ¬ (u.io_sfence_valid = 1 ∨ u.io_csr_satp_changed = 1 ∨ u.io_csr_vsatp_changed = 1 ∨ u.io_csr_hgatp_changed = 1 ∨ u.io_csr_priv_virt_changed = 1) → (((u.valid_1 = 1 ∧ u.io_resp_ready = 0) → o.first = u.valid ∧ o.second = 1) ∧
   (¬ (u.valid_1 = 1 ∧ u.io_resp_ready = 0) → o.second = u.valid ∧ (o.first = 1 ↔ o.ready = 1 ∧ u.io_req_valid = 1))))
/-- [FG-CORE/FC-LOOKUP-RESPONSE/CK-HIT-RESP] 任意命中向量的命中标志与最低路优先 -/
def goal_hit : Prop := ∀ (s : State) (u : Inputs),
  let o := (step s u).2.outputs
  (o.found = 0 ↔ u.hitVec_0 = 0 ∧ u.hitVec_1 = 0 ∧ u.hitVec_2 = 0 ∧ u.hitVec_3 = 0) ∧
  (o.found = 1 → o.way = (if u.hitVec_0 = 1 then 0 else if u.hitVec_1 = 1 then 1 else if u.hitVec_2 = 1 then 2 else 3))
/-- [FG-CORE/FC-REFILL-REPLACE/CK-REFILL-EVICT] 任意占用向量最低空路，满组按树历史选择 -/
def goal_victim : Prop := ∀ (s : State) (u : Inputs),
  let o := (step s u).2.outputs
  o.victim = (if u.«_GEN_4» &&& 1 = 0 then 0 else if u.«_GEN_4» &&& 2 = 0 then 1 else if u.«_GEN_4» &&& 4 = 0 then 2 else if u.«_GEN_4» ≠ 15 then 3 else if u.«_GEN_3» < 4 then (if u.«_GEN_3» &&& 1 = 0 then 0 else 1) else (if u.«_GEN_3» < 6 then 2 else 3))
/-- [FG-CORE/FC-CONFIG-CLEAR/CK-BCLEAR] 位图写回单比特投影，清除优先于任意合并结果 -/
def goal_clear : Prop := ∀ (s : State) (u : Inputs),
  let o := (step s u).2.outputs
  u.io_csr_mbmc_BCLEAR = 1 → o.occupied = 0
/-- [FG-RECOVERY/FC-FLUSH-RESET/CK-FLUSH] 五类取消源均清空两级有效位 -/
def goal_flush : Prop := ∀ (s : State) (u : Inputs),
  let o := (step s u).2.outputs
  (u.io_sfence_valid = 1 ∨ u.io_csr_satp_changed = 1 ∨ u.io_csr_vsatp_changed = 1 ∨ u.io_csr_hgatp_changed = 1 ∨ u.io_csr_priv_virt_changed = 1) → o.first = 0 ∧ o.second = 0
/-- [FG-RECOVERY/FC-FLUSH-RESET/CK-RESET] 复位清空两级有效位和位图位 -/
def goal_reset : Prop := ∀ (s : State) (u : Inputs),
  let o := (step s u).2.outputs
  u.reset = 1 → o.first = 0 ∧ o.second = 0 ∧ o.occupied = 0
/-- [FG-MBIST/FC-MBIST/CK-MBIST] SRAM 确认时屏蔽功能读写，hold 禁写 -/
def goal_mbist : Prop := ∀ (s : State) (u : Inputs),
  let o := (step s u).2.outputs
  u.mbistBd_ack = 1 → o.read_en = u.mbistBd_re ∧ (o.write_en = 1 ↔ u.mbistBd_we = 1 ∧ u.io_broadcast_ram_hold = 0)
/-- [FG-CLOCK/FC-CLOCK-GATING/CK-CLOCKGATE] 门控锁存器输入四类使能 -/
def goal_gate : Prop := ∀ (s : State) (u : Inputs),
  let o := (step s u).2.outputs
  o.enable = 1 ↔ u.te_cgen = 1 ∨ u.bd_req = 1 ∨ (u.io_refill_valid = 1 ∧ ¬ (u.io_sfence_valid = 1 ∨ u.io_csr_satp_changed = 1 ∨ u.io_csr_vsatp_changed = 1 ∨ u.io_csr_hgatp_changed = 1 ∨ u.io_csr_priv_virt_changed = 1)) ∨ (u.io_req_valid = 1 ∧ u.io_refill_valid = 0 ∧ ¬ (u.valid_1 = 1 ∧ u.io_resp_ready = 0))
end RTL2LeanGoals
