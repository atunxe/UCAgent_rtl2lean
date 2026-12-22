import Verification
namespace RTL2LeanProofs
def p0_goal_locked_ends_witness : Verification.Trace := {
  inputs := [⟨0,0,0,0⟩,⟨0,0,0,1⟩,⟨0x3a0,0xffffffffffffffff,1,0⟩,
    ⟨0x3a6,0xffffffffffffffff,1,0⟩,⟨0,0,0,0⟩,⟨0,0,0,0⟩] }
example : p0_goal_locked_ends_witness.verifies 0 5 .hit = true := by native_decide
end RTL2LeanProofs
