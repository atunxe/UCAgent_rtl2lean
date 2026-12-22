import Verification
namespace RTL2LeanProofs
def p3_goal_fine_page_accept_counterexample : Verification.Trace := { inputs := [
  { (default : Model.Inputs) with reset := 1 },
  default,
  { (default : Model.Inputs) with io_ptw_resp_valid := 1, io_ptw_resp_bits_s1_valididx_0 := 1, io_ptw_resp_bits_s1_entry_level := 1, io_ptw_resp_bits_s2xlate := 1, io_tlb_req_0_valid := 1, io_tlb_req_0_bits_vpn := 1, io_tlb_req_0_bits_s2xlate := 1, io_tlb_req_0_bits_getGpa := 0 },
  default] }
end RTL2LeanProofs
