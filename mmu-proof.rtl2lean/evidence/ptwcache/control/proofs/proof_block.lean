import Verification
namespace RTL2LeanProofs
private theorem blocked (f r a b : Bool) :
    (if true && !!((f && r) && (a && !(f || b))) then RTL2Lean.Event.failed else .quiet) ≠ .failed := by
  cases f <;> cases r <;> cases a <;> cases b <;> decide
theorem p1_goal_block : Model.p1_goal_block_safe := by
  intro s u n _ _
  apply blocked
end RTL2LeanProofs
