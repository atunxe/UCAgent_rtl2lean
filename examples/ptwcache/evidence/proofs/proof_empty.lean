import Verification
namespace RTL2LeanProofs
def p9_goal_empty_witness : Verification.Trace := { inputs := [⟨0, 0, 0, 1, 0, 0⟩, ⟨0, 1, 1, 0, 1, 0⟩] }
example : p9_goal_empty_witness.verifies 9 1 .hit = true := by native_decide
end RTL2LeanProofs
