import Verification
namespace RTL2LeanProofs
private def z := Verification.inputFromWord 0
def p11_goal_flush_2_1_witness : Verification.Trace := { inputs := [
  { z with reset := 1 },
  { z with reset := 1 },
  z,
  { z with io_csr_satp_changed := 1 },
  { z with io_tlb_req_0_valid := 1 },
  z,
  z] }
end RTL2LeanProofs
