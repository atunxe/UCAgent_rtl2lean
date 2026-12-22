import LeanGoals
theorem RTL2LeanProofs.lean_goal_overlap : RTL2LeanGoals.goal_overlap := by
  unfold RTL2LeanGoals.goal_overlap
  native_decide
