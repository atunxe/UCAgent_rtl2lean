import Verification
namespace RTL2LeanProofs
def p1_goal_fresh_witness : Verification.Trace := { inputs := [⟨6,0,0,1,0⟩] }
example : p1_goal_fresh_witness.verifies 1 0 .hit = true := by native_decide
end RTL2LeanProofs
