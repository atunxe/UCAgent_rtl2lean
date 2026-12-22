import LeanGoals
import Std.Tactic.BVDecide
theorem RTL2LeanProofs.lean_goal_history : RTL2LeanGoals.goal_history := by
  intro a b i
  have h : a = b := by
    cases a; cases b; congr 1; bv_decide
  rw [h]
