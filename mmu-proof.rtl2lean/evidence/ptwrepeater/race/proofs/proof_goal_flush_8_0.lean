import Verification
namespace RTL2LeanProofs
private def z := Verification.inputFromWord 0
def p18_goal_flush_8_0_witness : Verification.Trace := { inputs := [
  { z with reset := 1 },
  { z with reset := 1 },
  z,
  { z with io_csr_hgatp_changed := 1 },
  z,
  z,
  z] }
end RTL2LeanProofs
