import LeanGoals
theorem RTL2LeanProofs.lean_goal_hfence : RTL2LeanGoals.goal_hfence := by
  unfold RTL2LeanGoals.goal_hfence
  native_decide
