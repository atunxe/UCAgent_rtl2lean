import LeanGoals
namespace RTL2LeanProofs
theorem lean_goal_large : RTL2LeanGoals.goal_large := by
  unfold RTL2LeanGoals.goal_large; native_decide
end RTL2LeanProofs
