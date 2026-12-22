import Support
set_option maxRecDepth 8192
set_option maxHeartbeats 0
open Projection
namespace RTL2LeanProofs
private theorem one (b : Bool) : BitVec.ofNat 1 (RTL2Lean.pack [b]) = (if b then 1 else 0) := by cases b <;> rfl
theorem lean_goal_safe : RTL2LeanGoals.goal_safe := by
  intro s a b c
  change BitVec.ofNat 1 (RTL2Lean.pack [(Model.step (Model.step s a).1 b).1.regs.getLsbD 0]) = _
  rw [one, stepBit _ _ 0 (by decide)]
  change (if ((Model.step s a).1.regs.getLsbD 217) && (!((((((((((((((((b.«waiting_resp_0».getLsbD 0) || (b.«waiting_resp_1».getLsbD 0)) || (b.«waiting_resp_2».getLsbD 0)) || (b.«waiting_resp_3».getLsbD 0)) || (b.«waiting_resp_4».getLsbD 0)) || (b.«waiting_resp_5».getLsbD 0)) || (b.«waiting_resp_6».getLsbD 0)) || (b.«waiting_resp_7».getLsbD 0)) || (b.«waiting_resp_8».getLsbD 0)) || (b.«waiting_resp_9».getLsbD 0)) || (b.«waiting_resp_10».getLsbD 0)) || (b.«waiting_resp_11».getLsbD 0)) || (b.«waiting_resp_12».getLsbD 0)) || (b.«waiting_resp_13».getLsbD 0)) || (b.«waiting_resp_14».getLsbD 0)) || (b.«waiting_resp_15».getLsbD 0))) then (1 : BitVec 1) else 0) = _
  rw [stepBit _ _ 217 (by decide)]
  change (if (a.io_wfi_wfiReq.getLsbD 0) && (!((((((((((((((((b.«waiting_resp_0».getLsbD 0) || (b.«waiting_resp_1».getLsbD 0)) || (b.«waiting_resp_2».getLsbD 0)) || (b.«waiting_resp_3».getLsbD 0)) || (b.«waiting_resp_4».getLsbD 0)) || (b.«waiting_resp_5».getLsbD 0)) || (b.«waiting_resp_6».getLsbD 0)) || (b.«waiting_resp_7».getLsbD 0)) || (b.«waiting_resp_8».getLsbD 0)) || (b.«waiting_resp_9».getLsbD 0)) || (b.«waiting_resp_10».getLsbD 0)) || (b.«waiting_resp_11».getLsbD 0)) || (b.«waiting_resp_12».getLsbD 0)) || (b.«waiting_resp_13».getLsbD 0)) || (b.«waiting_resp_14».getLsbD 0)) || (b.«waiting_resp_15».getLsbD 0))) then (1 : BitVec 1) else 0) = _
  bv_decide
end RTL2LeanProofs
