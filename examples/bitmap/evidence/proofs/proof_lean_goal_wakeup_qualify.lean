import LeanGoals
namespace RTL2LeanProofs
theorem lean_goal_wakeup_qualify : RTL2LeanGoals.goal_wakeup_qualify := by
  unfold RTL2LeanGoals.goal_wakeup_qualify
  native_decide
end RTL2LeanProofs
