import Verification
namespace RTL2LeanProofs
set_option maxRecDepth 16000
set_option maxHeartbeats 5000000
def p3_goal_perf1_witness : Verification.Trace := { inputs := [⟨1, 1, 0, 0, 0, 4, 4, 4, 4, 4, 4⟩, ⟨1, 1, 0, 0, 0, 4, 4, 4, 4, 4, 4⟩, ⟨1, 1, 0, 0, 0, 4, 4, 4, 4, 4, 4⟩] }
example : p3_goal_perf1_witness.verifies 3 2 .hit = true := by decide
end RTL2LeanProofs
