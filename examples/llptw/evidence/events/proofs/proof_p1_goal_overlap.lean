import Verification
namespace RTL2LeanProofs
set_option maxRecDepth 16000
set_option maxHeartbeats 5000000
def p1_goal_overlap_witness : Verification.Trace := { inputs := [⟨1, 0, 0, 0, 1, 6, 6, 0, 0, 0, 0⟩] }
example : p1_goal_overlap_witness.verifies 1 0 .hit = true := by decide
end RTL2LeanProofs
