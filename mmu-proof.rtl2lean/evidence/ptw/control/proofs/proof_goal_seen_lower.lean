import Verification
namespace RTL2LeanProofs
def p7_goal_seen_lower_witness : Verification.Trace := {
  inputs := [
    { Verification.inputFromWord 0 with io_csr_satp_mode := 8, io_csr_vsatp_mode := 8, io_csr_hgatp_mode := 8, io_req_bits_req_info_source := 1, io_req_bits_req_info_vpn := 8, reset := 1, io_req_bits_l2Hit := 1, io_llptw_ready := 1 },
    { Verification.inputFromWord 0 with io_csr_satp_mode := 8, io_csr_vsatp_mode := 8, io_csr_hgatp_mode := 8, io_req_bits_req_info_source := 1, io_req_bits_req_info_vpn := 8, io_req_valid := 1, io_req_bits_l2Hit := 1, io_llptw_ready := 1 },
    { Verification.inputFromWord 0 with io_csr_satp_mode := 8, io_csr_vsatp_mode := 8, io_csr_hgatp_mode := 8, io_req_bits_req_info_source := 1, io_req_bits_req_info_vpn := 8, io_req_bits_l2Hit := 1, io_llptw_ready := 1 },
    { Verification.inputFromWord 0 with io_csr_satp_mode := 8, io_csr_vsatp_mode := 8, io_csr_hgatp_mode := 8, io_req_bits_req_info_source := 1, io_req_bits_req_info_vpn := 8, io_req_bits_l2Hit := 1, io_llptw_ready := 1 },
    { Verification.inputFromWord 0 with io_csr_satp_mode := 8, io_csr_vsatp_mode := 8, io_csr_hgatp_mode := 8, io_req_bits_req_info_source := 1, io_req_bits_req_info_vpn := 8, io_mem_req_ready := 1, io_req_bits_l2Hit := 1, io_llptw_ready := 1 },
    { Verification.inputFromWord 0 with io_csr_satp_mode := 8, io_csr_vsatp_mode := 8, io_csr_hgatp_mode := 8, io_req_bits_req_info_source := 1, io_req_bits_req_info_vpn := 8, io_mem_req_ready := 1, io_mem_resp_valid := 1, io_mem_resp_bits := 1, io_req_bits_l2Hit := 1, io_llptw_ready := 1 },
    { Verification.inputFromWord 0 with io_csr_satp_mode := 8, io_csr_vsatp_mode := 8, io_csr_hgatp_mode := 8, io_req_bits_req_info_source := 1, io_req_bits_req_info_vpn := 8, io_mem_req_ready := 1, io_mem_resp_bits := 1, io_req_bits_l2Hit := 1, io_llptw_ready := 1 }
  ]
}
end RTL2LeanProofs
