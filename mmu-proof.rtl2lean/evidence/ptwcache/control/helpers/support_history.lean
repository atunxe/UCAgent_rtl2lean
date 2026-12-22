import Verification
namespace History
set_option maxHeartbeats 2000000
set_option maxRecDepth 4096
theorem pick (xs : List Bool) (k : Nat) (h : k < 22) :
    (BitVec.ofNat 22 (RTL2Lean.pack xs)).getLsbD k = xs[k]?.getD false := by
  rw [BitVec.getLsbD_ofNat]
  simp only [h, decide_true, Bool.true_and]
  clear h
  induction xs generalizing k with
  | nil => simp [RTL2Lean.pack]
  | cons b xs ih =>
    change (RTL2Lean.pack xs * 2 + (if b then 1 else 0)).testBit k = _
    cases k with
    | zero =>
      rw [Nat.testBit_zero]
      cases b <;> simp [Nat.add_mod]
    | succ k =>
      rw [Nat.testBit_succ]
      have e : (RTL2Lean.pack xs * 2 + (if b then 1 else 0)) / 2 = RTL2Lean.pack xs := by split <;> omega
      rw [e, ih]; rfl

def safe (s : Model.State) : Prop :=
  ((s.regs.getLsbD 16 || s.regs.getLsbD 17) && s.regs.getLsbD 19) = false

theorem history (s : Model.State) (u : Nat → Model.Inputs) (n : Nat) (h : Model.init s) :
    safe (Model.stateAt s u n) := by
  apply Verification.invariantAt safe s u _ _ n
  · have a : s.regs.getLsbD 16 = false := RTL2Lean.initBit (i:=16) s.regs h (by decide) (by decide)
    have b : s.regs.getLsbD 17 = false := RTL2Lean.initBit (i:=17) s.regs h (by decide) (by decide)
    unfold safe
    rw [a,b]; rfl
  · intro t i _
    unfold safe
    have proj (xs : List Bool) :
        (((BitVec.ofNat 22 (RTL2Lean.pack xs)).getLsbD 16 || (BitVec.ofNat 22 (RTL2Lean.pack xs)).getLsbD 17) && (BitVec.ofNat 22 (RTL2Lean.pack xs)).getLsbD 19) = false ↔
        ((xs[16]?.getD false || xs[17]?.getD false) && xs[19]?.getD false) = false := by
      rw [pick xs 16 (by decide), pick xs 17 (by decide), pick xs 19 (by decide)]
    have logic (f r v : Bool) : ((f || r) && (if r then false else (!f && v))) = false := by
      cases f <;> cases r <;> rfl
    apply (proj _).mpr
    apply logic
end History
