import Verification
namespace RTL2LeanProofs
def p1_goal_pbmt_counterexample : Verification.Trace :=
  { inputs := [⟨2,1,0,0,0,1,0,0,1,0,0,3,0,1,1,1,0,0,0,1,0,1,0,0⟩] }
example : p1_goal_pbmt_counterexample.verifies 1 0 .failed = true := by native_decide
end RTL2LeanProofs
