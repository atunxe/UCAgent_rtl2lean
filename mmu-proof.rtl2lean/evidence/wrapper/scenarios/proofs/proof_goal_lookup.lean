import LeanGoals
theorem RTL2LeanProofs.lean_goal_lookup : RTL2LeanGoals.goal_lookup := by
  unfold RTL2LeanGoals.goal_lookup
  native_decide
