import Verification
namespace RTL2LeanProofs
def p1_goal_retry_witness : Verification.Trace :=
  { inputs := [default, { (default : Model.Inputs) with reset := 1 },
               { (default : Model.Inputs) with io_req_valid := 1 }, default, default,
               { (default : Model.Inputs) with io_mem_mask := 1 },
               { (default : Model.Inputs) with io_mem_req_ready := 1 }] }
example : p1_goal_retry_witness.verifies 1 6 .hit = true := by native_decide
end RTL2LeanProofs
