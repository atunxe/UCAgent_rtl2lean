import Verification
open Model
namespace RTL2LeanProofs
private theorem table : ∀ c : BitVec 4, ∀ v : BitVec 1,
    (step (initialState 0) ⟨c,v⟩).2.events[0]! ≠ RTL2Lean.Event.failed := by native_decide
theorem p0_goal_ready : p0_goal_ready_safe := by
  intro s u t _ _
  exact table (u t).counter (u t).io_tlb_req_0_valid
end RTL2LeanProofs
