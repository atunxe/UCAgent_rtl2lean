import LeanGoals
namespace RTL2LeanProofs
theorem lean_goal_masks : RTL2LeanGoals.goal_masks := by
  unfold RTL2LeanGoals.goal_masks
  native_decide
end RTL2LeanProofs
