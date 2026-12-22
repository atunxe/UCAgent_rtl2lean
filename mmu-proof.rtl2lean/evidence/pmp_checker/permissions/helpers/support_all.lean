import Verification
namespace PermissionProof
def ok (n : Nat) : Bool :=
  decide ((Model.step (Model.initialState 0) ⟨BitVec.ofNat 18 n⟩).2.events = Array.replicate 15 RTL2Lean.Event.quiet)
theorem exhaustive : (List.range 262144).all ok = true := by native_decide
theorem clean (s : Model.State) (i : Model.Inputs) :
    (Model.step s i).2.events = Array.replicate 15 RTL2Lean.Event.quiet := by
  obtain ⟨v⟩ := i
  have h := List.all_eq_true.mp exhaustive v.toNat (List.mem_range.mpr v.isLt)
  unfold ok at h
  simp only [BitVec.ofNat_toNat, BitVec.setWidth_eq] at h
  exact of_decide_eq_true (by exact h)
end PermissionProof
