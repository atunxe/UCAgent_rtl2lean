import Verification
namespace RTL2LeanProofs
set_option maxRecDepth 16000
set_option maxHeartbeats 5000000
def p4_goal_perf2_witness : Verification.Trace := { inputs := [⟨0, 0, 1, 1, 0, 4, 0, 0, 0, 0, 0⟩, ⟨0, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0⟩, ⟨0, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0⟩] }
example : p4_goal_perf2_witness.verifies 4 2 .hit = true := by decide
end RTL2LeanProofs
