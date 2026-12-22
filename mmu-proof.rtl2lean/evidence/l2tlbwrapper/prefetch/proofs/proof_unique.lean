import Verification
namespace RTL2LeanProofs
def p0_goal_unique_counterexample : Verification.Trace := { inputs := [
  ⟨0,0,0,0,0,1,1,0,0,0,0,0⟩,⟨0,0,0,0,0,1,1,0,0,0,0,0⟩,
  ⟨0,0,0,0,0,1,0,0,0,0,0,0⟩,⟨0,0,0,0,0,1,0,0,0,0,0,0⟩,
  ⟨0,0,0,0,0,1,0,0,1,0,16,0⟩,⟨0,0,0,0,0,1,0,0,1,0,17,0⟩,
  ⟨0,0,0,0,0,1,0,0,0,0,0,0⟩] }
example : p0_goal_unique_counterexample.verifies 0 6 .failed = true := by native_decide
end RTL2LeanProofs
