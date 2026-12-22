import Verification
namespace RTL2LeanProofs
def p4_goal_cancel_counterexample : Verification.Trace := { inputs := [⟨0, 0, 0, 1, 0, 0⟩, ⟨0, 0, 1, 0, 1, 0⟩, ⟨0, 0, 0, 0, 1, 0⟩, ⟨0, 0, 0, 0, 1, 0⟩, ⟨1, 0, 0, 0, 1, 0⟩] }
example : p4_goal_cancel_counterexample.verifies 4 4 .failed = true := by native_decide
end RTL2LeanProofs
