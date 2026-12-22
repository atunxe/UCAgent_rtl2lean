import LeanGoals
theorem RTL2LeanProofs.lean_goal_collision : RTL2LeanGoals.goal_collision := by
  unfold RTL2LeanGoals.goal_collision
  native_decide
