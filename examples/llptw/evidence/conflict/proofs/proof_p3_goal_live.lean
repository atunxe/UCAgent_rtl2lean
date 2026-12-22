import Verification
namespace RTL2LeanProofs
set_option maxRecDepth 16000
set_option maxHeartbeats 5000000
def p3_goal_live_counterexample : Verification.Trace := { inputs := [⟨1, 0, 0, 8, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 10, 0, 0, 0, 0, 0⟩] }
example : p3_goal_live_counterexample.verifies 3 0 .failed = true := by decide
end RTL2LeanProofs
