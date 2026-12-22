import LeanGoals
import Std.Tactic.BVDecide
open Model RTL2Lean
set_option maxHeartbeats 0
set_option maxRecDepth 10000
theorem packed {w : Nat} (b : Bool) (l : List Bool) :
    BitVec.ofNat w (pack (b::l)) = (BitVec.ofNat w (pack l) <<< 1) + (if b then 1 else 0) := by
  change BitVec.ofNat w (pack l * 2 + (if b then 1 else 0)) = _
  rw [BitVec.ofNat_add]
  congr 1
  · apply BitVec.eq_of_toNat_eq
    simp only [BitVec.toNat_ofNat, BitVec.toNat_shiftLeft, Nat.shiftLeft_eq, Nat.mod_mul_mod]
  · cases b <;> rfl
theorem bitpack (l : List Bool) (i : Nat) : (pack l).testBit i = l[i]?.getD false := by
  induction l generalizing i with
  | nil => simp [pack]
  | cons b l ih =>
    change (pack l * 2 + (if b then 1 else 0)).testBit i = _
    cases i with
    | zero => cases b <;> simp [Nat.testBit_zero] <;> omega
    | succ i =>
      rw [Nat.testBit_add_one, show (pack l * 2 + (if b then 1 else 0)) / 2 = pack l by cases b <;> simp <;> omega, ih]
      simp
theorem field {w a n : Nat} (l : List Bool) (h : a+n ≤ w) :
    (BitVec.ofNat w (pack l)).extractLsb' a n = BitVec.ofNat n (pack ((l.drop a).take n)) := by
  apply BitVec.eq_of_getLsbD_eq
  intro j hj
  rw [BitVec.getLsbD_extractLsb', BitVec.getLsbD_ofNat, BitVec.getLsbD_ofNat, bitpack, bitpack]
  simp [hj, show a+j < w by omega, List.getElem?_take]
