import support_trace
namespace RTL2LeanProofs
def p2_goal_wrap_witness : Verification.Trace := scenario
example : p2_goal_wrap_witness.verifies 2 2 .hit = true := by native_decide
end RTL2LeanProofs
