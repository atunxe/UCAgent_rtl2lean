import LeanGoals
import Std.Tactic.BVDecide
namespace RTL2LeanProofs
private theorem ite_prop_iff_or (p a b : Prop) [Decidable p] : (if p then a else b) ↔ (p ∧ a) ∨ (¬p ∧ b) := by
  by_cases h : p <;> simp [h]
private theorem one (b : Bool) : BitVec.ofNat 1 (RTL2Lean.pack [b]) = (if b then 1 else 0) := by cases b <;> rfl
private theorem three (a b c : Bool) : BitVec.ofNat 3 (RTL2Lean.pack [a,b,c]) =
    (if a then 1 else 0) + (if b then 2 else 0) + (if c then 4 else 0) := by
  cases a <;> cases b <;> cases c <;> rfl
set_option maxHeartbeats 2000000 in
theorem lean_goal_order : RTL2LeanGoals.goal_order := by
  intro s u
  cases u
  simp only [Model.step, one, three]
  simp only [ite_prop_iff_or]
  bv_decide
end RTL2LeanProofs
