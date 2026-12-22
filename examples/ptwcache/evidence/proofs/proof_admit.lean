import Verification
namespace RTL2LeanProofs
def p5_goal_admit_counterexample : Verification.Trace := { inputs := [⟨0, 0, 0, 1, 0, 0⟩, ⟨1, 0, 1, 0, 1, 0⟩] }
example : p5_goal_admit_counterexample.verifies 5 1 .failed = true := by native_decide
end RTL2LeanProofs
