import Verification
namespace RTL2LeanProofs
def p0_goal_global_counterexample : Verification.Trace where
  inputs := (List.range 12).map fun n => { reset := BitVec.ofBool (n == 0), issue := BitVec.ofBool (n == 7) }
example : p0_goal_global_counterexample.verifies 0 11 .failed = true := by native_decide
end RTL2LeanProofs
