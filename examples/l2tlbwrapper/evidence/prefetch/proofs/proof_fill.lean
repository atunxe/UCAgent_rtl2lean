import Verification
namespace RTL2LeanProofs
def p1_goal_fill_witness : Verification.Trace := { inputs := [
  ⟨0,0,0,0,0,1,1,0,0,0,0,0⟩,⟨0,0,0,0,0,1,1,0,0,0,0,0⟩,
  ⟨0,0,0,0,0,1,0,0,0,0,0,0⟩,⟨0,0,0,0,0,1,0,0,0,0,0,0⟩,
  ⟨0,0,0,0,0,1,0,0,1,0,16,0⟩,⟨0,0,0,0,0,1,0,0,1,0,24,0⟩,
  ⟨0,0,0,0,0,1,0,0,1,0,32,0⟩,⟨0,0,0,0,0,1,0,0,1,0,40,0⟩,
  ⟨0,0,0,0,0,1,0,0,0,0,0,0⟩] }
example : p1_goal_fill_witness.verifies 1 8 .hit = true := by native_decide
end RTL2LeanProofs
