import LeanGoals
theorem RTL2LeanProofs.lean_goal_duplicate : RTL2LeanGoals.goal_duplicate := by
  unfold RTL2LeanGoals.goal_duplicate
  native_decide
