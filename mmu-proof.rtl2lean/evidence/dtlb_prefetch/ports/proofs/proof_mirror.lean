import support_history
namespace RTL2LeanProofs
theorem p2_goal_mirror : Model.p2_goal_mirror_safe := by
  intro s u n h _
  exact (History.safe _ (u n) (History.reach s u n h)).2.2
end RTL2LeanProofs
