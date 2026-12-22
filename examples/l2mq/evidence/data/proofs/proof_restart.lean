import LeanGoals
namespace RTL2LeanProofs
theorem lean_goal_restart : RTL2LeanGoals.goal_restart := by
  unfold RTL2LeanGoals.goal_restart
  native_decide
end RTL2LeanProofs
