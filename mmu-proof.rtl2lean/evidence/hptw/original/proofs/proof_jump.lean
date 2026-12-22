import LeanGoals
namespace RTL2LeanProofs
theorem lean_goal_jump : RTL2LeanGoals.goal_jump := by
  unfold RTL2LeanGoals.goal_jump
  native_decide
end RTL2LeanProofs
