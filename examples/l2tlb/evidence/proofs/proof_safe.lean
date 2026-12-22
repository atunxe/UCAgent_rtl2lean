import Verification
import Std.Tactic.BVDecide
namespace RTL2LeanProofs
open Model RTL2Lean
set_option maxRecDepth 16384
set_option maxHeartbeats 8000000
private theorem lo (b : Bool) (l : List Bool) : (pack (b::l)).testBit 0 = b := by
  change (pack l * 2 + (if b then 1 else 0)).testBit 0 = b
  cases b <;> simp [Nat.testBit_zero, Nat.add_mod]
private theorem hi (b : Bool) (l : List Bool) (i : Nat) :
    (pack (b::l)).testBit (i+1) = (pack l).testBit i := by
  change (pack l * 2 + (if b then 1 else 0)).testBit (i+1) = _
  rw [Nat.testBit_succ, show (pack l * 2 + (if b then 1 else 0)) / 2 = pack l by split <;> omega]
private def inv (s : State) :=
  (s.regs.getLsbD 35 = true → s.regs.getLsbD 37 = true) ∧
  (s.regs.getLsbD 34 = true → s.regs.getLsbD 0 = true)
private theorem advance (s : State) (i : Inputs) (h : inv s) : inv (step s i).1 := by
  simp only [inv, step, BitVec.getLsbD_ofNat, Nat.reduceLT, decide_true, Bool.true_and, hi, lo] at *
  bv_decide
private theorem ok (s : State) (i : Inputs) (h : inv s) : p3_goal_safe_holds (step s i).2 := by
  simp [inv, p3_goal_safe_holds, step] at *
  bv_decide
theorem p3_goal_safe : Model.p3_goal_safe_safe := by
  intro s u n h _
  have base : inv s := by
    unfold init at h
    unfold inv
    bv_decide
  exact ok _ _ (Verification.invariantAt inv s u base advance n)
end RTL2LeanProofs
