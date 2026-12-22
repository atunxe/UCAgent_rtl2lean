import Verification
namespace RTL2LeanProofs
set_option maxRecDepth 16000
set_option maxHeartbeats 5000000
def p2_goal_perf0_witness : Verification.Trace := { inputs := [⟨1, 0, 0, 0, 1, 6, 6, 0, 0, 0, 0⟩, ⟨0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0⟩, ⟨0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0⟩] }
example : p2_goal_perf0_witness.verifies 2 2 .hit = true := by decide
end RTL2LeanProofs
