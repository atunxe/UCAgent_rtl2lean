import LeanGoals
namespace RTL2LeanProofs
theorem lean_goal_walk : RTL2LeanGoals.goal_walk := by
  unfold RTL2LeanGoals.goal_walk
  native_decide
end RTL2LeanProofs
