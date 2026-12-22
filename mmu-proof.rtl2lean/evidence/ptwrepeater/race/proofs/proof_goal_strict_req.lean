import Verification
namespace RTL2LeanProofs
private def z := Verification.inputFromWord 0
def p0_goal_strict_req_counterexample : Verification.Trace := { inputs := [
  { z with reset := 1 },
  { z with reset := 1 },
  z,
  { z with io_sfence_valid := 1 },
  z,
  { z with io_tlb_req_0_valid := 1 },
  z] }
end RTL2LeanProofs
