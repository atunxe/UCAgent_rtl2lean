import LeanGoals
namespace RTL2LeanProofs
theorem lean_goal_reset : RTL2LeanGoals.goal_reset := by
  unfold RTL2LeanGoals.goal_reset
  native_decide
end RTL2LeanProofs
