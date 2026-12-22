import Verification
namespace RTL2LeanProofs
def p2_goal_overlap_witness : Verification.Trace :=
  { inputs := [default,
    { (default : Model.Inputs) with reset := 1 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_gvpn := 263171, io_sfence_valid := 1 },
    default] }
example : p2_goal_overlap_witness.verifies 2 3 .hit = true := by native_decide
end RTL2LeanProofs
