import Verification
namespace RTL2LeanProofs
def p9_goal_four_issue_candidates_witness : Verification.Trace := { inputs := [
  { (default : Model.Inputs) with reset := 1 },
  default,
  { (default : Model.Inputs) with io_tlb_req_0_valid := 1, io_tlb_req_0_bits_vpn := 0, io_tlb_req_0_bits_s2xlate := 0, io_tlb_req_0_bits_getGpa := 0, io_tlb_req_1_valid := 1, io_tlb_req_1_bits_vpn := 1, io_tlb_req_1_bits_s2xlate := 0, io_tlb_req_1_bits_getGpa := 0, io_tlb_req_2_valid := 1, io_tlb_req_2_bits_vpn := 2, io_tlb_req_2_bits_s2xlate := 0, io_tlb_req_2_bits_getGpa := 0, io_tlb_req_3_valid := 1, io_tlb_req_3_bits_vpn := 3, io_tlb_req_3_bits_s2xlate := 0, io_tlb_req_3_bits_getGpa := 0 }] }
end RTL2LeanProofs
