import Verification
namespace RTL2LeanProofs
set_option maxRecDepth 16000
set_option maxHeartbeats 5000000
def p0_goal_stable_id_counterexample : Verification.Trace := { inputs := [⟨0, 0, 0, 8, 0, 0, 16, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 1, 6, 6, 0, 0, 0, 0⟩] }
example : p0_goal_stable_id_counterexample.verifies 0 0 .failed = true := by decide
end RTL2LeanProofs
