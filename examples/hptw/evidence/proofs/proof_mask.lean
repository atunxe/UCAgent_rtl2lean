import LeanGoals
namespace RTL2LeanProofs
theorem lean_goal_mask : RTL2LeanGoals.goal_mask := by
  unfold RTL2LeanGoals.goal_mask
  native_decide
end RTL2LeanProofs
