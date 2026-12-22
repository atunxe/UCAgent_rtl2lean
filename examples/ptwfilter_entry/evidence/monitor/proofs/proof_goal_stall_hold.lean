import Verification
namespace RTL2LeanProofs
def p1_goal_stall_hold_counterexample : Verification.Trace := { inputs := [
  { (default : Model.Inputs) with reset := 1 },
  default,
  { (default : Model.Inputs) with io_tlb_req_0_valid := 1, io_tlb_req_0_bits_vpn := 5, io_tlb_req_0_bits_s2xlate := 0, io_tlb_req_0_bits_getGpa := 0 },
  { (default : Model.Inputs) with io_tlb_req_3_valid := 1, io_tlb_req_3_bits_vpn := 9, io_tlb_req_3_bits_s2xlate := 0, io_tlb_req_3_bits_getGpa := 0 },
  default] }
end RTL2LeanProofs
