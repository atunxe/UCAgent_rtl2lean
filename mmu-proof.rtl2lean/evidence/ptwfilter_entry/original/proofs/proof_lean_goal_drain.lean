import LeanGoals
namespace RTL2LeanProofs
theorem lean_goal_drain : RTL2LeanGoals.goal_drain := by
  unfold RTL2LeanGoals.goal_drain; native_decide
end RTL2LeanProofs
