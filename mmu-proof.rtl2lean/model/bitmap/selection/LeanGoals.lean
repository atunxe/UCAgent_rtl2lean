import Verification
open Model
namespace RTL2LeanGoals
/-- [FG-API/FC-REQ-CONTRACT/CK-REQ-READY] All states: ready iff an empty slot exists. -/
def goal_ready : Prop := ∀ (s : State) (u : Inputs),
  (step s u).2.outputs.io_req_ready = 1 ↔ u.state_0 = 0 ∨ u.state_1 = 0 ∨ u.state_2 = 0 ∨ u.state_3 = 0 ∨ u.state_4 = 0 ∨ u.state_5 = 0 ∨ u.state_6 = 0 ∨ u.state_7 = 0
/-- [FG-CORE/FC-RESP/CK-RESP-ORDER] All states: an unstalled completed slot wins in ascending order. -/
def goal_order : Prop := ∀ (s : State) (u : Inputs),
  let o := (step s u).2.outputs
  if u.state_0 = 6 then o.selected = 0 ∧ (o.io_resp_valid = 1 ↔ u.wakeup_stall = 0) else
  if u.state_1 = 6 then o.selected = 1 ∧ (o.io_resp_valid = 1 ↔ u.wakeup_stall = 0) else
  if u.state_2 = 6 then o.selected = 2 ∧ (o.io_resp_valid = 1 ↔ u.wakeup_stall = 0) else
  if u.state_3 = 6 then o.selected = 3 ∧ (o.io_resp_valid = 1 ↔ u.wakeup_stall = 0) else
  if u.state_4 = 6 then o.selected = 4 ∧ (o.io_resp_valid = 1 ↔ u.wakeup_stall = 0) else
  if u.state_5 = 6 then o.selected = 5 ∧ (o.io_resp_valid = 1 ↔ u.wakeup_stall = 0) else
  if u.state_6 = 6 then o.selected = 6 ∧ (o.io_resp_valid = 1 ↔ u.wakeup_stall = 0) else
  if u.state_7 = 6 then o.selected = 7 ∧ (o.io_resp_valid = 1 ↔ u.wakeup_stall = 0) else
  o.io_resp_valid = 0
end RTL2LeanGoals
