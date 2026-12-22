import Verification
namespace RTL2LeanProofs
def p7_goal_count_counterexample : Verification.Trace := { inputs := [⟨0, 0, 0, 1, 0, 0⟩, ⟨0, 1, 1, 0, 1, 0⟩, ⟨0, 0, 1, 0, 1, 0⟩, ⟨0, 0, 0, 0, 1, 0⟩, ⟨0, 0, 0, 0, 1, 0⟩] }
example : p7_goal_count_counterexample.verifies 7 4 .failed = true := by native_decide
end RTL2LeanProofs
