import support_history
namespace RTL2LeanProofs
theorem p1_goal_clear : Model.p1_goal_clear_safe := by
  intro s u n h _
  exact (History.safe _ (u n) (History.reach s u n h)).2.1
end RTL2LeanProofs
