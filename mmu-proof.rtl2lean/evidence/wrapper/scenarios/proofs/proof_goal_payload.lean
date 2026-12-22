import LeanGoals
theorem RTL2LeanProofs.lean_goal_payload : RTL2LeanGoals.goal_payload := by
  unfold RTL2LeanGoals.goal_payload
  native_decide
