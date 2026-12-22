import support_trace
namespace RTL2LeanProofs
def p5_goal_flush_storage_counterexample : Verification.Trace := scenario
example : p5_goal_flush_storage_counterexample.verifies 5 11 .failed = true := by native_decide
end RTL2LeanProofs
