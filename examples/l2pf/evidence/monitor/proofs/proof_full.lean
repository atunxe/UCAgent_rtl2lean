import support_trace
namespace RTL2LeanProofs
def p1_goal_full_witness : Verification.Trace := scenario
example : p1_goal_full_witness.verifies 1 8 .hit = true := by native_decide
end RTL2LeanProofs
