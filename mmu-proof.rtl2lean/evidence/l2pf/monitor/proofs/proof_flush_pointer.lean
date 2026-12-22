import support_trace
namespace RTL2LeanProofs
def p4_goal_flush_pointer_counterexample : Verification.Trace := scenario
example : p4_goal_flush_pointer_counterexample.verifies 4 11 .failed = true := by native_decide
end RTL2LeanProofs
