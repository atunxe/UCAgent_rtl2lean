import LeanGoals
namespace RTL2LeanProofs
theorem lean_goal_refill : RTL2LeanGoals.goal_refill := by
  unfold RTL2LeanGoals.goal_refill
  native_decide
end RTL2LeanProofs
