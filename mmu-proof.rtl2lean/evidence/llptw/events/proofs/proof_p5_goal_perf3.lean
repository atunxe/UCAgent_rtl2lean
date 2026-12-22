import Verification
namespace RTL2LeanProofs
set_option maxRecDepth 16000
set_option maxHeartbeats 5000000
def p5_goal_perf3_witness : Verification.Trace := { inputs := [⟨0, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0⟩, ⟨0, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0⟩, ⟨0, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0⟩] }
example : p5_goal_perf3_witness.verifies 5 2 .hit = true := by decide
end RTL2LeanProofs
