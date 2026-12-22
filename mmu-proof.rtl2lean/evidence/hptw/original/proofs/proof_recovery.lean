import LeanGoals
namespace RTL2LeanProofs
theorem lean_goal_recovery : RTL2LeanGoals.goal_recovery := by
  unfold RTL2LeanGoals.goal_recovery
  native_decide
end RTL2LeanProofs
