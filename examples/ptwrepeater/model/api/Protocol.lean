import Runtime

namespace Model

set_option linter.unusedVariables false

structure Inputs where
  «io_csr_hgatp_changed» : BitVec 1
  «io_csr_priv_virt_changed» : BitVec 1
  «io_csr_satp_changed» : BitVec 1
  «io_csr_vsatp_changed» : BitVec 1
  «io_ptw_req_0_ready» : BitVec 1
  «io_ptw_resp_bits_s1_addr_low» : BitVec 3
  «io_ptw_resp_bits_s1_af» : BitVec 1
  «io_ptw_resp_bits_s1_entry_asid» : BitVec 16
  «io_ptw_resp_bits_s1_entry_level» : BitVec 2
  «io_ptw_resp_bits_s1_entry_n» : BitVec 1
  «io_ptw_resp_bits_s1_entry_pbmt» : BitVec 2
  «io_ptw_resp_bits_s1_entry_perm_a» : BitVec 1
  «io_ptw_resp_bits_s1_entry_perm_d» : BitVec 1
  «io_ptw_resp_bits_s1_entry_perm_g» : BitVec 1
  «io_ptw_resp_bits_s1_entry_perm_r» : BitVec 1
  «io_ptw_resp_bits_s1_entry_perm_u» : BitVec 1
  «io_ptw_resp_bits_s1_entry_perm_w» : BitVec 1
  «io_ptw_resp_bits_s1_entry_perm_x» : BitVec 1
  «io_ptw_resp_bits_s1_entry_ppn» : BitVec 41
  «io_ptw_resp_bits_s1_entry_tag» : BitVec 35
  «io_ptw_resp_bits_s1_entry_v» : BitVec 1
  «io_ptw_resp_bits_s1_entry_vmid» : BitVec 14
  «io_ptw_resp_bits_s1_pf» : BitVec 1
  «io_ptw_resp_bits_s1_ppn_low_0» : BitVec 3
  «io_ptw_resp_bits_s1_ppn_low_1» : BitVec 3
  «io_ptw_resp_bits_s1_ppn_low_2» : BitVec 3
  «io_ptw_resp_bits_s1_ppn_low_3» : BitVec 3
  «io_ptw_resp_bits_s1_ppn_low_4» : BitVec 3
  «io_ptw_resp_bits_s1_ppn_low_5» : BitVec 3
  «io_ptw_resp_bits_s1_ppn_low_6» : BitVec 3
  «io_ptw_resp_bits_s1_ppn_low_7» : BitVec 3
  «io_ptw_resp_bits_s1_pteidx_0» : BitVec 1
  «io_ptw_resp_bits_s1_pteidx_1» : BitVec 1
  «io_ptw_resp_bits_s1_pteidx_2» : BitVec 1
  «io_ptw_resp_bits_s1_pteidx_3» : BitVec 1
  «io_ptw_resp_bits_s1_pteidx_4» : BitVec 1
  «io_ptw_resp_bits_s1_pteidx_5» : BitVec 1
  «io_ptw_resp_bits_s1_pteidx_6» : BitVec 1
  «io_ptw_resp_bits_s1_pteidx_7» : BitVec 1
  «io_ptw_resp_bits_s1_valididx_0» : BitVec 1
  «io_ptw_resp_bits_s1_valididx_1» : BitVec 1
  «io_ptw_resp_bits_s1_valididx_2» : BitVec 1
  «io_ptw_resp_bits_s1_valididx_3» : BitVec 1
  «io_ptw_resp_bits_s1_valididx_4» : BitVec 1
  «io_ptw_resp_bits_s1_valididx_5» : BitVec 1
  «io_ptw_resp_bits_s1_valididx_6» : BitVec 1
  «io_ptw_resp_bits_s1_valididx_7» : BitVec 1
  «io_ptw_resp_bits_s2_entry_level» : BitVec 2
  «io_ptw_resp_bits_s2_entry_n» : BitVec 1
  «io_ptw_resp_bits_s2_entry_pbmt» : BitVec 2
  «io_ptw_resp_bits_s2_entry_perm_a» : BitVec 1
  «io_ptw_resp_bits_s2_entry_perm_d» : BitVec 1
  «io_ptw_resp_bits_s2_entry_perm_r» : BitVec 1
  «io_ptw_resp_bits_s2_entry_perm_w» : BitVec 1
  «io_ptw_resp_bits_s2_entry_perm_x» : BitVec 1
  «io_ptw_resp_bits_s2_entry_ppn» : BitVec 38
  «io_ptw_resp_bits_s2_entry_tag» : BitVec 38
  «io_ptw_resp_bits_s2_entry_vmid» : BitVec 14
  «io_ptw_resp_bits_s2_gaf» : BitVec 1
  «io_ptw_resp_bits_s2_gpf» : BitVec 1
  «io_ptw_resp_bits_s2xlate» : BitVec 2
  «io_ptw_resp_valid» : BitVec 1
  «io_sfence_valid» : BitVec 1
  «io_tlb_req_0_bits_s2xlate» : BitVec 2
  «io_tlb_req_0_bits_vpn» : BitVec 38
  «io_tlb_req_0_valid» : BitVec 1
  «io_tlb_resp_ready» : BitVec 1
  «reset» : BitVec 1
  deriving Repr, Inhabited

structure Outputs where
  «io_ptw_req_0_bits_s2xlate» : BitVec 2
  «io_ptw_req_0_bits_vpn» : BitVec 38
  «io_ptw_req_0_valid» : BitVec 1
  «io_ptw_resp_ready» : BitVec 1
  «io_tlb_req_0_ready» : BitVec 1
  «io_tlb_resp_bits_s1_addr_low» : BitVec 3
  «io_tlb_resp_bits_s1_af» : BitVec 1
  «io_tlb_resp_bits_s1_entry_asid» : BitVec 16
  «io_tlb_resp_bits_s1_entry_level» : BitVec 2
  «io_tlb_resp_bits_s1_entry_n» : BitVec 1
  «io_tlb_resp_bits_s1_entry_pbmt» : BitVec 2
  «io_tlb_resp_bits_s1_entry_perm_a» : BitVec 1
  «io_tlb_resp_bits_s1_entry_perm_d» : BitVec 1
  «io_tlb_resp_bits_s1_entry_perm_g» : BitVec 1
  «io_tlb_resp_bits_s1_entry_perm_r» : BitVec 1
  «io_tlb_resp_bits_s1_entry_perm_u» : BitVec 1
  «io_tlb_resp_bits_s1_entry_perm_w» : BitVec 1
  «io_tlb_resp_bits_s1_entry_perm_x» : BitVec 1
  «io_tlb_resp_bits_s1_entry_ppn» : BitVec 41
  «io_tlb_resp_bits_s1_entry_tag» : BitVec 35
  «io_tlb_resp_bits_s1_entry_v» : BitVec 1
  «io_tlb_resp_bits_s1_entry_vmid» : BitVec 14
  «io_tlb_resp_bits_s1_pf» : BitVec 1
  «io_tlb_resp_bits_s1_ppn_low_0» : BitVec 3
  «io_tlb_resp_bits_s1_ppn_low_1» : BitVec 3
  «io_tlb_resp_bits_s1_ppn_low_2» : BitVec 3
  «io_tlb_resp_bits_s1_ppn_low_3» : BitVec 3
  «io_tlb_resp_bits_s1_ppn_low_4» : BitVec 3
  «io_tlb_resp_bits_s1_ppn_low_5» : BitVec 3
  «io_tlb_resp_bits_s1_ppn_low_6» : BitVec 3
  «io_tlb_resp_bits_s1_ppn_low_7» : BitVec 3
  «io_tlb_resp_bits_s1_pteidx_0» : BitVec 1
  «io_tlb_resp_bits_s1_pteidx_1» : BitVec 1
  «io_tlb_resp_bits_s1_pteidx_2» : BitVec 1
  «io_tlb_resp_bits_s1_pteidx_3» : BitVec 1
  «io_tlb_resp_bits_s1_pteidx_4» : BitVec 1
  «io_tlb_resp_bits_s1_pteidx_5» : BitVec 1
  «io_tlb_resp_bits_s1_pteidx_6» : BitVec 1
  «io_tlb_resp_bits_s1_pteidx_7» : BitVec 1
  «io_tlb_resp_bits_s1_valididx_0» : BitVec 1
  «io_tlb_resp_bits_s1_valididx_1» : BitVec 1
  «io_tlb_resp_bits_s1_valididx_2» : BitVec 1
  «io_tlb_resp_bits_s1_valididx_3» : BitVec 1
  «io_tlb_resp_bits_s1_valididx_4» : BitVec 1
  «io_tlb_resp_bits_s1_valididx_5» : BitVec 1
  «io_tlb_resp_bits_s1_valididx_6» : BitVec 1
  «io_tlb_resp_bits_s1_valididx_7» : BitVec 1
  «io_tlb_resp_bits_s2_entry_level» : BitVec 2
  «io_tlb_resp_bits_s2_entry_n» : BitVec 1
  «io_tlb_resp_bits_s2_entry_pbmt» : BitVec 2
  «io_tlb_resp_bits_s2_entry_perm_a» : BitVec 1
  «io_tlb_resp_bits_s2_entry_perm_d» : BitVec 1
  «io_tlb_resp_bits_s2_entry_perm_r» : BitVec 1
  «io_tlb_resp_bits_s2_entry_perm_w» : BitVec 1
  «io_tlb_resp_bits_s2_entry_perm_x» : BitVec 1
  «io_tlb_resp_bits_s2_entry_ppn» : BitVec 38
  «io_tlb_resp_bits_s2_entry_tag» : BitVec 38
  «io_tlb_resp_bits_s2_entry_vmid» : BitVec 14
  «io_tlb_resp_bits_s2_gaf» : BitVec 1
  «io_tlb_resp_bits_s2_gpf» : BitVec 1
  «io_tlb_resp_bits_s2xlate» : BitVec 2
  «io_tlb_resp_valid» : BitVec 1
  deriving Repr, Inhabited

structure State where
  regs : BitVec 628

structure Frame where
  outputs : Outputs
  events : Array RTL2Lean.Event
  enabledAssertions : Array Bool
  deriving Repr, Inhabited

private def wireInit_0 (input : Inputs) (state : State) : Array Bool := #[false, true, input.«io_csr_hgatp_changed».getLsbD 0, input.«io_csr_priv_virt_changed».getLsbD 0, input.«io_csr_satp_changed».getLsbD 0, input.«io_csr_vsatp_changed».getLsbD 0, input.«io_ptw_req_0_ready».getLsbD 0, input.«io_ptw_resp_bits_s1_addr_low».getLsbD 0, input.«io_ptw_resp_bits_s1_addr_low».getLsbD 1, input.«io_ptw_resp_bits_s1_addr_low».getLsbD 2, input.«io_ptw_resp_bits_s1_af».getLsbD 0, input.«io_ptw_resp_bits_s1_entry_asid».getLsbD 0, input.«io_ptw_resp_bits_s1_entry_asid».getLsbD 1, input.«io_ptw_resp_bits_s1_entry_asid».getLsbD 2, input.«io_ptw_resp_bits_s1_entry_asid».getLsbD 3, input.«io_ptw_resp_bits_s1_entry_asid».getLsbD 4, input.«io_ptw_resp_bits_s1_entry_asid».getLsbD 5, input.«io_ptw_resp_bits_s1_entry_asid».getLsbD 6, input.«io_ptw_resp_bits_s1_entry_asid».getLsbD 7, input.«io_ptw_resp_bits_s1_entry_asid».getLsbD 8, input.«io_ptw_resp_bits_s1_entry_asid».getLsbD 9, input.«io_ptw_resp_bits_s1_entry_asid».getLsbD 10, input.«io_ptw_resp_bits_s1_entry_asid».getLsbD 11, input.«io_ptw_resp_bits_s1_entry_asid».getLsbD 12, input.«io_ptw_resp_bits_s1_entry_asid».getLsbD 13, input.«io_ptw_resp_bits_s1_entry_asid».getLsbD 14, input.«io_ptw_resp_bits_s1_entry_asid».getLsbD 15, input.«io_ptw_resp_bits_s1_entry_level».getLsbD 0, input.«io_ptw_resp_bits_s1_entry_level».getLsbD 1, input.«io_ptw_resp_bits_s1_entry_n».getLsbD 0, input.«io_ptw_resp_bits_s1_entry_pbmt».getLsbD 0, input.«io_ptw_resp_bits_s1_entry_pbmt».getLsbD 1, input.«io_ptw_resp_bits_s1_entry_perm_a».getLsbD 0, input.«io_ptw_resp_bits_s1_entry_perm_d».getLsbD 0, input.«io_ptw_resp_bits_s1_entry_perm_g».getLsbD 0, input.«io_ptw_resp_bits_s1_entry_perm_r».getLsbD 0, input.«io_ptw_resp_bits_s1_entry_perm_u».getLsbD 0, input.«io_ptw_resp_bits_s1_entry_perm_w».getLsbD 0, input.«io_ptw_resp_bits_s1_entry_perm_x».getLsbD 0, input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 0, input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 1, input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 2, input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 3, input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 4, input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 5, input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 6, input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 7, input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 8, input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 9, input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 10, input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 11, input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 12, input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 13, input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 14, input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 15, input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 16, input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 17, input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 18, input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 19, input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 20, input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 21, input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 22, input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 23, input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 24, input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 25, input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 26, input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 27, input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 28, input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 29, input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 30, input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 31, input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 32, input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 33, input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 34, input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 35, input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 36, input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 37, input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 38, input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 39, input.«io_ptw_resp_bits_s1_entry_ppn».getLsbD 40, input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 0, input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 1, input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 2, input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 3, input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 4, input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 5, input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 6, input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 7, input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 8, input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 9, input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 10, input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 11, input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 12, input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 13, input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 14, input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 15, input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 16, input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 17, input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 18, input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 19, input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 20, input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 21, input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 22, input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 23, input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 24, input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 25, input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 26, input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 27, input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 28, input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 29, input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 30, input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 31, input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 32, input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 33, input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 34, input.«io_ptw_resp_bits_s1_entry_v».getLsbD 0, input.«io_ptw_resp_bits_s1_entry_vmid».getLsbD 0, input.«io_ptw_resp_bits_s1_entry_vmid».getLsbD 1, input.«io_ptw_resp_bits_s1_entry_vmid».getLsbD 2, input.«io_ptw_resp_bits_s1_entry_vmid».getLsbD 3, input.«io_ptw_resp_bits_s1_entry_vmid».getLsbD 4, input.«io_ptw_resp_bits_s1_entry_vmid».getLsbD 5, input.«io_ptw_resp_bits_s1_entry_vmid».getLsbD 6, input.«io_ptw_resp_bits_s1_entry_vmid».getLsbD 7, input.«io_ptw_resp_bits_s1_entry_vmid».getLsbD 8, input.«io_ptw_resp_bits_s1_entry_vmid».getLsbD 9, input.«io_ptw_resp_bits_s1_entry_vmid».getLsbD 10, input.«io_ptw_resp_bits_s1_entry_vmid».getLsbD 11, input.«io_ptw_resp_bits_s1_entry_vmid».getLsbD 12, input.«io_ptw_resp_bits_s1_entry_vmid».getLsbD 13, input.«io_ptw_resp_bits_s1_pf».getLsbD 0, input.«io_ptw_resp_bits_s1_ppn_low_0».getLsbD 0, input.«io_ptw_resp_bits_s1_ppn_low_0».getLsbD 1, input.«io_ptw_resp_bits_s1_ppn_low_0».getLsbD 2, input.«io_ptw_resp_bits_s1_ppn_low_1».getLsbD 0, input.«io_ptw_resp_bits_s1_ppn_low_1».getLsbD 1, input.«io_ptw_resp_bits_s1_ppn_low_1».getLsbD 2, input.«io_ptw_resp_bits_s1_ppn_low_2».getLsbD 0, input.«io_ptw_resp_bits_s1_ppn_low_2».getLsbD 1, input.«io_ptw_resp_bits_s1_ppn_low_2».getLsbD 2, input.«io_ptw_resp_bits_s1_ppn_low_3».getLsbD 0, input.«io_ptw_resp_bits_s1_ppn_low_3».getLsbD 1, input.«io_ptw_resp_bits_s1_ppn_low_3».getLsbD 2, input.«io_ptw_resp_bits_s1_ppn_low_4».getLsbD 0, input.«io_ptw_resp_bits_s1_ppn_low_4».getLsbD 1, input.«io_ptw_resp_bits_s1_ppn_low_4».getLsbD 2, input.«io_ptw_resp_bits_s1_ppn_low_5».getLsbD 0, input.«io_ptw_resp_bits_s1_ppn_low_5».getLsbD 1, input.«io_ptw_resp_bits_s1_ppn_low_5».getLsbD 2, input.«io_ptw_resp_bits_s1_ppn_low_6».getLsbD 0, input.«io_ptw_resp_bits_s1_ppn_low_6».getLsbD 1, input.«io_ptw_resp_bits_s1_ppn_low_6».getLsbD 2, input.«io_ptw_resp_bits_s1_ppn_low_7».getLsbD 0, input.«io_ptw_resp_bits_s1_ppn_low_7».getLsbD 1, input.«io_ptw_resp_bits_s1_ppn_low_7».getLsbD 2, input.«io_ptw_resp_bits_s1_pteidx_0».getLsbD 0, input.«io_ptw_resp_bits_s1_pteidx_1».getLsbD 0, input.«io_ptw_resp_bits_s1_pteidx_2».getLsbD 0, input.«io_ptw_resp_bits_s1_pteidx_3».getLsbD 0, input.«io_ptw_resp_bits_s1_pteidx_4».getLsbD 0, input.«io_ptw_resp_bits_s1_pteidx_5».getLsbD 0, input.«io_ptw_resp_bits_s1_pteidx_6».getLsbD 0, input.«io_ptw_resp_bits_s1_pteidx_7».getLsbD 0, input.«io_ptw_resp_bits_s1_valididx_0».getLsbD 0, input.«io_ptw_resp_bits_s1_valididx_1».getLsbD 0, input.«io_ptw_resp_bits_s1_valididx_2».getLsbD 0, input.«io_ptw_resp_bits_s1_valididx_3».getLsbD 0, input.«io_ptw_resp_bits_s1_valididx_4».getLsbD 0, input.«io_ptw_resp_bits_s1_valididx_5».getLsbD 0, input.«io_ptw_resp_bits_s1_valididx_6».getLsbD 0, input.«io_ptw_resp_bits_s1_valididx_7».getLsbD 0, input.«io_ptw_resp_bits_s2_entry_level».getLsbD 0, input.«io_ptw_resp_bits_s2_entry_level».getLsbD 1, input.«io_ptw_resp_bits_s2_entry_n».getLsbD 0, input.«io_ptw_resp_bits_s2_entry_pbmt».getLsbD 0, input.«io_ptw_resp_bits_s2_entry_pbmt».getLsbD 1, input.«io_ptw_resp_bits_s2_entry_perm_a».getLsbD 0, input.«io_ptw_resp_bits_s2_entry_perm_d».getLsbD 0, input.«io_ptw_resp_bits_s2_entry_perm_r».getLsbD 0, input.«io_ptw_resp_bits_s2_entry_perm_w».getLsbD 0, input.«io_ptw_resp_bits_s2_entry_perm_x».getLsbD 0, input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 0, input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 1, input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 2, input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 3, input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 4, input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 5, input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 6, input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 7, input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 8, input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 9, input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 10, input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 11, input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 12, input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 13, input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 14, input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 15, input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 16, input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 17, input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 18, input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 19, input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 20, input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 21, input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 22, input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 23, input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 24, input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 25, input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 26, input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 27, input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 28, input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 29, input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 30, input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 31, input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 32, input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 33, input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 34, input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 35, input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 36, input.«io_ptw_resp_bits_s2_entry_ppn».getLsbD 37, input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 0, input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 1, input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 2, input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 3, input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 4, input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 5, input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 6, input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 7, input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 8, input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 9, input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 10, input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 11, input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 12, input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 13, input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 14, input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 15, input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 16, input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 17, input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 18, input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 19, input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 20, input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 21, input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 22, input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 23, input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 24, input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 25, input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 26, input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 27, input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 28, input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 29, input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 30, input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 31, input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 32, input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 33, input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 34, input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 35, input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 36]

private def wireInit_1 (input : Inputs) (state : State) : Array Bool := #[input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 37, input.«io_ptw_resp_bits_s2_entry_vmid».getLsbD 0, input.«io_ptw_resp_bits_s2_entry_vmid».getLsbD 1, input.«io_ptw_resp_bits_s2_entry_vmid».getLsbD 2, input.«io_ptw_resp_bits_s2_entry_vmid».getLsbD 3, input.«io_ptw_resp_bits_s2_entry_vmid».getLsbD 4, input.«io_ptw_resp_bits_s2_entry_vmid».getLsbD 5, input.«io_ptw_resp_bits_s2_entry_vmid».getLsbD 6, input.«io_ptw_resp_bits_s2_entry_vmid».getLsbD 7, input.«io_ptw_resp_bits_s2_entry_vmid».getLsbD 8, input.«io_ptw_resp_bits_s2_entry_vmid».getLsbD 9, input.«io_ptw_resp_bits_s2_entry_vmid».getLsbD 10, input.«io_ptw_resp_bits_s2_entry_vmid».getLsbD 11, input.«io_ptw_resp_bits_s2_entry_vmid».getLsbD 12, input.«io_ptw_resp_bits_s2_entry_vmid».getLsbD 13, input.«io_ptw_resp_bits_s2_gaf».getLsbD 0, input.«io_ptw_resp_bits_s2_gpf».getLsbD 0, input.«io_ptw_resp_bits_s2xlate».getLsbD 0, input.«io_ptw_resp_bits_s2xlate».getLsbD 1, input.«io_ptw_resp_valid».getLsbD 0, input.«io_sfence_valid».getLsbD 0, input.«io_tlb_req_0_bits_s2xlate».getLsbD 0, input.«io_tlb_req_0_bits_s2xlate».getLsbD 1, input.«io_tlb_req_0_bits_vpn».getLsbD 0, input.«io_tlb_req_0_bits_vpn».getLsbD 1, input.«io_tlb_req_0_bits_vpn».getLsbD 2, input.«io_tlb_req_0_bits_vpn».getLsbD 3, input.«io_tlb_req_0_bits_vpn».getLsbD 4, input.«io_tlb_req_0_bits_vpn».getLsbD 5, input.«io_tlb_req_0_bits_vpn».getLsbD 6, input.«io_tlb_req_0_bits_vpn».getLsbD 7, input.«io_tlb_req_0_bits_vpn».getLsbD 8, input.«io_tlb_req_0_bits_vpn».getLsbD 9, input.«io_tlb_req_0_bits_vpn».getLsbD 10, input.«io_tlb_req_0_bits_vpn».getLsbD 11, input.«io_tlb_req_0_bits_vpn».getLsbD 12, input.«io_tlb_req_0_bits_vpn».getLsbD 13, input.«io_tlb_req_0_bits_vpn».getLsbD 14, input.«io_tlb_req_0_bits_vpn».getLsbD 15, input.«io_tlb_req_0_bits_vpn».getLsbD 16, input.«io_tlb_req_0_bits_vpn».getLsbD 17, input.«io_tlb_req_0_bits_vpn».getLsbD 18, input.«io_tlb_req_0_bits_vpn».getLsbD 19, input.«io_tlb_req_0_bits_vpn».getLsbD 20, input.«io_tlb_req_0_bits_vpn».getLsbD 21, input.«io_tlb_req_0_bits_vpn».getLsbD 22, input.«io_tlb_req_0_bits_vpn».getLsbD 23, input.«io_tlb_req_0_bits_vpn».getLsbD 24, input.«io_tlb_req_0_bits_vpn».getLsbD 25, input.«io_tlb_req_0_bits_vpn».getLsbD 26, input.«io_tlb_req_0_bits_vpn».getLsbD 27, input.«io_tlb_req_0_bits_vpn».getLsbD 28, input.«io_tlb_req_0_bits_vpn».getLsbD 29, input.«io_tlb_req_0_bits_vpn».getLsbD 30, input.«io_tlb_req_0_bits_vpn».getLsbD 31, input.«io_tlb_req_0_bits_vpn».getLsbD 32, input.«io_tlb_req_0_bits_vpn».getLsbD 33, input.«io_tlb_req_0_bits_vpn».getLsbD 34, input.«io_tlb_req_0_bits_vpn».getLsbD 35, input.«io_tlb_req_0_bits_vpn».getLsbD 36, input.«io_tlb_req_0_bits_vpn».getLsbD 37, input.«io_tlb_req_0_valid».getLsbD 0, input.«io_tlb_resp_ready».getLsbD 0, input.«reset».getLsbD 0, state.regs.getLsbD 0, state.regs.getLsbD 1, state.regs.getLsbD 2, state.regs.getLsbD 3, state.regs.getLsbD 4, state.regs.getLsbD 5, state.regs.getLsbD 6, state.regs.getLsbD 7, state.regs.getLsbD 8, state.regs.getLsbD 9, state.regs.getLsbD 10, state.regs.getLsbD 11, state.regs.getLsbD 12, state.regs.getLsbD 13, state.regs.getLsbD 14, state.regs.getLsbD 15, state.regs.getLsbD 16, state.regs.getLsbD 17, state.regs.getLsbD 18, state.regs.getLsbD 19, state.regs.getLsbD 20, state.regs.getLsbD 21, state.regs.getLsbD 22, state.regs.getLsbD 23, state.regs.getLsbD 24, state.regs.getLsbD 25, state.regs.getLsbD 26, state.regs.getLsbD 27, state.regs.getLsbD 28, state.regs.getLsbD 29, state.regs.getLsbD 30, state.regs.getLsbD 31, state.regs.getLsbD 32, state.regs.getLsbD 33, state.regs.getLsbD 34, state.regs.getLsbD 35, state.regs.getLsbD 36, state.regs.getLsbD 37, state.regs.getLsbD 38, state.regs.getLsbD 39, state.regs.getLsbD 40, state.regs.getLsbD 41, state.regs.getLsbD 42, state.regs.getLsbD 43, state.regs.getLsbD 44, state.regs.getLsbD 45, state.regs.getLsbD 46, state.regs.getLsbD 47, state.regs.getLsbD 48, state.regs.getLsbD 49, state.regs.getLsbD 50, state.regs.getLsbD 51, state.regs.getLsbD 52, state.regs.getLsbD 53, state.regs.getLsbD 54, state.regs.getLsbD 55, state.regs.getLsbD 56, state.regs.getLsbD 57, state.regs.getLsbD 58, state.regs.getLsbD 59, state.regs.getLsbD 60, state.regs.getLsbD 61, state.regs.getLsbD 62, state.regs.getLsbD 63, state.regs.getLsbD 64, state.regs.getLsbD 65, state.regs.getLsbD 66, state.regs.getLsbD 67, state.regs.getLsbD 68, state.regs.getLsbD 69, state.regs.getLsbD 70, state.regs.getLsbD 71, state.regs.getLsbD 72, state.regs.getLsbD 73, state.regs.getLsbD 74, state.regs.getLsbD 75, state.regs.getLsbD 76, state.regs.getLsbD 77, state.regs.getLsbD 78, state.regs.getLsbD 79, state.regs.getLsbD 80, state.regs.getLsbD 81, state.regs.getLsbD 82, state.regs.getLsbD 83, state.regs.getLsbD 84, state.regs.getLsbD 85, state.regs.getLsbD 86, state.regs.getLsbD 87, state.regs.getLsbD 88, state.regs.getLsbD 89, state.regs.getLsbD 90, state.regs.getLsbD 91, state.regs.getLsbD 92, state.regs.getLsbD 93, state.regs.getLsbD 94, state.regs.getLsbD 95, state.regs.getLsbD 96, state.regs.getLsbD 97, state.regs.getLsbD 98, state.regs.getLsbD 99, state.regs.getLsbD 100, state.regs.getLsbD 101, state.regs.getLsbD 102, state.regs.getLsbD 103, state.regs.getLsbD 104, state.regs.getLsbD 105, state.regs.getLsbD 106, state.regs.getLsbD 107, state.regs.getLsbD 108, state.regs.getLsbD 109, state.regs.getLsbD 110, state.regs.getLsbD 111, state.regs.getLsbD 112, state.regs.getLsbD 113, state.regs.getLsbD 114, state.regs.getLsbD 115, state.regs.getLsbD 116, state.regs.getLsbD 117, state.regs.getLsbD 118, state.regs.getLsbD 119, state.regs.getLsbD 120, state.regs.getLsbD 121, state.regs.getLsbD 122, state.regs.getLsbD 123, state.regs.getLsbD 124, state.regs.getLsbD 125, state.regs.getLsbD 126, state.regs.getLsbD 127, state.regs.getLsbD 128, state.regs.getLsbD 129, state.regs.getLsbD 130, state.regs.getLsbD 131, state.regs.getLsbD 132, state.regs.getLsbD 133, state.regs.getLsbD 134, state.regs.getLsbD 135, state.regs.getLsbD 136, state.regs.getLsbD 137, state.regs.getLsbD 138, state.regs.getLsbD 139, state.regs.getLsbD 140, state.regs.getLsbD 141, state.regs.getLsbD 142, state.regs.getLsbD 143, state.regs.getLsbD 144, state.regs.getLsbD 145, state.regs.getLsbD 146, state.regs.getLsbD 147, state.regs.getLsbD 148, state.regs.getLsbD 149, state.regs.getLsbD 150, state.regs.getLsbD 151, state.regs.getLsbD 152, state.regs.getLsbD 153, state.regs.getLsbD 154, state.regs.getLsbD 155, state.regs.getLsbD 156, state.regs.getLsbD 157, state.regs.getLsbD 158, state.regs.getLsbD 159, state.regs.getLsbD 160, state.regs.getLsbD 161, state.regs.getLsbD 162, state.regs.getLsbD 163, state.regs.getLsbD 164, state.regs.getLsbD 165, state.regs.getLsbD 166, state.regs.getLsbD 167, state.regs.getLsbD 168, state.regs.getLsbD 169, state.regs.getLsbD 170, state.regs.getLsbD 171, state.regs.getLsbD 172, state.regs.getLsbD 173, state.regs.getLsbD 174, state.regs.getLsbD 175, state.regs.getLsbD 176, state.regs.getLsbD 177, state.regs.getLsbD 178, state.regs.getLsbD 179, state.regs.getLsbD 180, state.regs.getLsbD 181, state.regs.getLsbD 182, state.regs.getLsbD 183, state.regs.getLsbD 184, state.regs.getLsbD 185, state.regs.getLsbD 186, state.regs.getLsbD 187, state.regs.getLsbD 188, state.regs.getLsbD 189, state.regs.getLsbD 190, state.regs.getLsbD 191]

private def wireInit_2 (input : Inputs) (state : State) : Array Bool := #[state.regs.getLsbD 192, state.regs.getLsbD 193, state.regs.getLsbD 194, state.regs.getLsbD 195, state.regs.getLsbD 196, state.regs.getLsbD 197, state.regs.getLsbD 198, state.regs.getLsbD 199, state.regs.getLsbD 200, state.regs.getLsbD 201, state.regs.getLsbD 202, state.regs.getLsbD 203, state.regs.getLsbD 204, state.regs.getLsbD 205, state.regs.getLsbD 206, state.regs.getLsbD 207, state.regs.getLsbD 208, state.regs.getLsbD 209, state.regs.getLsbD 210, state.regs.getLsbD 211, state.regs.getLsbD 212, state.regs.getLsbD 213, state.regs.getLsbD 214, state.regs.getLsbD 215, state.regs.getLsbD 216, state.regs.getLsbD 217, state.regs.getLsbD 218, state.regs.getLsbD 219, state.regs.getLsbD 220, state.regs.getLsbD 221, state.regs.getLsbD 222, state.regs.getLsbD 223, state.regs.getLsbD 224, state.regs.getLsbD 225, state.regs.getLsbD 226, state.regs.getLsbD 227, state.regs.getLsbD 228, state.regs.getLsbD 229, state.regs.getLsbD 230, state.regs.getLsbD 231, state.regs.getLsbD 232, state.regs.getLsbD 233, state.regs.getLsbD 234, state.regs.getLsbD 235, state.regs.getLsbD 236, state.regs.getLsbD 237, state.regs.getLsbD 238, state.regs.getLsbD 239, state.regs.getLsbD 240, state.regs.getLsbD 241, state.regs.getLsbD 242, state.regs.getLsbD 243, state.regs.getLsbD 244, state.regs.getLsbD 245, state.regs.getLsbD 246, state.regs.getLsbD 247, state.regs.getLsbD 248, state.regs.getLsbD 249, state.regs.getLsbD 250, state.regs.getLsbD 251, state.regs.getLsbD 252, state.regs.getLsbD 253, state.regs.getLsbD 254, state.regs.getLsbD 255, state.regs.getLsbD 256, state.regs.getLsbD 257, state.regs.getLsbD 258, state.regs.getLsbD 259, state.regs.getLsbD 260, state.regs.getLsbD 261, state.regs.getLsbD 262, state.regs.getLsbD 263, state.regs.getLsbD 264, state.regs.getLsbD 265, state.regs.getLsbD 266, state.regs.getLsbD 267, state.regs.getLsbD 268, state.regs.getLsbD 269, state.regs.getLsbD 270, state.regs.getLsbD 271, state.regs.getLsbD 272, state.regs.getLsbD 273, state.regs.getLsbD 274, state.regs.getLsbD 275, state.regs.getLsbD 276, state.regs.getLsbD 277, state.regs.getLsbD 278, state.regs.getLsbD 279, state.regs.getLsbD 280, state.regs.getLsbD 281, state.regs.getLsbD 282, state.regs.getLsbD 283, state.regs.getLsbD 284, state.regs.getLsbD 285, state.regs.getLsbD 286, state.regs.getLsbD 287, state.regs.getLsbD 288, state.regs.getLsbD 289, state.regs.getLsbD 290, state.regs.getLsbD 291, state.regs.getLsbD 292, state.regs.getLsbD 293, state.regs.getLsbD 294, state.regs.getLsbD 295, state.regs.getLsbD 296, state.regs.getLsbD 297, state.regs.getLsbD 298, state.regs.getLsbD 299, state.regs.getLsbD 300, state.regs.getLsbD 301, state.regs.getLsbD 302, state.regs.getLsbD 303, state.regs.getLsbD 304, state.regs.getLsbD 305, state.regs.getLsbD 306, state.regs.getLsbD 307, state.regs.getLsbD 308, state.regs.getLsbD 309, state.regs.getLsbD 310, state.regs.getLsbD 311, state.regs.getLsbD 312, state.regs.getLsbD 313, state.regs.getLsbD 314, state.regs.getLsbD 315, state.regs.getLsbD 316, state.regs.getLsbD 317, state.regs.getLsbD 318, state.regs.getLsbD 319, state.regs.getLsbD 320, state.regs.getLsbD 321, state.regs.getLsbD 322, state.regs.getLsbD 323, state.regs.getLsbD 324, state.regs.getLsbD 325, state.regs.getLsbD 326, state.regs.getLsbD 327, state.regs.getLsbD 328, state.regs.getLsbD 329, state.regs.getLsbD 330, state.regs.getLsbD 331, state.regs.getLsbD 332, state.regs.getLsbD 333, state.regs.getLsbD 334, state.regs.getLsbD 335, state.regs.getLsbD 336, state.regs.getLsbD 337, state.regs.getLsbD 338, state.regs.getLsbD 339, state.regs.getLsbD 340, state.regs.getLsbD 341, state.regs.getLsbD 342, state.regs.getLsbD 343, state.regs.getLsbD 344, state.regs.getLsbD 345, state.regs.getLsbD 346, state.regs.getLsbD 347, state.regs.getLsbD 348, state.regs.getLsbD 349, state.regs.getLsbD 350, state.regs.getLsbD 351, state.regs.getLsbD 352, state.regs.getLsbD 353, state.regs.getLsbD 354, state.regs.getLsbD 355, state.regs.getLsbD 356, state.regs.getLsbD 357, state.regs.getLsbD 358, state.regs.getLsbD 359, state.regs.getLsbD 360, state.regs.getLsbD 361, state.regs.getLsbD 362, state.regs.getLsbD 363, state.regs.getLsbD 364, state.regs.getLsbD 365, state.regs.getLsbD 366, state.regs.getLsbD 367, state.regs.getLsbD 368, state.regs.getLsbD 369, state.regs.getLsbD 370, state.regs.getLsbD 371, state.regs.getLsbD 372, state.regs.getLsbD 373, state.regs.getLsbD 374, state.regs.getLsbD 375, state.regs.getLsbD 376, state.regs.getLsbD 377, state.regs.getLsbD 378, state.regs.getLsbD 379, state.regs.getLsbD 380, state.regs.getLsbD 381, state.regs.getLsbD 382, state.regs.getLsbD 383, state.regs.getLsbD 384, state.regs.getLsbD 385, state.regs.getLsbD 386, state.regs.getLsbD 387, state.regs.getLsbD 388, state.regs.getLsbD 389, state.regs.getLsbD 390, state.regs.getLsbD 391, state.regs.getLsbD 392, state.regs.getLsbD 393, state.regs.getLsbD 394, state.regs.getLsbD 395, state.regs.getLsbD 396, state.regs.getLsbD 397, state.regs.getLsbD 398, state.regs.getLsbD 399, state.regs.getLsbD 400, state.regs.getLsbD 401, state.regs.getLsbD 402, state.regs.getLsbD 403, state.regs.getLsbD 404, state.regs.getLsbD 405, state.regs.getLsbD 406, state.regs.getLsbD 407, state.regs.getLsbD 408, state.regs.getLsbD 409, state.regs.getLsbD 410, state.regs.getLsbD 411, state.regs.getLsbD 412, state.regs.getLsbD 413, state.regs.getLsbD 414, state.regs.getLsbD 415, state.regs.getLsbD 416, state.regs.getLsbD 417, state.regs.getLsbD 418, state.regs.getLsbD 419, state.regs.getLsbD 420, state.regs.getLsbD 421, state.regs.getLsbD 422, state.regs.getLsbD 423, state.regs.getLsbD 424, state.regs.getLsbD 425, state.regs.getLsbD 426, state.regs.getLsbD 427, state.regs.getLsbD 428, state.regs.getLsbD 429, state.regs.getLsbD 430, state.regs.getLsbD 431, state.regs.getLsbD 432, state.regs.getLsbD 433, state.regs.getLsbD 434, state.regs.getLsbD 435, state.regs.getLsbD 436, state.regs.getLsbD 437, state.regs.getLsbD 438, state.regs.getLsbD 439, state.regs.getLsbD 440, state.regs.getLsbD 441, state.regs.getLsbD 442, state.regs.getLsbD 443, state.regs.getLsbD 444, state.regs.getLsbD 445, state.regs.getLsbD 446, state.regs.getLsbD 447]

private def wireInit_3 (input : Inputs) (state : State) : Array Bool := #[state.regs.getLsbD 448, state.regs.getLsbD 449, state.regs.getLsbD 450, state.regs.getLsbD 451, state.regs.getLsbD 452, state.regs.getLsbD 453, state.regs.getLsbD 454, state.regs.getLsbD 455, state.regs.getLsbD 456, state.regs.getLsbD 457, state.regs.getLsbD 458, state.regs.getLsbD 459, state.regs.getLsbD 460, state.regs.getLsbD 461, state.regs.getLsbD 462, state.regs.getLsbD 463, state.regs.getLsbD 464, state.regs.getLsbD 465, state.regs.getLsbD 466, state.regs.getLsbD 467, state.regs.getLsbD 468, state.regs.getLsbD 469, state.regs.getLsbD 470, state.regs.getLsbD 471, state.regs.getLsbD 472, state.regs.getLsbD 473, state.regs.getLsbD 474, state.regs.getLsbD 475, state.regs.getLsbD 476, state.regs.getLsbD 477, state.regs.getLsbD 478, state.regs.getLsbD 479, state.regs.getLsbD 480, state.regs.getLsbD 481, state.regs.getLsbD 482, state.regs.getLsbD 483, state.regs.getLsbD 484, state.regs.getLsbD 485, state.regs.getLsbD 486, state.regs.getLsbD 487, state.regs.getLsbD 488, state.regs.getLsbD 489, state.regs.getLsbD 490, state.regs.getLsbD 491, state.regs.getLsbD 492, state.regs.getLsbD 493, state.regs.getLsbD 494, state.regs.getLsbD 495, state.regs.getLsbD 496, state.regs.getLsbD 497, state.regs.getLsbD 498, state.regs.getLsbD 499, state.regs.getLsbD 500, state.regs.getLsbD 501, state.regs.getLsbD 502, state.regs.getLsbD 503, state.regs.getLsbD 504, state.regs.getLsbD 505, state.regs.getLsbD 506, state.regs.getLsbD 507, state.regs.getLsbD 508, state.regs.getLsbD 509, state.regs.getLsbD 510, state.regs.getLsbD 511, state.regs.getLsbD 512, state.regs.getLsbD 513, state.regs.getLsbD 514, state.regs.getLsbD 515, state.regs.getLsbD 516, state.regs.getLsbD 517, state.regs.getLsbD 518, state.regs.getLsbD 519, state.regs.getLsbD 520, state.regs.getLsbD 521, state.regs.getLsbD 522, state.regs.getLsbD 523, state.regs.getLsbD 524, state.regs.getLsbD 525, state.regs.getLsbD 526, state.regs.getLsbD 527, state.regs.getLsbD 528, state.regs.getLsbD 529, state.regs.getLsbD 530, state.regs.getLsbD 531, state.regs.getLsbD 532, state.regs.getLsbD 533, state.regs.getLsbD 534, state.regs.getLsbD 535, state.regs.getLsbD 536, state.regs.getLsbD 537, state.regs.getLsbD 538, state.regs.getLsbD 539, state.regs.getLsbD 540, state.regs.getLsbD 541, state.regs.getLsbD 542, state.regs.getLsbD 543, state.regs.getLsbD 544, state.regs.getLsbD 545, state.regs.getLsbD 546, state.regs.getLsbD 547, state.regs.getLsbD 548, state.regs.getLsbD 549, state.regs.getLsbD 550, state.regs.getLsbD 551, state.regs.getLsbD 552, state.regs.getLsbD 553, state.regs.getLsbD 554, state.regs.getLsbD 555, state.regs.getLsbD 556, state.regs.getLsbD 557, state.regs.getLsbD 558, state.regs.getLsbD 559, state.regs.getLsbD 560, state.regs.getLsbD 561, state.regs.getLsbD 562, state.regs.getLsbD 563, state.regs.getLsbD 564, state.regs.getLsbD 565, state.regs.getLsbD 566, state.regs.getLsbD 567, state.regs.getLsbD 568, state.regs.getLsbD 569, state.regs.getLsbD 570, state.regs.getLsbD 571, state.regs.getLsbD 572, state.regs.getLsbD 573, state.regs.getLsbD 574, state.regs.getLsbD 575, state.regs.getLsbD 576, state.regs.getLsbD 577, state.regs.getLsbD 578, state.regs.getLsbD 579, state.regs.getLsbD 580, state.regs.getLsbD 581, state.regs.getLsbD 582, state.regs.getLsbD 583, state.regs.getLsbD 584, state.regs.getLsbD 585, state.regs.getLsbD 586, state.regs.getLsbD 587, state.regs.getLsbD 588, state.regs.getLsbD 589, state.regs.getLsbD 590, state.regs.getLsbD 591, state.regs.getLsbD 592, state.regs.getLsbD 593, state.regs.getLsbD 594, state.regs.getLsbD 595, state.regs.getLsbD 596, state.regs.getLsbD 597, state.regs.getLsbD 598, state.regs.getLsbD 599, state.regs.getLsbD 600, state.regs.getLsbD 601, state.regs.getLsbD 602, state.regs.getLsbD 603, state.regs.getLsbD 604, state.regs.getLsbD 605, state.regs.getLsbD 606, state.regs.getLsbD 607, state.regs.getLsbD 608, state.regs.getLsbD 609, state.regs.getLsbD 610, state.regs.getLsbD 611, state.regs.getLsbD 612, state.regs.getLsbD 613, state.regs.getLsbD 614, state.regs.getLsbD 615, state.regs.getLsbD 616, state.regs.getLsbD 617, state.regs.getLsbD 618, state.regs.getLsbD 619, state.regs.getLsbD 620, state.regs.getLsbD 621, state.regs.getLsbD 622, state.regs.getLsbD 623, state.regs.getLsbD 624, state.regs.getLsbD 625, state.regs.getLsbD 626, state.regs.getLsbD 627]

private def gateBlock_0 : Array (RTL2Lean.Gate RTL2Lean.GateOp) := #[
  ⟨.muxGate, 319, 0, 947⟩,
  ⟨.muxGate, 319, 0, 946⟩,
  ⟨.notGate, 630, 0, 0⟩,
  ⟨.notGate, 628, 0, 0⟩,
  ⟨.notGate, 629, 0, 0⟩,
  ⟨.orGate, 276, 4, 0⟩,
  ⟨.xorGate, 636, 271, 0⟩,
  ⟨.xorGate, 637, 272, 0⟩,
  ⟨.xorGate, 638, 171, 0⟩,
  ⟨.xorGate, 639, 172, 0⟩,
  ⟨.xorGate, 640, 178, 0⟩,
  ⟨.xorGate, 641, 179, 0⟩,
  ⟨.xorGate, 642, 180, 0⟩,
  ⟨.xorGate, 643, 176, 0⟩,
  ⟨.xorGate, 644, 177, 0⟩,
  ⟨.xorGate, 645, 181, 0⟩,
  ⟨.xorGate, 646, 182, 0⟩,
  ⟨.xorGate, 647, 183, 0⟩,
  ⟨.xorGate, 648, 184, 0⟩,
  ⟨.xorGate, 649, 185, 0⟩,
  ⟨.xorGate, 650, 186, 0⟩,
  ⟨.xorGate, 651, 187, 0⟩,
  ⟨.xorGate, 652, 188, 0⟩,
  ⟨.xorGate, 653, 189, 0⟩,
  ⟨.xorGate, 654, 190, 0⟩,
  ⟨.xorGate, 655, 191, 0⟩,
  ⟨.xorGate, 656, 192, 0⟩,
  ⟨.xorGate, 657, 193, 0⟩,
  ⟨.xorGate, 658, 194, 0⟩,
  ⟨.xorGate, 659, 195, 0⟩,
  ⟨.xorGate, 660, 196, 0⟩,
  ⟨.xorGate, 661, 197, 0⟩,
  ⟨.xorGate, 662, 198, 0⟩,
  ⟨.xorGate, 663, 199, 0⟩,
  ⟨.xorGate, 664, 200, 0⟩,
  ⟨.xorGate, 665, 201, 0⟩,
  ⟨.xorGate, 666, 202, 0⟩,
  ⟨.xorGate, 667, 203, 0⟩,
  ⟨.xorGate, 668, 204, 0⟩,
  ⟨.xorGate, 669, 205, 0⟩,
  ⟨.xorGate, 670, 206, 0⟩,
  ⟨.xorGate, 671, 207, 0⟩,
  ⟨.xorGate, 672, 208, 0⟩,
  ⟨.xorGate, 673, 209, 0⟩,
  ⟨.xorGate, 674, 210, 0⟩,
  ⟨.xorGate, 675, 211, 0⟩,
  ⟨.xorGate, 676, 212, 0⟩,
  ⟨.xorGate, 677, 213, 0⟩,
  ⟨.xorGate, 678, 214, 0⟩,
  ⟨.xorGate, 679, 215, 0⟩,
  ⟨.xorGate, 680, 216, 0⟩,
  ⟨.xorGate, 681, 217, 0⟩,
  ⟨.xorGate, 682, 218, 0⟩,
  ⟨.xorGate, 683, 174, 0⟩,
  ⟨.xorGate, 684, 175, 0⟩,
  ⟨.xorGate, 685, 173, 0⟩,
  ⟨.xorGate, 686, 257, 0⟩,
  ⟨.xorGate, 687, 258, 0⟩,
  ⟨.xorGate, 688, 259, 0⟩,
  ⟨.xorGate, 689, 260, 0⟩,
  ⟨.xorGate, 690, 261, 0⟩,
  ⟨.xorGate, 691, 262, 0⟩,
  ⟨.xorGate, 692, 263, 0⟩,
  ⟨.xorGate, 693, 264, 0⟩,
  ⟨.xorGate, 694, 265, 0⟩,
  ⟨.xorGate, 695, 266, 0⟩,
  ⟨.xorGate, 696, 267, 0⟩,
  ⟨.xorGate, 697, 268, 0⟩,
  ⟨.xorGate, 698, 269, 0⟩,
  ⟨.xorGate, 699, 270, 0⟩,
  ⟨.xorGate, 700, 219, 0⟩,
  ⟨.xorGate, 701, 220, 0⟩,
  ⟨.xorGate, 702, 221, 0⟩,
  ⟨.xorGate, 703, 222, 0⟩,
  ⟨.xorGate, 704, 223, 0⟩,
  ⟨.xorGate, 705, 224, 0⟩,
  ⟨.xorGate, 706, 225, 0⟩,
  ⟨.xorGate, 707, 226, 0⟩,
  ⟨.xorGate, 708, 227, 0⟩,
  ⟨.xorGate, 709, 228, 0⟩,
  ⟨.xorGate, 710, 229, 0⟩,
  ⟨.xorGate, 711, 230, 0⟩,
  ⟨.xorGate, 712, 231, 0⟩,
  ⟨.xorGate, 713, 232, 0⟩,
  ⟨.xorGate, 714, 233, 0⟩,
  ⟨.xorGate, 715, 234, 0⟩,
  ⟨.xorGate, 716, 235, 0⟩,
  ⟨.xorGate, 717, 236, 0⟩,
  ⟨.xorGate, 718, 237, 0⟩,
  ⟨.xorGate, 719, 238, 0⟩,
  ⟨.xorGate, 720, 239, 0⟩,
  ⟨.xorGate, 721, 240, 0⟩,
  ⟨.xorGate, 722, 241, 0⟩,
  ⟨.xorGate, 723, 242, 0⟩,
  ⟨.xorGate, 724, 243, 0⟩,
  ⟨.xorGate, 725, 244, 0⟩,
  ⟨.xorGate, 726, 245, 0⟩,
  ⟨.xorGate, 727, 246, 0⟩,
  ⟨.xorGate, 728, 247, 0⟩,
  ⟨.xorGate, 729, 248, 0⟩,
  ⟨.xorGate, 730, 249, 0⟩,
  ⟨.xorGate, 731, 250, 0⟩,
  ⟨.xorGate, 732, 251, 0⟩,
  ⟨.xorGate, 733, 252, 0⟩,
  ⟨.xorGate, 734, 253, 0⟩,
  ⟨.xorGate, 735, 254, 0⟩,
  ⟨.xorGate, 736, 255, 0⟩,
  ⟨.xorGate, 737, 256, 0⟩,
  ⟨.xorGate, 738, 10, 0⟩,
  ⟨.xorGate, 739, 130, 0⟩,
  ⟨.xorGate, 740, 162, 0⟩,
  ⟨.xorGate, 741, 161, 0⟩,
  ⟨.xorGate, 742, 160, 0⟩,
  ⟨.xorGate, 743, 159, 0⟩,
  ⟨.xorGate, 744, 158, 0⟩,
  ⟨.xorGate, 745, 157, 0⟩,
  ⟨.xorGate, 746, 156, 0⟩,
  ⟨.xorGate, 747, 155, 0⟩,
  ⟨.xorGate, 748, 170, 0⟩,
  ⟨.xorGate, 749, 169, 0⟩,
  ⟨.xorGate, 750, 168, 0⟩,
  ⟨.xorGate, 751, 167, 0⟩,
  ⟨.xorGate, 752, 166, 0⟩,
  ⟨.xorGate, 753, 165, 0⟩,
  ⟨.xorGate, 754, 164, 0⟩,
  ⟨.xorGate, 755, 163, 0⟩,
  ⟨.xorGate, 756, 152, 0⟩,
  ⟨.xorGate, 757, 153, 0⟩,
  ⟨.xorGate, 758, 154, 0⟩,
  ⟨.xorGate, 759, 149, 0⟩,
  ⟨.xorGate, 760, 150, 0⟩,
  ⟨.xorGate, 761, 151, 0⟩,
  ⟨.xorGate, 762, 146, 0⟩,
  ⟨.xorGate, 763, 147, 0⟩,
  ⟨.xorGate, 764, 148, 0⟩,
  ⟨.xorGate, 765, 143, 0⟩,
  ⟨.xorGate, 766, 144, 0⟩,
  ⟨.xorGate, 767, 145, 0⟩,
  ⟨.xorGate, 768, 140, 0⟩,
  ⟨.xorGate, 769, 141, 0⟩,
  ⟨.xorGate, 770, 142, 0⟩,
  ⟨.xorGate, 771, 137, 0⟩,
  ⟨.xorGate, 772, 138, 0⟩,
  ⟨.xorGate, 773, 139, 0⟩,
  ⟨.xorGate, 774, 134, 0⟩,
  ⟨.xorGate, 775, 135, 0⟩,
  ⟨.xorGate, 776, 136, 0⟩,
  ⟨.xorGate, 777, 131, 0⟩,
  ⟨.xorGate, 778, 132, 0⟩,
  ⟨.xorGate, 779, 133, 0⟩,
  ⟨.xorGate, 780, 7, 0⟩,
  ⟨.xorGate, 781, 8, 0⟩,
  ⟨.xorGate, 782, 9, 0⟩,
  ⟨.xorGate, 783, 39, 0⟩,
  ⟨.xorGate, 784, 40, 0⟩,
  ⟨.xorGate, 785, 41, 0⟩,
  ⟨.xorGate, 786, 42, 0⟩,
  ⟨.xorGate, 787, 43, 0⟩,
  ⟨.xorGate, 788, 44, 0⟩,
  ⟨.xorGate, 789, 45, 0⟩,
  ⟨.xorGate, 790, 46, 0⟩,
  ⟨.xorGate, 791, 47, 0⟩,
  ⟨.xorGate, 792, 48, 0⟩,
  ⟨.xorGate, 793, 49, 0⟩,
  ⟨.xorGate, 794, 50, 0⟩,
  ⟨.xorGate, 795, 51, 0⟩,
  ⟨.xorGate, 796, 52, 0⟩,
  ⟨.xorGate, 797, 53, 0⟩,
  ⟨.xorGate, 798, 54, 0⟩,
  ⟨.xorGate, 799, 55, 0⟩,
  ⟨.xorGate, 800, 56, 0⟩,
  ⟨.xorGate, 801, 57, 0⟩,
  ⟨.xorGate, 802, 58, 0⟩,
  ⟨.xorGate, 803, 59, 0⟩,
  ⟨.xorGate, 804, 60, 0⟩,
  ⟨.xorGate, 805, 61, 0⟩,
  ⟨.xorGate, 806, 62, 0⟩,
  ⟨.xorGate, 807, 63, 0⟩,
  ⟨.xorGate, 808, 64, 0⟩,
  ⟨.xorGate, 809, 65, 0⟩,
  ⟨.xorGate, 810, 66, 0⟩,
  ⟨.xorGate, 811, 67, 0⟩,
  ⟨.xorGate, 812, 68, 0⟩,
  ⟨.xorGate, 813, 69, 0⟩,
  ⟨.xorGate, 814, 70, 0⟩,
  ⟨.xorGate, 815, 71, 0⟩,
  ⟨.xorGate, 816, 72, 0⟩,
  ⟨.xorGate, 817, 73, 0⟩,
  ⟨.xorGate, 818, 74, 0⟩,
  ⟨.xorGate, 819, 75, 0⟩,
  ⟨.xorGate, 820, 76, 0⟩,
  ⟨.xorGate, 821, 77, 0⟩,
  ⟨.xorGate, 822, 78, 0⟩,
  ⟨.xorGate, 823, 79, 0⟩,
  ⟨.xorGate, 824, 115, 0⟩,
  ⟨.xorGate, 825, 27, 0⟩,
  ⟨.xorGate, 826, 28, 0⟩,
  ⟨.xorGate, 827, 35, 0⟩,
  ⟨.xorGate, 828, 37, 0⟩,
  ⟨.xorGate, 829, 38, 0⟩,
  ⟨.xorGate, 830, 36, 0⟩,
  ⟨.xorGate, 831, 34, 0⟩,
  ⟨.xorGate, 832, 32, 0⟩,
  ⟨.xorGate, 833, 33, 0⟩,
  ⟨.xorGate, 834, 30, 0⟩,
  ⟨.xorGate, 835, 31, 0⟩,
  ⟨.xorGate, 836, 29, 0⟩,
  ⟨.xorGate, 837, 116, 0⟩,
  ⟨.xorGate, 838, 117, 0⟩,
  ⟨.xorGate, 839, 118, 0⟩,
  ⟨.xorGate, 840, 119, 0⟩,
  ⟨.xorGate, 841, 120, 0⟩,
  ⟨.xorGate, 842, 121, 0⟩,
  ⟨.xorGate, 843, 122, 0⟩,
  ⟨.xorGate, 844, 123, 0⟩,
  ⟨.xorGate, 845, 124, 0⟩,
  ⟨.xorGate, 846, 125, 0⟩,
  ⟨.xorGate, 847, 126, 0⟩,
  ⟨.xorGate, 848, 127, 0⟩,
  ⟨.xorGate, 849, 128, 0⟩,
  ⟨.xorGate, 850, 129, 0⟩,
  ⟨.xorGate, 851, 11, 0⟩,
  ⟨.xorGate, 852, 12, 0⟩,
  ⟨.xorGate, 853, 13, 0⟩,
  ⟨.xorGate, 854, 14, 0⟩,
  ⟨.xorGate, 855, 15, 0⟩,
  ⟨.xorGate, 856, 16, 0⟩,
  ⟨.xorGate, 857, 17, 0⟩,
  ⟨.xorGate, 858, 18, 0⟩,
  ⟨.xorGate, 859, 19, 0⟩,
  ⟨.xorGate, 860, 20, 0⟩,
  ⟨.xorGate, 861, 21, 0⟩,
  ⟨.xorGate, 862, 22, 0⟩,
  ⟨.xorGate, 863, 23, 0⟩,
  ⟨.xorGate, 864, 24, 0⟩,
  ⟨.xorGate, 865, 25, 0⟩,
  ⟨.xorGate, 866, 26, 0⟩,
  ⟨.xorGate, 867, 80, 0⟩,
  ⟨.xorGate, 868, 81, 0⟩,
  ⟨.xorGate, 869, 82, 0⟩,
  ⟨.xorGate, 870, 83, 0⟩,
  ⟨.xorGate, 871, 84, 0⟩,
  ⟨.xorGate, 872, 85, 0⟩,
  ⟨.xorGate, 873, 86, 0⟩,
  ⟨.xorGate, 874, 87, 0⟩,
  ⟨.xorGate, 875, 88, 0⟩,
  ⟨.xorGate, 876, 89, 0⟩,
  ⟨.xorGate, 877, 90, 0⟩,
  ⟨.xorGate, 878, 91, 0⟩,
  ⟨.xorGate, 879, 92, 0⟩,
  ⟨.xorGate, 880, 93, 0⟩,
  ⟨.xorGate, 881, 94, 0⟩,
  ⟨.xorGate, 882, 95, 0⟩,
  ⟨.xorGate, 883, 96, 0⟩,
  ⟨.xorGate, 884, 97, 0⟩,
  ⟨.xorGate, 885, 98, 0⟩,
]

private def gateBlock_1 : Array (RTL2Lean.Gate RTL2Lean.GateOp) := #[
  ⟨.xorGate, 886, 99, 0⟩,
  ⟨.xorGate, 887, 100, 0⟩,
  ⟨.xorGate, 888, 101, 0⟩,
  ⟨.xorGate, 889, 102, 0⟩,
  ⟨.xorGate, 890, 103, 0⟩,
  ⟨.xorGate, 891, 104, 0⟩,
  ⟨.xorGate, 892, 105, 0⟩,
  ⟨.xorGate, 893, 106, 0⟩,
  ⟨.xorGate, 894, 107, 0⟩,
  ⟨.xorGate, 895, 108, 0⟩,
  ⟨.xorGate, 896, 109, 0⟩,
  ⟨.xorGate, 897, 110, 0⟩,
  ⟨.xorGate, 898, 111, 0⟩,
  ⟨.xorGate, 899, 112, 0⟩,
  ⟨.xorGate, 900, 113, 0⟩,
  ⟨.xorGate, 901, 114, 0⟩,
  ⟨.xorGate, 902, 273, 0⟩,
  ⟨.xorGate, 903, 274, 0⟩,
  ⟨.xorGate, 904, 277, 0⟩,
  ⟨.xorGate, 905, 278, 0⟩,
  ⟨.xorGate, 906, 279, 0⟩,
  ⟨.xorGate, 907, 280, 0⟩,
  ⟨.xorGate, 908, 281, 0⟩,
  ⟨.xorGate, 909, 282, 0⟩,
  ⟨.xorGate, 910, 283, 0⟩,
  ⟨.xorGate, 911, 284, 0⟩,
  ⟨.xorGate, 912, 285, 0⟩,
  ⟨.xorGate, 913, 286, 0⟩,
  ⟨.xorGate, 914, 287, 0⟩,
  ⟨.xorGate, 915, 288, 0⟩,
  ⟨.xorGate, 916, 289, 0⟩,
  ⟨.xorGate, 917, 290, 0⟩,
  ⟨.xorGate, 918, 291, 0⟩,
  ⟨.xorGate, 919, 292, 0⟩,
  ⟨.xorGate, 920, 293, 0⟩,
  ⟨.xorGate, 921, 294, 0⟩,
  ⟨.xorGate, 922, 295, 0⟩,
  ⟨.xorGate, 923, 296, 0⟩,
  ⟨.xorGate, 924, 297, 0⟩,
  ⟨.xorGate, 925, 298, 0⟩,
  ⟨.xorGate, 926, 299, 0⟩,
  ⟨.xorGate, 927, 300, 0⟩,
  ⟨.xorGate, 928, 301, 0⟩,
  ⟨.xorGate, 929, 302, 0⟩,
  ⟨.xorGate, 930, 303, 0⟩,
  ⟨.xorGate, 931, 304, 0⟩,
  ⟨.xorGate, 932, 305, 0⟩,
  ⟨.xorGate, 933, 306, 0⟩,
  ⟨.xorGate, 934, 307, 0⟩,
  ⟨.xorGate, 935, 308, 0⟩,
  ⟨.xorGate, 936, 309, 0⟩,
  ⟨.xorGate, 937, 310, 0⟩,
  ⟨.xorGate, 938, 311, 0⟩,
  ⟨.xorGate, 939, 312, 0⟩,
  ⟨.xorGate, 940, 313, 0⟩,
  ⟨.xorGate, 941, 314, 0⟩,
  ⟨.xorGate, 942, 315, 0⟩,
  ⟨.xorGate, 943, 316, 0⟩,
  ⟨.orGate, 630, 631, 0⟩,
  ⟨.orGate, 628, 629, 0⟩,
  ⟨.orGate, 5, 2, 0⟩,
  ⟨.notGate, 634, 0, 0⟩,
  ⟨.notGate, 635, 0, 0⟩,
  ⟨.notGate, 633, 0, 0⟩,
  ⟨.notGate, 319, 0, 0⟩,
  ⟨.muxGate, 633, 0, 628⟩,
  ⟨.muxGate, 633, 0, 629⟩,
  ⟨.muxGate, 633, 1, 630⟩,
  ⟨.muxGate, 633, 0, 631⟩,
  ⟨.notGate, 948, 0, 0⟩,
  ⟨.andGate, 318, 948, 0⟩,
  ⟨.notGate, 949, 0, 0⟩,
  ⟨.andGate, 6, 949, 0⟩,
  ⟨.orGate, 950, 631, 0⟩,
  ⟨.orGate, 951, 629, 0⟩,
  ⟨.orGate, 628, 952, 0⟩,
  ⟨.orGate, 951, 952, 0⟩,
  ⟨.orGate, 953, 5, 0⟩,
  ⟨.orGate, 954, 955, 0⟩,
  ⟨.orGate, 956, 957, 0⟩,
  ⟨.orGate, 958, 959, 0⟩,
  ⟨.orGate, 960, 961, 0⟩,
  ⟨.orGate, 962, 963, 0⟩,
  ⟨.orGate, 964, 965, 0⟩,
  ⟨.orGate, 966, 967, 0⟩,
  ⟨.orGate, 968, 969, 0⟩,
  ⟨.orGate, 970, 971, 0⟩,
  ⟨.orGate, 972, 973, 0⟩,
  ⟨.orGate, 974, 975, 0⟩,
  ⟨.orGate, 976, 977, 0⟩,
  ⟨.orGate, 978, 979, 0⟩,
  ⟨.orGate, 980, 981, 0⟩,
  ⟨.orGate, 982, 983, 0⟩,
  ⟨.orGate, 984, 985, 0⟩,
  ⟨.orGate, 986, 987, 0⟩,
  ⟨.orGate, 988, 989, 0⟩,
  ⟨.orGate, 990, 991, 0⟩,
  ⟨.orGate, 992, 993, 0⟩,
  ⟨.orGate, 994, 995, 0⟩,
  ⟨.orGate, 996, 997, 0⟩,
  ⟨.orGate, 998, 999, 0⟩,
  ⟨.orGate, 1000, 1001, 0⟩,
  ⟨.orGate, 1002, 1003, 0⟩,
  ⟨.orGate, 1004, 1005, 0⟩,
  ⟨.orGate, 1006, 1007, 0⟩,
  ⟨.orGate, 1008, 1009, 0⟩,
  ⟨.orGate, 1010, 1011, 0⟩,
  ⟨.orGate, 1012, 1013, 0⟩,
  ⟨.orGate, 1014, 1015, 0⟩,
  ⟨.orGate, 1016, 1017, 0⟩,
  ⟨.orGate, 1018, 1019, 0⟩,
  ⟨.orGate, 1020, 1021, 0⟩,
  ⟨.orGate, 1022, 1023, 0⟩,
  ⟨.orGate, 1024, 1025, 0⟩,
  ⟨.orGate, 1026, 1027, 0⟩,
  ⟨.orGate, 1028, 1029, 0⟩,
  ⟨.orGate, 1030, 1031, 0⟩,
  ⟨.orGate, 1032, 1033, 0⟩,
  ⟨.orGate, 1034, 1035, 0⟩,
  ⟨.orGate, 1036, 1037, 0⟩,
  ⟨.orGate, 1038, 1039, 0⟩,
  ⟨.orGate, 1040, 1041, 0⟩,
  ⟨.orGate, 1042, 1043, 0⟩,
  ⟨.orGate, 1044, 1045, 0⟩,
  ⟨.orGate, 1046, 1047, 0⟩,
  ⟨.orGate, 1048, 1049, 0⟩,
  ⟨.orGate, 1050, 1051, 0⟩,
  ⟨.orGate, 1052, 1053, 0⟩,
  ⟨.orGate, 1054, 1055, 0⟩,
  ⟨.orGate, 1056, 1057, 0⟩,
  ⟨.orGate, 1058, 1059, 0⟩,
  ⟨.orGate, 1060, 1061, 0⟩,
  ⟨.orGate, 1062, 1063, 0⟩,
  ⟨.orGate, 1064, 1065, 0⟩,
  ⟨.orGate, 1066, 1067, 0⟩,
  ⟨.orGate, 1068, 1069, 0⟩,
  ⟨.orGate, 1070, 1071, 0⟩,
  ⟨.orGate, 1072, 1073, 0⟩,
  ⟨.orGate, 1074, 1075, 0⟩,
  ⟨.orGate, 1076, 1077, 0⟩,
  ⟨.orGate, 1078, 1079, 0⟩,
  ⟨.orGate, 1080, 1081, 0⟩,
  ⟨.orGate, 1082, 1083, 0⟩,
  ⟨.orGate, 1084, 1085, 0⟩,
  ⟨.orGate, 1086, 1087, 0⟩,
  ⟨.orGate, 1088, 1089, 0⟩,
  ⟨.orGate, 1090, 1091, 0⟩,
  ⟨.orGate, 1092, 1093, 0⟩,
  ⟨.orGate, 1094, 1095, 0⟩,
  ⟨.orGate, 1096, 1097, 0⟩,
  ⟨.orGate, 1098, 1099, 0⟩,
  ⟨.orGate, 1100, 1101, 0⟩,
  ⟨.orGate, 1102, 1103, 0⟩,
  ⟨.orGate, 1104, 1105, 0⟩,
  ⟨.orGate, 1106, 1107, 0⟩,
  ⟨.orGate, 1108, 1109, 0⟩,
  ⟨.orGate, 1110, 1111, 0⟩,
  ⟨.orGate, 1112, 1113, 0⟩,
  ⟨.orGate, 1114, 1115, 0⟩,
  ⟨.orGate, 1116, 1117, 0⟩,
  ⟨.orGate, 1118, 1119, 0⟩,
  ⟨.orGate, 1120, 1121, 0⟩,
  ⟨.orGate, 1122, 1123, 0⟩,
  ⟨.orGate, 1124, 1125, 0⟩,
  ⟨.orGate, 1126, 1127, 0⟩,
  ⟨.orGate, 1128, 1129, 0⟩,
  ⟨.orGate, 1130, 1131, 0⟩,
  ⟨.orGate, 1132, 1133, 0⟩,
  ⟨.orGate, 1134, 1135, 0⟩,
  ⟨.orGate, 1136, 1137, 0⟩,
  ⟨.orGate, 1138, 1139, 0⟩,
  ⟨.orGate, 1140, 1141, 0⟩,
  ⟨.orGate, 1142, 1143, 0⟩,
  ⟨.orGate, 1144, 1145, 0⟩,
  ⟨.orGate, 1146, 1147, 0⟩,
  ⟨.orGate, 1148, 1149, 0⟩,
  ⟨.orGate, 1150, 1151, 0⟩,
  ⟨.orGate, 1152, 1153, 0⟩,
  ⟨.orGate, 1154, 1155, 0⟩,
  ⟨.orGate, 1156, 1157, 0⟩,
  ⟨.orGate, 1158, 1159, 0⟩,
  ⟨.orGate, 1160, 1161, 0⟩,
  ⟨.orGate, 1162, 1163, 0⟩,
  ⟨.orGate, 1164, 1165, 0⟩,
  ⟨.orGate, 1166, 1167, 0⟩,
  ⟨.orGate, 1168, 1169, 0⟩,
  ⟨.orGate, 1170, 1171, 0⟩,
  ⟨.orGate, 1172, 1173, 0⟩,
  ⟨.orGate, 1174, 1175, 0⟩,
  ⟨.orGate, 1176, 1177, 0⟩,
  ⟨.orGate, 1178, 1179, 0⟩,
  ⟨.orGate, 1180, 1181, 0⟩,
  ⟨.orGate, 1182, 1183, 0⟩,
  ⟨.orGate, 1184, 1185, 0⟩,
  ⟨.orGate, 1186, 1187, 0⟩,
  ⟨.orGate, 1188, 1189, 0⟩,
  ⟨.orGate, 1190, 1191, 0⟩,
  ⟨.orGate, 1192, 1193, 0⟩,
  ⟨.orGate, 1194, 1195, 0⟩,
  ⟨.orGate, 1196, 1197, 0⟩,
  ⟨.orGate, 1198, 1199, 0⟩,
  ⟨.orGate, 1200, 1201, 0⟩,
  ⟨.orGate, 1202, 1203, 0⟩,
  ⟨.orGate, 1204, 1205, 0⟩,
  ⟨.orGate, 1206, 1207, 0⟩,
  ⟨.orGate, 1208, 1209, 0⟩,
  ⟨.orGate, 1210, 1211, 0⟩,
  ⟨.orGate, 1212, 1213, 0⟩,
  ⟨.orGate, 1214, 1215, 0⟩,
  ⟨.orGate, 1216, 1217, 0⟩,
  ⟨.orGate, 1218, 1219, 0⟩,
  ⟨.orGate, 1220, 1221, 0⟩,
  ⟨.orGate, 1222, 1223, 0⟩,
  ⟨.orGate, 1224, 1225, 0⟩,
  ⟨.orGate, 1226, 1227, 0⟩,
  ⟨.orGate, 1228, 1229, 0⟩,
  ⟨.orGate, 1230, 1231, 0⟩,
  ⟨.orGate, 1232, 1233, 0⟩,
  ⟨.orGate, 1234, 1235, 0⟩,
  ⟨.orGate, 1236, 1237, 0⟩,
  ⟨.orGate, 1238, 1239, 0⟩,
  ⟨.orGate, 1240, 1241, 0⟩,
  ⟨.orGate, 1242, 1243, 0⟩,
  ⟨.orGate, 1244, 1245, 0⟩,
  ⟨.orGate, 1246, 1247, 0⟩,
  ⟨.orGate, 1248, 1249, 0⟩,
  ⟨.orGate, 1250, 1251, 0⟩,
  ⟨.orGate, 1252, 1253, 0⟩,
  ⟨.orGate, 1254, 1255, 0⟩,
  ⟨.orGate, 1256, 1257, 0⟩,
  ⟨.orGate, 1258, 1259, 0⟩,
  ⟨.orGate, 1260, 1261, 0⟩,
  ⟨.orGate, 953, 1264, 0⟩,
  ⟨.andGate, 1268, 1267, 0⟩,
  ⟨.andGate, 1273, 275, 0⟩,
  ⟨.orGate, 1274, 945, 0⟩,
  ⟨.andGate, 1275, 317, 0⟩,
  ⟨.orGate, 1276, 945, 0⟩,
  ⟨.muxGate, 1276, 1, 628⟩,
  ⟨.muxGate, 1276, 1, 629⟩,
  ⟨.muxGate, 1276, 0, 630⟩,
  ⟨.muxGate, 1276, 0, 631⟩,
  ⟨.orGate, 1263, 1277, 0⟩,
  ⟨.orGate, 1278, 1277, 0⟩,
  ⟨.orGate, 1278, 1262, 0⟩,
  ⟨.orGate, 1279, 1262, 0⟩,
  ⟨.orGate, 1280, 1262, 0⟩,
  ⟨.orGate, 1281, 2, 0⟩,
  ⟨.orGate, 1282, 1283, 0⟩,
  ⟨.orGate, 1284, 1285, 0⟩,
  ⟨.orGate, 1286, 1287, 0⟩,
  ⟨.orGate, 1288, 1289, 0⟩,
  ⟨.orGate, 1290, 1291, 0⟩,
  ⟨.orGate, 1292, 1293, 0⟩,
  ⟨.orGate, 1294, 1295, 0⟩,
  ⟨.orGate, 1296, 1297, 0⟩,
]

private def gateBlock_2 : Array (RTL2Lean.Gate RTL2Lean.GateOp) := #[
  ⟨.orGate, 1298, 1299, 0⟩,
  ⟨.orGate, 1300, 1301, 0⟩,
  ⟨.orGate, 1302, 1303, 0⟩,
  ⟨.orGate, 1304, 1305, 0⟩,
  ⟨.orGate, 1306, 1307, 0⟩,
  ⟨.orGate, 1308, 1309, 0⟩,
  ⟨.orGate, 1310, 1311, 0⟩,
  ⟨.orGate, 1312, 1313, 0⟩,
  ⟨.orGate, 1314, 1315, 0⟩,
  ⟨.orGate, 1316, 1317, 0⟩,
  ⟨.orGate, 1318, 1319, 0⟩,
  ⟨.orGate, 1320, 1321, 0⟩,
  ⟨.orGate, 1322, 1323, 0⟩,
  ⟨.orGate, 1324, 1325, 0⟩,
  ⟨.orGate, 1326, 1327, 0⟩,
  ⟨.orGate, 1328, 1329, 0⟩,
  ⟨.orGate, 1330, 1331, 0⟩,
  ⟨.orGate, 1332, 1333, 0⟩,
  ⟨.orGate, 1334, 1335, 0⟩,
  ⟨.orGate, 1336, 1337, 0⟩,
  ⟨.orGate, 1338, 1339, 0⟩,
  ⟨.orGate, 1340, 1341, 0⟩,
  ⟨.orGate, 1342, 1343, 0⟩,
  ⟨.orGate, 1344, 1345, 0⟩,
  ⟨.orGate, 1346, 1347, 0⟩,
  ⟨.orGate, 1348, 1349, 0⟩,
  ⟨.orGate, 1350, 1351, 0⟩,
  ⟨.orGate, 1352, 1353, 0⟩,
  ⟨.orGate, 1354, 1355, 0⟩,
  ⟨.orGate, 1356, 1357, 0⟩,
  ⟨.orGate, 1358, 1359, 0⟩,
  ⟨.orGate, 1360, 1361, 0⟩,
  ⟨.orGate, 1362, 1363, 0⟩,
  ⟨.orGate, 1364, 1365, 0⟩,
  ⟨.orGate, 1366, 1367, 0⟩,
  ⟨.orGate, 1368, 1369, 0⟩,
  ⟨.orGate, 1370, 1371, 0⟩,
  ⟨.orGate, 1372, 1373, 0⟩,
  ⟨.orGate, 1374, 1375, 0⟩,
  ⟨.orGate, 1376, 1377, 0⟩,
  ⟨.orGate, 1378, 1379, 0⟩,
  ⟨.orGate, 1380, 1381, 0⟩,
  ⟨.orGate, 1382, 1383, 0⟩,
  ⟨.orGate, 1384, 1385, 0⟩,
  ⟨.orGate, 1386, 1387, 0⟩,
  ⟨.orGate, 1388, 1389, 0⟩,
  ⟨.orGate, 1390, 1391, 0⟩,
  ⟨.orGate, 1392, 1393, 0⟩,
  ⟨.orGate, 1394, 1395, 0⟩,
  ⟨.orGate, 1396, 1397, 0⟩,
  ⟨.orGate, 1398, 1399, 0⟩,
  ⟨.orGate, 1400, 1401, 0⟩,
  ⟨.orGate, 1402, 1403, 0⟩,
  ⟨.orGate, 1404, 1405, 0⟩,
  ⟨.orGate, 1406, 1407, 0⟩,
  ⟨.orGate, 1408, 1409, 0⟩,
  ⟨.orGate, 1410, 1411, 0⟩,
  ⟨.orGate, 1412, 1413, 0⟩,
  ⟨.orGate, 1414, 1415, 0⟩,
  ⟨.orGate, 1416, 1417, 0⟩,
  ⟨.orGate, 1418, 1419, 0⟩,
  ⟨.orGate, 1420, 1421, 0⟩,
  ⟨.orGate, 1422, 1423, 0⟩,
  ⟨.orGate, 1424, 1425, 0⟩,
  ⟨.orGate, 1426, 1427, 0⟩,
  ⟨.orGate, 1428, 1429, 0⟩,
  ⟨.orGate, 1430, 1431, 0⟩,
  ⟨.orGate, 1432, 1433, 0⟩,
  ⟨.orGate, 1434, 1435, 0⟩,
  ⟨.orGate, 1436, 3, 0⟩,
  ⟨.andGate, 1437, 635, 0⟩,
  ⟨.andGate, 1437, 275, 0⟩,
  ⟨.andGate, 1437, 317, 0⟩,
  ⟨.muxGate, 1438, 238, 505⟩,
  ⟨.muxGate, 1438, 239, 506⟩,
  ⟨.muxGate, 1438, 240, 507⟩,
  ⟨.muxGate, 1438, 241, 508⟩,
  ⟨.muxGate, 1438, 242, 509⟩,
  ⟨.muxGate, 1438, 243, 510⟩,
  ⟨.muxGate, 1438, 244, 511⟩,
  ⟨.muxGate, 1438, 245, 512⟩,
  ⟨.muxGate, 1438, 246, 513⟩,
  ⟨.muxGate, 1438, 247, 514⟩,
  ⟨.muxGate, 1438, 248, 515⟩,
  ⟨.muxGate, 1438, 249, 516⟩,
  ⟨.muxGate, 1438, 250, 517⟩,
  ⟨.muxGate, 1438, 251, 518⟩,
  ⟨.muxGate, 1438, 252, 519⟩,
  ⟨.muxGate, 1438, 253, 520⟩,
  ⟨.muxGate, 1438, 254, 521⟩,
  ⟨.muxGate, 1438, 255, 522⟩,
  ⟨.muxGate, 1438, 256, 523⟩,
  ⟨.muxGate, 1438, 10, 485⟩,
  ⟨.muxGate, 1438, 130, 484⟩,
  ⟨.muxGate, 1438, 162, 483⟩,
  ⟨.muxGate, 1438, 161, 482⟩,
  ⟨.muxGate, 1438, 160, 481⟩,
  ⟨.muxGate, 1438, 159, 480⟩,
  ⟨.muxGate, 1438, 158, 479⟩,
  ⟨.muxGate, 1438, 157, 478⟩,
  ⟨.muxGate, 1438, 156, 477⟩,
  ⟨.muxGate, 1438, 155, 476⟩,
  ⟨.muxGate, 1438, 170, 475⟩,
  ⟨.muxGate, 1438, 169, 474⟩,
  ⟨.muxGate, 1438, 168, 473⟩,
  ⟨.muxGate, 1438, 167, 472⟩,
  ⟨.muxGate, 1438, 166, 471⟩,
  ⟨.muxGate, 1438, 165, 470⟩,
  ⟨.muxGate, 1438, 164, 469⟩,
  ⟨.muxGate, 1438, 163, 468⟩,
  ⟨.muxGate, 1438, 152, 465⟩,
  ⟨.muxGate, 1438, 153, 466⟩,
  ⟨.muxGate, 1438, 154, 467⟩,
  ⟨.muxGate, 1438, 149, 462⟩,
  ⟨.muxGate, 1438, 150, 463⟩,
  ⟨.muxGate, 1438, 151, 464⟩,
  ⟨.muxGate, 1438, 146, 459⟩,
  ⟨.muxGate, 1438, 147, 460⟩,
  ⟨.muxGate, 1438, 148, 461⟩,
  ⟨.muxGate, 1438, 143, 456⟩,
  ⟨.muxGate, 1438, 144, 457⟩,
  ⟨.muxGate, 1438, 145, 458⟩,
  ⟨.muxGate, 1438, 140, 453⟩,
  ⟨.muxGate, 1438, 141, 454⟩,
  ⟨.muxGate, 1438, 142, 455⟩,
  ⟨.muxGate, 1438, 137, 450⟩,
  ⟨.muxGate, 1438, 138, 451⟩,
  ⟨.muxGate, 1438, 139, 452⟩,
  ⟨.muxGate, 1438, 134, 447⟩,
  ⟨.muxGate, 1438, 135, 448⟩,
  ⟨.muxGate, 1438, 136, 449⟩,
  ⟨.muxGate, 1438, 131, 444⟩,
  ⟨.muxGate, 1438, 132, 445⟩,
  ⟨.muxGate, 1438, 133, 446⟩,
  ⟨.muxGate, 1438, 7, 441⟩,
  ⟨.muxGate, 1438, 8, 442⟩,
  ⟨.muxGate, 1438, 9, 443⟩,
  ⟨.muxGate, 1438, 39, 400⟩,
  ⟨.muxGate, 1438, 40, 401⟩,
  ⟨.muxGate, 1438, 41, 402⟩,
  ⟨.muxGate, 1438, 42, 403⟩,
  ⟨.muxGate, 1438, 43, 404⟩,
  ⟨.muxGate, 1438, 44, 405⟩,
  ⟨.muxGate, 1438, 45, 406⟩,
  ⟨.muxGate, 1438, 46, 407⟩,
  ⟨.muxGate, 1438, 47, 408⟩,
  ⟨.muxGate, 1438, 48, 409⟩,
  ⟨.muxGate, 1438, 49, 410⟩,
  ⟨.muxGate, 1438, 50, 411⟩,
  ⟨.muxGate, 1438, 51, 412⟩,
  ⟨.muxGate, 1438, 52, 413⟩,
  ⟨.muxGate, 1438, 53, 414⟩,
  ⟨.muxGate, 1438, 54, 415⟩,
  ⟨.muxGate, 1438, 55, 416⟩,
  ⟨.muxGate, 1438, 56, 417⟩,
  ⟨.muxGate, 1438, 57, 418⟩,
  ⟨.muxGate, 1438, 58, 419⟩,
  ⟨.muxGate, 1438, 59, 420⟩,
  ⟨.muxGate, 1438, 60, 421⟩,
  ⟨.muxGate, 1438, 61, 422⟩,
  ⟨.muxGate, 1438, 62, 423⟩,
  ⟨.muxGate, 1438, 63, 424⟩,
  ⟨.muxGate, 1438, 64, 425⟩,
  ⟨.muxGate, 1438, 65, 426⟩,
  ⟨.muxGate, 1438, 66, 427⟩,
  ⟨.muxGate, 1438, 67, 428⟩,
  ⟨.muxGate, 1438, 68, 429⟩,
  ⟨.muxGate, 1438, 69, 430⟩,
  ⟨.muxGate, 1438, 70, 431⟩,
  ⟨.muxGate, 1438, 71, 432⟩,
  ⟨.muxGate, 1438, 72, 433⟩,
  ⟨.muxGate, 1438, 73, 434⟩,
  ⟨.muxGate, 1438, 74, 435⟩,
  ⟨.muxGate, 1438, 75, 436⟩,
  ⟨.muxGate, 1438, 76, 437⟩,
  ⟨.muxGate, 1438, 77, 438⟩,
  ⟨.muxGate, 1438, 78, 439⟩,
  ⟨.muxGate, 1438, 79, 440⟩,
  ⟨.muxGate, 1438, 115, 399⟩,
  ⟨.muxGate, 1438, 27, 397⟩,
  ⟨.muxGate, 1438, 28, 398⟩,
  ⟨.muxGate, 1438, 35, 396⟩,
  ⟨.muxGate, 1438, 37, 395⟩,
  ⟨.muxGate, 1438, 38, 394⟩,
  ⟨.muxGate, 1438, 36, 393⟩,
  ⟨.muxGate, 1438, 34, 392⟩,
  ⟨.muxGate, 1438, 32, 391⟩,
  ⟨.muxGate, 1438, 33, 390⟩,
  ⟨.muxGate, 1438, 30, 388⟩,
  ⟨.muxGate, 1438, 31, 389⟩,
  ⟨.muxGate, 1438, 29, 387⟩,
  ⟨.muxGate, 1438, 116, 373⟩,
  ⟨.muxGate, 1438, 117, 374⟩,
  ⟨.muxGate, 1438, 118, 375⟩,
  ⟨.muxGate, 1438, 119, 376⟩,
  ⟨.muxGate, 1438, 120, 377⟩,
  ⟨.muxGate, 1438, 121, 378⟩,
  ⟨.muxGate, 1438, 122, 379⟩,
  ⟨.muxGate, 1438, 123, 380⟩,
  ⟨.muxGate, 1438, 124, 381⟩,
  ⟨.muxGate, 1438, 125, 382⟩,
  ⟨.muxGate, 1438, 126, 383⟩,
  ⟨.muxGate, 1438, 127, 384⟩,
  ⟨.muxGate, 1438, 128, 385⟩,
  ⟨.muxGate, 1438, 129, 386⟩,
  ⟨.muxGate, 1438, 11, 357⟩,
  ⟨.muxGate, 1438, 12, 358⟩,
  ⟨.muxGate, 1438, 13, 359⟩,
  ⟨.muxGate, 1438, 14, 360⟩,
  ⟨.muxGate, 1438, 15, 361⟩,
  ⟨.muxGate, 1438, 16, 362⟩,
  ⟨.muxGate, 1438, 17, 363⟩,
  ⟨.muxGate, 1438, 18, 364⟩,
  ⟨.muxGate, 1438, 19, 365⟩,
  ⟨.muxGate, 1438, 20, 366⟩,
  ⟨.muxGate, 1438, 21, 367⟩,
  ⟨.muxGate, 1438, 22, 368⟩,
  ⟨.muxGate, 1438, 23, 369⟩,
  ⟨.muxGate, 1438, 24, 370⟩,
  ⟨.muxGate, 1438, 25, 371⟩,
  ⟨.muxGate, 1438, 26, 372⟩,
  ⟨.muxGate, 1438, 80, 322⟩,
  ⟨.muxGate, 1438, 81, 323⟩,
  ⟨.muxGate, 1438, 82, 324⟩,
  ⟨.muxGate, 1438, 83, 325⟩,
  ⟨.muxGate, 1438, 84, 326⟩,
  ⟨.muxGate, 1438, 85, 327⟩,
  ⟨.muxGate, 1438, 86, 328⟩,
  ⟨.muxGate, 1438, 87, 329⟩,
  ⟨.muxGate, 1438, 88, 330⟩,
  ⟨.muxGate, 1438, 89, 331⟩,
  ⟨.muxGate, 1438, 90, 332⟩,
  ⟨.muxGate, 1438, 91, 333⟩,
  ⟨.muxGate, 1438, 92, 334⟩,
  ⟨.muxGate, 1438, 93, 335⟩,
  ⟨.muxGate, 1438, 94, 336⟩,
  ⟨.muxGate, 1438, 95, 337⟩,
  ⟨.muxGate, 1438, 96, 338⟩,
  ⟨.muxGate, 1438, 97, 339⟩,
  ⟨.muxGate, 1438, 98, 340⟩,
  ⟨.muxGate, 1438, 99, 341⟩,
  ⟨.muxGate, 1438, 100, 342⟩,
  ⟨.muxGate, 1438, 101, 343⟩,
  ⟨.muxGate, 1438, 102, 344⟩,
  ⟨.muxGate, 1438, 103, 345⟩,
  ⟨.muxGate, 1438, 104, 346⟩,
  ⟨.muxGate, 1438, 105, 347⟩,
  ⟨.muxGate, 1438, 106, 348⟩,
  ⟨.muxGate, 1438, 107, 349⟩,
  ⟨.muxGate, 1438, 108, 350⟩,
  ⟨.muxGate, 1438, 109, 351⟩,
  ⟨.muxGate, 1438, 110, 352⟩,
  ⟨.muxGate, 1438, 111, 353⟩,
  ⟨.muxGate, 1438, 112, 354⟩,
  ⟨.muxGate, 1438, 113, 355⟩,
  ⟨.muxGate, 1438, 114, 356⟩,
]

private def gateBlock_3 : Array (RTL2Lean.Gate RTL2Lean.GateOp) := #[
  ⟨.muxGate, 1438, 273, 320⟩,
  ⟨.muxGate, 1438, 274, 321⟩,
  ⟨.muxGate, 1438, 271, 587⟩,
  ⟨.muxGate, 1438, 272, 586⟩,
  ⟨.muxGate, 1438, 171, 584⟩,
  ⟨.muxGate, 1438, 172, 585⟩,
  ⟨.muxGate, 1438, 178, 583⟩,
  ⟨.muxGate, 1438, 179, 582⟩,
  ⟨.muxGate, 1438, 180, 581⟩,
  ⟨.muxGate, 1438, 176, 580⟩,
  ⟨.muxGate, 1438, 177, 579⟩,
  ⟨.muxGate, 1438, 181, 541⟩,
  ⟨.muxGate, 1438, 182, 542⟩,
  ⟨.muxGate, 1438, 183, 543⟩,
  ⟨.muxGate, 1438, 184, 544⟩,
  ⟨.muxGate, 1438, 185, 545⟩,
  ⟨.muxGate, 1438, 186, 546⟩,
  ⟨.muxGate, 1438, 187, 547⟩,
  ⟨.muxGate, 1438, 188, 548⟩,
  ⟨.muxGate, 1438, 189, 549⟩,
  ⟨.muxGate, 1438, 190, 550⟩,
  ⟨.muxGate, 1438, 191, 551⟩,
  ⟨.muxGate, 1438, 192, 552⟩,
  ⟨.muxGate, 1438, 193, 553⟩,
  ⟨.muxGate, 1438, 194, 554⟩,
  ⟨.muxGate, 1438, 195, 555⟩,
  ⟨.muxGate, 1438, 196, 556⟩,
  ⟨.muxGate, 1438, 197, 557⟩,
  ⟨.muxGate, 1438, 198, 558⟩,
  ⟨.muxGate, 1438, 199, 559⟩,
  ⟨.muxGate, 1438, 200, 560⟩,
  ⟨.muxGate, 1438, 201, 561⟩,
  ⟨.muxGate, 1438, 202, 562⟩,
  ⟨.muxGate, 1438, 203, 563⟩,
  ⟨.muxGate, 1438, 204, 564⟩,
  ⟨.muxGate, 1438, 205, 565⟩,
  ⟨.muxGate, 1438, 206, 566⟩,
  ⟨.muxGate, 1438, 207, 567⟩,
  ⟨.muxGate, 1438, 208, 568⟩,
  ⟨.muxGate, 1438, 209, 569⟩,
  ⟨.muxGate, 1438, 210, 570⟩,
  ⟨.muxGate, 1438, 211, 571⟩,
  ⟨.muxGate, 1438, 212, 572⟩,
  ⟨.muxGate, 1438, 213, 573⟩,
  ⟨.muxGate, 1438, 214, 574⟩,
  ⟨.muxGate, 1438, 215, 575⟩,
  ⟨.muxGate, 1438, 216, 576⟩,
  ⟨.muxGate, 1438, 217, 577⟩,
  ⟨.muxGate, 1438, 218, 578⟩,
  ⟨.muxGate, 1438, 174, 539⟩,
  ⟨.muxGate, 1438, 175, 540⟩,
  ⟨.muxGate, 1438, 173, 538⟩,
  ⟨.muxGate, 1438, 257, 524⟩,
  ⟨.muxGate, 1438, 258, 525⟩,
  ⟨.muxGate, 1438, 259, 526⟩,
  ⟨.muxGate, 1438, 260, 527⟩,
  ⟨.muxGate, 1438, 261, 528⟩,
  ⟨.muxGate, 1438, 262, 529⟩,
  ⟨.muxGate, 1438, 263, 530⟩,
  ⟨.muxGate, 1438, 264, 531⟩,
  ⟨.muxGate, 1438, 265, 532⟩,
  ⟨.muxGate, 1438, 266, 533⟩,
  ⟨.muxGate, 1438, 267, 534⟩,
  ⟨.muxGate, 1438, 268, 535⟩,
  ⟨.muxGate, 1438, 269, 536⟩,
  ⟨.muxGate, 1438, 270, 537⟩,
  ⟨.muxGate, 1438, 219, 486⟩,
  ⟨.muxGate, 1438, 220, 487⟩,
  ⟨.muxGate, 1438, 221, 488⟩,
  ⟨.muxGate, 1438, 222, 489⟩,
  ⟨.muxGate, 1438, 223, 490⟩,
  ⟨.muxGate, 1438, 224, 491⟩,
  ⟨.muxGate, 1438, 225, 492⟩,
  ⟨.muxGate, 1438, 226, 493⟩,
  ⟨.muxGate, 1438, 227, 494⟩,
  ⟨.muxGate, 1438, 228, 495⟩,
  ⟨.muxGate, 1438, 229, 496⟩,
  ⟨.muxGate, 1438, 230, 497⟩,
  ⟨.muxGate, 1438, 231, 498⟩,
  ⟨.muxGate, 1438, 232, 499⟩,
  ⟨.muxGate, 1438, 233, 500⟩,
  ⟨.muxGate, 1438, 234, 501⟩,
  ⟨.muxGate, 1438, 235, 502⟩,
  ⟨.muxGate, 1438, 236, 503⟩,
  ⟨.muxGate, 1438, 237, 504⟩,
  ⟨.orGate, 1438, 948, 0⟩,
  ⟨.andGate, 1438, 317, 0⟩,
  ⟨.notGate, 1439, 0, 0⟩,
  ⟨.muxGate, 1440, 277, 626⟩,
  ⟨.muxGate, 1440, 278, 627⟩,
  ⟨.muxGate, 1440, 279, 588⟩,
  ⟨.muxGate, 1440, 280, 589⟩,
  ⟨.muxGate, 1440, 281, 590⟩,
  ⟨.muxGate, 1440, 282, 591⟩,
  ⟨.muxGate, 1440, 283, 592⟩,
  ⟨.muxGate, 1440, 284, 593⟩,
  ⟨.muxGate, 1440, 285, 594⟩,
  ⟨.muxGate, 1440, 286, 595⟩,
  ⟨.muxGate, 1440, 287, 596⟩,
  ⟨.muxGate, 1440, 288, 597⟩,
  ⟨.muxGate, 1440, 289, 598⟩,
  ⟨.muxGate, 1440, 290, 599⟩,
  ⟨.muxGate, 1440, 291, 600⟩,
  ⟨.muxGate, 1440, 292, 601⟩,
  ⟨.muxGate, 1440, 293, 602⟩,
  ⟨.muxGate, 1440, 294, 603⟩,
  ⟨.muxGate, 1440, 295, 604⟩,
  ⟨.muxGate, 1440, 296, 605⟩,
  ⟨.muxGate, 1440, 297, 606⟩,
  ⟨.muxGate, 1440, 298, 607⟩,
  ⟨.muxGate, 1440, 299, 608⟩,
  ⟨.muxGate, 1440, 300, 609⟩,
  ⟨.muxGate, 1440, 301, 610⟩,
  ⟨.muxGate, 1440, 302, 611⟩,
  ⟨.muxGate, 1440, 303, 612⟩,
  ⟨.muxGate, 1440, 304, 613⟩,
  ⟨.muxGate, 1440, 305, 614⟩,
  ⟨.muxGate, 1440, 306, 615⟩,
  ⟨.muxGate, 1440, 307, 616⟩,
  ⟨.muxGate, 1440, 308, 617⟩,
  ⟨.muxGate, 1440, 309, 618⟩,
  ⟨.muxGate, 1440, 310, 619⟩,
  ⟨.muxGate, 1440, 311, 620⟩,
  ⟨.muxGate, 1440, 312, 621⟩,
  ⟨.muxGate, 1440, 313, 622⟩,
  ⟨.muxGate, 1440, 314, 623⟩,
  ⟨.muxGate, 1440, 315, 624⟩,
  ⟨.muxGate, 1440, 316, 625⟩,
  ⟨.orGate, 1440, 949, 0⟩,
  ⟨.muxGate, 1440, 0, 628⟩,
  ⟨.muxGate, 1440, 1, 629⟩,
  ⟨.muxGate, 1440, 0, 630⟩,
  ⟨.muxGate, 1440, 0, 631⟩,
  ⟨.notGate, 1441, 0, 0⟩,
  ⟨.notGate, 1446, 0, 0⟩,
  ⟨.notGate, 1447, 0, 0⟩,
  ⟨.notGate, 1448, 0, 0⟩,
  ⟨.notGate, 1449, 0, 0⟩,
  ⟨.notGate, 1450, 0, 0⟩,
  ⟨.orGate, 1451, 3, 0⟩,
  ⟨.orGate, 1452, 1453, 0⟩,
  ⟨.orGate, 1454, 1455, 0⟩,
  ⟨.orGate, 1456, 1457, 0⟩,
  ⟨.orGate, 1458, 1459, 0⟩,
  ⟨.orGate, 1460, 1461, 0⟩,
  ⟨.orGate, 1462, 1463, 0⟩,
  ⟨.orGate, 1464, 1465, 0⟩,
  ⟨.orGate, 1466, 1467, 0⟩,
  ⟨.orGate, 1468, 1469, 0⟩,
  ⟨.orGate, 1470, 1471, 0⟩,
  ⟨.orGate, 1472, 1473, 0⟩,
  ⟨.orGate, 1474, 1475, 0⟩,
  ⟨.orGate, 1476, 1477, 0⟩,
  ⟨.orGate, 1478, 1479, 0⟩,
  ⟨.orGate, 1480, 1481, 0⟩,
  ⟨.orGate, 1482, 1483, 0⟩,
  ⟨.orGate, 1484, 1485, 0⟩,
  ⟨.orGate, 1486, 1487, 0⟩,
  ⟨.orGate, 1488, 1489, 0⟩,
  ⟨.orGate, 1490, 1491, 0⟩,
  ⟨.orGate, 1492, 1493, 0⟩,
  ⟨.orGate, 1494, 1495, 0⟩,
  ⟨.orGate, 1496, 1497, 0⟩,
  ⟨.orGate, 1498, 1499, 0⟩,
  ⟨.orGate, 1500, 1501, 0⟩,
  ⟨.orGate, 1502, 1503, 0⟩,
  ⟨.orGate, 1504, 1505, 0⟩,
  ⟨.orGate, 1506, 1507, 0⟩,
  ⟨.orGate, 1508, 1509, 0⟩,
  ⟨.orGate, 1510, 1511, 0⟩,
  ⟨.orGate, 1512, 1513, 0⟩,
  ⟨.orGate, 1514, 1515, 0⟩,
  ⟨.orGate, 1516, 1517, 0⟩,
  ⟨.orGate, 1519, 1520, 0⟩,
  ⟨.orGate, 1521, 1522, 0⟩,
  ⟨.orGate, 1523, 1524, 0⟩,
  ⟨.orGate, 1525, 1526, 0⟩,
  ⟨.orGate, 1527, 1528, 0⟩,
  ⟨.andGate, 1530, 634, 0⟩,
  ⟨.andGate, 1531, 948, 0⟩,
  ⟨.andGate, 1532, 949, 0⟩,
  ⟨.andGate, 1802, 1275, 0⟩,
  ⟨.andGate, 1803, 1801, 0⟩,
  ⟨.andGate, 1849, 1844, 0⟩,
  ⟨.orGate, 1851, 1850, 0⟩,
  ⟨.andGate, 1851, 948, 0⟩,
  ⟨.andGate, 1845, 1852, 0⟩,
  ⟨.andGate, 1846, 1852, 0⟩,
  ⟨.andGate, 1847, 1852, 0⟩,
  ⟨.andGate, 1848, 1852, 0⟩,
  ⟨.andGate, 1442, 1853, 0⟩,
  ⟨.andGate, 1443, 1853, 0⟩,
  ⟨.andGate, 1444, 1853, 0⟩,
  ⟨.andGate, 1445, 1853, 0⟩,
  ⟨.orGate, 1854, 1853, 0⟩,
  ⟨.andGate, 1269, 1854, 0⟩,
  ⟨.andGate, 1270, 1854, 0⟩,
  ⟨.andGate, 1271, 1854, 0⟩,
  ⟨.andGate, 1272, 1854, 0⟩,
  ⟨.orGate, 1856, 1857, 0⟩,
  ⟨.orGate, 1858, 1859, 0⟩,
  ⟨.orGate, 1860, 1861, 0⟩,
  ⟨.orGate, 1862, 1863, 0⟩,
  ⟨.orGate, 1864, 1865, 0⟩,
  ⟨.orGate, 1866, 1867, 0⟩,
  ⟨.orGate, 1868, 1869, 0⟩,
  ⟨.orGate, 1870, 1871, 0⟩,
  ⟨.orGate, 1872, 1873, 0⟩,
  ⟨.orGate, 1874, 1875, 0⟩,
  ⟨.orGate, 1876, 1877, 0⟩,
  ⟨.orGate, 1878, 1879, 0⟩,
  ⟨.orGate, 1880, 1881, 0⟩,
  ⟨.orGate, 1882, 1883, 0⟩,
  ⟨.orGate, 1884, 1885, 0⟩,
  ⟨.orGate, 1886, 1887, 0⟩,
  ⟨.orGate, 1888, 1518, 0⟩,
  ⟨.orGate, 1889, 1890, 0⟩,
  ⟨.orGate, 1891, 1892, 0⟩,
  ⟨.andGate, 1894, 949, 0⟩,
  ⟨.muxGate, 1897, 1, 628⟩,
  ⟨.muxGate, 1897, 0, 629⟩,
  ⟨.muxGate, 1897, 1, 630⟩,
  ⟨.muxGate, 1897, 0, 631⟩,
  ⟨.muxGate, 319, 0, 1898⟩,
  ⟨.muxGate, 319, 0, 1899⟩,
  ⟨.andGate, 1901, 949, 0⟩,
  ⟨.orGate, 1900, 1910, 0⟩,
  ⟨.orGate, 1911, 1906, 0⟩,
  ⟨.orGate, 1912, 1907, 0⟩,
  ⟨.orGate, 1913, 1908, 0⟩,
  ⟨.orGate, 1914, 1909, 0⟩,
  ⟨.orGate, 1915, 1916, 0⟩,
  ⟨.orGate, 1917, 1918, 0⟩,
  ⟨.orGate, 1919, 1920, 0⟩,
  ⟨.orGate, 1921, 1922, 0⟩,
  ⟨.orGate, 1923, 1924, 0⟩,
  ⟨.orGate, 1925, 1926, 0⟩,
  ⟨.orGate, 1927, 1928, 0⟩,
  ⟨.orGate, 1929, 1930, 0⟩,
  ⟨.orGate, 1932, 1933, 0⟩,
  ⟨.andGate, 1934, 948, 0⟩,
  ⟨.andGate, 1935, 1850, 0⟩,
  ⟨.andGate, 1936, 1850, 0⟩,
  ⟨.andGate, 1937, 1850, 0⟩,
  ⟨.andGate, 1938, 1850, 0⟩,
  ⟨.orGate, 1942, 1852, 0⟩,
  ⟨.orGate, 1947, 1948, 0⟩,
  ⟨.orGate, 1949, 1950, 0⟩,
  ⟨.orGate, 1951, 1952, 0⟩,
  ⟨.orGate, 1953, 1954, 0⟩,
  ⟨.orGate, 1955, 1893, 0⟩,
  ⟨.orGate, 1957, 1943, 0⟩,
  ⟨.orGate, 1851, 1958, 0⟩,
  ⟨.orGate, 1851, 1959, 0⟩,
  ⟨.orGate, 1960, 1946, 0⟩,
  ⟨.orGate, 1962, 1963, 0⟩,
]

private def gateBlock_4 : Array (RTL2Lean.Gate RTL2Lean.GateOp) := #[
  ⟨.orGate, 1964, 1965, 0⟩,
  ⟨.notGate, 1966, 0, 0⟩,
  ⟨.orGate, 1967, 1902, 0⟩,
  ⟨.orGate, 1968, 1944, 0⟩,
  ⟨.orGate, 1969, 1945, 0⟩,
  ⟨.orGate, 1970, 1905, 0⟩,
  ⟨.orGate, 1971, 1972, 0⟩,
  ⟨.andGate, 317, 1973, 0⟩,
  ⟨.muxGate, 1961, 1974, 628⟩,
  ⟨.orGate, 1975, 1903, 0⟩,
  ⟨.orGate, 1976, 1904, 0⟩,
  ⟨.muxGate, 1961, 1977, 631⟩,
  ⟨.orGate, 1978, 1931, 0⟩,
  ⟨.orGate, 1266, 1979, 0⟩,
  ⟨.muxGate, 319, 1, 1980⟩,
  ⟨.muxGate, 1961, 1981, 629⟩,
  ⟨.muxGate, 1961, 1982, 630⟩,
  ⟨.muxGate, 319, 0, 1983⟩,
  ⟨.notGate, 1984, 0, 0⟩,
  ⟨.muxGate, 319, 0, 1987⟩,
  ⟨.muxGate, 319, 0, 1988⟩,
  ⟨.andGate, 275, 1990, 0⟩,
  ⟨.orGate, 1265, 1993, 0⟩,
]

set_option maxRecDepth 8192 in
set_option maxHeartbeats 0 in
private def evalWires (state : State) (input : Inputs) : Array Bool :=
  let wires := wireInit_0 input state
  let wires := wires ++ wireInit_1 input state
  let wires := wires ++ wireInit_2 input state
  let wires := wires ++ wireInit_3 input state
  let wires := RTL2Lean.evalGates RTL2Lean.evaluateGate gateBlock_0 wires
  let wires := RTL2Lean.evalGates RTL2Lean.evaluateGate gateBlock_1 wires
  let wires := RTL2Lean.evalGates RTL2Lean.evaluateGate gateBlock_2 wires
  let wires := RTL2Lean.evalGates RTL2Lean.evaluateGate gateBlock_3 wires
  let wires := RTL2Lean.evalGates RTL2Lean.evaluateGate gateBlock_4 wires
  wires

private def packChunk_0 (wires : Array Bool) : List Bool :=
  [wires[1716]!, wires[1717]!, wires[1681]!, wires[1682]!, wires[1683]!, wires[1684]!, wires[1685]!, wires[1686]!, wires[1687]!, wires[1688]!, wires[1689]!, wires[1690]!, wires[1691]!, wires[1692]!, wires[1693]!, wires[1694]!, wires[1695]!, wires[1696]!, wires[1697]!, wires[1698]!, wires[1699]!, wires[1700]!, wires[1701]!, wires[1702]!, wires[1703]!, wires[1704]!, wires[1705]!, wires[1706]!, wires[1707]!, wires[1708]!, wires[1709]!, wires[1710]!, wires[1711]!, wires[1712]!, wires[1713]!, wires[1714]!, wires[1715]!, wires[1665]!, wires[1666]!, wires[1667]!, wires[1668]!, wires[1669]!, wires[1670]!, wires[1671]!, wires[1672]!, wires[1673]!, wires[1674]!, wires[1675]!, wires[1676]!, wires[1677]!, wires[1678]!, wires[1679]!, wires[1680]!, wires[1651]!, wires[1652]!, wires[1653]!, wires[1654]!, wires[1655]!, wires[1656]!, wires[1657]!, wires[1658]!, wires[1659]!, wires[1660]!, wires[1661]!, wires[1662]!, wires[1663]!, wires[1664]!, wires[1650]!, wires[1648]!, wires[1649]!, wires[1647]!, wires[1646]!, wires[1645]!, wires[1644]!, wires[1643]!, wires[1642]!, wires[1641]!, wires[1639]!, wires[1640]!, wires[1638]!, wires[1597]!, wires[1598]!, wires[1599]!, wires[1600]!, wires[1601]!, wires[1602]!, wires[1603]!, wires[1604]!, wires[1605]!, wires[1606]!, wires[1607]!, wires[1608]!, wires[1609]!, wires[1610]!, wires[1611]!, wires[1612]!, wires[1613]!, wires[1614]!, wires[1615]!, wires[1616]!, wires[1617]!, wires[1618]!, wires[1619]!, wires[1620]!, wires[1621]!, wires[1622]!, wires[1623]!, wires[1624]!, wires[1625]!, wires[1626]!, wires[1627]!, wires[1628]!, wires[1629]!, wires[1630]!, wires[1631]!, wires[1632]!, wires[1633]!, wires[1634]!, wires[1635]!, wires[1636]!, wires[1637]!, wires[1594]!, wires[1595]!, wires[1596]!, wires[1591]!, wires[1592]!, wires[1593]!, wires[1588]!, wires[1589]!, wires[1590]!, wires[1585]!, wires[1586]!, wires[1587]!, wires[1582]!, wires[1583]!, wires[1584]!, wires[1579]!, wires[1580]!, wires[1581]!, wires[1576]!, wires[1577]!, wires[1578]!, wires[1573]!, wires[1574]!, wires[1575]!, wires[1570]!, wires[1571]!, wires[1572]!, wires[1569]!, wires[1568]!, wires[1567]!, wires[1566]!, wires[1565]!, wires[1564]!, wires[1563]!, wires[1562]!, wires[1561]!, wires[1560]!, wires[1559]!, wires[1558]!, wires[1557]!, wires[1556]!, wires[1555]!, wires[1554]!, wires[1553]!, wires[1552]!, wires[1782]!, wires[1783]!, wires[1784]!, wires[1785]!, wires[1786]!, wires[1787]!, wires[1788]!, wires[1789]!, wires[1790]!, wires[1791]!, wires[1792]!, wires[1793]!, wires[1794]!, wires[1795]!, wires[1796]!, wires[1797]!, wires[1798]!, wires[1799]!, wires[1800]!, wires[1533]!, wires[1534]!, wires[1535]!, wires[1536]!, wires[1537]!, wires[1538]!, wires[1539]!, wires[1540]!, wires[1541]!, wires[1542]!, wires[1543]!, wires[1544]!, wires[1545]!, wires[1546]!, wires[1547]!, wires[1548]!, wires[1549]!, wires[1550]!, wires[1551]!, wires[1768]!, wires[1769]!, wires[1770]!, wires[1771]!, wires[1772]!, wires[1773]!, wires[1774]!, wires[1775]!, wires[1776]!, wires[1777]!, wires[1778]!, wires[1779]!, wires[1780]!, wires[1781]!, wires[1767]!, wires[1765]!, wires[1766]!, wires[1727]!, wires[1728]!, wires[1729]!, wires[1730]!, wires[1731]!, wires[1732]!, wires[1733]!, wires[1734]!, wires[1735]!, wires[1736]!, wires[1737]!, wires[1738]!, wires[1739]!, wires[1740]!, wires[1741]!, wires[1742]!, wires[1743]!, wires[1744]!, wires[1745]!, wires[1746]!, wires[1747]!, wires[1748]!, wires[1749]!, wires[1750]!, wires[1751]!, wires[1752]!, wires[1753]!, wires[1754]!, wires[1755]!, wires[1756]!, wires[1757]!, wires[1758]!, wires[1759]!, wires[1760]!, wires[1761]!]

private def packChunk_1 (wires : Array Bool) : List Bool :=
  [wires[1762]!, wires[1763]!, wires[1764]!, wires[1726]!, wires[1725]!, wires[1724]!, wires[1723]!, wires[1722]!, wires[1720]!, wires[1721]!, wires[1719]!, wires[1718]!, wires[1806]!, wires[1807]!, wires[1808]!, wires[1809]!, wires[1810]!, wires[1811]!, wires[1812]!, wires[1813]!, wires[1814]!, wires[1815]!, wires[1816]!, wires[1817]!, wires[1818]!, wires[1819]!, wires[1820]!, wires[1821]!, wires[1822]!, wires[1823]!, wires[1824]!, wires[1825]!, wires[1826]!, wires[1827]!, wires[1828]!, wires[1829]!, wires[1830]!, wires[1831]!, wires[1832]!, wires[1833]!, wires[1834]!, wires[1835]!, wires[1836]!, wires[1837]!, wires[1838]!, wires[1839]!, wires[1840]!, wires[1841]!, wires[1842]!, wires[1843]!, wires[1804]!, wires[1805]!, wires[1986]!, wires[1991]!, wires[1992]!, wires[1989]!, wires[1529]!, wires[632]!, wires[1895]!, wires[1896]!, wires[271]!, wires[272]!, wires[171]!, wires[172]!, wires[178]!, wires[179]!, wires[180]!, wires[176]!, wires[177]!, wires[181]!, wires[182]!, wires[183]!, wires[184]!, wires[185]!, wires[186]!, wires[187]!, wires[188]!, wires[189]!, wires[190]!, wires[191]!, wires[192]!, wires[193]!, wires[194]!, wires[195]!, wires[196]!, wires[197]!, wires[198]!, wires[199]!, wires[200]!, wires[201]!, wires[202]!, wires[203]!, wires[204]!, wires[205]!, wires[206]!, wires[207]!, wires[208]!, wires[209]!, wires[210]!, wires[211]!, wires[212]!, wires[213]!, wires[214]!, wires[215]!, wires[216]!, wires[217]!, wires[218]!, wires[174]!, wires[175]!, wires[173]!, wires[257]!, wires[258]!, wires[259]!, wires[260]!, wires[261]!, wires[262]!, wires[263]!, wires[264]!, wires[265]!, wires[266]!, wires[267]!, wires[268]!, wires[269]!, wires[270]!, wires[219]!, wires[220]!, wires[221]!, wires[222]!, wires[223]!, wires[224]!, wires[225]!, wires[226]!, wires[227]!, wires[228]!, wires[229]!, wires[230]!, wires[231]!, wires[232]!, wires[233]!, wires[234]!, wires[235]!, wires[236]!, wires[237]!, wires[238]!, wires[239]!, wires[240]!, wires[241]!, wires[242]!, wires[243]!, wires[244]!, wires[245]!, wires[246]!, wires[247]!, wires[248]!, wires[249]!, wires[250]!, wires[251]!, wires[252]!, wires[253]!, wires[254]!, wires[255]!, wires[256]!, wires[10]!, wires[130]!, wires[162]!, wires[161]!, wires[160]!, wires[159]!, wires[158]!, wires[157]!, wires[156]!, wires[155]!, wires[170]!, wires[169]!, wires[168]!, wires[167]!, wires[166]!, wires[165]!, wires[164]!, wires[163]!, wires[152]!, wires[153]!, wires[154]!, wires[149]!, wires[150]!, wires[151]!, wires[146]!, wires[147]!, wires[148]!, wires[143]!, wires[144]!, wires[145]!, wires[140]!, wires[141]!, wires[142]!, wires[137]!, wires[138]!, wires[139]!, wires[134]!, wires[135]!, wires[136]!, wires[131]!, wires[132]!, wires[133]!, wires[7]!, wires[8]!, wires[9]!, wires[39]!, wires[40]!, wires[41]!, wires[42]!, wires[43]!, wires[44]!, wires[45]!, wires[46]!, wires[47]!, wires[48]!, wires[49]!, wires[50]!, wires[51]!, wires[52]!, wires[53]!, wires[54]!, wires[55]!, wires[56]!, wires[57]!, wires[58]!, wires[59]!, wires[60]!, wires[61]!, wires[62]!, wires[63]!, wires[64]!, wires[65]!, wires[66]!, wires[67]!, wires[68]!, wires[69]!, wires[70]!, wires[71]!, wires[72]!, wires[73]!, wires[74]!, wires[75]!, wires[76]!, wires[77]!, wires[78]!, wires[79]!, wires[115]!, wires[27]!, wires[28]!, wires[35]!, wires[37]!, wires[38]!, wires[36]!, wires[34]!]

private def packChunk_2 (wires : Array Bool) : List Bool :=
  [wires[32]!, wires[33]!, wires[30]!, wires[31]!, wires[29]!, wires[116]!, wires[117]!, wires[118]!, wires[119]!, wires[120]!, wires[121]!, wires[122]!, wires[123]!, wires[124]!, wires[125]!, wires[126]!, wires[127]!, wires[128]!, wires[129]!, wires[11]!, wires[12]!, wires[13]!, wires[14]!, wires[15]!, wires[16]!, wires[17]!, wires[18]!, wires[19]!, wires[20]!, wires[21]!, wires[22]!, wires[23]!, wires[24]!, wires[25]!, wires[26]!, wires[80]!, wires[81]!, wires[82]!, wires[83]!, wires[84]!, wires[85]!, wires[86]!, wires[87]!, wires[88]!, wires[89]!, wires[90]!, wires[91]!, wires[92]!, wires[93]!, wires[94]!, wires[95]!, wires[96]!, wires[97]!, wires[98]!, wires[99]!, wires[100]!, wires[101]!, wires[102]!, wires[103]!, wires[104]!, wires[105]!, wires[106]!, wires[107]!, wires[108]!, wires[109]!, wires[110]!, wires[111]!, wires[112]!, wires[113]!, wires[114]!, wires[273]!, wires[274]!, wires[277]!, wires[278]!, wires[279]!, wires[280]!, wires[281]!, wires[282]!, wires[283]!, wires[284]!, wires[285]!, wires[286]!, wires[287]!, wires[288]!, wires[289]!, wires[290]!, wires[291]!, wires[292]!, wires[293]!, wires[294]!, wires[295]!, wires[296]!, wires[297]!, wires[298]!, wires[299]!, wires[300]!, wires[301]!, wires[302]!, wires[303]!, wires[304]!, wires[305]!, wires[306]!, wires[307]!, wires[308]!, wires[309]!, wires[310]!, wires[311]!, wires[312]!, wires[313]!, wires[314]!, wires[315]!, wires[316]!, wires[1855]!, wires[944]!, wires[1940]!, wires[1939]!]

private def packChunk_3 (wires : Array Bool) : List Bool :=
  [wires[320]!, wires[321]!, wires[322]!, wires[323]!, wires[324]!, wires[325]!, wires[326]!, wires[327]!, wires[328]!, wires[329]!, wires[330]!, wires[331]!, wires[332]!, wires[333]!, wires[334]!, wires[335]!, wires[336]!, wires[337]!, wires[338]!, wires[339]!, wires[340]!, wires[341]!, wires[342]!, wires[343]!, wires[344]!, wires[345]!, wires[346]!, wires[347]!, wires[348]!, wires[349]!, wires[350]!, wires[351]!, wires[352]!, wires[353]!, wires[354]!, wires[355]!, wires[356]!, wires[357]!, wires[358]!, wires[359]!, wires[360]!, wires[361]!, wires[362]!, wires[363]!, wires[364]!, wires[365]!, wires[366]!, wires[367]!, wires[368]!, wires[369]!, wires[370]!, wires[371]!, wires[372]!, wires[373]!, wires[374]!, wires[375]!, wires[376]!, wires[377]!, wires[378]!, wires[379]!, wires[380]!, wires[381]!, wires[382]!, wires[383]!, wires[384]!, wires[385]!, wires[386]!, wires[387]!, wires[388]!, wires[389]!, wires[390]!, wires[391]!, wires[392]!, wires[393]!, wires[394]!, wires[395]!, wires[396]!, wires[397]!, wires[398]!, wires[399]!, wires[400]!, wires[401]!, wires[402]!, wires[403]!, wires[404]!, wires[405]!, wires[406]!, wires[407]!, wires[408]!, wires[409]!, wires[410]!, wires[411]!, wires[412]!, wires[413]!, wires[414]!, wires[415]!, wires[416]!, wires[417]!, wires[418]!, wires[419]!, wires[420]!, wires[421]!, wires[422]!, wires[423]!, wires[424]!, wires[425]!, wires[426]!, wires[427]!, wires[428]!, wires[429]!, wires[430]!, wires[431]!, wires[432]!, wires[433]!, wires[434]!, wires[435]!, wires[436]!, wires[437]!, wires[438]!, wires[439]!, wires[440]!, wires[441]!, wires[442]!, wires[443]!, wires[444]!, wires[445]!, wires[446]!, wires[447]!, wires[448]!, wires[449]!, wires[450]!, wires[451]!, wires[452]!, wires[453]!, wires[454]!, wires[455]!, wires[456]!, wires[457]!, wires[458]!, wires[459]!, wires[460]!, wires[461]!, wires[462]!, wires[463]!, wires[464]!, wires[465]!, wires[466]!, wires[467]!, wires[468]!, wires[469]!, wires[470]!, wires[471]!, wires[472]!, wires[473]!, wires[474]!, wires[475]!, wires[476]!, wires[477]!, wires[478]!, wires[479]!, wires[480]!, wires[481]!, wires[482]!, wires[483]!, wires[484]!, wires[485]!, wires[486]!, wires[487]!, wires[488]!, wires[489]!, wires[490]!, wires[491]!, wires[492]!, wires[493]!, wires[494]!, wires[495]!, wires[496]!, wires[497]!, wires[498]!, wires[499]!, wires[500]!, wires[501]!, wires[502]!, wires[503]!, wires[504]!, wires[505]!, wires[506]!, wires[507]!, wires[508]!, wires[509]!, wires[510]!, wires[511]!, wires[512]!, wires[513]!, wires[514]!, wires[515]!, wires[516]!, wires[517]!, wires[518]!, wires[519]!, wires[520]!, wires[521]!, wires[522]!, wires[523]!, wires[524]!, wires[525]!, wires[526]!, wires[527]!, wires[528]!, wires[529]!, wires[530]!, wires[531]!, wires[532]!, wires[533]!, wires[534]!, wires[535]!, wires[536]!, wires[537]!, wires[538]!, wires[539]!, wires[540]!, wires[541]!, wires[542]!, wires[543]!, wires[544]!, wires[545]!, wires[546]!, wires[547]!, wires[548]!, wires[549]!, wires[550]!, wires[551]!, wires[552]!, wires[553]!, wires[554]!, wires[555]!, wires[556]!, wires[557]!, wires[558]!, wires[559]!, wires[560]!, wires[561]!, wires[562]!, wires[563]!, wires[564]!, wires[565]!, wires[566]!, wires[567]!, wires[568]!, wires[569]!, wires[570]!, wires[571]!, wires[572]!, wires[573]!, wires[574]!, wires[575]!]

private def packChunk_4 (wires : Array Bool) : List Bool :=
  [wires[576]!, wires[577]!, wires[578]!, wires[579]!, wires[580]!, wires[581]!, wires[582]!, wires[583]!, wires[584]!, wires[585]!, wires[586]!, wires[587]!, wires[588]!, wires[589]!, wires[590]!, wires[591]!, wires[592]!, wires[593]!, wires[594]!, wires[595]!, wires[596]!, wires[597]!, wires[598]!, wires[599]!, wires[600]!, wires[601]!, wires[602]!, wires[603]!, wires[604]!, wires[605]!, wires[606]!, wires[607]!, wires[608]!, wires[609]!, wires[610]!, wires[611]!, wires[612]!, wires[613]!, wires[614]!, wires[615]!, wires[616]!, wires[617]!, wires[618]!, wires[619]!, wires[620]!, wires[621]!, wires[622]!, wires[623]!, wires[624]!, wires[625]!, wires[626]!, wires[627]!, wires[628]!, wires[629]!, wires[630]!, wires[631]!, wires[632]!, wires[633]!, wires[634]!, wires[635]!, wires[636]!, wires[637]!, wires[638]!, wires[639]!, wires[640]!, wires[641]!, wires[642]!, wires[643]!, wires[644]!, wires[645]!, wires[646]!, wires[647]!, wires[648]!, wires[649]!, wires[650]!, wires[651]!, wires[652]!, wires[653]!, wires[654]!, wires[655]!, wires[656]!, wires[657]!, wires[658]!, wires[659]!, wires[660]!, wires[661]!, wires[662]!, wires[663]!, wires[664]!, wires[665]!, wires[666]!, wires[667]!, wires[668]!, wires[669]!, wires[670]!, wires[671]!, wires[672]!, wires[673]!, wires[674]!, wires[675]!, wires[676]!, wires[677]!, wires[678]!, wires[679]!, wires[680]!, wires[681]!, wires[682]!, wires[683]!, wires[684]!, wires[685]!, wires[686]!, wires[687]!, wires[688]!, wires[689]!, wires[690]!, wires[691]!, wires[692]!, wires[693]!, wires[694]!, wires[695]!, wires[696]!, wires[697]!, wires[698]!, wires[699]!, wires[700]!, wires[701]!, wires[702]!, wires[703]!, wires[704]!, wires[705]!, wires[706]!, wires[707]!, wires[708]!, wires[709]!, wires[710]!, wires[711]!, wires[712]!, wires[713]!, wires[714]!, wires[715]!, wires[716]!, wires[717]!, wires[718]!, wires[719]!, wires[720]!, wires[721]!, wires[722]!, wires[723]!, wires[724]!, wires[725]!, wires[726]!, wires[727]!, wires[728]!, wires[729]!, wires[730]!, wires[731]!, wires[732]!, wires[733]!, wires[734]!, wires[735]!, wires[736]!, wires[737]!, wires[738]!, wires[739]!, wires[740]!, wires[741]!, wires[742]!, wires[743]!, wires[744]!, wires[745]!, wires[746]!, wires[747]!, wires[748]!, wires[749]!, wires[750]!, wires[751]!, wires[752]!, wires[753]!, wires[754]!, wires[755]!, wires[756]!, wires[757]!, wires[758]!, wires[759]!, wires[760]!, wires[761]!, wires[762]!, wires[763]!, wires[764]!, wires[765]!, wires[766]!, wires[767]!, wires[768]!, wires[769]!, wires[770]!, wires[771]!, wires[772]!, wires[773]!, wires[774]!, wires[775]!, wires[776]!, wires[777]!, wires[778]!, wires[779]!, wires[780]!, wires[781]!, wires[782]!, wires[783]!, wires[784]!, wires[785]!, wires[786]!, wires[787]!, wires[788]!, wires[789]!, wires[790]!, wires[791]!, wires[792]!, wires[793]!, wires[794]!, wires[795]!, wires[796]!, wires[797]!, wires[798]!, wires[799]!, wires[800]!, wires[801]!, wires[802]!, wires[803]!, wires[804]!, wires[805]!, wires[806]!, wires[807]!, wires[808]!, wires[809]!, wires[810]!, wires[811]!, wires[812]!, wires[813]!, wires[814]!, wires[815]!, wires[816]!, wires[817]!, wires[818]!, wires[819]!, wires[820]!, wires[821]!, wires[822]!, wires[823]!, wires[824]!, wires[825]!, wires[826]!, wires[827]!, wires[828]!, wires[829]!, wires[830]!, wires[831]!]

private def packChunk_5 (wires : Array Bool) : List Bool :=
  [wires[832]!, wires[833]!, wires[834]!, wires[835]!, wires[836]!, wires[837]!, wires[838]!, wires[839]!, wires[840]!, wires[841]!, wires[842]!, wires[843]!, wires[844]!, wires[845]!, wires[846]!, wires[847]!, wires[848]!, wires[849]!, wires[850]!, wires[851]!, wires[852]!, wires[853]!, wires[854]!, wires[855]!, wires[856]!, wires[857]!, wires[858]!, wires[859]!, wires[860]!, wires[861]!, wires[862]!, wires[863]!, wires[864]!, wires[865]!, wires[866]!, wires[867]!, wires[868]!, wires[869]!, wires[870]!, wires[871]!, wires[872]!, wires[873]!, wires[874]!, wires[875]!, wires[876]!, wires[877]!, wires[878]!, wires[879]!, wires[880]!, wires[881]!, wires[882]!, wires[883]!, wires[884]!, wires[885]!, wires[886]!, wires[887]!, wires[888]!, wires[889]!, wires[890]!, wires[891]!, wires[892]!, wires[893]!, wires[894]!, wires[895]!, wires[896]!, wires[897]!, wires[898]!, wires[899]!, wires[900]!, wires[901]!, wires[902]!, wires[903]!, wires[904]!, wires[905]!, wires[906]!, wires[907]!, wires[908]!, wires[909]!, wires[910]!, wires[911]!, wires[912]!, wires[913]!, wires[914]!, wires[915]!, wires[916]!, wires[917]!, wires[918]!, wires[919]!, wires[920]!, wires[921]!, wires[922]!, wires[923]!, wires[924]!, wires[925]!, wires[926]!, wires[927]!, wires[928]!, wires[929]!, wires[930]!, wires[931]!, wires[932]!, wires[933]!, wires[934]!, wires[935]!, wires[936]!, wires[937]!, wires[938]!, wires[939]!, wires[940]!, wires[941]!, wires[942]!, wires[943]!, wires[944]!, wires[945]!, wires[949]!, wires[948]!]

def initialState (unconstrained : BitVec 628 := 0) : State :=
  { regs := (unconstrained &&& BitVec.ofNat _ 0xffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff00fffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff) }

def init (state : State) : Prop :=
  (state.regs &&& BitVec.ofNat _ 0xff00000000000000000000000000000000000000000000000000000000000000000000000000000) = BitVec.ofNat _ 0x0

set_option maxRecDepth 8192 in
set_option maxHeartbeats 0 in
private def evaluate (clockEdge : Bool) (state : State) (input : Inputs) : State × Frame :=
  let wires := evalWires state input
  let ev_p0_env_req := if wires[1437]! && !wires[1985]! then RTL2Lean.Event.failed else .quiet
  let ev_p1_env_resp := if wires[1437]! && !wires[1994]! then RTL2Lean.Event.failed else .quiet
  let ev_p2_goal_late := if true && wires[1941]! then RTL2Lean.Event.hit else .quiet
  let ev_p3_goal_wait := if true && wires[1956]! then RTL2Lean.Event.hit else .quiet
  let next : State := { regs := if clockEdge then BitVec.ofNat _ (RTL2Lean.packChunks [
    packChunk_0 wires,
    packChunk_1 wires,
    packChunk_2 wires]) else BitVec.ofNat _ (RTL2Lean.packChunks [
    packChunk_3 wires,
    packChunk_4 wires,
    packChunk_5 wires]) }
  (next, ⟨{ «io_ptw_req_0_bits_s2xlate» := BitVec.ofNat _ (RTL2Lean.pack [wires[626]!, wires[627]!]), «io_ptw_req_0_bits_vpn» := BitVec.ofNat _ (RTL2Lean.pack [wires[588]!, wires[589]!, wires[590]!, wires[591]!, wires[592]!, wires[593]!, wires[594]!, wires[595]!, wires[596]!, wires[597]!, wires[598]!, wires[599]!, wires[600]!, wires[601]!, wires[602]!, wires[603]!, wires[604]!, wires[605]!, wires[606]!, wires[607]!, wires[608]!, wires[609]!, wires[610]!, wires[611]!, wires[612]!, wires[613]!, wires[614]!, wires[615]!, wires[616]!, wires[617]!, wires[618]!, wires[619]!, wires[620]!, wires[621]!, wires[622]!, wires[623]!, wires[624]!, wires[625]!]), «io_ptw_req_0_valid» := BitVec.ofNat _ (RTL2Lean.pack [wires[949]!]), «io_ptw_resp_ready» := BitVec.ofNat _ (RTL2Lean.pack [wires[1273]!]), «io_tlb_req_0_ready» := BitVec.ofNat _ (RTL2Lean.pack [wires[1275]!]), «io_tlb_resp_bits_s1_addr_low» := BitVec.ofNat _ (RTL2Lean.pack [wires[441]!, wires[442]!, wires[443]!]), «io_tlb_resp_bits_s1_af» := BitVec.ofNat _ (RTL2Lean.pack [wires[485]!]), «io_tlb_resp_bits_s1_entry_asid» := BitVec.ofNat _ (RTL2Lean.pack [wires[357]!, wires[358]!, wires[359]!, wires[360]!, wires[361]!, wires[362]!, wires[363]!, wires[364]!, wires[365]!, wires[366]!, wires[367]!, wires[368]!, wires[369]!, wires[370]!, wires[371]!, wires[372]!]), «io_tlb_resp_bits_s1_entry_level» := BitVec.ofNat _ (RTL2Lean.pack [wires[397]!, wires[398]!]), «io_tlb_resp_bits_s1_entry_n» := BitVec.ofNat _ (RTL2Lean.pack [wires[387]!]), «io_tlb_resp_bits_s1_entry_pbmt» := BitVec.ofNat _ (RTL2Lean.pack [wires[388]!, wires[389]!]), «io_tlb_resp_bits_s1_entry_perm_a» := BitVec.ofNat _ (RTL2Lean.pack [wires[391]!]), «io_tlb_resp_bits_s1_entry_perm_d» := BitVec.ofNat _ (RTL2Lean.pack [wires[390]!]), «io_tlb_resp_bits_s1_entry_perm_g» := BitVec.ofNat _ (RTL2Lean.pack [wires[392]!]), «io_tlb_resp_bits_s1_entry_perm_r» := BitVec.ofNat _ (RTL2Lean.pack [wires[396]!]), «io_tlb_resp_bits_s1_entry_perm_u» := BitVec.ofNat _ (RTL2Lean.pack [wires[393]!]), «io_tlb_resp_bits_s1_entry_perm_w» := BitVec.ofNat _ (RTL2Lean.pack [wires[395]!]), «io_tlb_resp_bits_s1_entry_perm_x» := BitVec.ofNat _ (RTL2Lean.pack [wires[394]!]), «io_tlb_resp_bits_s1_entry_ppn» := BitVec.ofNat _ (RTL2Lean.pack [wires[400]!, wires[401]!, wires[402]!, wires[403]!, wires[404]!, wires[405]!, wires[406]!, wires[407]!, wires[408]!, wires[409]!, wires[410]!, wires[411]!, wires[412]!, wires[413]!, wires[414]!, wires[415]!, wires[416]!, wires[417]!, wires[418]!, wires[419]!, wires[420]!, wires[421]!, wires[422]!, wires[423]!, wires[424]!, wires[425]!, wires[426]!, wires[427]!, wires[428]!, wires[429]!, wires[430]!, wires[431]!, wires[432]!, wires[433]!, wires[434]!, wires[435]!, wires[436]!, wires[437]!, wires[438]!, wires[439]!, wires[440]!]), «io_tlb_resp_bits_s1_entry_tag» := BitVec.ofNat _ (RTL2Lean.pack [wires[322]!, wires[323]!, wires[324]!, wires[325]!, wires[326]!, wires[327]!, wires[328]!, wires[329]!, wires[330]!, wires[331]!, wires[332]!, wires[333]!, wires[334]!, wires[335]!, wires[336]!, wires[337]!, wires[338]!, wires[339]!, wires[340]!, wires[341]!, wires[342]!, wires[343]!, wires[344]!, wires[345]!, wires[346]!, wires[347]!, wires[348]!, wires[349]!, wires[350]!, wires[351]!, wires[352]!, wires[353]!, wires[354]!, wires[355]!, wires[356]!]), «io_tlb_resp_bits_s1_entry_v» := BitVec.ofNat _ (RTL2Lean.pack [wires[399]!]), «io_tlb_resp_bits_s1_entry_vmid» := BitVec.ofNat _ (RTL2Lean.pack [wires[373]!, wires[374]!, wires[375]!, wires[376]!, wires[377]!, wires[378]!, wires[379]!, wires[380]!, wires[381]!, wires[382]!, wires[383]!, wires[384]!, wires[385]!, wires[386]!]), «io_tlb_resp_bits_s1_pf» := BitVec.ofNat _ (RTL2Lean.pack [wires[484]!]), «io_tlb_resp_bits_s1_ppn_low_0» := BitVec.ofNat _ (RTL2Lean.pack [wires[444]!, wires[445]!, wires[446]!]), «io_tlb_resp_bits_s1_ppn_low_1» := BitVec.ofNat _ (RTL2Lean.pack [wires[447]!, wires[448]!, wires[449]!]), «io_tlb_resp_bits_s1_ppn_low_2» := BitVec.ofNat _ (RTL2Lean.pack [wires[450]!, wires[451]!, wires[452]!]), «io_tlb_resp_bits_s1_ppn_low_3» := BitVec.ofNat _ (RTL2Lean.pack [wires[453]!, wires[454]!, wires[455]!]), «io_tlb_resp_bits_s1_ppn_low_4» := BitVec.ofNat _ (RTL2Lean.pack [wires[456]!, wires[457]!, wires[458]!]), «io_tlb_resp_bits_s1_ppn_low_5» := BitVec.ofNat _ (RTL2Lean.pack [wires[459]!, wires[460]!, wires[461]!]), «io_tlb_resp_bits_s1_ppn_low_6» := BitVec.ofNat _ (RTL2Lean.pack [wires[462]!, wires[463]!, wires[464]!]), «io_tlb_resp_bits_s1_ppn_low_7» := BitVec.ofNat _ (RTL2Lean.pack [wires[465]!, wires[466]!, wires[467]!]), «io_tlb_resp_bits_s1_pteidx_0» := BitVec.ofNat _ (RTL2Lean.pack [wires[476]!]), «io_tlb_resp_bits_s1_pteidx_1» := BitVec.ofNat _ (RTL2Lean.pack [wires[477]!]), «io_tlb_resp_bits_s1_pteidx_2» := BitVec.ofNat _ (RTL2Lean.pack [wires[478]!]), «io_tlb_resp_bits_s1_pteidx_3» := BitVec.ofNat _ (RTL2Lean.pack [wires[479]!]), «io_tlb_resp_bits_s1_pteidx_4» := BitVec.ofNat _ (RTL2Lean.pack [wires[480]!]), «io_tlb_resp_bits_s1_pteidx_5» := BitVec.ofNat _ (RTL2Lean.pack [wires[481]!]), «io_tlb_resp_bits_s1_pteidx_6» := BitVec.ofNat _ (RTL2Lean.pack [wires[482]!]), «io_tlb_resp_bits_s1_pteidx_7» := BitVec.ofNat _ (RTL2Lean.pack [wires[483]!]), «io_tlb_resp_bits_s1_valididx_0» := BitVec.ofNat _ (RTL2Lean.pack [wires[468]!]), «io_tlb_resp_bits_s1_valididx_1» := BitVec.ofNat _ (RTL2Lean.pack [wires[469]!]), «io_tlb_resp_bits_s1_valididx_2» := BitVec.ofNat _ (RTL2Lean.pack [wires[470]!]), «io_tlb_resp_bits_s1_valididx_3» := BitVec.ofNat _ (RTL2Lean.pack [wires[471]!]), «io_tlb_resp_bits_s1_valididx_4» := BitVec.ofNat _ (RTL2Lean.pack [wires[472]!]), «io_tlb_resp_bits_s1_valididx_5» := BitVec.ofNat _ (RTL2Lean.pack [wires[473]!]), «io_tlb_resp_bits_s1_valididx_6» := BitVec.ofNat _ (RTL2Lean.pack [wires[474]!]), «io_tlb_resp_bits_s1_valididx_7» := BitVec.ofNat _ (RTL2Lean.pack [wires[475]!]), «io_tlb_resp_bits_s2_entry_level» := BitVec.ofNat _ (RTL2Lean.pack [wires[584]!, wires[585]!]), «io_tlb_resp_bits_s2_entry_n» := BitVec.ofNat _ (RTL2Lean.pack [wires[538]!]), «io_tlb_resp_bits_s2_entry_pbmt» := BitVec.ofNat _ (RTL2Lean.pack [wires[539]!, wires[540]!]), «io_tlb_resp_bits_s2_entry_perm_a» := BitVec.ofNat _ (RTL2Lean.pack [wires[580]!]), «io_tlb_resp_bits_s2_entry_perm_d» := BitVec.ofNat _ (RTL2Lean.pack [wires[579]!]), «io_tlb_resp_bits_s2_entry_perm_r» := BitVec.ofNat _ (RTL2Lean.pack [wires[583]!]), «io_tlb_resp_bits_s2_entry_perm_w» := BitVec.ofNat _ (RTL2Lean.pack [wires[582]!]), «io_tlb_resp_bits_s2_entry_perm_x» := BitVec.ofNat _ (RTL2Lean.pack [wires[581]!]), «io_tlb_resp_bits_s2_entry_ppn» := BitVec.ofNat _ (RTL2Lean.pack [wires[541]!, wires[542]!, wires[543]!, wires[544]!, wires[545]!, wires[546]!, wires[547]!, wires[548]!, wires[549]!, wires[550]!, wires[551]!, wires[552]!, wires[553]!, wires[554]!, wires[555]!, wires[556]!, wires[557]!, wires[558]!, wires[559]!, wires[560]!, wires[561]!, wires[562]!, wires[563]!, wires[564]!, wires[565]!, wires[566]!, wires[567]!, wires[568]!, wires[569]!, wires[570]!, wires[571]!, wires[572]!, wires[573]!, wires[574]!, wires[575]!, wires[576]!, wires[577]!, wires[578]!]), «io_tlb_resp_bits_s2_entry_tag» := BitVec.ofNat _ (RTL2Lean.pack [wires[486]!, wires[487]!, wires[488]!, wires[489]!, wires[490]!, wires[491]!, wires[492]!, wires[493]!, wires[494]!, wires[495]!, wires[496]!, wires[497]!, wires[498]!, wires[499]!, wires[500]!, wires[501]!, wires[502]!, wires[503]!, wires[504]!, wires[505]!, wires[506]!, wires[507]!, wires[508]!, wires[509]!, wires[510]!, wires[511]!, wires[512]!, wires[513]!, wires[514]!, wires[515]!, wires[516]!, wires[517]!, wires[518]!, wires[519]!, wires[520]!, wires[521]!, wires[522]!, wires[523]!]), «io_tlb_resp_bits_s2_entry_vmid» := BitVec.ofNat _ (RTL2Lean.pack [wires[524]!, wires[525]!, wires[526]!, wires[527]!, wires[528]!, wires[529]!, wires[530]!, wires[531]!, wires[532]!, wires[533]!, wires[534]!, wires[535]!, wires[536]!, wires[537]!]), «io_tlb_resp_bits_s2_gaf» := BitVec.ofNat _ (RTL2Lean.pack [wires[587]!]), «io_tlb_resp_bits_s2_gpf» := BitVec.ofNat _ (RTL2Lean.pack [wires[586]!]), «io_tlb_resp_bits_s2xlate» := BitVec.ofNat _ (RTL2Lean.pack [wires[320]!, wires[321]!]), «io_tlb_resp_valid» := BitVec.ofNat _ (RTL2Lean.pack [wires[948]!]) }, #[ev_p0_env_req, ev_p1_env_resp, ev_p2_goal_late, ev_p3_goal_wait], #[false, false, false, false]⟩)

def settle (state : State) (input : Inputs) : State × Outputs :=
  let (next, frame) := evaluate false state input
  (next, frame.outputs)

def step (state : State) (input : Inputs) : State × Frame :=
  evaluate true state input

def runPrefix (state : State) : List Inputs → List Frame
  | [] => []
  | input :: tail =>
    let (next, frame) := step state input
    frame :: runPrefix next tail

def stateAt (state : State) (inputs : Nat → Inputs) : Nat → State
  | 0 => state
  | n + 1 => (step (stateAt state inputs n) (inputs n)).1

def frameAt (state : State) (inputs : Nat → Inputs) (n : Nat) : Frame :=
  (step (stateAt state inputs n) (inputs n)).2

def assumes (frame : Frame) : Bool :=
  frame.events[0]! != .failed && frame.events[1]! != .failed

def admissible (state : State) (inputs : Nat → Inputs) : Prop :=
  init state ∧ (∀ n, assumes (frameAt state inputs n) = true)

def admissibleThrough (state : State) (inputs : Nat → Inputs) (cycle : Nat) : Prop :=
  ∀ n ≤ cycle, assumes (frameAt state inputs n) = true

def p0_env_req_constraint (frame : Frame) : Prop := frame.events[0]! ≠ .failed

def p1_env_resp_constraint (frame : Frame) : Prop := frame.events[1]! ≠ .failed

def p2_goal_late_hit (frame : Frame) : Prop := frame.events[2]! = .hit
def p2_goal_late_reachable : Prop :=
  ∃ (s : State) (inputs : List Inputs), init s ∧
    (∀ f ∈ runPrefix s inputs, assumes f = true) ∧ ∃ f ∈ runPrefix s inputs, p2_goal_late_hit f

def p3_goal_wait_hit (frame : Frame) : Prop := frame.events[3]! = .hit
def p3_goal_wait_reachable : Prop :=
  ∃ (s : State) (inputs : List Inputs), init s ∧
    (∀ f ∈ runPrefix s inputs, assumes f = true) ∧ ∃ f ∈ runPrefix s inputs, p3_goal_wait_hit f

end Model
