import LeanGoals
namespace RTL2LeanProofs
theorem lean_goal_flush_clear : RTL2LeanGoals.goal_flush_clear := by
  unfold RTL2LeanGoals.goal_flush_clear
  native_decide
end RTL2LeanProofs
