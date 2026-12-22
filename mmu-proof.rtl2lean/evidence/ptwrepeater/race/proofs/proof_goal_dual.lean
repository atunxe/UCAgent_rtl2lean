import Verification
namespace RTL2LeanProofs
private def z := Verification.inputFromWord 0
def p4_goal_dual_witness : Verification.Trace := { inputs := [
  { z with reset := 1 },
  { z with reset := 1 },
  z,
  { z with io_tlb_req_0_valid := 1 },
  { z with io_ptw_req_0_ready := 1 },
  { z with io_tlb_req_0_valid := 1 },
  { z with io_ptw_req_0_ready := 1 },
  { z with io_tlb_req_0_valid := 1, io_ptw_resp_valid := 1 },
  { z with io_tlb_req_0_valid := 1, io_ptw_resp_valid := 1 },
  { z with io_tlb_req_0_valid := 1, io_ptw_resp_valid := 1, io_ptw_req_0_ready := 1, io_tlb_resp_ready := 1 },
  { z with io_tlb_req_0_valid := 1, io_ptw_resp_valid := 1 },
  z] }
end RTL2LeanProofs
