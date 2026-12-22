import Verification
namespace RTL2LeanProofs
def p8_goal_full_witness : Verification.Trace := { inputs := [⟨0, 0, 0, 1, 0, 0⟩, ⟨0, 0, 1, 0, 0, 0⟩, ⟨0, 0, 1, 0, 0, 0⟩, ⟨0, 0, 1, 0, 0, 0⟩, ⟨0, 0, 1, 0, 0, 0⟩] }
example : p8_goal_full_witness.verifies 8 4 .hit = true := by native_decide
end RTL2LeanProofs
