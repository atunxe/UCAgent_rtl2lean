import Verification
namespace RTL2LeanProofs
def p10_goal_wait_witness : Verification.Trace := { inputs := [⟨0, 0, 0, 1, 0, 0⟩, ⟨0, 1, 1, 0, 1, 1⟩] }
example : p10_goal_wait_witness.verifies 10 1 .hit = true := by native_decide
end RTL2LeanProofs
