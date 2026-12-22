import LeanGoals
namespace RTL2LeanProofs
theorem lean_goal_wakeup_hold : RTL2LeanGoals.goal_wakeup_hold := by
  unfold RTL2LeanGoals.goal_wakeup_hold
  native_decide
end RTL2LeanProofs
