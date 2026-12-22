import Verification
namespace RTL2LeanProofs
theorem p0_goal_priority : Model.p0_goal_priority_safe := by
  intro s u n _ _
  let a := (u n).v0.getLsbD 0
  let b := (u n).accept.getLsbD 0
  change (if (true && !(!(a && (!a && b)))) then RTL2Lean.Event.failed else .quiet) ≠ .failed
  cases ha : a <;> cases hb : b <;> decide
end RTL2LeanProofs
