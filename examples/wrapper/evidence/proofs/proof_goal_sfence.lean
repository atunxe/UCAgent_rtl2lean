import LeanGoals
theorem RTL2LeanProofs.lean_goal_sfence : RTL2LeanGoals.goal_sfence := by
  unfold RTL2LeanGoals.goal_sfence
  native_decide
