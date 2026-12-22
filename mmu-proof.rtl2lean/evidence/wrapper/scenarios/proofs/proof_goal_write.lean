import LeanGoals
theorem RTL2LeanProofs.lean_goal_write : RTL2LeanGoals.goal_write := by
  unfold RTL2LeanGoals.goal_write
  native_decide
