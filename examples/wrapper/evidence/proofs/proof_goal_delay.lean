import LeanGoals
theorem RTL2LeanProofs.lean_goal_delay : RTL2LeanGoals.goal_delay := by
  unfold RTL2LeanGoals.goal_delay
  native_decide
