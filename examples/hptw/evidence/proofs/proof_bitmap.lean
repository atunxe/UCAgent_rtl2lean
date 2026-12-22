import LeanGoals
namespace RTL2LeanProofs
theorem lean_goal_bitmap : RTL2LeanGoals.goal_bitmap := by
  unfold RTL2LeanGoals.goal_bitmap
  native_decide
end RTL2LeanProofs
