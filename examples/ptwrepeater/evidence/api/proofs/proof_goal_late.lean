import Verification
namespace RTL2LeanProofs
private def z := Verification.inputFromWord 0
def p2_goal_late_witness : Verification.Trace := { inputs := [
  { z with reset := 1 },
  { z with reset := 1 },
  { z with io_tlb_req_0_valid := 1 },
  { z with io_ptw_req_0_ready := 1 },
  { z with io_sfence_valid := 1 },
  z,
  z,
  { z with io_tlb_req_0_valid := 1, io_ptw_resp_valid := 1, io_tlb_req_0_bits_vpn := 2, io_ptw_resp_bits_s2xlate := 3 },
  z] }
end RTL2LeanProofs
