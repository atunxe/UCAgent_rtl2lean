import Verification
namespace RTL2LeanProofs
def p1_goal_keep_bits_counterexample : Verification.Trace := { inputs := [
  { (default : Model.Inputs) with reset := 1 },
  default,
  { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 3, io_req_bits_bmppn := 5, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
  { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 6, io_req_bits_bmppn := 66, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
  { (default : Model.Inputs) with io_cache_req_ready := 1 },
  { (default : Model.Inputs) with io_cache_req_ready := 1 },
  { (default : Model.Inputs) with io_cache_resp_valid := 1, io_cache_resp_bits_hit := 1, io_cache_resp_bits_order := 1, io_cache_resp_bits_cfs_5 := 1 },
  { (default : Model.Inputs) with io_cache_resp_valid := 1, io_cache_resp_bits_hit := 1, io_cache_resp_bits_order := 0, io_cache_resp_bits_cfs_5 := 1 },
  default] }
end RTL2LeanProofs
