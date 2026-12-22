import Verification
namespace RTL2LeanProofs
def p17_goal_perf1_witness : Verification.Trace := {
  inputs := [
    { Verification.inputFromWord 0 with io_csr_satp_mode := 8, io_csr_vsatp_mode := 8, io_csr_hgatp_mode := 8, io_req_bits_req_info_source := 1, io_req_bits_req_info_vpn := 8, reset := 1 },
    { Verification.inputFromWord 0 with io_csr_satp_mode := 8, io_csr_vsatp_mode := 8, io_csr_hgatp_mode := 8, io_req_bits_req_info_source := 1, io_req_bits_req_info_vpn := 8, io_req_valid := 1 },
    { Verification.inputFromWord 0 with io_csr_satp_mode := 8, io_csr_vsatp_mode := 8, io_csr_hgatp_mode := 8, io_req_bits_req_info_source := 1, io_req_bits_req_info_vpn := 8 },
    { Verification.inputFromWord 0 with io_csr_satp_mode := 8, io_csr_vsatp_mode := 8, io_csr_hgatp_mode := 8, io_req_bits_req_info_source := 1, io_req_bits_req_info_vpn := 8 },
    { Verification.inputFromWord 0 with io_csr_satp_mode := 8, io_csr_vsatp_mode := 8, io_csr_hgatp_mode := 8, io_req_bits_req_info_source := 1, io_req_bits_req_info_vpn := 8, io_mem_req_ready := 1 }
  ]
}
end RTL2LeanProofs
