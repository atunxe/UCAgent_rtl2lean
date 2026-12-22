import support_eval
namespace History
open Model RTL2Lean
set_option maxRecDepth 16000
set_option maxHeartbeats 0
theorem packBit (bs : List Bool) (i : Nat) : (pack bs).testBit i = bs.getD i false := by
  induction bs generalizing i with
  | nil => simp [pack, List.getD]
  | cons x xs ih =>
    change (pack xs * 2 + (if x then 1 else 0)).testBit i = _
    cases i with
    | zero => cases x <;> simp [Nat.testBit_zero, List.getD, Nat.add_mod]
    | succ i =>
      rw [Nat.testBit_succ, show (pack xs * 2 + (if x then 1 else 0)) / 2 = pack xs by split <;> omega, ih]
      rfl
def inv (s : State) : Prop :=
  let b := s.regs.getLsbD
  (b 17 → (b 25 = (!b 16 && b 9)) ∧ (b 24 = (!b 16 && b 10)) ∧ (b 23 = (!b 16 && b 11)) ∧ b 12 = b 19 ∧ b 14 = b 21) ∧
  (b 18 → b 13 = b 20 ∧ b 15 = b 22)
theorem stable (s : State) (i : Inputs) (h : inv s) : inv (step s i).1 := by
  simp only [inv, step_eq, expose, if_true, BitVec.getLsbD_ofNat, packBit] at *
  simp [List.getD] at *
  bv_decide
theorem reach (s : State) (u : Nat → Inputs) (n : Nat) (h : init s) : inv (stateAt s u n) := by
  induction n with
  | zero => simp only [stateAt, inv, init] at *; bv_decide
  | succ n ih => exact stable _ _ ih
theorem safe (s : State) (i : Inputs) (h : inv s) :
    p0_goal_latency_holds (step s i).2 ∧ p1_goal_clear_holds (step s i).2 ∧ p2_goal_mirror_holds (step s i).2 := by
  simp [inv,p0_goal_latency_holds,p1_goal_clear_holds,p2_goal_mirror_holds,step_eq,expose] at *
  bv_decide
end History
