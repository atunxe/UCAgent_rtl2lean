import Verification
namespace RTL2LeanProofs
set_option maxRecDepth 16000
set_option maxHeartbeats 5000000
def p0_goal_blocked_witness : Verification.Trace := { inputs := [⟨1, 1, 0, 0, 0, 4, 4, 4, 4, 4, 4⟩] }
example : p0_goal_blocked_witness.verifies 0 0 .hit = true := by decide
end RTL2LeanProofs
