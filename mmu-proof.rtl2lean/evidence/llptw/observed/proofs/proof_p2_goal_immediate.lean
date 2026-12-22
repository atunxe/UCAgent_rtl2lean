import Verification
namespace RTL2LeanProofs
set_option maxRecDepth 16000
set_option maxHeartbeats 5000000
def p2_goal_immediate_counterexample : Verification.Trace := { inputs := [⟨0, 0, 0, 8, 0, 0, 16, 0, 0, 17, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 5, 6, 9, 0, 0, 0⟩] }
example : p2_goal_immediate_counterexample.verifies 2 0 .failed = true := by decide
end RTL2LeanProofs
