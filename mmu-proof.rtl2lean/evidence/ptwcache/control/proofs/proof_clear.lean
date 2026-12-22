import support_history
namespace RTL2LeanProofs
private theorem cleared (f p v r : Bool) (h : ((f || p) && v) = false) :
    (if true && !!(f && (if r then false else v)) then RTL2Lean.Event.failed else .quiet) ≠ .failed := by
  cases f <;> cases p <;> cases v <;> cases r <;> simp_all
theorem p6_goal_clear : Model.p6_goal_clear_safe := by
  intro s u n h _
  exact cleared _ _ _ ((u n).reset.getLsbD 0) (History.history s u n h)
end RTL2LeanProofs
