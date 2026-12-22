import Verification
namespace RTL2LeanProofs
def p2_goal_overlap_counterexample : Verification.Trace := { inputs := [⟨0, 0, 0, 1, 0, 0⟩, ⟨0, 0, 1, 0, 1, 0⟩, ⟨0, 0, 0, 0, 1, 0⟩, ⟨0, 0, 0, 0, 1, 0⟩, ⟨0, 0, 1, 0, 1, 0⟩] }
example : p2_goal_overlap_counterexample.verifies 2 4 .failed = true := by native_decide
end RTL2LeanProofs
