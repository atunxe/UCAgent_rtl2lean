import LeanGoals
theorem RTL2LeanProofs.lean_goal_reset : RTL2LeanGoals.goal_reset := by
  unfold RTL2LeanGoals.goal_reset
  native_decide
