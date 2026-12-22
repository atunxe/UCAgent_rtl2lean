import LeanGoals
namespace RTL2LeanProofs
theorem lean_goal_mixed : RTL2LeanGoals.goal_mixed := by
  unfold RTL2LeanGoals.goal_mixed
  native_decide
end RTL2LeanProofs
