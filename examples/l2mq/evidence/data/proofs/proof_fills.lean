import LeanGoals
namespace RTL2LeanProofs
theorem lean_goal_fills : RTL2LeanGoals.goal_fills := by
  unfold RTL2LeanGoals.goal_fills
  native_decide
end RTL2LeanProofs
