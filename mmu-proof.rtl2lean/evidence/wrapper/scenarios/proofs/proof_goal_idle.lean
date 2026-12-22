import LeanGoals
theorem RTL2LeanProofs.lean_goal_idle : RTL2LeanGoals.goal_idle := by
  unfold RTL2LeanGoals.goal_idle
  native_decide
