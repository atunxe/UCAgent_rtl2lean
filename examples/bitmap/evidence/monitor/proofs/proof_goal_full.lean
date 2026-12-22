import Verification
namespace RTL2LeanProofs
def p2_goal_full_witness : Verification.Trace := { inputs := [
  { (default : Model.Inputs) with reset := 1 },
  default,
  { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 0, io_req_bits_bmppn := 0, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
  { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 1, io_req_bits_bmppn := 64, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
  { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 2, io_req_bits_bmppn := 128, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
  { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 3, io_req_bits_bmppn := 192, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
  { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 4, io_req_bits_bmppn := 256, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
  { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 5, io_req_bits_bmppn := 320, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
  { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 6, io_req_bits_bmppn := 384, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
  { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 7, io_req_bits_bmppn := 448, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
  { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 0, io_req_bits_bmppn := 512, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 }] }
end RTL2LeanProofs
