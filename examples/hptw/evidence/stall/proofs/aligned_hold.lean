import Verification
namespace RTL2LeanProofs
def p0_goal_hold_counterexample : Verification.Trace :=
  { inputs := [default, { (default : Model.Inputs) with reset := 1 },
               { (default : Model.Inputs) with io_req_valid := 1 }, default, default,
               { (default : Model.Inputs) with io_mem_mask := 1 }] }
example : p0_goal_hold_counterexample.verifies 0 5 .failed = true := by native_decide
end RTL2LeanProofs
