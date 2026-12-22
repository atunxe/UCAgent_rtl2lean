import Verification
namespace RTL2LeanProofs
def p0_goal_keep_valid_counterexample : Verification.Trace := { inputs := [
  { (default : Model.Inputs) with reset := 1 },
  default,
  { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 3, io_req_bits_bmppn := 5, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 0, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
  { (default : Model.Inputs) with io_pmp_resp_ld := 1 },
  default,
  default] }
end RTL2LeanProofs
