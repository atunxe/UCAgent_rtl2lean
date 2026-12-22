import Verification
import Std.Tactic.BVDecide
open Model RTL2Lean
namespace RTL2LeanProofs
set_option maxRecDepth 16000
set_option maxHeartbeats 8000000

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

def nextBits (s : State) (u : Inputs) : List Bool :=
  let a := u.io_requestor_0_req_valid.getLsbD 0
  let b := u.io_requestor_1_req_valid.getLsbD 0
  let x := u.io_requestor_0_req_bits_cmd.getLsbD
  let y := u.io_requestor_1_req_bits_cmd.getLsbD
  let r := u.reset.getLsbD 0
  let q := s.regs.getLsbD
  [x 0,x 1,x 2,y 0,y 1,y 2,if r then false else a,if r then false else b,true,
   u.io_requestor_1_req_bits_vaddr.getLsbD 12,u.io_requestor_1_req_bits_vaddr.getLsbD 13,u.io_requestor_1_req_bits_vaddr.getLsbD 14,
   u.io_requestor_0_req_bits_vaddr.getLsbD 12,u.io_requestor_0_req_bits_vaddr.getLsbD 13,u.io_requestor_0_req_bits_vaddr.getLsbD 14,
   if b then y 0 else q 15,if b then y 1 else q 16,if b then y 2 else q 17,
   if a then x 0 else q 18,if a then x 1 else q 19,if a then x 2 else q 20,
   if r then false else b,if r then false else a]

theorem bridge (s : State) (u : Inputs) : (step s u).1.regs = BitVec.ofNat 23 (pack (nextBits s u)) := by rfl

def ok (v : Bool) := (if true && !v then Event.failed else Event.quiet) ≠ Event.failed
theorem good : ok true := by simp [ok]
def latency (s : State) (u : Inputs) :=
  let q := s.regs.getLsbD
  let r := u.reset.getLsbD 0
  ok ((!q 8 || r) || !(((if r then false else q 22) != q 6) || ((if r then false else q 21) != q 7)))
def cmds (s : State) (u : Inputs) :=
  let q := s.regs.getLsbD
  let r := u.reset.getLsbD 0
  ok (!q 8 || ((!(if r then false else q 22) || !((q 18 != q 0) || (q 19 != q 1) || (q 20 != q 2))) &&
              (!(if r then false else q 21) || !((q 15 != q 3) || (q 16 != q 4) || (q 17 != q 5)))))

theorem start (s : State) (h : Model.init s) : s.regs.getLsbD 8 = false := by
  unfold Model.init at h
  bv_decide

theorem after (s : State) (u v : Inputs) : latency (step s u).1 v ∧ cmds (step s u).1 v := by
  simp only [latency, cmds, bridge, BitVec.getLsbD_ofNat, packBit]
  simp [nextBits, List.getD]
  cases h : (v.reset.getLsbD 0) <;> cases ha : (u.io_requestor_0_req_valid.getLsbD 0) <;>
    cases hb : (u.io_requestor_1_req_valid.getLsbD 0) <;> cases hr : (u.reset.getLsbD 0) <;> simp_all [good]
end RTL2LeanProofs
