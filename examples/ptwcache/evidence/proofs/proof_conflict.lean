import Verification
namespace RTL2LeanProofs
private theorem conflict (f w a : Bool) :
    (if true && !!((w && f) && (!(w && f) || (a && !(f || (!(w && f) && w))))) then RTL2Lean.Event.failed else .quiet) ≠ .failed := by
  cases f <;> cases w <;> cases a <;> decide
theorem p0_goal_conflict : Model.p0_goal_conflict_safe := by
  intro s u n _ _
  apply conflict
end RTL2LeanProofs
