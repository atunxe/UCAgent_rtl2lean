import LeanGoals
namespace RTL2LeanProofs
theorem lean_goal_fences : RTL2LeanGoals.goal_fences := by
  unfold RTL2LeanGoals.goal_fences
  native_decide
end RTL2LeanProofs
