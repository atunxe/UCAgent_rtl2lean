import LeanGoals
namespace RTL2LeanProofs
theorem lean_goal_reset_clear : RTL2LeanGoals.goal_reset_clear := by
  unfold RTL2LeanGoals.goal_reset_clear
  native_decide
end RTL2LeanProofs
