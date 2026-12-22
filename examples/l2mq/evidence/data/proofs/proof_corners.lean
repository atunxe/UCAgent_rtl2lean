import LeanGoals
namespace RTL2LeanProofs
theorem lean_goal_corners : RTL2LeanGoals.goal_corners := by
  unfold RTL2LeanGoals.goal_corners
  native_decide
end RTL2LeanProofs
