import support_history
namespace RTL2LeanProofs
private theorem quiet (f p v r : Bool) (h : ((f || p) && v) = false) :
    (if true && !!((r || p) && (if r then false else v)) then RTL2Lean.Event.failed else .quiet) ≠ .failed := by
  cases f <;> cases p <;> cases v <;> cases r <;> simp_all
theorem p3_goal_reset : Model.p3_goal_reset_safe := by
  intro s u n h _
  exact quiet _ _ _ ((u n).reset.getLsbD 0) (History.history s u n h)
end RTL2LeanProofs
