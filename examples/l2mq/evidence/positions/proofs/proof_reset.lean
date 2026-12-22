import LeanGoals
namespace RTL2LeanProofs
set_option maxRecDepth 8192
set_option maxHeartbeats 4000000
theorem lean_goal_reset : RTL2LeanGoals.goal_reset := by
  have h : (List.range 8192).all (fun i => (List.range 256).all (fun j =>
      Ring.reset ⟨BitVec.ofNat 13 i⟩ (BitVec.ofNat 8 j) 0)) = true := by native_decide
  intro s c p
  have a := List.all_eq_true.mp h s.regs.toNat (List.mem_range.mpr s.regs.isLt)
  have b := List.all_eq_true.mp a c.toNat (List.mem_range.mpr c.isLt)
  change Ring.reset s c 0 = true
  simpa using b
end RTL2LeanProofs
