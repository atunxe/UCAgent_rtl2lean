import Verification
namespace RTL2LeanProofs
private def idleInput : Model.Inputs := {
  io_csr_hgatp_changed := 0
  io_csr_hgatp_vmid := 0
  io_csr_priv_virt_changed := 0
  io_csr_satp_asid := 0
  io_csr_satp_changed := 0
  io_csr_vsatp_asid := 0
  io_csr_vsatp_changed := 0
  io_ptw_req_0_ready := 0
  io_ptw_resp_bits_s1_addr_low := 0
  io_ptw_resp_bits_s1_af := 0
  io_ptw_resp_bits_s1_entry_asid := 0
  io_ptw_resp_bits_s1_entry_level := 0
  io_ptw_resp_bits_s1_entry_n := 0
  io_ptw_resp_bits_s1_entry_pbmt := 0
  io_ptw_resp_bits_s1_entry_perm_a := 0
  io_ptw_resp_bits_s1_entry_perm_d := 0
  io_ptw_resp_bits_s1_entry_perm_g := 0
  io_ptw_resp_bits_s1_entry_perm_r := 0
  io_ptw_resp_bits_s1_entry_perm_u := 0
  io_ptw_resp_bits_s1_entry_perm_w := 0
  io_ptw_resp_bits_s1_entry_perm_x := 0
  io_ptw_resp_bits_s1_entry_ppn := 0
  io_ptw_resp_bits_s1_entry_tag := 0
  io_ptw_resp_bits_s1_entry_v := 0
  io_ptw_resp_bits_s1_entry_vmid := 0
  io_ptw_resp_bits_s1_pf := 0
  io_ptw_resp_bits_s1_ppn_low_0 := 0
  io_ptw_resp_bits_s1_ppn_low_1 := 0
  io_ptw_resp_bits_s1_ppn_low_2 := 0
  io_ptw_resp_bits_s1_ppn_low_3 := 0
  io_ptw_resp_bits_s1_ppn_low_4 := 0
  io_ptw_resp_bits_s1_ppn_low_5 := 0
  io_ptw_resp_bits_s1_ppn_low_6 := 0
  io_ptw_resp_bits_s1_ppn_low_7 := 0
  io_ptw_resp_bits_s1_pteidx_0 := 0
  io_ptw_resp_bits_s1_pteidx_1 := 0
  io_ptw_resp_bits_s1_pteidx_2 := 0
  io_ptw_resp_bits_s1_pteidx_3 := 0
  io_ptw_resp_bits_s1_pteidx_4 := 0
  io_ptw_resp_bits_s1_pteidx_5 := 0
  io_ptw_resp_bits_s1_pteidx_6 := 0
  io_ptw_resp_bits_s1_pteidx_7 := 0
  io_ptw_resp_bits_s1_valididx_0 := 0
  io_ptw_resp_bits_s1_valididx_1 := 0
  io_ptw_resp_bits_s1_valididx_2 := 0
  io_ptw_resp_bits_s1_valididx_3 := 0
  io_ptw_resp_bits_s1_valididx_4 := 0
  io_ptw_resp_bits_s1_valididx_5 := 0
  io_ptw_resp_bits_s1_valididx_6 := 0
  io_ptw_resp_bits_s1_valididx_7 := 0
  io_ptw_resp_bits_s2_entry_level := 0
  io_ptw_resp_bits_s2_entry_n := 0
  io_ptw_resp_bits_s2_entry_pbmt := 0
  io_ptw_resp_bits_s2_entry_perm_a := 0
  io_ptw_resp_bits_s2_entry_perm_d := 0
  io_ptw_resp_bits_s2_entry_perm_r := 0
  io_ptw_resp_bits_s2_entry_perm_w := 0
  io_ptw_resp_bits_s2_entry_perm_x := 0
  io_ptw_resp_bits_s2_entry_ppn := 0
  io_ptw_resp_bits_s2_entry_tag := 0
  io_ptw_resp_bits_s2_entry_vmid := 0
  io_ptw_resp_bits_s2_gaf := 0
  io_ptw_resp_bits_s2_gpf := 0
  io_ptw_resp_bits_s2xlate := 0
  io_ptw_resp_valid := 0
  io_sfence_valid := 0
  io_tlb_req_0_bits_getGpa := 0
  io_tlb_req_0_bits_s2xlate := 0
  io_tlb_req_0_bits_vpn := 0
  io_tlb_req_0_valid := 0
  reset := 0
}
def p0_goal_ninth_counterexample : Verification.Trace := { inputs := [
  { idleInput with reset := 1, io_ptw_req_0_ready := 1 },
  { idleInput with reset := 1, io_ptw_req_0_ready := 1 },
  { idleInput with io_ptw_req_0_ready := 1 },
  { idleInput with io_ptw_req_0_ready := 1 },
  { idleInput with io_ptw_req_0_ready := 1, io_tlb_req_0_valid := 1, io_tlb_req_0_bits_getGpa := 1 },
  { idleInput with io_ptw_req_0_ready := 1, io_tlb_req_0_valid := 1, io_tlb_req_0_bits_vpn := 1, io_tlb_req_0_bits_getGpa := 1 },
  { idleInput with io_ptw_req_0_ready := 1, io_tlb_req_0_valid := 1, io_tlb_req_0_bits_vpn := 2, io_tlb_req_0_bits_getGpa := 1 },
  { idleInput with io_ptw_req_0_ready := 1, io_tlb_req_0_valid := 1, io_tlb_req_0_bits_vpn := 3, io_tlb_req_0_bits_getGpa := 1 },
  { idleInput with io_ptw_req_0_ready := 1, io_tlb_req_0_valid := 1, io_tlb_req_0_bits_vpn := 4, io_tlb_req_0_bits_getGpa := 1 },
  { idleInput with io_ptw_req_0_ready := 1, io_tlb_req_0_valid := 1, io_tlb_req_0_bits_vpn := 5, io_tlb_req_0_bits_getGpa := 1 },
  { idleInput with io_ptw_req_0_ready := 1, io_tlb_req_0_valid := 1, io_tlb_req_0_bits_vpn := 6, io_tlb_req_0_bits_getGpa := 1 },
  { idleInput with io_ptw_req_0_ready := 1, io_tlb_req_0_valid := 1, io_tlb_req_0_bits_vpn := 7, io_tlb_req_0_bits_getGpa := 1 },
  { idleInput with io_ptw_req_0_ready := 1, io_tlb_req_0_valid := 1, io_tlb_req_0_bits_vpn := 8 },
  { idleInput with io_ptw_req_0_ready := 1 }, { idleInput with io_ptw_req_0_ready := 1 }] }
end RTL2LeanProofs
