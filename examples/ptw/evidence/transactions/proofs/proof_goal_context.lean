import Verification
namespace RTL2LeanProofs
def p2_goal_context_counterexample : Verification.Trace := {
  inputs := [
    { Verification.inputFromWord 0 with io_csr_satp_mode := 8, io_csr_vsatp_mode := 8, io_csr_hgatp_mode := 8, io_req_bits_req_info_source := 1, io_req_bits_req_info_vpn := 8, reset := 1 },
    { Verification.inputFromWord 0 with io_csr_satp_mode := 8, io_csr_vsatp_mode := 8, io_csr_hgatp_mode := 8, io_req_bits_req_info_source := 1, io_req_bits_req_info_vpn := 16, io_req_valid := 1 },
    { Verification.inputFromWord 0 with io_csr_satp_mode := 8, io_csr_vsatp_mode := 8, io_csr_hgatp_mode := 8, io_req_bits_req_info_source := 1, io_req_bits_req_info_vpn := 8 },
    { Verification.inputFromWord 0 with io_csr_satp_mode := 8, io_csr_vsatp_mode := 8, io_csr_hgatp_mode := 8, io_req_bits_req_info_source := 1, io_req_bits_req_info_vpn := 8, io_sfence_valid := 1 },
    { Verification.inputFromWord 0 with io_csr_satp_mode := 8, io_csr_vsatp_mode := 8, io_csr_hgatp_mode := 8, io_req_bits_req_info_source := 1, io_req_bits_req_info_vpn := 8, io_req_valid := 1, io_req_bits_stage1Hit := 1, io_req_bits_req_info_s2xlate := 3, io_req_bits_stage1_pteidx_0 := 1, io_req_bits_stage1_entry_0_tag := 1, io_req_bits_stage1_entry_0_v := 1, io_req_bits_stage1_entry_0_perm_r := 1, io_req_bits_stage1_entry_0_perm_a := 1, io_hptw_req_ready := 1, io_hptw_resp_bits_h_resp_entry_perm_r := 1 },
    { Verification.inputFromWord 0 with io_csr_satp_mode := 8, io_csr_vsatp_mode := 8, io_csr_hgatp_mode := 8, io_req_bits_req_info_source := 1, io_req_bits_req_info_vpn := 8, io_req_bits_stage1Hit := 1, io_req_bits_req_info_s2xlate := 3, io_req_bits_stage1_pteidx_0 := 1, io_req_bits_stage1_entry_0_tag := 1, io_req_bits_stage1_entry_0_v := 1, io_req_bits_stage1_entry_0_perm_r := 1, io_req_bits_stage1_entry_0_perm_a := 1, io_hptw_req_ready := 1, io_hptw_resp_bits_h_resp_entry_perm_r := 1 }
  ]
}
end RTL2LeanProofs
