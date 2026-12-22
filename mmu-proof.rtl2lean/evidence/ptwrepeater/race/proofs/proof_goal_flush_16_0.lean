import Verification
namespace RTL2LeanProofs
private def z := Verification.inputFromWord 0
def p22_goal_flush_16_0_witness : Verification.Trace := { inputs := [
  { z with reset := 1 },
  { z with reset := 1 },
  z,
  { z with io_csr_priv_virt_changed := 1 },
  z,
  z,
  z] }
end RTL2LeanProofs
