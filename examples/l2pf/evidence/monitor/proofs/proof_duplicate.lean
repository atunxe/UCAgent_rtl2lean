import support_trace
namespace RTL2LeanProofs
def p3_goal_duplicate_witness : Verification.Trace := scenario
example : p3_goal_duplicate_witness.verifies 3 9 .hit = true := by native_decide
end RTL2LeanProofs
