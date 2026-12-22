import LeanGoals
namespace RTL2LeanProofs
theorem lean_goal_selectors : RTL2LeanGoals.goal_selectors := by
  unfold RTL2LeanGoals.goal_selectors
  native_decide
end RTL2LeanProofs
