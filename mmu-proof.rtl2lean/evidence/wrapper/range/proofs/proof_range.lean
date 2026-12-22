import LeanGoals
private theorem packed : ∀ a b c d e f : Bool,
    (BitVec.ofNat 6 (RTL2Lean.pack [a,b,c,d,if f then false else e,f])).toNat < 48 := by
  decide
set_option maxRecDepth 8192 in
theorem RTL2LeanProofs.lean_goal_range : RTL2LeanGoals.goal_range := by
  intro tree
  exact packed _ _ _ _ (tree.getLsbD 30) (tree.getLsbD 46)
