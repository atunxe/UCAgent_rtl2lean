import Verification
namespace RTL2LeanProofs
def p1_goal_inherit_witness : Verification.Trace :=
  { inputs := [default,
    { (default : Model.Inputs) with reset := 1 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_gvpn := 263171 },
    { (default : Model.Inputs) with io_pmp_resp_ld := 1 },
    { (default : Model.Inputs) with reset := 1 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_bitmapCheck_jmp_bitmap_check := 1, io_req_bits_bitmapCheck_ptes_0 := 83 },
    { (default : Model.Inputs) with io_bitmap_req_ready := 1 },
    default] }
example : p1_goal_inherit_witness.verifies 1 7 .hit = true := by native_decide
end RTL2LeanProofs
