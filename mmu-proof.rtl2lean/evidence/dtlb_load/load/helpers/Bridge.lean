import Verification
import Std.Tactic.BVDecide
open Model RTL2Lean
namespace RTL2LeanProofs
set_option maxRecDepth 32000
set_option maxHeartbeats 12000000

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

def slot (u : Inputs) (a k : BitVec 1) := if u.reset.getLsbD 0 then false else a.getLsbD 0 && !k.getLsbD 0
def next (u : Inputs) :=
  let a := slot u u.io_requestor_0_req_valid u.io_requestor_0_req_bits_kill
  let b := slot u u.io_requestor_1_req_valid u.io_requestor_1_req_bits_kill
  let c := slot u u.io_requestor_2_req_valid u.io_requestor_2_req_bits_kill
  let d := slot u u.io_requestor_3_req_valid u.io_requestor_3_req_bits_kill
  [a,b,c,d,true,d,c,b,a]
theorem bridge (s : State) (u : Inputs) : (step s u).1.regs = BitVec.ofNat 9 (pack (next u)) := by rfl
theorem start (s : State) (h : Model.init s) : s.regs.getLsbD 4 = false := by
  unfold Model.init at h
  bv_decide

def ok (x : Bool) := (if true && !x then Event.failed else Event.quiet) ≠ Event.failed
def timing (s : State) (u : Inputs) :=
  let q := s.regs.getLsbD
  let r := u.reset.getLsbD 0
  ok ((!q 4 || r) || !((((if r then false else q 8) != q 0) || ((if r then false else q 7) != q 1)) ||
     (((if r then false else q 6) != q 2) || ((if r then false else q 5) != q 3))))
theorem good : ok true := by simp [ok]

end RTL2LeanProofs
