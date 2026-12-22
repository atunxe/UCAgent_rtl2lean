import Verification
namespace RTL2LeanProofs
def p1_goal_control_witness : Verification.Trace where
  inputs := (List.range 12).map fun n => { reset := BitVec.ofBool (n == 0), issue := 0 }
example : p1_goal_control_witness.verifies 1 11 .hit = true := by native_decide
end RTL2LeanProofs
