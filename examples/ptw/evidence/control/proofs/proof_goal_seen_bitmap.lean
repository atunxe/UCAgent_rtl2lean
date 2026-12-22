import Verification
namespace RTL2LeanProofs
def p9_goal_seen_bitmap_witness : Verification.Trace := {
  inputs := [
    { Verification.inputFromWord 0 with io_csr_satp_mode := 8, io_csr_vsatp_mode := 8, io_csr_hgatp_mode := 8, io_req_bits_req_info_source := 1, io_req_bits_req_info_vpn := 8, reset := 1, io_csr_mbmc_BME := 1, io_bitmap_req_ready := 1, io_bitmap_resp_bits_cf := 1 },
    { Verification.inputFromWord 0 with io_csr_satp_mode := 8, io_csr_vsatp_mode := 8, io_csr_hgatp_mode := 8, io_req_bits_req_info_source := 1, io_req_bits_req_info_vpn := 8, io_req_valid := 1, io_csr_mbmc_BME := 1, io_bitmap_req_ready := 1, io_bitmap_resp_bits_cf := 1 },
    { Verification.inputFromWord 0 with io_csr_satp_mode := 8, io_csr_vsatp_mode := 8, io_csr_hgatp_mode := 8, io_req_bits_req_info_source := 1, io_req_bits_req_info_vpn := 8, io_csr_mbmc_BME := 1, io_bitmap_req_ready := 1, io_bitmap_resp_bits_cf := 1 },
    { Verification.inputFromWord 0 with io_csr_satp_mode := 8, io_csr_vsatp_mode := 8, io_csr_hgatp_mode := 8, io_req_bits_req_info_source := 1, io_req_bits_req_info_vpn := 8, io_csr_mbmc_BME := 1, io_bitmap_req_ready := 1, io_bitmap_resp_bits_cf := 1 },
    { Verification.inputFromWord 0 with io_csr_satp_mode := 8, io_csr_vsatp_mode := 8, io_csr_hgatp_mode := 8, io_req_bits_req_info_source := 1, io_req_bits_req_info_vpn := 8, io_mem_req_ready := 1, io_csr_mbmc_BME := 1, io_bitmap_req_ready := 1, io_bitmap_resp_bits_cf := 1 },
    { Verification.inputFromWord 0 with io_csr_satp_mode := 8, io_csr_vsatp_mode := 8, io_csr_hgatp_mode := 8, io_req_bits_req_info_source := 1, io_req_bits_req_info_vpn := 8, io_mem_req_ready := 1, io_mem_resp_valid := 1, io_mem_resp_bits := 195, io_csr_mbmc_BME := 1, io_bitmap_req_ready := 1, io_bitmap_resp_bits_cf := 1 },
    { Verification.inputFromWord 0 with io_csr_satp_mode := 8, io_csr_vsatp_mode := 8, io_csr_hgatp_mode := 8, io_req_bits_req_info_source := 1, io_req_bits_req_info_vpn := 8, io_mem_req_ready := 1, io_mem_resp_bits := 195, io_csr_mbmc_BME := 1, io_bitmap_req_ready := 1, io_bitmap_resp_bits_cf := 1 },
    { Verification.inputFromWord 0 with io_csr_satp_mode := 8, io_csr_vsatp_mode := 8, io_csr_hgatp_mode := 8, io_req_bits_req_info_source := 1, io_req_bits_req_info_vpn := 8, io_mem_req_ready := 1, io_mem_resp_bits := 195, io_csr_mbmc_BME := 1, io_bitmap_req_ready := 1, io_bitmap_resp_bits_cf := 1 },
    { Verification.inputFromWord 0 with io_csr_satp_mode := 8, io_csr_vsatp_mode := 8, io_csr_hgatp_mode := 8, io_req_bits_req_info_source := 1, io_req_bits_req_info_vpn := 8, io_mem_req_ready := 1, io_mem_resp_bits := 195, io_csr_mbmc_BME := 1, io_bitmap_req_ready := 1, io_bitmap_resp_valid := 1, io_bitmap_resp_bits_cf := 1 },
    { Verification.inputFromWord 0 with io_csr_satp_mode := 8, io_csr_vsatp_mode := 8, io_csr_hgatp_mode := 8, io_req_bits_req_info_source := 1, io_req_bits_req_info_vpn := 8, io_mem_req_ready := 1, io_mem_resp_bits := 195, io_resp_ready := 1, io_csr_mbmc_BME := 1, io_bitmap_req_ready := 1, io_bitmap_resp_bits_cf := 1 }
  ]
}
end RTL2LeanProofs
