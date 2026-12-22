import Verification
namespace RTL2LeanProofs
set_option maxRecDepth 16000
set_option maxHeartbeats 5000000
def p1_goal_stable_cache_counterexample : Verification.Trace := { inputs := [⟨0, 0, 0, 8, 0, 0, 9, 0, 0, 10, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 9, 1, 1, 6, 9, 9, 0, 0, 0⟩] }
example : p1_goal_stable_cache_counterexample.verifies 1 0 .failed = true := by decide
end RTL2LeanProofs
