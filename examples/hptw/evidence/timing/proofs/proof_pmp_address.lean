import Verification
namespace RTL2LeanProofs
def p0_goal_pmp_address_counterexample : Verification.Trace :=
  { inputs := [default,
    { (default : Model.Inputs) with reset := 1 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_gvpn := 263171 },
    default,
    { (default : Model.Inputs) with io_mem_req_ready := 1 },
    { (default : Model.Inputs) with io_mem_resp_valid := 1, io_mem_resp_bits := 2049 },
    { (default : Model.Inputs) with io_mem_resp_bits := 2049 },
    { (default : Model.Inputs) with io_mem_resp_bits := 2049, io_mem_req_ready := 1 }] }
example : p0_goal_pmp_address_counterexample.verifies 0 7 .failed = true := by native_decide
end RTL2LeanProofs
