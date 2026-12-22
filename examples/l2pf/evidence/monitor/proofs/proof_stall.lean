import support_trace
namespace RTL2LeanProofs
def p0_goal_stall_witness : Verification.Trace := scenario
example : p0_goal_stall_witness.verifies 0 3 .hit = true := by native_decide
end RTL2LeanProofs
