import Verification
namespace RTL2LeanProofs
def p2_goal_stale_witness : Verification.Trace := { inputs := [⟨6,0,0,1,64⟩] }
example : p2_goal_stale_witness.verifies 2 0 .hit = true := by native_decide
end RTL2LeanProofs
