import Verification
namespace RTL2LeanProofs
def p5_goal_no_stale_completion_counterexample : Verification.Trace := { inputs := [
  { (default : Model.Inputs) with reset := 1 },
  default,
  { (default : Model.Inputs) with io_tlb_req_0_valid := 1, io_tlb_req_0_bits_vpn := 0, io_tlb_req_0_bits_s2xlate := 0, io_tlb_req_0_bits_getGpa := 1 },
  default,
  { (default : Model.Inputs) with io_tlb_req_0_valid := 1, io_tlb_req_0_bits_vpn := 1, io_tlb_req_0_bits_s2xlate := 0, io_tlb_req_0_bits_getGpa := 1 },
  default,
  { (default : Model.Inputs) with io_tlb_req_0_valid := 1, io_tlb_req_0_bits_vpn := 2, io_tlb_req_0_bits_s2xlate := 0, io_tlb_req_0_bits_getGpa := 1 },
  default,
  { (default : Model.Inputs) with io_tlb_req_0_valid := 1, io_tlb_req_0_bits_vpn := 3, io_tlb_req_0_bits_s2xlate := 0, io_tlb_req_0_bits_getGpa := 1 },
  default,
  { (default : Model.Inputs) with io_ptw_req_0_ready := 1 },
  { (default : Model.Inputs) with io_ptw_req_0_ready := 1 },
  { (default : Model.Inputs) with io_ptw_req_0_ready := 1 },
  { (default : Model.Inputs) with io_ptw_req_0_ready := 1 },
  { (default : Model.Inputs) with io_flush := 1 },
  { (default : Model.Inputs) with io_ptw_resp_valid := 1, io_ptw_resp_bits_s1_valididx_0 := 1 }] }
end RTL2LeanProofs
