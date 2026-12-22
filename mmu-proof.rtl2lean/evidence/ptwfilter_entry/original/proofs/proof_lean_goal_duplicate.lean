import LeanGoals
namespace RTL2LeanProofs
theorem lean_goal_duplicate : RTL2LeanGoals.goal_duplicate := by
  unfold RTL2LeanGoals.goal_duplicate; native_decide
end RTL2LeanProofs
