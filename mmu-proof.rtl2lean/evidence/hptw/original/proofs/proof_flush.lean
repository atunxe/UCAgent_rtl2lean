import LeanGoals
namespace RTL2LeanProofs
theorem lean_goal_flush : RTL2LeanGoals.goal_flush := by
  unfold RTL2LeanGoals.goal_flush
  native_decide
end RTL2LeanProofs
