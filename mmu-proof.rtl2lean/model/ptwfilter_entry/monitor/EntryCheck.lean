import Runtime
import RTL2LeanGates_0
import RTL2LeanGates_1
import RTL2LeanGates_2
import RTL2LeanGates_3
import RTL2LeanGates_4

namespace Model

set_option linter.unusedVariables false

structure Inputs where
  «io_csr_hgatp_vmid» : BitVec 16
  «io_csr_satp_asid» : BitVec 16
  «io_csr_vsatp_asid» : BitVec 16
  «io_fastResp_bits_s1_addr_low» : BitVec 3
  «io_fastResp_bits_s1_entry_tag» : BitVec 35
  «io_fastResp_bits_s2_entry_tag» : BitVec 38
  «io_fastResp_bits_s2xlate» : BitVec 2
  «io_fastResp_valid» : BitVec 1
  «io_flush» : BitVec 1
  «io_ptw_req_0_ready» : BitVec 1
  «io_ptw_resp_bits_s1_addr_low» : BitVec 3
  «io_ptw_resp_bits_s1_entry_asid» : BitVec 16
  «io_ptw_resp_bits_s1_entry_level» : BitVec 2
  «io_ptw_resp_bits_s1_entry_n» : BitVec 1
  «io_ptw_resp_bits_s1_entry_perm_g» : BitVec 1
  «io_ptw_resp_bits_s1_entry_tag» : BitVec 35
  «io_ptw_resp_bits_s1_entry_vmid» : BitVec 14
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
  «io_ptw_resp_bits_s2_entry_tag» : BitVec 38
  «io_ptw_resp_bits_s2_entry_vmid» : BitVec 14
  «io_ptw_resp_bits_s2xlate» : BitVec 2
  «io_ptw_resp_valid» : BitVec 1
  «io_tlb_req_0_bits_getGpa» : BitVec 1
  «io_tlb_req_0_bits_s2xlate» : BitVec 2
  «io_tlb_req_0_bits_vpn» : BitVec 38
  «io_tlb_req_0_valid» : BitVec 1
  «io_tlb_req_1_bits_getGpa» : BitVec 1
  «io_tlb_req_1_bits_s2xlate» : BitVec 2
  «io_tlb_req_1_bits_vpn» : BitVec 38
  «io_tlb_req_1_valid» : BitVec 1
  «io_tlb_req_2_bits_getGpa» : BitVec 1
  «io_tlb_req_2_bits_s2xlate» : BitVec 2
  «io_tlb_req_2_bits_vpn» : BitVec 38
  «io_tlb_req_2_valid» : BitVec 1
  «io_tlb_req_3_bits_getGpa» : BitVec 1
  «io_tlb_req_3_bits_s2xlate» : BitVec 2
  «io_tlb_req_3_bits_vpn» : BitVec 38
  «io_tlb_req_3_valid» : BitVec 1
  «reset» : BitVec 1
  deriving Repr, Inhabited

structure Outputs where
  «io_fastHint_bits_id» : BitVec 4
  «io_fastHint_valid» : BitVec 1
  «io_getGpa» : BitVec 1
  «io_hint_req_0_full» : BitVec 1
  «io_hint_req_0_id» : BitVec 4
  «io_hint_req_1_full» : BitVec 1
  «io_hint_req_1_id» : BitVec 4
  «io_hint_req_2_full» : BitVec 1
  «io_hint_req_2_id» : BitVec 4
  «io_hint_resp_bits_id» : BitVec 4
  «io_hint_resp_bits_replay_all» : BitVec 1
  «io_hint_resp_valid» : BitVec 1
  «io_ptw_req_0_bits_s2xlate» : BitVec 2
  «io_ptw_req_0_bits_vpn» : BitVec 38
  «io_ptw_req_0_valid» : BitVec 1
  «io_refill» : BitVec 1
  deriving Repr, Inhabited

structure State where
  regs : BitVec 752

structure Frame where
  outputs : Outputs
  events : Array RTL2Lean.Event
  enabledAssertions : Array Bool
  deriving Repr, Inhabited

private def wireInit_0 (input : Inputs) (state : State) : Array Bool := #[false, true, input.«io_csr_hgatp_vmid».getLsbD 0, input.«io_csr_hgatp_vmid».getLsbD 1, input.«io_csr_hgatp_vmid».getLsbD 2, input.«io_csr_hgatp_vmid».getLsbD 3, input.«io_csr_hgatp_vmid».getLsbD 4, input.«io_csr_hgatp_vmid».getLsbD 5, input.«io_csr_hgatp_vmid».getLsbD 6, input.«io_csr_hgatp_vmid».getLsbD 7, input.«io_csr_hgatp_vmid».getLsbD 8, input.«io_csr_hgatp_vmid».getLsbD 9, input.«io_csr_hgatp_vmid».getLsbD 10, input.«io_csr_hgatp_vmid».getLsbD 11, input.«io_csr_hgatp_vmid».getLsbD 12, input.«io_csr_hgatp_vmid».getLsbD 13, input.«io_csr_hgatp_vmid».getLsbD 14, input.«io_csr_hgatp_vmid».getLsbD 15, input.«io_csr_satp_asid».getLsbD 0, input.«io_csr_satp_asid».getLsbD 1, input.«io_csr_satp_asid».getLsbD 2, input.«io_csr_satp_asid».getLsbD 3, input.«io_csr_satp_asid».getLsbD 4, input.«io_csr_satp_asid».getLsbD 5, input.«io_csr_satp_asid».getLsbD 6, input.«io_csr_satp_asid».getLsbD 7, input.«io_csr_satp_asid».getLsbD 8, input.«io_csr_satp_asid».getLsbD 9, input.«io_csr_satp_asid».getLsbD 10, input.«io_csr_satp_asid».getLsbD 11, input.«io_csr_satp_asid».getLsbD 12, input.«io_csr_satp_asid».getLsbD 13, input.«io_csr_satp_asid».getLsbD 14, input.«io_csr_satp_asid».getLsbD 15, input.«io_csr_vsatp_asid».getLsbD 0, input.«io_csr_vsatp_asid».getLsbD 1, input.«io_csr_vsatp_asid».getLsbD 2, input.«io_csr_vsatp_asid».getLsbD 3, input.«io_csr_vsatp_asid».getLsbD 4, input.«io_csr_vsatp_asid».getLsbD 5, input.«io_csr_vsatp_asid».getLsbD 6, input.«io_csr_vsatp_asid».getLsbD 7, input.«io_csr_vsatp_asid».getLsbD 8, input.«io_csr_vsatp_asid».getLsbD 9, input.«io_csr_vsatp_asid».getLsbD 10, input.«io_csr_vsatp_asid».getLsbD 11, input.«io_csr_vsatp_asid».getLsbD 12, input.«io_csr_vsatp_asid».getLsbD 13, input.«io_csr_vsatp_asid».getLsbD 14, input.«io_csr_vsatp_asid».getLsbD 15, input.«io_fastResp_bits_s1_addr_low».getLsbD 0, input.«io_fastResp_bits_s1_addr_low».getLsbD 1, input.«io_fastResp_bits_s1_addr_low».getLsbD 2, input.«io_fastResp_bits_s1_entry_tag».getLsbD 0, input.«io_fastResp_bits_s1_entry_tag».getLsbD 1, input.«io_fastResp_bits_s1_entry_tag».getLsbD 2, input.«io_fastResp_bits_s1_entry_tag».getLsbD 3, input.«io_fastResp_bits_s1_entry_tag».getLsbD 4, input.«io_fastResp_bits_s1_entry_tag».getLsbD 5, input.«io_fastResp_bits_s1_entry_tag».getLsbD 6, input.«io_fastResp_bits_s1_entry_tag».getLsbD 7, input.«io_fastResp_bits_s1_entry_tag».getLsbD 8, input.«io_fastResp_bits_s1_entry_tag».getLsbD 9, input.«io_fastResp_bits_s1_entry_tag».getLsbD 10, input.«io_fastResp_bits_s1_entry_tag».getLsbD 11, input.«io_fastResp_bits_s1_entry_tag».getLsbD 12, input.«io_fastResp_bits_s1_entry_tag».getLsbD 13, input.«io_fastResp_bits_s1_entry_tag».getLsbD 14, input.«io_fastResp_bits_s1_entry_tag».getLsbD 15, input.«io_fastResp_bits_s1_entry_tag».getLsbD 16, input.«io_fastResp_bits_s1_entry_tag».getLsbD 17, input.«io_fastResp_bits_s1_entry_tag».getLsbD 18, input.«io_fastResp_bits_s1_entry_tag».getLsbD 19, input.«io_fastResp_bits_s1_entry_tag».getLsbD 20, input.«io_fastResp_bits_s1_entry_tag».getLsbD 21, input.«io_fastResp_bits_s1_entry_tag».getLsbD 22, input.«io_fastResp_bits_s1_entry_tag».getLsbD 23, input.«io_fastResp_bits_s1_entry_tag».getLsbD 24, input.«io_fastResp_bits_s1_entry_tag».getLsbD 25, input.«io_fastResp_bits_s1_entry_tag».getLsbD 26, input.«io_fastResp_bits_s1_entry_tag».getLsbD 27, input.«io_fastResp_bits_s1_entry_tag».getLsbD 28, input.«io_fastResp_bits_s1_entry_tag».getLsbD 29, input.«io_fastResp_bits_s1_entry_tag».getLsbD 30, input.«io_fastResp_bits_s1_entry_tag».getLsbD 31, input.«io_fastResp_bits_s1_entry_tag».getLsbD 32, input.«io_fastResp_bits_s1_entry_tag».getLsbD 33, input.«io_fastResp_bits_s1_entry_tag».getLsbD 34, input.«io_fastResp_bits_s2_entry_tag».getLsbD 0, input.«io_fastResp_bits_s2_entry_tag».getLsbD 1, input.«io_fastResp_bits_s2_entry_tag».getLsbD 2, input.«io_fastResp_bits_s2_entry_tag».getLsbD 3, input.«io_fastResp_bits_s2_entry_tag».getLsbD 4, input.«io_fastResp_bits_s2_entry_tag».getLsbD 5, input.«io_fastResp_bits_s2_entry_tag».getLsbD 6, input.«io_fastResp_bits_s2_entry_tag».getLsbD 7, input.«io_fastResp_bits_s2_entry_tag».getLsbD 8, input.«io_fastResp_bits_s2_entry_tag».getLsbD 9, input.«io_fastResp_bits_s2_entry_tag».getLsbD 10, input.«io_fastResp_bits_s2_entry_tag».getLsbD 11, input.«io_fastResp_bits_s2_entry_tag».getLsbD 12, input.«io_fastResp_bits_s2_entry_tag».getLsbD 13, input.«io_fastResp_bits_s2_entry_tag».getLsbD 14, input.«io_fastResp_bits_s2_entry_tag».getLsbD 15, input.«io_fastResp_bits_s2_entry_tag».getLsbD 16, input.«io_fastResp_bits_s2_entry_tag».getLsbD 17, input.«io_fastResp_bits_s2_entry_tag».getLsbD 18, input.«io_fastResp_bits_s2_entry_tag».getLsbD 19, input.«io_fastResp_bits_s2_entry_tag».getLsbD 20, input.«io_fastResp_bits_s2_entry_tag».getLsbD 21, input.«io_fastResp_bits_s2_entry_tag».getLsbD 22, input.«io_fastResp_bits_s2_entry_tag».getLsbD 23, input.«io_fastResp_bits_s2_entry_tag».getLsbD 24, input.«io_fastResp_bits_s2_entry_tag».getLsbD 25, input.«io_fastResp_bits_s2_entry_tag».getLsbD 26, input.«io_fastResp_bits_s2_entry_tag».getLsbD 27, input.«io_fastResp_bits_s2_entry_tag».getLsbD 28, input.«io_fastResp_bits_s2_entry_tag».getLsbD 29, input.«io_fastResp_bits_s2_entry_tag».getLsbD 30, input.«io_fastResp_bits_s2_entry_tag».getLsbD 31, input.«io_fastResp_bits_s2_entry_tag».getLsbD 32, input.«io_fastResp_bits_s2_entry_tag».getLsbD 33, input.«io_fastResp_bits_s2_entry_tag».getLsbD 34, input.«io_fastResp_bits_s2_entry_tag».getLsbD 35, input.«io_fastResp_bits_s2_entry_tag».getLsbD 36, input.«io_fastResp_bits_s2_entry_tag».getLsbD 37, input.«io_fastResp_bits_s2xlate».getLsbD 0, input.«io_fastResp_bits_s2xlate».getLsbD 1, input.«io_fastResp_valid».getLsbD 0, input.«io_flush».getLsbD 0, input.«io_ptw_req_0_ready».getLsbD 0, input.«io_ptw_resp_bits_s1_addr_low».getLsbD 0, input.«io_ptw_resp_bits_s1_addr_low».getLsbD 1, input.«io_ptw_resp_bits_s1_addr_low».getLsbD 2, input.«io_ptw_resp_bits_s1_entry_asid».getLsbD 0, input.«io_ptw_resp_bits_s1_entry_asid».getLsbD 1, input.«io_ptw_resp_bits_s1_entry_asid».getLsbD 2, input.«io_ptw_resp_bits_s1_entry_asid».getLsbD 3, input.«io_ptw_resp_bits_s1_entry_asid».getLsbD 4, input.«io_ptw_resp_bits_s1_entry_asid».getLsbD 5, input.«io_ptw_resp_bits_s1_entry_asid».getLsbD 6, input.«io_ptw_resp_bits_s1_entry_asid».getLsbD 7, input.«io_ptw_resp_bits_s1_entry_asid».getLsbD 8, input.«io_ptw_resp_bits_s1_entry_asid».getLsbD 9, input.«io_ptw_resp_bits_s1_entry_asid».getLsbD 10, input.«io_ptw_resp_bits_s1_entry_asid».getLsbD 11, input.«io_ptw_resp_bits_s1_entry_asid».getLsbD 12, input.«io_ptw_resp_bits_s1_entry_asid».getLsbD 13, input.«io_ptw_resp_bits_s1_entry_asid».getLsbD 14, input.«io_ptw_resp_bits_s1_entry_asid».getLsbD 15, input.«io_ptw_resp_bits_s1_entry_level».getLsbD 0, input.«io_ptw_resp_bits_s1_entry_level».getLsbD 1, input.«io_ptw_resp_bits_s1_entry_n».getLsbD 0, input.«io_ptw_resp_bits_s1_entry_perm_g».getLsbD 0, input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 0, input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 1, input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 2, input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 3, input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 4, input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 5, input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 6, input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 7, input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 8, input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 9, input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 10, input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 11, input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 12, input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 13, input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 14, input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 15, input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 16, input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 17, input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 18, input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 19, input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 20, input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 21, input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 22, input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 23, input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 24, input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 25, input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 26, input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 27, input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 28, input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 29, input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 30, input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 31, input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 32, input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 33, input.«io_ptw_resp_bits_s1_entry_tag».getLsbD 34, input.«io_ptw_resp_bits_s1_entry_vmid».getLsbD 0, input.«io_ptw_resp_bits_s1_entry_vmid».getLsbD 1, input.«io_ptw_resp_bits_s1_entry_vmid».getLsbD 2, input.«io_ptw_resp_bits_s1_entry_vmid».getLsbD 3, input.«io_ptw_resp_bits_s1_entry_vmid».getLsbD 4, input.«io_ptw_resp_bits_s1_entry_vmid».getLsbD 5, input.«io_ptw_resp_bits_s1_entry_vmid».getLsbD 6, input.«io_ptw_resp_bits_s1_entry_vmid».getLsbD 7, input.«io_ptw_resp_bits_s1_entry_vmid».getLsbD 8, input.«io_ptw_resp_bits_s1_entry_vmid».getLsbD 9, input.«io_ptw_resp_bits_s1_entry_vmid».getLsbD 10, input.«io_ptw_resp_bits_s1_entry_vmid».getLsbD 11, input.«io_ptw_resp_bits_s1_entry_vmid».getLsbD 12, input.«io_ptw_resp_bits_s1_entry_vmid».getLsbD 13, input.«io_ptw_resp_bits_s1_valididx_0».getLsbD 0, input.«io_ptw_resp_bits_s1_valididx_1».getLsbD 0, input.«io_ptw_resp_bits_s1_valididx_2».getLsbD 0, input.«io_ptw_resp_bits_s1_valididx_3».getLsbD 0, input.«io_ptw_resp_bits_s1_valididx_4».getLsbD 0, input.«io_ptw_resp_bits_s1_valididx_5».getLsbD 0, input.«io_ptw_resp_bits_s1_valididx_6».getLsbD 0, input.«io_ptw_resp_bits_s1_valididx_7».getLsbD 0, input.«io_ptw_resp_bits_s2_entry_level».getLsbD 0, input.«io_ptw_resp_bits_s2_entry_level».getLsbD 1, input.«io_ptw_resp_bits_s2_entry_n».getLsbD 0, input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 0, input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 1, input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 2, input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 3, input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 4, input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 5, input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 6, input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 7, input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 8, input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 9, input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 10, input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 11, input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 12, input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 13, input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 14, input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 15, input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 16, input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 17, input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 18, input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 19, input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 20, input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 21, input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 22, input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 23, input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 24, input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 25, input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 26, input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 27, input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 28, input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 29, input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 30, input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 31, input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 32, input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 33, input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 34, input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 35, input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 36, input.«io_ptw_resp_bits_s2_entry_tag».getLsbD 37, input.«io_ptw_resp_bits_s2_entry_vmid».getLsbD 0, input.«io_ptw_resp_bits_s2_entry_vmid».getLsbD 1, input.«io_ptw_resp_bits_s2_entry_vmid».getLsbD 2, input.«io_ptw_resp_bits_s2_entry_vmid».getLsbD 3]

private def wireInit_1 (input : Inputs) (state : State) : Array Bool := #[input.«io_ptw_resp_bits_s2_entry_vmid».getLsbD 4, input.«io_ptw_resp_bits_s2_entry_vmid».getLsbD 5, input.«io_ptw_resp_bits_s2_entry_vmid».getLsbD 6, input.«io_ptw_resp_bits_s2_entry_vmid».getLsbD 7, input.«io_ptw_resp_bits_s2_entry_vmid».getLsbD 8, input.«io_ptw_resp_bits_s2_entry_vmid».getLsbD 9, input.«io_ptw_resp_bits_s2_entry_vmid».getLsbD 10, input.«io_ptw_resp_bits_s2_entry_vmid».getLsbD 11, input.«io_ptw_resp_bits_s2_entry_vmid».getLsbD 12, input.«io_ptw_resp_bits_s2_entry_vmid».getLsbD 13, input.«io_ptw_resp_bits_s2xlate».getLsbD 0, input.«io_ptw_resp_bits_s2xlate».getLsbD 1, input.«io_ptw_resp_valid».getLsbD 0, input.«io_tlb_req_0_bits_getGpa».getLsbD 0, input.«io_tlb_req_0_bits_s2xlate».getLsbD 0, input.«io_tlb_req_0_bits_s2xlate».getLsbD 1, input.«io_tlb_req_0_bits_vpn».getLsbD 0, input.«io_tlb_req_0_bits_vpn».getLsbD 1, input.«io_tlb_req_0_bits_vpn».getLsbD 2, input.«io_tlb_req_0_bits_vpn».getLsbD 3, input.«io_tlb_req_0_bits_vpn».getLsbD 4, input.«io_tlb_req_0_bits_vpn».getLsbD 5, input.«io_tlb_req_0_bits_vpn».getLsbD 6, input.«io_tlb_req_0_bits_vpn».getLsbD 7, input.«io_tlb_req_0_bits_vpn».getLsbD 8, input.«io_tlb_req_0_bits_vpn».getLsbD 9, input.«io_tlb_req_0_bits_vpn».getLsbD 10, input.«io_tlb_req_0_bits_vpn».getLsbD 11, input.«io_tlb_req_0_bits_vpn».getLsbD 12, input.«io_tlb_req_0_bits_vpn».getLsbD 13, input.«io_tlb_req_0_bits_vpn».getLsbD 14, input.«io_tlb_req_0_bits_vpn».getLsbD 15, input.«io_tlb_req_0_bits_vpn».getLsbD 16, input.«io_tlb_req_0_bits_vpn».getLsbD 17, input.«io_tlb_req_0_bits_vpn».getLsbD 18, input.«io_tlb_req_0_bits_vpn».getLsbD 19, input.«io_tlb_req_0_bits_vpn».getLsbD 20, input.«io_tlb_req_0_bits_vpn».getLsbD 21, input.«io_tlb_req_0_bits_vpn».getLsbD 22, input.«io_tlb_req_0_bits_vpn».getLsbD 23, input.«io_tlb_req_0_bits_vpn».getLsbD 24, input.«io_tlb_req_0_bits_vpn».getLsbD 25, input.«io_tlb_req_0_bits_vpn».getLsbD 26, input.«io_tlb_req_0_bits_vpn».getLsbD 27, input.«io_tlb_req_0_bits_vpn».getLsbD 28, input.«io_tlb_req_0_bits_vpn».getLsbD 29, input.«io_tlb_req_0_bits_vpn».getLsbD 30, input.«io_tlb_req_0_bits_vpn».getLsbD 31, input.«io_tlb_req_0_bits_vpn».getLsbD 32, input.«io_tlb_req_0_bits_vpn».getLsbD 33, input.«io_tlb_req_0_bits_vpn».getLsbD 34, input.«io_tlb_req_0_bits_vpn».getLsbD 35, input.«io_tlb_req_0_bits_vpn».getLsbD 36, input.«io_tlb_req_0_bits_vpn».getLsbD 37, input.«io_tlb_req_0_valid».getLsbD 0, input.«io_tlb_req_1_bits_getGpa».getLsbD 0, input.«io_tlb_req_1_bits_s2xlate».getLsbD 0, input.«io_tlb_req_1_bits_s2xlate».getLsbD 1, input.«io_tlb_req_1_bits_vpn».getLsbD 0, input.«io_tlb_req_1_bits_vpn».getLsbD 1, input.«io_tlb_req_1_bits_vpn».getLsbD 2, input.«io_tlb_req_1_bits_vpn».getLsbD 3, input.«io_tlb_req_1_bits_vpn».getLsbD 4, input.«io_tlb_req_1_bits_vpn».getLsbD 5, input.«io_tlb_req_1_bits_vpn».getLsbD 6, input.«io_tlb_req_1_bits_vpn».getLsbD 7, input.«io_tlb_req_1_bits_vpn».getLsbD 8, input.«io_tlb_req_1_bits_vpn».getLsbD 9, input.«io_tlb_req_1_bits_vpn».getLsbD 10, input.«io_tlb_req_1_bits_vpn».getLsbD 11, input.«io_tlb_req_1_bits_vpn».getLsbD 12, input.«io_tlb_req_1_bits_vpn».getLsbD 13, input.«io_tlb_req_1_bits_vpn».getLsbD 14, input.«io_tlb_req_1_bits_vpn».getLsbD 15, input.«io_tlb_req_1_bits_vpn».getLsbD 16, input.«io_tlb_req_1_bits_vpn».getLsbD 17, input.«io_tlb_req_1_bits_vpn».getLsbD 18, input.«io_tlb_req_1_bits_vpn».getLsbD 19, input.«io_tlb_req_1_bits_vpn».getLsbD 20, input.«io_tlb_req_1_bits_vpn».getLsbD 21, input.«io_tlb_req_1_bits_vpn».getLsbD 22, input.«io_tlb_req_1_bits_vpn».getLsbD 23, input.«io_tlb_req_1_bits_vpn».getLsbD 24, input.«io_tlb_req_1_bits_vpn».getLsbD 25, input.«io_tlb_req_1_bits_vpn».getLsbD 26, input.«io_tlb_req_1_bits_vpn».getLsbD 27, input.«io_tlb_req_1_bits_vpn».getLsbD 28, input.«io_tlb_req_1_bits_vpn».getLsbD 29, input.«io_tlb_req_1_bits_vpn».getLsbD 30, input.«io_tlb_req_1_bits_vpn».getLsbD 31, input.«io_tlb_req_1_bits_vpn».getLsbD 32, input.«io_tlb_req_1_bits_vpn».getLsbD 33, input.«io_tlb_req_1_bits_vpn».getLsbD 34, input.«io_tlb_req_1_bits_vpn».getLsbD 35, input.«io_tlb_req_1_bits_vpn».getLsbD 36, input.«io_tlb_req_1_bits_vpn».getLsbD 37, input.«io_tlb_req_1_valid».getLsbD 0, input.«io_tlb_req_2_bits_getGpa».getLsbD 0, input.«io_tlb_req_2_bits_s2xlate».getLsbD 0, input.«io_tlb_req_2_bits_s2xlate».getLsbD 1, input.«io_tlb_req_2_bits_vpn».getLsbD 0, input.«io_tlb_req_2_bits_vpn».getLsbD 1, input.«io_tlb_req_2_bits_vpn».getLsbD 2, input.«io_tlb_req_2_bits_vpn».getLsbD 3, input.«io_tlb_req_2_bits_vpn».getLsbD 4, input.«io_tlb_req_2_bits_vpn».getLsbD 5, input.«io_tlb_req_2_bits_vpn».getLsbD 6, input.«io_tlb_req_2_bits_vpn».getLsbD 7, input.«io_tlb_req_2_bits_vpn».getLsbD 8, input.«io_tlb_req_2_bits_vpn».getLsbD 9, input.«io_tlb_req_2_bits_vpn».getLsbD 10, input.«io_tlb_req_2_bits_vpn».getLsbD 11, input.«io_tlb_req_2_bits_vpn».getLsbD 12, input.«io_tlb_req_2_bits_vpn».getLsbD 13, input.«io_tlb_req_2_bits_vpn».getLsbD 14, input.«io_tlb_req_2_bits_vpn».getLsbD 15, input.«io_tlb_req_2_bits_vpn».getLsbD 16, input.«io_tlb_req_2_bits_vpn».getLsbD 17, input.«io_tlb_req_2_bits_vpn».getLsbD 18, input.«io_tlb_req_2_bits_vpn».getLsbD 19, input.«io_tlb_req_2_bits_vpn».getLsbD 20, input.«io_tlb_req_2_bits_vpn».getLsbD 21, input.«io_tlb_req_2_bits_vpn».getLsbD 22, input.«io_tlb_req_2_bits_vpn».getLsbD 23, input.«io_tlb_req_2_bits_vpn».getLsbD 24, input.«io_tlb_req_2_bits_vpn».getLsbD 25, input.«io_tlb_req_2_bits_vpn».getLsbD 26, input.«io_tlb_req_2_bits_vpn».getLsbD 27, input.«io_tlb_req_2_bits_vpn».getLsbD 28, input.«io_tlb_req_2_bits_vpn».getLsbD 29, input.«io_tlb_req_2_bits_vpn».getLsbD 30, input.«io_tlb_req_2_bits_vpn».getLsbD 31, input.«io_tlb_req_2_bits_vpn».getLsbD 32, input.«io_tlb_req_2_bits_vpn».getLsbD 33, input.«io_tlb_req_2_bits_vpn».getLsbD 34, input.«io_tlb_req_2_bits_vpn».getLsbD 35, input.«io_tlb_req_2_bits_vpn».getLsbD 36, input.«io_tlb_req_2_bits_vpn».getLsbD 37, input.«io_tlb_req_2_valid».getLsbD 0, input.«io_tlb_req_3_bits_getGpa».getLsbD 0, input.«io_tlb_req_3_bits_s2xlate».getLsbD 0, input.«io_tlb_req_3_bits_s2xlate».getLsbD 1, input.«io_tlb_req_3_bits_vpn».getLsbD 0, input.«io_tlb_req_3_bits_vpn».getLsbD 1, input.«io_tlb_req_3_bits_vpn».getLsbD 2, input.«io_tlb_req_3_bits_vpn».getLsbD 3, input.«io_tlb_req_3_bits_vpn».getLsbD 4, input.«io_tlb_req_3_bits_vpn».getLsbD 5, input.«io_tlb_req_3_bits_vpn».getLsbD 6, input.«io_tlb_req_3_bits_vpn».getLsbD 7, input.«io_tlb_req_3_bits_vpn».getLsbD 8, input.«io_tlb_req_3_bits_vpn».getLsbD 9, input.«io_tlb_req_3_bits_vpn».getLsbD 10, input.«io_tlb_req_3_bits_vpn».getLsbD 11, input.«io_tlb_req_3_bits_vpn».getLsbD 12, input.«io_tlb_req_3_bits_vpn».getLsbD 13, input.«io_tlb_req_3_bits_vpn».getLsbD 14, input.«io_tlb_req_3_bits_vpn».getLsbD 15, input.«io_tlb_req_3_bits_vpn».getLsbD 16, input.«io_tlb_req_3_bits_vpn».getLsbD 17, input.«io_tlb_req_3_bits_vpn».getLsbD 18, input.«io_tlb_req_3_bits_vpn».getLsbD 19, input.«io_tlb_req_3_bits_vpn».getLsbD 20, input.«io_tlb_req_3_bits_vpn».getLsbD 21, input.«io_tlb_req_3_bits_vpn».getLsbD 22, input.«io_tlb_req_3_bits_vpn».getLsbD 23, input.«io_tlb_req_3_bits_vpn».getLsbD 24, input.«io_tlb_req_3_bits_vpn».getLsbD 25, input.«io_tlb_req_3_bits_vpn».getLsbD 26, input.«io_tlb_req_3_bits_vpn».getLsbD 27, input.«io_tlb_req_3_bits_vpn».getLsbD 28, input.«io_tlb_req_3_bits_vpn».getLsbD 29, input.«io_tlb_req_3_bits_vpn».getLsbD 30, input.«io_tlb_req_3_bits_vpn».getLsbD 31, input.«io_tlb_req_3_bits_vpn».getLsbD 32, input.«io_tlb_req_3_bits_vpn».getLsbD 33, input.«io_tlb_req_3_bits_vpn».getLsbD 34, input.«io_tlb_req_3_bits_vpn».getLsbD 35, input.«io_tlb_req_3_bits_vpn».getLsbD 36, input.«io_tlb_req_3_bits_vpn».getLsbD 37, input.«io_tlb_req_3_valid».getLsbD 0, input.«reset».getLsbD 0, state.regs.getLsbD 0, state.regs.getLsbD 1, state.regs.getLsbD 2, state.regs.getLsbD 3, state.regs.getLsbD 4, state.regs.getLsbD 5, state.regs.getLsbD 6, state.regs.getLsbD 7, state.regs.getLsbD 8, state.regs.getLsbD 9, state.regs.getLsbD 10, state.regs.getLsbD 11, state.regs.getLsbD 12, state.regs.getLsbD 13, state.regs.getLsbD 14, state.regs.getLsbD 15, state.regs.getLsbD 16, state.regs.getLsbD 17, state.regs.getLsbD 18, state.regs.getLsbD 19, state.regs.getLsbD 20, state.regs.getLsbD 21, state.regs.getLsbD 22, state.regs.getLsbD 23, state.regs.getLsbD 24, state.regs.getLsbD 25, state.regs.getLsbD 26, state.regs.getLsbD 27, state.regs.getLsbD 28, state.regs.getLsbD 29, state.regs.getLsbD 30, state.regs.getLsbD 31, state.regs.getLsbD 32, state.regs.getLsbD 33, state.regs.getLsbD 34, state.regs.getLsbD 35, state.regs.getLsbD 36, state.regs.getLsbD 37, state.regs.getLsbD 38, state.regs.getLsbD 39, state.regs.getLsbD 40, state.regs.getLsbD 41, state.regs.getLsbD 42, state.regs.getLsbD 43, state.regs.getLsbD 44, state.regs.getLsbD 45, state.regs.getLsbD 46, state.regs.getLsbD 47, state.regs.getLsbD 48, state.regs.getLsbD 49, state.regs.getLsbD 50, state.regs.getLsbD 51, state.regs.getLsbD 52, state.regs.getLsbD 53, state.regs.getLsbD 54, state.regs.getLsbD 55, state.regs.getLsbD 56, state.regs.getLsbD 57, state.regs.getLsbD 58, state.regs.getLsbD 59, state.regs.getLsbD 60, state.regs.getLsbD 61, state.regs.getLsbD 62, state.regs.getLsbD 63, state.regs.getLsbD 64, state.regs.getLsbD 65, state.regs.getLsbD 66, state.regs.getLsbD 67, state.regs.getLsbD 68, state.regs.getLsbD 69, state.regs.getLsbD 70, state.regs.getLsbD 71, state.regs.getLsbD 72, state.regs.getLsbD 73]

private def wireInit_2 (input : Inputs) (state : State) : Array Bool := #[state.regs.getLsbD 74, state.regs.getLsbD 75, state.regs.getLsbD 76, state.regs.getLsbD 77, state.regs.getLsbD 78, state.regs.getLsbD 79, state.regs.getLsbD 80, state.regs.getLsbD 81, state.regs.getLsbD 82, state.regs.getLsbD 83, state.regs.getLsbD 84, state.regs.getLsbD 85, state.regs.getLsbD 86, state.regs.getLsbD 87, state.regs.getLsbD 88, state.regs.getLsbD 89, state.regs.getLsbD 90, state.regs.getLsbD 91, state.regs.getLsbD 92, state.regs.getLsbD 93, state.regs.getLsbD 94, state.regs.getLsbD 95, state.regs.getLsbD 96, state.regs.getLsbD 97, state.regs.getLsbD 98, state.regs.getLsbD 99, state.regs.getLsbD 100, state.regs.getLsbD 101, state.regs.getLsbD 102, state.regs.getLsbD 103, state.regs.getLsbD 104, state.regs.getLsbD 105, state.regs.getLsbD 106, state.regs.getLsbD 107, state.regs.getLsbD 108, state.regs.getLsbD 109, state.regs.getLsbD 110, state.regs.getLsbD 111, state.regs.getLsbD 112, state.regs.getLsbD 113, state.regs.getLsbD 114, state.regs.getLsbD 115, state.regs.getLsbD 116, state.regs.getLsbD 117, state.regs.getLsbD 118, state.regs.getLsbD 119, state.regs.getLsbD 120, state.regs.getLsbD 121, state.regs.getLsbD 122, state.regs.getLsbD 123, state.regs.getLsbD 124, state.regs.getLsbD 125, state.regs.getLsbD 126, state.regs.getLsbD 127, state.regs.getLsbD 128, state.regs.getLsbD 129, state.regs.getLsbD 130, state.regs.getLsbD 131, state.regs.getLsbD 132, state.regs.getLsbD 133, state.regs.getLsbD 134, state.regs.getLsbD 135, state.regs.getLsbD 136, state.regs.getLsbD 137, state.regs.getLsbD 138, state.regs.getLsbD 139, state.regs.getLsbD 140, state.regs.getLsbD 141, state.regs.getLsbD 142, state.regs.getLsbD 143, state.regs.getLsbD 144, state.regs.getLsbD 145, state.regs.getLsbD 146, state.regs.getLsbD 147, state.regs.getLsbD 148, state.regs.getLsbD 149, state.regs.getLsbD 150, state.regs.getLsbD 151, state.regs.getLsbD 152, state.regs.getLsbD 153, state.regs.getLsbD 154, state.regs.getLsbD 155, state.regs.getLsbD 156, state.regs.getLsbD 157, state.regs.getLsbD 158, state.regs.getLsbD 159, state.regs.getLsbD 160, state.regs.getLsbD 161, state.regs.getLsbD 162, state.regs.getLsbD 163, state.regs.getLsbD 164, state.regs.getLsbD 165, state.regs.getLsbD 166, state.regs.getLsbD 167, state.regs.getLsbD 168, state.regs.getLsbD 169, state.regs.getLsbD 170, state.regs.getLsbD 171, state.regs.getLsbD 172, state.regs.getLsbD 173, state.regs.getLsbD 174, state.regs.getLsbD 175, state.regs.getLsbD 176, state.regs.getLsbD 177, state.regs.getLsbD 178, state.regs.getLsbD 179, state.regs.getLsbD 180, state.regs.getLsbD 181, state.regs.getLsbD 182, state.regs.getLsbD 183, state.regs.getLsbD 184, state.regs.getLsbD 185, state.regs.getLsbD 186, state.regs.getLsbD 187, state.regs.getLsbD 188, state.regs.getLsbD 189, state.regs.getLsbD 190, state.regs.getLsbD 191, state.regs.getLsbD 192, state.regs.getLsbD 193, state.regs.getLsbD 194, state.regs.getLsbD 195, state.regs.getLsbD 196, state.regs.getLsbD 197, state.regs.getLsbD 198, state.regs.getLsbD 199, state.regs.getLsbD 200, state.regs.getLsbD 201, state.regs.getLsbD 202, state.regs.getLsbD 203, state.regs.getLsbD 204, state.regs.getLsbD 205, state.regs.getLsbD 206, state.regs.getLsbD 207, state.regs.getLsbD 208, state.regs.getLsbD 209, state.regs.getLsbD 210, state.regs.getLsbD 211, state.regs.getLsbD 212, state.regs.getLsbD 213, state.regs.getLsbD 214, state.regs.getLsbD 215, state.regs.getLsbD 216, state.regs.getLsbD 217, state.regs.getLsbD 218, state.regs.getLsbD 219, state.regs.getLsbD 220, state.regs.getLsbD 221, state.regs.getLsbD 222, state.regs.getLsbD 223, state.regs.getLsbD 224, state.regs.getLsbD 225, state.regs.getLsbD 226, state.regs.getLsbD 227, state.regs.getLsbD 228, state.regs.getLsbD 229, state.regs.getLsbD 230, state.regs.getLsbD 231, state.regs.getLsbD 232, state.regs.getLsbD 233, state.regs.getLsbD 234, state.regs.getLsbD 235, state.regs.getLsbD 236, state.regs.getLsbD 237, state.regs.getLsbD 238, state.regs.getLsbD 239, state.regs.getLsbD 240, state.regs.getLsbD 241, state.regs.getLsbD 242, state.regs.getLsbD 243, state.regs.getLsbD 244, state.regs.getLsbD 245, state.regs.getLsbD 246, state.regs.getLsbD 247, state.regs.getLsbD 248, state.regs.getLsbD 249, state.regs.getLsbD 250, state.regs.getLsbD 251, state.regs.getLsbD 252, state.regs.getLsbD 253, state.regs.getLsbD 254, state.regs.getLsbD 255, state.regs.getLsbD 256, state.regs.getLsbD 257, state.regs.getLsbD 258, state.regs.getLsbD 259, state.regs.getLsbD 260, state.regs.getLsbD 261, state.regs.getLsbD 262, state.regs.getLsbD 263, state.regs.getLsbD 264, state.regs.getLsbD 265, state.regs.getLsbD 266, state.regs.getLsbD 267, state.regs.getLsbD 268, state.regs.getLsbD 269, state.regs.getLsbD 270, state.regs.getLsbD 271, state.regs.getLsbD 272, state.regs.getLsbD 273, state.regs.getLsbD 274, state.regs.getLsbD 275, state.regs.getLsbD 276, state.regs.getLsbD 277, state.regs.getLsbD 278, state.regs.getLsbD 279, state.regs.getLsbD 280, state.regs.getLsbD 281, state.regs.getLsbD 282, state.regs.getLsbD 283, state.regs.getLsbD 284, state.regs.getLsbD 285, state.regs.getLsbD 286, state.regs.getLsbD 287, state.regs.getLsbD 288, state.regs.getLsbD 289, state.regs.getLsbD 290, state.regs.getLsbD 291, state.regs.getLsbD 292, state.regs.getLsbD 293, state.regs.getLsbD 294, state.regs.getLsbD 295, state.regs.getLsbD 296, state.regs.getLsbD 297, state.regs.getLsbD 298, state.regs.getLsbD 299, state.regs.getLsbD 300, state.regs.getLsbD 301, state.regs.getLsbD 302, state.regs.getLsbD 303, state.regs.getLsbD 304, state.regs.getLsbD 305, state.regs.getLsbD 306, state.regs.getLsbD 307, state.regs.getLsbD 308, state.regs.getLsbD 309, state.regs.getLsbD 310, state.regs.getLsbD 311, state.regs.getLsbD 312, state.regs.getLsbD 313, state.regs.getLsbD 314, state.regs.getLsbD 315, state.regs.getLsbD 316, state.regs.getLsbD 317, state.regs.getLsbD 318, state.regs.getLsbD 319, state.regs.getLsbD 320, state.regs.getLsbD 321, state.regs.getLsbD 322, state.regs.getLsbD 323, state.regs.getLsbD 324, state.regs.getLsbD 325, state.regs.getLsbD 326, state.regs.getLsbD 327, state.regs.getLsbD 328, state.regs.getLsbD 329]

private def wireInit_3 (input : Inputs) (state : State) : Array Bool := #[state.regs.getLsbD 330, state.regs.getLsbD 331, state.regs.getLsbD 332, state.regs.getLsbD 333, state.regs.getLsbD 334, state.regs.getLsbD 335, state.regs.getLsbD 336, state.regs.getLsbD 337, state.regs.getLsbD 338, state.regs.getLsbD 339, state.regs.getLsbD 340, state.regs.getLsbD 341, state.regs.getLsbD 342, state.regs.getLsbD 343, state.regs.getLsbD 344, state.regs.getLsbD 345, state.regs.getLsbD 346, state.regs.getLsbD 347, state.regs.getLsbD 348, state.regs.getLsbD 349, state.regs.getLsbD 350, state.regs.getLsbD 351, state.regs.getLsbD 352, state.regs.getLsbD 353, state.regs.getLsbD 354, state.regs.getLsbD 355, state.regs.getLsbD 356, state.regs.getLsbD 357, state.regs.getLsbD 358, state.regs.getLsbD 359, state.regs.getLsbD 360, state.regs.getLsbD 361, state.regs.getLsbD 362, state.regs.getLsbD 363, state.regs.getLsbD 364, state.regs.getLsbD 365, state.regs.getLsbD 366, state.regs.getLsbD 367, state.regs.getLsbD 368, state.regs.getLsbD 369, state.regs.getLsbD 370, state.regs.getLsbD 371, state.regs.getLsbD 372, state.regs.getLsbD 373, state.regs.getLsbD 374, state.regs.getLsbD 375, state.regs.getLsbD 376, state.regs.getLsbD 377, state.regs.getLsbD 378, state.regs.getLsbD 379, state.regs.getLsbD 380, state.regs.getLsbD 381, state.regs.getLsbD 382, state.regs.getLsbD 383, state.regs.getLsbD 384, state.regs.getLsbD 385, state.regs.getLsbD 386, state.regs.getLsbD 387, state.regs.getLsbD 388, state.regs.getLsbD 389, state.regs.getLsbD 390, state.regs.getLsbD 391, state.regs.getLsbD 392, state.regs.getLsbD 393, state.regs.getLsbD 394, state.regs.getLsbD 395, state.regs.getLsbD 396, state.regs.getLsbD 397, state.regs.getLsbD 398, state.regs.getLsbD 399, state.regs.getLsbD 400, state.regs.getLsbD 401, state.regs.getLsbD 402, state.regs.getLsbD 403, state.regs.getLsbD 404, state.regs.getLsbD 405, state.regs.getLsbD 406, state.regs.getLsbD 407, state.regs.getLsbD 408, state.regs.getLsbD 409, state.regs.getLsbD 410, state.regs.getLsbD 411, state.regs.getLsbD 412, state.regs.getLsbD 413, state.regs.getLsbD 414, state.regs.getLsbD 415, state.regs.getLsbD 416, state.regs.getLsbD 417, state.regs.getLsbD 418, state.regs.getLsbD 419, state.regs.getLsbD 420, state.regs.getLsbD 421, state.regs.getLsbD 422, state.regs.getLsbD 423, state.regs.getLsbD 424, state.regs.getLsbD 425, state.regs.getLsbD 426, state.regs.getLsbD 427, state.regs.getLsbD 428, state.regs.getLsbD 429, state.regs.getLsbD 430, state.regs.getLsbD 431, state.regs.getLsbD 432, state.regs.getLsbD 433, state.regs.getLsbD 434, state.regs.getLsbD 435, state.regs.getLsbD 436, state.regs.getLsbD 437, state.regs.getLsbD 438, state.regs.getLsbD 439, state.regs.getLsbD 440, state.regs.getLsbD 441, state.regs.getLsbD 442, state.regs.getLsbD 443, state.regs.getLsbD 444, state.regs.getLsbD 445, state.regs.getLsbD 446, state.regs.getLsbD 447, state.regs.getLsbD 448, state.regs.getLsbD 449, state.regs.getLsbD 450, state.regs.getLsbD 451, state.regs.getLsbD 452, state.regs.getLsbD 453, state.regs.getLsbD 454, state.regs.getLsbD 455, state.regs.getLsbD 456, state.regs.getLsbD 457, state.regs.getLsbD 458, state.regs.getLsbD 459, state.regs.getLsbD 460, state.regs.getLsbD 461, state.regs.getLsbD 462, state.regs.getLsbD 463, state.regs.getLsbD 464, state.regs.getLsbD 465, state.regs.getLsbD 466, state.regs.getLsbD 467, state.regs.getLsbD 468, state.regs.getLsbD 469, state.regs.getLsbD 470, state.regs.getLsbD 471, state.regs.getLsbD 472, state.regs.getLsbD 473, state.regs.getLsbD 474, state.regs.getLsbD 475, state.regs.getLsbD 476, state.regs.getLsbD 477, state.regs.getLsbD 478, state.regs.getLsbD 479, state.regs.getLsbD 480, state.regs.getLsbD 481, state.regs.getLsbD 482, state.regs.getLsbD 483, state.regs.getLsbD 484, state.regs.getLsbD 485, state.regs.getLsbD 486, state.regs.getLsbD 487, state.regs.getLsbD 488, state.regs.getLsbD 489, state.regs.getLsbD 490, state.regs.getLsbD 491, state.regs.getLsbD 492, state.regs.getLsbD 493, state.regs.getLsbD 494, state.regs.getLsbD 495, state.regs.getLsbD 496, state.regs.getLsbD 497, state.regs.getLsbD 498, state.regs.getLsbD 499, state.regs.getLsbD 500, state.regs.getLsbD 501, state.regs.getLsbD 502, state.regs.getLsbD 503, state.regs.getLsbD 504, state.regs.getLsbD 505, state.regs.getLsbD 506, state.regs.getLsbD 507, state.regs.getLsbD 508, state.regs.getLsbD 509, state.regs.getLsbD 510, state.regs.getLsbD 511, state.regs.getLsbD 512, state.regs.getLsbD 513, state.regs.getLsbD 514, state.regs.getLsbD 515, state.regs.getLsbD 516, state.regs.getLsbD 517, state.regs.getLsbD 518, state.regs.getLsbD 519, state.regs.getLsbD 520, state.regs.getLsbD 521, state.regs.getLsbD 522, state.regs.getLsbD 523, state.regs.getLsbD 524, state.regs.getLsbD 525, state.regs.getLsbD 526, state.regs.getLsbD 527, state.regs.getLsbD 528, state.regs.getLsbD 529, state.regs.getLsbD 530, state.regs.getLsbD 531, state.regs.getLsbD 532, state.regs.getLsbD 533, state.regs.getLsbD 534, state.regs.getLsbD 535, state.regs.getLsbD 536, state.regs.getLsbD 537, state.regs.getLsbD 538, state.regs.getLsbD 539, state.regs.getLsbD 540, state.regs.getLsbD 541, state.regs.getLsbD 542, state.regs.getLsbD 543, state.regs.getLsbD 544, state.regs.getLsbD 545, state.regs.getLsbD 546, state.regs.getLsbD 547, state.regs.getLsbD 548, state.regs.getLsbD 549, state.regs.getLsbD 550, state.regs.getLsbD 551, state.regs.getLsbD 552, state.regs.getLsbD 553, state.regs.getLsbD 554, state.regs.getLsbD 555, state.regs.getLsbD 556, state.regs.getLsbD 557, state.regs.getLsbD 558, state.regs.getLsbD 559, state.regs.getLsbD 560, state.regs.getLsbD 561, state.regs.getLsbD 562, state.regs.getLsbD 563, state.regs.getLsbD 564, state.regs.getLsbD 565, state.regs.getLsbD 566, state.regs.getLsbD 567, state.regs.getLsbD 568, state.regs.getLsbD 569, state.regs.getLsbD 570, state.regs.getLsbD 571, state.regs.getLsbD 572, state.regs.getLsbD 573, state.regs.getLsbD 574, state.regs.getLsbD 575, state.regs.getLsbD 576, state.regs.getLsbD 577, state.regs.getLsbD 578, state.regs.getLsbD 579, state.regs.getLsbD 580, state.regs.getLsbD 581, state.regs.getLsbD 582, state.regs.getLsbD 583, state.regs.getLsbD 584, state.regs.getLsbD 585]

private def wireInit_4 (input : Inputs) (state : State) : Array Bool := #[state.regs.getLsbD 586, state.regs.getLsbD 587, state.regs.getLsbD 588, state.regs.getLsbD 589, state.regs.getLsbD 590, state.regs.getLsbD 591, state.regs.getLsbD 592, state.regs.getLsbD 593, state.regs.getLsbD 594, state.regs.getLsbD 595, state.regs.getLsbD 596, state.regs.getLsbD 597, state.regs.getLsbD 598, state.regs.getLsbD 599, state.regs.getLsbD 600, state.regs.getLsbD 601, state.regs.getLsbD 602, state.regs.getLsbD 603, state.regs.getLsbD 604, state.regs.getLsbD 605, state.regs.getLsbD 606, state.regs.getLsbD 607, state.regs.getLsbD 608, state.regs.getLsbD 609, state.regs.getLsbD 610, state.regs.getLsbD 611, state.regs.getLsbD 612, state.regs.getLsbD 613, state.regs.getLsbD 614, state.regs.getLsbD 615, state.regs.getLsbD 616, state.regs.getLsbD 617, state.regs.getLsbD 618, state.regs.getLsbD 619, state.regs.getLsbD 620, state.regs.getLsbD 621, state.regs.getLsbD 622, state.regs.getLsbD 623, state.regs.getLsbD 624, state.regs.getLsbD 625, state.regs.getLsbD 626, state.regs.getLsbD 627, state.regs.getLsbD 628, state.regs.getLsbD 629, state.regs.getLsbD 630, state.regs.getLsbD 631, state.regs.getLsbD 632, state.regs.getLsbD 633, state.regs.getLsbD 634, state.regs.getLsbD 635, state.regs.getLsbD 636, state.regs.getLsbD 637, state.regs.getLsbD 638, state.regs.getLsbD 639, state.regs.getLsbD 640, state.regs.getLsbD 641, state.regs.getLsbD 642, state.regs.getLsbD 643, state.regs.getLsbD 644, state.regs.getLsbD 645, state.regs.getLsbD 646, state.regs.getLsbD 647, state.regs.getLsbD 648, state.regs.getLsbD 649, state.regs.getLsbD 650, state.regs.getLsbD 651, state.regs.getLsbD 652, state.regs.getLsbD 653, state.regs.getLsbD 654, state.regs.getLsbD 655, state.regs.getLsbD 656, state.regs.getLsbD 657, state.regs.getLsbD 658, state.regs.getLsbD 659, state.regs.getLsbD 660, state.regs.getLsbD 661, state.regs.getLsbD 662, state.regs.getLsbD 663, state.regs.getLsbD 664, state.regs.getLsbD 665, state.regs.getLsbD 666, state.regs.getLsbD 667, state.regs.getLsbD 668, state.regs.getLsbD 669, state.regs.getLsbD 670, state.regs.getLsbD 671, state.regs.getLsbD 672, state.regs.getLsbD 673, state.regs.getLsbD 674, state.regs.getLsbD 675, state.regs.getLsbD 676, state.regs.getLsbD 677, state.regs.getLsbD 678, state.regs.getLsbD 679, state.regs.getLsbD 680, state.regs.getLsbD 681, state.regs.getLsbD 682, state.regs.getLsbD 683, state.regs.getLsbD 684, state.regs.getLsbD 685, state.regs.getLsbD 686, state.regs.getLsbD 687, state.regs.getLsbD 688, state.regs.getLsbD 689, state.regs.getLsbD 690, state.regs.getLsbD 691, state.regs.getLsbD 692, state.regs.getLsbD 693, state.regs.getLsbD 694, state.regs.getLsbD 695, state.regs.getLsbD 696, state.regs.getLsbD 697, state.regs.getLsbD 698, state.regs.getLsbD 699, state.regs.getLsbD 700, state.regs.getLsbD 701, state.regs.getLsbD 702, state.regs.getLsbD 703, state.regs.getLsbD 704, state.regs.getLsbD 705, state.regs.getLsbD 706, state.regs.getLsbD 707, state.regs.getLsbD 708, state.regs.getLsbD 709, state.regs.getLsbD 710, state.regs.getLsbD 711, state.regs.getLsbD 712, state.regs.getLsbD 713, state.regs.getLsbD 714, state.regs.getLsbD 715, state.regs.getLsbD 716, state.regs.getLsbD 717, state.regs.getLsbD 718, state.regs.getLsbD 719, state.regs.getLsbD 720, state.regs.getLsbD 721, state.regs.getLsbD 722, state.regs.getLsbD 723, state.regs.getLsbD 724, state.regs.getLsbD 725, state.regs.getLsbD 726, state.regs.getLsbD 727, state.regs.getLsbD 728, state.regs.getLsbD 729, state.regs.getLsbD 730, state.regs.getLsbD 731, state.regs.getLsbD 732, state.regs.getLsbD 733, state.regs.getLsbD 734, state.regs.getLsbD 735, state.regs.getLsbD 736, state.regs.getLsbD 737, state.regs.getLsbD 738, state.regs.getLsbD 739, state.regs.getLsbD 740, state.regs.getLsbD 741, state.regs.getLsbD 742, state.regs.getLsbD 743, state.regs.getLsbD 744, state.regs.getLsbD 745, state.regs.getLsbD 746, state.regs.getLsbD 747, state.regs.getLsbD 748, state.regs.getLsbD 749, state.regs.getLsbD 750, state.regs.getLsbD 751]

set_option maxRecDepth 8192 in
set_option maxHeartbeats 0 in
private def evalWires (state : State) (input : Inputs) : Array Bool :=
  let wires := wireInit_0 input state
  let wires := wires ++ wireInit_1 input state
  let wires := wires ++ wireInit_2 input state
  let wires := wires ++ wireInit_3 input state
  let wires := wires ++ wireInit_4 input state
  let wires := RTL2Lean.evalGates RTL2Lean.evaluateGate RTL2LeanGates_0.gateBlock_0 wires
  let wires := RTL2Lean.evalGates RTL2Lean.evaluateGate RTL2LeanGates_0.gateBlock_1 wires
  let wires := RTL2Lean.evalGates RTL2Lean.evaluateGate RTL2LeanGates_0.gateBlock_2 wires
  let wires := RTL2Lean.evalGates RTL2Lean.evaluateGate RTL2LeanGates_0.gateBlock_3 wires
  let wires := RTL2Lean.evalGates RTL2Lean.evaluateGate RTL2LeanGates_0.gateBlock_4 wires
  let wires := RTL2Lean.evalGates RTL2Lean.evaluateGate RTL2LeanGates_0.gateBlock_5 wires
  let wires := RTL2Lean.evalGates RTL2Lean.evaluateGate RTL2LeanGates_0.gateBlock_6 wires
  let wires := RTL2Lean.evalGates RTL2Lean.evaluateGate RTL2LeanGates_0.gateBlock_7 wires
  let wires := RTL2Lean.evalGates RTL2Lean.evaluateGate RTL2LeanGates_0.gateBlock_8 wires
  let wires := RTL2Lean.evalGates RTL2Lean.evaluateGate RTL2LeanGates_0.gateBlock_9 wires
  let wires := RTL2Lean.evalGates RTL2Lean.evaluateGate RTL2LeanGates_0.gateBlock_10 wires
  let wires := RTL2Lean.evalGates RTL2Lean.evaluateGate RTL2LeanGates_0.gateBlock_11 wires
  let wires := RTL2Lean.evalGates RTL2Lean.evaluateGate RTL2LeanGates_0.gateBlock_12 wires
  let wires := RTL2Lean.evalGates RTL2Lean.evaluateGate RTL2LeanGates_0.gateBlock_13 wires
  let wires := RTL2Lean.evalGates RTL2Lean.evaluateGate RTL2LeanGates_0.gateBlock_14 wires
  let wires := RTL2Lean.evalGates RTL2Lean.evaluateGate RTL2LeanGates_0.gateBlock_15 wires
  let wires := RTL2Lean.evalGates RTL2Lean.evaluateGate RTL2LeanGates_1.gateBlock_16 wires
  let wires := RTL2Lean.evalGates RTL2Lean.evaluateGate RTL2LeanGates_1.gateBlock_17 wires
  let wires := RTL2Lean.evalGates RTL2Lean.evaluateGate RTL2LeanGates_1.gateBlock_18 wires
  let wires := RTL2Lean.evalGates RTL2Lean.evaluateGate RTL2LeanGates_1.gateBlock_19 wires
  let wires := RTL2Lean.evalGates RTL2Lean.evaluateGate RTL2LeanGates_1.gateBlock_20 wires
  let wires := RTL2Lean.evalGates RTL2Lean.evaluateGate RTL2LeanGates_1.gateBlock_21 wires
  let wires := RTL2Lean.evalGates RTL2Lean.evaluateGate RTL2LeanGates_1.gateBlock_22 wires
  let wires := RTL2Lean.evalGates RTL2Lean.evaluateGate RTL2LeanGates_1.gateBlock_23 wires
  let wires := RTL2Lean.evalGates RTL2Lean.evaluateGate RTL2LeanGates_1.gateBlock_24 wires
  let wires := RTL2Lean.evalGates RTL2Lean.evaluateGate RTL2LeanGates_1.gateBlock_25 wires
  let wires := RTL2Lean.evalGates RTL2Lean.evaluateGate RTL2LeanGates_1.gateBlock_26 wires
  let wires := RTL2Lean.evalGates RTL2Lean.evaluateGate RTL2LeanGates_1.gateBlock_27 wires
  let wires := RTL2Lean.evalGates RTL2Lean.evaluateGate RTL2LeanGates_1.gateBlock_28 wires
  let wires := RTL2Lean.evalGates RTL2Lean.evaluateGate RTL2LeanGates_1.gateBlock_29 wires
  let wires := RTL2Lean.evalGates RTL2Lean.evaluateGate RTL2LeanGates_1.gateBlock_30 wires
  let wires := RTL2Lean.evalGates RTL2Lean.evaluateGate RTL2LeanGates_1.gateBlock_31 wires
  let wires := RTL2Lean.evalGates RTL2Lean.evaluateGate RTL2LeanGates_2.gateBlock_32 wires
  let wires := RTL2Lean.evalGates RTL2Lean.evaluateGate RTL2LeanGates_2.gateBlock_33 wires
  let wires := RTL2Lean.evalGates RTL2Lean.evaluateGate RTL2LeanGates_2.gateBlock_34 wires
  let wires := RTL2Lean.evalGates RTL2Lean.evaluateGate RTL2LeanGates_2.gateBlock_35 wires
  let wires := RTL2Lean.evalGates RTL2Lean.evaluateGate RTL2LeanGates_2.gateBlock_36 wires
  let wires := RTL2Lean.evalGates RTL2Lean.evaluateGate RTL2LeanGates_2.gateBlock_37 wires
  let wires := RTL2Lean.evalGates RTL2Lean.evaluateGate RTL2LeanGates_2.gateBlock_38 wires
  let wires := RTL2Lean.evalGates RTL2Lean.evaluateGate RTL2LeanGates_2.gateBlock_39 wires
  let wires := RTL2Lean.evalGates RTL2Lean.evaluateGate RTL2LeanGates_2.gateBlock_40 wires
  let wires := RTL2Lean.evalGates RTL2Lean.evaluateGate RTL2LeanGates_2.gateBlock_41 wires
  let wires := RTL2Lean.evalGates RTL2Lean.evaluateGate RTL2LeanGates_2.gateBlock_42 wires
  let wires := RTL2Lean.evalGates RTL2Lean.evaluateGate RTL2LeanGates_2.gateBlock_43 wires
  let wires := RTL2Lean.evalGates RTL2Lean.evaluateGate RTL2LeanGates_2.gateBlock_44 wires
  let wires := RTL2Lean.evalGates RTL2Lean.evaluateGate RTL2LeanGates_2.gateBlock_45 wires
  let wires := RTL2Lean.evalGates RTL2Lean.evaluateGate RTL2LeanGates_2.gateBlock_46 wires
  let wires := RTL2Lean.evalGates RTL2Lean.evaluateGate RTL2LeanGates_2.gateBlock_47 wires
  let wires := RTL2Lean.evalGates RTL2Lean.evaluateGate RTL2LeanGates_3.gateBlock_48 wires
  let wires := RTL2Lean.evalGates RTL2Lean.evaluateGate RTL2LeanGates_3.gateBlock_49 wires
  let wires := RTL2Lean.evalGates RTL2Lean.evaluateGate RTL2LeanGates_3.gateBlock_50 wires
  let wires := RTL2Lean.evalGates RTL2Lean.evaluateGate RTL2LeanGates_3.gateBlock_51 wires
  let wires := RTL2Lean.evalGates RTL2Lean.evaluateGate RTL2LeanGates_3.gateBlock_52 wires
  let wires := RTL2Lean.evalGates RTL2Lean.evaluateGate RTL2LeanGates_3.gateBlock_53 wires
  let wires := RTL2Lean.evalGates RTL2Lean.evaluateGate RTL2LeanGates_3.gateBlock_54 wires
  let wires := RTL2Lean.evalGates RTL2Lean.evaluateGate RTL2LeanGates_3.gateBlock_55 wires
  let wires := RTL2Lean.evalGates RTL2Lean.evaluateGate RTL2LeanGates_3.gateBlock_56 wires
  let wires := RTL2Lean.evalGates RTL2Lean.evaluateGate RTL2LeanGates_3.gateBlock_57 wires
  let wires := RTL2Lean.evalGates RTL2Lean.evaluateGate RTL2LeanGates_3.gateBlock_58 wires
  let wires := RTL2Lean.evalGates RTL2Lean.evaluateGate RTL2LeanGates_3.gateBlock_59 wires
  let wires := RTL2Lean.evalGates RTL2Lean.evaluateGate RTL2LeanGates_3.gateBlock_60 wires
  let wires := RTL2Lean.evalGates RTL2Lean.evaluateGate RTL2LeanGates_3.gateBlock_61 wires
  let wires := RTL2Lean.evalGates RTL2Lean.evaluateGate RTL2LeanGates_3.gateBlock_62 wires
  let wires := RTL2Lean.evalGates RTL2Lean.evaluateGate RTL2LeanGates_3.gateBlock_63 wires
  let wires := RTL2Lean.evalGates RTL2Lean.evaluateGate RTL2LeanGates_4.gateBlock_64 wires
  let wires := RTL2Lean.evalGates RTL2Lean.evaluateGate RTL2LeanGates_4.gateBlock_65 wires
  let wires := RTL2Lean.evalGates RTL2Lean.evaluateGate RTL2LeanGates_4.gateBlock_66 wires
  let wires := RTL2Lean.evalGates RTL2Lean.evaluateGate RTL2LeanGates_4.gateBlock_67 wires
  let wires := RTL2Lean.evalGates RTL2Lean.evaluateGate RTL2LeanGates_4.gateBlock_68 wires
  let wires := RTL2Lean.evalGates RTL2Lean.evaluateGate RTL2LeanGates_4.gateBlock_69 wires
  let wires := RTL2Lean.evalGates RTL2Lean.evaluateGate RTL2LeanGates_4.gateBlock_70 wires
  let wires := RTL2Lean.evalGates RTL2Lean.evaluateGate RTL2LeanGates_4.gateBlock_71 wires
  let wires := RTL2Lean.evalGates RTL2Lean.evaluateGate RTL2LeanGates_4.gateBlock_72 wires
  let wires := RTL2Lean.evalGates RTL2Lean.evaluateGate RTL2LeanGates_4.gateBlock_73 wires
  let wires := RTL2Lean.evalGates RTL2Lean.evaluateGate RTL2LeanGates_4.gateBlock_74 wires
  wires

def p6_goal_fast_requires_previous_failure (state : State) (input : Inputs) : Bool :=
  let n421 := input.«io_flush».getLsbD 0
  let n3 := input.«reset».getLsbD 0
  let n522 := state.regs.getLsbD 15
  let n524 := state.regs.getLsbD 16
  let n22240 := state.regs.getLsbD 703
  let n22242 := state.regs.getLsbD 704
  let n22244 := state.regs.getLsbD 705
  let n22246 := state.regs.getLsbD 706
  let n22248 := state.regs.getLsbD 707
  let n22250 := state.regs.getLsbD 708
  let n22252 := state.regs.getLsbD 709
  let n22254 := state.regs.getLsbD 710
  let n22256 := state.regs.getLsbD 711
  let n22258 := state.regs.getLsbD 712
  let n22260 := state.regs.getLsbD 713
  let n22262 := state.regs.getLsbD 714
  let n22264 := state.regs.getLsbD 715
  let n22266 := state.regs.getLsbD 716
  let n22268 := state.regs.getLsbD 717
  let n22270 := state.regs.getLsbD 718
  let n22272 := state.regs.getLsbD 719
  let n536 := if n3 then false else n22240
  let n538 := if n3 then false else n22242
  let n540 := if n3 then false else n22244
  let n542 := if n3 then false else n22246
  let n544 := if n3 then false else n22248
  let n546 := if n3 then false else n22250
  let n548 := if n3 then false else n22252
  let n550 := if n3 then false else n22254
  let n552 := if n3 then false else n22256
  let n554 := if n3 then false else n22258
  let n556 := if n3 then false else n22260
  let n558 := if n3 then false else n22262
  let n560 := if n3 then false else n22264
  let n562 := if n3 then false else n22266
  let n564 := if n3 then false else n22268
  let n566 := if n3 then false else n22270
  let n568 := if n3 then false else n22272
  let n6442 := !n421
  let n14371 := !n522
  let n10640 := n538 || n540
  let n10539 := n542 || n544
  let n10642 := n546 || n548
  let n10540 := n550 || n552
  let n10662 := n554 || n556
  let n10551 := n558 || n560
  let n10679 := n562 || n564
  let n10552 := n566 || n568
  let n14501 := n524 && n6442
  let n10682 := n10640 || n10539
  let n10600 := n10642 || n10540
  let n10683 := n10662 || n10551
  let n10601 := n10679 || n10552
  let n10707 := n10682 || n10600
  let n506 := n10683 || n10601
  let n6443 := n10707 || n506
  let n6441 := n536 && n6443
  let n502 := n6441 && n6442
  let n14382 := !n502
  let n14500 := n14371 || n14382
  let n14502 := n14500 || n14501
  true && !n14502

def p7_goal_covered_zero_failure (state : State) (input : Inputs) : Bool :=
  let n3 := input.«reset».getLsbD 0
  let n528 := state.regs.getLsbD 18
  let n22274 := state.regs.getLsbD 720
  let n22276 := state.regs.getLsbD 721
  let n22278 := state.regs.getLsbD 722
  let n22280 := state.regs.getLsbD 723
  let n22282 := state.regs.getLsbD 724
  let n22284 := state.regs.getLsbD 725
  let n22286 := state.regs.getLsbD 726
  let n22288 := state.regs.getLsbD 727
  let n22290 := state.regs.getLsbD 728
  let n22292 := state.regs.getLsbD 729
  let n22294 := state.regs.getLsbD 730
  let n22296 := state.regs.getLsbD 731
  let n22298 := state.regs.getLsbD 732
  let n22300 := state.regs.getLsbD 733
  let n22302 := state.regs.getLsbD 734
  let n22304 := state.regs.getLsbD 735
  let n22306 := state.regs.getLsbD 736
  let n22308 := state.regs.getLsbD 737
  let n22310 := state.regs.getLsbD 738
  let n22312 := state.regs.getLsbD 739
  let n22314 := state.regs.getLsbD 740
  let n22316 := state.regs.getLsbD 741
  let n22318 := state.regs.getLsbD 742
  let n22320 := state.regs.getLsbD 743
  let n22322 := state.regs.getLsbD 744
  let n22324 := state.regs.getLsbD 745
  let n22326 := state.regs.getLsbD 746
  let n22328 := state.regs.getLsbD 747
  let n22330 := state.regs.getLsbD 748
  let n22332 := state.regs.getLsbD 749
  let n22334 := state.regs.getLsbD 750
  let n22336 := state.regs.getLsbD 751
  let n570 := if n3 then false else n22274
  let n572 := if n3 then false else n22276
  let n574 := if n3 then false else n22278
  let n576 := if n3 then false else n22280
  let n578 := if n3 then false else n22282
  let n580 := if n3 then false else n22284
  let n582 := if n3 then false else n22286
  let n584 := if n3 then false else n22288
  let n586 := if n3 then false else n22290
  let n588 := if n3 then false else n22292
  let n590 := if n3 then false else n22294
  let n592 := if n3 then false else n22296
  let n594 := if n3 then false else n22298
  let n596 := if n3 then false else n22300
  let n598 := if n3 then false else n22302
  let n600 := if n3 then false else n22304
  let n602 := if n3 then false else n22306
  let n604 := if n3 then false else n22308
  let n606 := if n3 then false else n22310
  let n608 := if n3 then false else n22312
  let n610 := if n3 then false else n22314
  let n612 := if n3 then false else n22316
  let n614 := if n3 then false else n22318
  let n616 := if n3 then false else n22320
  let n618 := if n3 then false else n22322
  let n620 := if n3 then false else n22324
  let n622 := if n3 then false else n22326
  let n624 := if n3 then false else n22328
  let n626 := if n3 then false else n22330
  let n628 := if n3 then false else n22332
  let n630 := if n3 then false else n22334
  let n632 := if n3 then false else n22336
  let n14390 := !n528
  let n6842 := !n570
  let n6844 := !n572
  let n6846 := !n574
  let n6848 := !n576
  let n6850 := !n578
  let n6852 := !n580
  let n6854 := !n582
  let n6856 := !n584
  let n6858 := !n586
  let n6860 := !n588
  let n6862 := !n590
  let n6864 := !n592
  let n6866 := !n594
  let n6868 := !n596
  let n6870 := !n598
  let n6840 := !n600
  let n14518 := n3 || n14390
  let n6843 := n602 && n6842
  let n6845 := n604 && n6844
  let n6847 := n606 && n6846
  let n6849 := n608 && n6848
  let n6851 := n610 && n6850
  let n6853 := n612 && n6852
  let n6855 := n614 && n6854
  let n6857 := n616 && n6856
  let n6859 := n618 && n6858
  let n6861 := n620 && n6860
  let n6863 := n622 && n6862
  let n6865 := n624 && n6864
  let n6867 := n626 && n6866
  let n6869 := n628 && n6868
  let n6871 := n630 && n6870
  let n6841 := n632 && n6840
  let n10839 := n6843 || n6845
  let n10840 := n6847 || n6849
  let n10847 := n6851 || n6853
  let n10858 := n6855 || n6857
  let n10868 := n6859 || n6861
  let n10877 := n6863 || n6865
  let n10882 := n6867 || n6869
  let n10884 := n6871 || n6841
  let n10885 := n10839 || n10840
  let n10886 := n10847 || n10858
  let n10887 := n10868 || n10877
  let n10897 := n10882 || n10884
  let n10917 := n10885 || n10886
  let n10925 := n10887 || n10897
  let n221 := n10917 || n10925
  let n14386 := !n221
  let n14519 := n14518 || n14386
  true && !n14519

private def packChunk_0 (wires : Array Bool) : List Bool :=
  [wires[16994]!, wires[16995]!, wires[16996]!, wires[16997]!, wires[16998]!, wires[16999]!, wires[17000]!, wires[17001]!, wires[17002]!, wires[17003]!, wires[17004]!, wires[17005]!, wires[17006]!, wires[15318]!, wires[15319]!, true, wires[9515]!, wires[13905]!, wires[13086]!, wires[11577]!, wires[1190]!, wires[12495]!, wires[18853]!, wires[19893]!, wires[19936]!, wires[19979]!, wires[20022]!, wires[20065]!, wires[20108]!, wires[20151]!, wires[19706]!, wires[19749]!, wires[19792]!, wires[19835]!, wires[19655]!, wires[19612]!, wires[19565]!, wires[19554]!, wires[18851]!, wires[18852]!, wires[19894]!, wires[19895]!, wires[19937]!, wires[19938]!, wires[19980]!, wires[19981]!, wires[20023]!, wires[20024]!, wires[20066]!, wires[20067]!, wires[20109]!, wires[20110]!, wires[20152]!, wires[20153]!, wires[19707]!, wires[19708]!, wires[19750]!, wires[19751]!, wires[19793]!, wires[19794]!, wires[19836]!, wires[19837]!, wires[19656]!, wires[19657]!, wires[19613]!, wires[19614]!, wires[19566]!, wires[19567]!, wires[19552]!, wires[19553]!, wires[18813]!, wires[18814]!, wires[18815]!, wires[18816]!, wires[18817]!, wires[18818]!, wires[18819]!, wires[18820]!, wires[18821]!, wires[18822]!, wires[18823]!, wires[18824]!, wires[18825]!, wires[18826]!, wires[18827]!, wires[18828]!, wires[18829]!, wires[18830]!, wires[18831]!, wires[18832]!, wires[18833]!, wires[18834]!, wires[18835]!, wires[18836]!, wires[18837]!, wires[18838]!, wires[18839]!, wires[18840]!, wires[18841]!, wires[18842]!, wires[18843]!, wires[18844]!, wires[18845]!, wires[18846]!, wires[18847]!, wires[18848]!, wires[18849]!, wires[18850]!, wires[19896]!, wires[19897]!, wires[19898]!, wires[19899]!, wires[19900]!, wires[19901]!, wires[19902]!, wires[19903]!, wires[19904]!, wires[19905]!, wires[19906]!, wires[19907]!, wires[19908]!, wires[19909]!, wires[19910]!, wires[19911]!, wires[19912]!, wires[19913]!, wires[19914]!, wires[19915]!, wires[19916]!, wires[19917]!, wires[19918]!, wires[19919]!, wires[19920]!, wires[19921]!, wires[19922]!, wires[19923]!, wires[19924]!, wires[19925]!, wires[19926]!, wires[19927]!, wires[19928]!, wires[19929]!, wires[19930]!, wires[19931]!, wires[19932]!, wires[19933]!, wires[19939]!, wires[19940]!, wires[19941]!, wires[19942]!, wires[19943]!, wires[19944]!, wires[19945]!, wires[19946]!, wires[19947]!, wires[19948]!, wires[19949]!, wires[19950]!, wires[19951]!, wires[19952]!, wires[19953]!, wires[19954]!, wires[19955]!, wires[19956]!, wires[19957]!, wires[19958]!, wires[19959]!, wires[19960]!, wires[19961]!, wires[19962]!, wires[19963]!, wires[19964]!, wires[19965]!, wires[19966]!, wires[19967]!, wires[19968]!, wires[19969]!, wires[19970]!, wires[19971]!, wires[19972]!, wires[19973]!, wires[19974]!, wires[19975]!, wires[19976]!, wires[19982]!, wires[19983]!, wires[19984]!, wires[19985]!, wires[19986]!, wires[19987]!, wires[19988]!, wires[19989]!, wires[19990]!, wires[19991]!, wires[19992]!, wires[19993]!, wires[19994]!, wires[19995]!, wires[19996]!, wires[19997]!, wires[19998]!, wires[19999]!, wires[20000]!, wires[20001]!, wires[20002]!, wires[20003]!, wires[20004]!, wires[20005]!, wires[20006]!, wires[20007]!, wires[20008]!, wires[20009]!, wires[20010]!, wires[20011]!, wires[20012]!, wires[20013]!, wires[20014]!, wires[20015]!, wires[20016]!, wires[20017]!, wires[20018]!, wires[20019]!, wires[20025]!, wires[20026]!, wires[20027]!, wires[20028]!, wires[20029]!, wires[20030]!, wires[20031]!, wires[20032]!, wires[20033]!, wires[20034]!, wires[20035]!, wires[20036]!, wires[20037]!, wires[20038]!, wires[20039]!, wires[20040]!, wires[20041]!, wires[20042]!, wires[20043]!, wires[20044]!, wires[20045]!, wires[20046]!, wires[20047]!, wires[20048]!, wires[20049]!, wires[20050]!, wires[20051]!, wires[20052]!, wires[20053]!, wires[20054]!, wires[20055]!, wires[20056]!, wires[20057]!, wires[20058]!]

private def packChunk_1 (wires : Array Bool) : List Bool :=
  [wires[20059]!, wires[20060]!, wires[20061]!, wires[20062]!, wires[20068]!, wires[20069]!, wires[20070]!, wires[20071]!, wires[20072]!, wires[20073]!, wires[20074]!, wires[20075]!, wires[20076]!, wires[20077]!, wires[20078]!, wires[20079]!, wires[20080]!, wires[20081]!, wires[20082]!, wires[20083]!, wires[20084]!, wires[20085]!, wires[20086]!, wires[20087]!, wires[20088]!, wires[20089]!, wires[20090]!, wires[20091]!, wires[20092]!, wires[20093]!, wires[20094]!, wires[20095]!, wires[20096]!, wires[20097]!, wires[20098]!, wires[20099]!, wires[20100]!, wires[20101]!, wires[20102]!, wires[20103]!, wires[20104]!, wires[20105]!, wires[20111]!, wires[20112]!, wires[20113]!, wires[20114]!, wires[20115]!, wires[20116]!, wires[20117]!, wires[20118]!, wires[20119]!, wires[20120]!, wires[20121]!, wires[20122]!, wires[20123]!, wires[20124]!, wires[20125]!, wires[20126]!, wires[20127]!, wires[20128]!, wires[20129]!, wires[20130]!, wires[20131]!, wires[20132]!, wires[20133]!, wires[20134]!, wires[20135]!, wires[20136]!, wires[20137]!, wires[20138]!, wires[20139]!, wires[20140]!, wires[20141]!, wires[20142]!, wires[20143]!, wires[20144]!, wires[20145]!, wires[20146]!, wires[20147]!, wires[20148]!, wires[20154]!, wires[20155]!, wires[20156]!, wires[20157]!, wires[20158]!, wires[20159]!, wires[20160]!, wires[20161]!, wires[20162]!, wires[20163]!, wires[20164]!, wires[20165]!, wires[20166]!, wires[20167]!, wires[20168]!, wires[20169]!, wires[20170]!, wires[20171]!, wires[20172]!, wires[20173]!, wires[20174]!, wires[20175]!, wires[20176]!, wires[20177]!, wires[20178]!, wires[20179]!, wires[20180]!, wires[20181]!, wires[20182]!, wires[20183]!, wires[20184]!, wires[20185]!, wires[20186]!, wires[20187]!, wires[20188]!, wires[20189]!, wires[20190]!, wires[20191]!, wires[19709]!, wires[19710]!, wires[19711]!, wires[19712]!, wires[19713]!, wires[19714]!, wires[19715]!, wires[19716]!, wires[19717]!, wires[19718]!, wires[19719]!, wires[19720]!, wires[19721]!, wires[19722]!, wires[19723]!, wires[19724]!, wires[19725]!, wires[19726]!, wires[19727]!, wires[19728]!, wires[19729]!, wires[19730]!, wires[19731]!, wires[19732]!, wires[19733]!, wires[19734]!, wires[19735]!, wires[19736]!, wires[19737]!, wires[19738]!, wires[19739]!, wires[19740]!, wires[19741]!, wires[19742]!, wires[19743]!, wires[19744]!, wires[19745]!, wires[19746]!, wires[19752]!, wires[19753]!, wires[19754]!, wires[19755]!, wires[19756]!, wires[19757]!, wires[19758]!, wires[19759]!, wires[19760]!, wires[19761]!, wires[19762]!, wires[19763]!, wires[19764]!, wires[19765]!, wires[19766]!, wires[19767]!, wires[19768]!, wires[19769]!, wires[19770]!, wires[19771]!, wires[19772]!, wires[19773]!, wires[19774]!, wires[19775]!, wires[19776]!, wires[19777]!, wires[19778]!, wires[19779]!, wires[19780]!, wires[19781]!, wires[19782]!, wires[19783]!, wires[19784]!, wires[19785]!, wires[19786]!, wires[19787]!, wires[19788]!, wires[19789]!, wires[19795]!, wires[19796]!, wires[19797]!, wires[19798]!, wires[19799]!, wires[19800]!, wires[19801]!, wires[19802]!, wires[19803]!, wires[19804]!, wires[19805]!, wires[19806]!, wires[19807]!, wires[19808]!, wires[19809]!, wires[19810]!, wires[19811]!, wires[19812]!, wires[19813]!, wires[19814]!, wires[19815]!, wires[19816]!, wires[19817]!, wires[19818]!, wires[19819]!, wires[19820]!, wires[19821]!, wires[19822]!, wires[19823]!, wires[19824]!, wires[19825]!, wires[19826]!, wires[19827]!, wires[19828]!, wires[19829]!, wires[19830]!, wires[19831]!, wires[19832]!, wires[19838]!, wires[19839]!, wires[19840]!, wires[19841]!, wires[19842]!, wires[19843]!, wires[19844]!, wires[19845]!, wires[19846]!, wires[19847]!, wires[19848]!, wires[19849]!, wires[19850]!, wires[19851]!, wires[19852]!, wires[19853]!, wires[19854]!, wires[19855]!, wires[19856]!, wires[19857]!, wires[19858]!, wires[19859]!, wires[19860]!, wires[19861]!]

private def packChunk_2 (wires : Array Bool) : List Bool :=
  [wires[19862]!, wires[19863]!, wires[19864]!, wires[19865]!, wires[19866]!, wires[19867]!, wires[19868]!, wires[19869]!, wires[19870]!, wires[19871]!, wires[19872]!, wires[19873]!, wires[19874]!, wires[19875]!, wires[19658]!, wires[19659]!, wires[19660]!, wires[19661]!, wires[19662]!, wires[19663]!, wires[19664]!, wires[19665]!, wires[19666]!, wires[19667]!, wires[19668]!, wires[19669]!, wires[19670]!, wires[19671]!, wires[19672]!, wires[19673]!, wires[19674]!, wires[19675]!, wires[19676]!, wires[19677]!, wires[19678]!, wires[19679]!, wires[19680]!, wires[19681]!, wires[19682]!, wires[19683]!, wires[19684]!, wires[19685]!, wires[19686]!, wires[19687]!, wires[19688]!, wires[19689]!, wires[19690]!, wires[19691]!, wires[19692]!, wires[19693]!, wires[19694]!, wires[19695]!, wires[19615]!, wires[19616]!, wires[19617]!, wires[19618]!, wires[19619]!, wires[19620]!, wires[19621]!, wires[19622]!, wires[19623]!, wires[19624]!, wires[19625]!, wires[19626]!, wires[19627]!, wires[19628]!, wires[19629]!, wires[19630]!, wires[19631]!, wires[19632]!, wires[19633]!, wires[19634]!, wires[19635]!, wires[19636]!, wires[19637]!, wires[19638]!, wires[19639]!, wires[19640]!, wires[19641]!, wires[19642]!, wires[19643]!, wires[19644]!, wires[19645]!, wires[19646]!, wires[19647]!, wires[19648]!, wires[19649]!, wires[19650]!, wires[19651]!, wires[19652]!, wires[19568]!, wires[19569]!, wires[19570]!, wires[19571]!, wires[19572]!, wires[19573]!, wires[19574]!, wires[19575]!, wires[19576]!, wires[19577]!, wires[19578]!, wires[19579]!, wires[19580]!, wires[19581]!, wires[19582]!, wires[19583]!, wires[19584]!, wires[19585]!, wires[19586]!, wires[19587]!, wires[19588]!, wires[19589]!, wires[19590]!, wires[19591]!, wires[19592]!, wires[19593]!, wires[19594]!, wires[19595]!, wires[19596]!, wires[19597]!, wires[19598]!, wires[19599]!, wires[19600]!, wires[19601]!, wires[19602]!, wires[19603]!, wires[19604]!, wires[19605]!, wires[19514]!, wires[19515]!, wires[19516]!, wires[19517]!, wires[19518]!, wires[19519]!, wires[19520]!, wires[19521]!, wires[19522]!, wires[19523]!, wires[19524]!, wires[19525]!, wires[19526]!, wires[19527]!, wires[19528]!, wires[19529]!, wires[19530]!, wires[19531]!, wires[19532]!, wires[19533]!, wires[19534]!, wires[19535]!, wires[19536]!, wires[19537]!, wires[19538]!, wires[19539]!, wires[19540]!, wires[19541]!, wires[19542]!, wires[19543]!, wires[19544]!, wires[19545]!, wires[19546]!, wires[19547]!, wires[19548]!, wires[19549]!, wires[19550]!, wires[19551]!, wires[16969]!, wires[16970]!, wires[16971]!, wires[16972]!, wires[16973]!, wires[16974]!, wires[16975]!, wires[16976]!, wires[16977]!, wires[16978]!, wires[16979]!, wires[16980]!, wires[16981]!, wires[16982]!, wires[16983]!, wires[16984]!, wires[16985]!, wires[16986]!, wires[16987]!, wires[16988]!, wires[16989]!, wires[16990]!, wires[16991]!, wires[16992]!, wires[16993]!, wires[9290]!, wires[13100]!, wires[13101]!, wires[13102]!, wires[13103]!, wires[13104]!, wires[13105]!, wires[13106]!, wires[13091]!, wires[13092]!, wires[13093]!, wires[13094]!, wires[13095]!, wires[13096]!, wires[13097]!, wires[13098]!, wires[13099]!, wires[20294]!, wires[20340]!, wires[20341]!, wires[20342]!, wires[20343]!, wires[20344]!, wires[20345]!, wires[20346]!, wires[20336]!, wires[20337]!, wires[20338]!, wires[20339]!, wires[20335]!, wires[20334]!, wires[20333]!, wires[20328]!, wires[20255]!, wires[20315]!, wires[20317]!, wires[20319]!, wires[20321]!, wires[20323]!, wires[20325]!, wires[20327]!, wires[20307]!, wires[20309]!, wires[20311]!, wires[20313]!, wires[20305]!, wires[20303]!, wires[20301]!, wires[20293]!]

private def packChunk_3 (wires : Array Bool) : List Bool :=
  [wires[438]!, wires[439]!, wires[440]!, wires[441]!, wires[442]!, wires[443]!, wires[444]!, wires[445]!, wires[446]!, wires[447]!, wires[448]!, wires[449]!, wires[450]!, wires[451]!, wires[452]!, wires[453]!, wires[454]!, wires[455]!, wires[456]!, wires[457]!, wires[458]!, wires[459]!, wires[460]!, wires[461]!, wires[462]!, wires[463]!, wires[464]!, wires[465]!, wires[466]!, wires[467]!, wires[468]!, wires[469]!, wires[470]!, wires[471]!, wires[472]!, wires[473]!, wires[474]!, wires[475]!, wires[476]!, wires[477]!, wires[478]!, wires[479]!, wires[480]!, wires[481]!, wires[482]!, wires[483]!, wires[484]!, wires[485]!, wires[486]!, wires[487]!, wires[488]!, wires[489]!, wires[490]!, wires[491]!, wires[492]!, wires[493]!, wires[494]!, wires[495]!, wires[496]!, wires[497]!, wires[498]!, wires[499]!, wires[500]!, wires[501]!, wires[502]!, wires[503]!, wires[504]!, wires[505]!, wires[506]!, wires[507]!, wires[508]!, wires[509]!, wires[510]!, wires[511]!, wires[512]!, wires[513]!, wires[514]!, wires[515]!, wires[516]!, wires[517]!, wires[518]!, wires[519]!, wires[520]!, wires[521]!, wires[522]!, wires[523]!, wires[524]!, wires[525]!, wires[526]!, wires[527]!, wires[528]!, wires[529]!, wires[530]!, wires[531]!, wires[532]!, wires[533]!, wires[534]!, wires[535]!, wires[536]!, wires[537]!, wires[538]!, wires[539]!, wires[540]!, wires[541]!, wires[542]!, wires[543]!, wires[544]!, wires[545]!, wires[546]!, wires[547]!, wires[548]!, wires[549]!, wires[550]!, wires[551]!, wires[552]!, wires[553]!, wires[554]!, wires[555]!, wires[556]!, wires[557]!, wires[558]!, wires[559]!, wires[560]!, wires[561]!, wires[562]!, wires[563]!, wires[564]!, wires[565]!, wires[566]!, wires[567]!, wires[568]!, wires[569]!, wires[570]!, wires[571]!, wires[572]!, wires[573]!, wires[574]!, wires[575]!, wires[576]!, wires[577]!, wires[578]!, wires[579]!, wires[580]!, wires[581]!, wires[582]!, wires[583]!, wires[584]!, wires[585]!, wires[586]!, wires[587]!, wires[588]!, wires[589]!, wires[590]!, wires[591]!, wires[592]!, wires[593]!, wires[594]!, wires[595]!, wires[596]!, wires[597]!, wires[598]!, wires[599]!, wires[600]!, wires[601]!, wires[602]!, wires[603]!, wires[604]!, wires[605]!, wires[606]!, wires[607]!, wires[608]!, wires[609]!, wires[610]!, wires[611]!, wires[612]!, wires[613]!, wires[614]!, wires[615]!, wires[616]!, wires[617]!, wires[618]!, wires[619]!, wires[620]!, wires[621]!, wires[622]!, wires[623]!, wires[624]!, wires[625]!, wires[626]!, wires[627]!, wires[628]!, wires[629]!, wires[630]!, wires[631]!, wires[632]!, wires[633]!, wires[634]!, wires[635]!, wires[636]!, wires[637]!, wires[638]!, wires[639]!, wires[640]!, wires[641]!, wires[642]!, wires[643]!, wires[644]!, wires[645]!, wires[646]!, wires[647]!, wires[648]!, wires[649]!, wires[650]!, wires[651]!, wires[652]!, wires[653]!, wires[654]!, wires[655]!, wires[656]!, wires[657]!, wires[658]!, wires[659]!, wires[660]!, wires[661]!, wires[662]!, wires[663]!, wires[664]!, wires[665]!, wires[666]!, wires[667]!, wires[668]!, wires[669]!, wires[670]!, wires[671]!, wires[672]!, wires[673]!, wires[674]!, wires[675]!, wires[676]!, wires[677]!, wires[678]!, wires[679]!, wires[680]!, wires[681]!, wires[682]!, wires[683]!, wires[684]!, wires[685]!, wires[686]!, wires[687]!, wires[688]!, wires[689]!, wires[690]!, wires[691]!, wires[692]!, wires[693]!]

private def packChunk_4 (wires : Array Bool) : List Bool :=
  [wires[694]!, wires[695]!, wires[696]!, wires[697]!, wires[698]!, wires[699]!, wires[700]!, wires[701]!, wires[702]!, wires[703]!, wires[704]!, wires[705]!, wires[706]!, wires[707]!, wires[708]!, wires[709]!, wires[710]!, wires[711]!, wires[712]!, wires[713]!, wires[714]!, wires[715]!, wires[716]!, wires[717]!, wires[718]!, wires[719]!, wires[720]!, wires[721]!, wires[722]!, wires[723]!, wires[724]!, wires[725]!, wires[726]!, wires[727]!, wires[728]!, wires[729]!, wires[730]!, wires[731]!, wires[732]!, wires[733]!, wires[734]!, wires[735]!, wires[736]!, wires[737]!, wires[738]!, wires[739]!, wires[740]!, wires[741]!, wires[742]!, wires[743]!, wires[744]!, wires[745]!, wires[746]!, wires[747]!, wires[748]!, wires[749]!, wires[750]!, wires[751]!, wires[752]!, wires[753]!, wires[754]!, wires[755]!, wires[756]!, wires[757]!, wires[758]!, wires[759]!, wires[760]!, wires[761]!, wires[762]!, wires[763]!, wires[764]!, wires[765]!, wires[766]!, wires[767]!, wires[768]!, wires[769]!, wires[770]!, wires[771]!, wires[772]!, wires[773]!, wires[774]!, wires[775]!, wires[776]!, wires[777]!, wires[778]!, wires[779]!, wires[780]!, wires[781]!, wires[782]!, wires[783]!, wires[784]!, wires[785]!, wires[786]!, wires[787]!, wires[788]!, wires[789]!, wires[790]!, wires[791]!, wires[792]!, wires[793]!, wires[794]!, wires[795]!, wires[796]!, wires[797]!, wires[798]!, wires[799]!, wires[800]!, wires[801]!, wires[802]!, wires[803]!, wires[804]!, wires[805]!, wires[806]!, wires[807]!, wires[808]!, wires[809]!, wires[810]!, wires[811]!, wires[812]!, wires[813]!, wires[814]!, wires[815]!, wires[816]!, wires[817]!, wires[818]!, wires[819]!, wires[820]!, wires[821]!, wires[822]!, wires[823]!, wires[824]!, wires[825]!, wires[826]!, wires[827]!, wires[828]!, wires[829]!, wires[830]!, wires[831]!, wires[832]!, wires[833]!, wires[834]!, wires[835]!, wires[836]!, wires[837]!, wires[838]!, wires[839]!, wires[840]!, wires[841]!, wires[842]!, wires[843]!, wires[844]!, wires[845]!, wires[846]!, wires[847]!, wires[848]!, wires[849]!, wires[850]!, wires[851]!, wires[852]!, wires[853]!, wires[854]!, wires[855]!, wires[856]!, wires[857]!, wires[858]!, wires[859]!, wires[860]!, wires[861]!, wires[862]!, wires[863]!, wires[864]!, wires[865]!, wires[866]!, wires[867]!, wires[868]!, wires[869]!, wires[870]!, wires[871]!, wires[872]!, wires[873]!, wires[874]!, wires[875]!, wires[876]!, wires[877]!, wires[878]!, wires[879]!, wires[880]!, wires[881]!, wires[882]!, wires[883]!, wires[884]!, wires[885]!, wires[886]!, wires[887]!, wires[888]!, wires[889]!, wires[890]!, wires[891]!, wires[892]!, wires[893]!, wires[894]!, wires[895]!, wires[896]!, wires[897]!, wires[898]!, wires[899]!, wires[900]!, wires[901]!, wires[902]!, wires[903]!, wires[904]!, wires[905]!, wires[906]!, wires[907]!, wires[908]!, wires[909]!, wires[910]!, wires[911]!, wires[912]!, wires[913]!, wires[914]!, wires[915]!, wires[916]!, wires[917]!, wires[918]!, wires[919]!, wires[920]!, wires[921]!, wires[922]!, wires[923]!, wires[924]!, wires[925]!, wires[926]!, wires[927]!, wires[928]!, wires[929]!, wires[930]!, wires[931]!, wires[932]!, wires[933]!, wires[934]!, wires[935]!, wires[936]!, wires[937]!, wires[938]!, wires[939]!, wires[940]!, wires[941]!, wires[942]!, wires[943]!, wires[944]!, wires[945]!, wires[946]!, wires[947]!, wires[948]!, wires[949]!]

private def packChunk_5 (wires : Array Bool) : List Bool :=
  [wires[950]!, wires[951]!, wires[952]!, wires[953]!, wires[954]!, wires[955]!, wires[956]!, wires[957]!, wires[958]!, wires[959]!, wires[960]!, wires[961]!, wires[962]!, wires[963]!, wires[964]!, wires[965]!, wires[966]!, wires[967]!, wires[968]!, wires[969]!, wires[970]!, wires[971]!, wires[972]!, wires[973]!, wires[974]!, wires[975]!, wires[976]!, wires[977]!, wires[978]!, wires[979]!, wires[980]!, wires[981]!, wires[982]!, wires[983]!, wires[984]!, wires[985]!, wires[986]!, wires[987]!, wires[988]!, wires[989]!, wires[990]!, wires[991]!, wires[992]!, wires[993]!, wires[994]!, wires[995]!, wires[996]!, wires[997]!, wires[998]!, wires[999]!, wires[1000]!, wires[1001]!, wires[1002]!, wires[1003]!, wires[1004]!, wires[1005]!, wires[1006]!, wires[1007]!, wires[1008]!, wires[1009]!, wires[1010]!, wires[1011]!, wires[1012]!, wires[1013]!, wires[1014]!, wires[1015]!, wires[1016]!, wires[1017]!, wires[1018]!, wires[1019]!, wires[1020]!, wires[1021]!, wires[1022]!, wires[1023]!, wires[1024]!, wires[1025]!, wires[1026]!, wires[1027]!, wires[1028]!, wires[1029]!, wires[1030]!, wires[1031]!, wires[1032]!, wires[1033]!, wires[1034]!, wires[1035]!, wires[1036]!, wires[1037]!, wires[1038]!, wires[1039]!, wires[1040]!, wires[1041]!, wires[1042]!, wires[1043]!, wires[1044]!, wires[1045]!, wires[1046]!, wires[1047]!, wires[1048]!, wires[1049]!, wires[1050]!, wires[1051]!, wires[1052]!, wires[1053]!, wires[1054]!, wires[1055]!, wires[1056]!, wires[1057]!, wires[1058]!, wires[1059]!, wires[1060]!, wires[1061]!, wires[1062]!, wires[1063]!, wires[1064]!, wires[1065]!, wires[1066]!, wires[1067]!, wires[1068]!, wires[1069]!, wires[1070]!, wires[1071]!, wires[1072]!, wires[1073]!, wires[1074]!, wires[1075]!, wires[1076]!, wires[1077]!, wires[1078]!, wires[1079]!, wires[1080]!, wires[1081]!, wires[1082]!, wires[1083]!, wires[1084]!, wires[1085]!, wires[1086]!, wires[1087]!, wires[1088]!, wires[1089]!, wires[1090]!, wires[1091]!, wires[1092]!, wires[1093]!, wires[1094]!, wires[1095]!, wires[1096]!, wires[1097]!, wires[1098]!, wires[1099]!, wires[1100]!, wires[1101]!, wires[1102]!, wires[1103]!, wires[1104]!, wires[1105]!, wires[1106]!, wires[1107]!, wires[1108]!, wires[1109]!, wires[1110]!, wires[1111]!, wires[1112]!, wires[1113]!, wires[1114]!, wires[1115]!, wires[1116]!, wires[1117]!, wires[1118]!, wires[1119]!, wires[1120]!, wires[1121]!, wires[1122]!, wires[1123]!, wires[1124]!, wires[1125]!, wires[1126]!, wires[1127]!, wires[1128]!, wires[1129]!, wires[1130]!, wires[1131]!, wires[1132]!, wires[1133]!, wires[1134]!, wires[1135]!, wires[1136]!, wires[1137]!, wires[1138]!, wires[1139]!, wires[1140]!, wires[1191]!, wires[1192]!, wires[1193]!, wires[1194]!, wires[1195]!, wires[1196]!, wires[1197]!, wires[1198]!, wires[1199]!, wires[1200]!, wires[1201]!, wires[1202]!, wires[1203]!, wires[1204]!, wires[1205]!, wires[1206]!, wires[1207]!, wires[1208]!, wires[1209]!, wires[1210]!, wires[1211]!, wires[1212]!, wires[1213]!, wires[1214]!, wires[1215]!, wires[1216]!, wires[1217]!, wires[1218]!, wires[1219]!, wires[1220]!, wires[1221]!, wires[1222]!, wires[1223]!, wires[1224]!, wires[1225]!, wires[1226]!, wires[1227]!, wires[1228]!, wires[1229]!, wires[1230]!, wires[1231]!, wires[1232]!, wires[1233]!, wires[1234]!, wires[1235]!, wires[1236]!, wires[1237]!, wires[1238]!, wires[1239]!]

def initialState (unconstrained : BitVec 752 := 0) : State :=
  { regs := (unconstrained &&& BitVec.ofNat _ 0xffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffc07fff) }

def init (state : State) : Prop :=
  (state.regs &&& BitVec.ofNat _ 0x3f8000) = BitVec.ofNat _ 0x0

set_option maxRecDepth 8192 in
set_option maxHeartbeats 0 in
private def evaluate (clockEdge : Bool) (state : State) (input : Inputs) : State × Frame :=
  let wires := evalWires state input
  let ev_p0_env_response_mode := if true && !wires[10181]! then RTL2Lean.Event.failed else .quiet
  let ev_p1_goal_stall_hold := if true && !wires[20348]! then RTL2Lean.Event.failed else .quiet
  let ev_p2_goal_gpa_needs_hit := if true && !wires[20355]! then RTL2Lean.Event.failed else .quiet
  let ev_p3_goal_fine_page_accept := if true && !wires[20347]! then RTL2Lean.Event.failed else .quiet
  let ev_p4_goal_fine_page_hint := if true && !wires[17482]! then RTL2Lean.Event.failed else .quiet
  let ev_p5_goal_no_stale_completion := if true && !wires[20354]! then RTL2Lean.Event.failed else .quiet
  let ev_p6_goal_fast_requires_previous := if p6_goal_fast_requires_previous_failure state input then RTL2Lean.Event.failed else .quiet
  let ev_p7_goal_covered_zero := if p7_goal_covered_zero_failure state input then RTL2Lean.Event.failed else .quiet
  let ev_p8_goal_bank_full := if true && wires[16399]! then RTL2Lean.Event.hit else .quiet
  let ev_p9_goal_four_issue_candidates := if true && wires[18759]! then RTL2Lean.Event.hit else .quiet
  let ev_p10_goal_multi := if true && wires[20349]! then RTL2Lean.Event.hit else .quiet
  let ev_p11_goal_suppressed := if true && wires[12494]! then RTL2Lean.Event.hit else .quiet
  let next : State := { regs := if clockEdge then BitVec.ofNat _ (RTL2Lean.packChunks [
    packChunk_0 wires,
    packChunk_1 wires,
    packChunk_2 wires]) else BitVec.ofNat _ (RTL2Lean.packChunks [
    packChunk_3 wires,
    packChunk_4 wires,
    packChunk_5 wires]) }
  (next, ⟨{ «io_fastHint_bits_id» := BitVec.ofNat _ (RTL2Lean.pack [wires[9541]!, wires[9542]!, wires[9543]!, wires[9544]!]), «io_fastHint_valid» := BitVec.ofNat _ (RTL2Lean.pack [wires[11999]!]), «io_getGpa» := BitVec.ofNat _ (RTL2Lean.pack [wires[20350]!]), «io_hint_req_0_full» := BitVec.ofNat _ (RTL2Lean.pack [wires[15277]!]), «io_hint_req_0_id» := BitVec.ofNat _ (RTL2Lean.pack [wires[16655]!, wires[16656]!, wires[16657]!, wires[16658]!]), «io_hint_req_1_full» := BitVec.ofNat _ (RTL2Lean.pack [wires[15275]!]), «io_hint_req_1_id» := BitVec.ofNat _ (RTL2Lean.pack [wires[16672]!, wires[16676]!, wires[16682]!, wires[16686]!]), «io_hint_req_2_full» := BitVec.ofNat _ (RTL2Lean.pack [wires[15273]!]), «io_hint_req_2_id» := BitVec.ofNat _ (RTL2Lean.pack [wires[16820]!, wires[16827]!, wires[16831]!, wires[16840]!]), «io_hint_resp_bits_id» := BitVec.ofNat _ (RTL2Lean.pack [wires[19562]!, wires[18863]!, wires[17342]!, wires[16846]!]), «io_hint_resp_bits_replay_all» := BitVec.ofNat _ (RTL2Lean.pack [wires[20198]!]), «io_hint_resp_valid» := BitVec.ofNat _ (RTL2Lean.pack [wires[16663]!]), «io_ptw_req_0_bits_s2xlate» := BitVec.ofNat _ (RTL2Lean.pack [wires[15318]!, wires[15319]!]), «io_ptw_req_0_bits_vpn» := BitVec.ofNat _ (RTL2Lean.pack [wires[16969]!, wires[16970]!, wires[16971]!, wires[16972]!, wires[16973]!, wires[16974]!, wires[16975]!, wires[16976]!, wires[16977]!, wires[16978]!, wires[16979]!, wires[16980]!, wires[16981]!, wires[16982]!, wires[16983]!, wires[16984]!, wires[16985]!, wires[16986]!, wires[16987]!, wires[16988]!, wires[16989]!, wires[16990]!, wires[16991]!, wires[16992]!, wires[16993]!, wires[16994]!, wires[16995]!, wires[16996]!, wires[16997]!, wires[16998]!, wires[16999]!, wires[17000]!, wires[17001]!, wires[17002]!, wires[17003]!, wires[17004]!, wires[17005]!, wires[17006]!]), «io_ptw_req_0_valid» := BitVec.ofNat _ (RTL2Lean.pack [wires[12004]!]), «io_refill» := BitVec.ofNat _ (RTL2Lean.pack [wires[16663]!]) }, #[ev_p0_env_response_mode, ev_p1_goal_stall_hold, ev_p2_goal_gpa_needs_hit, ev_p3_goal_fine_page_accept, ev_p4_goal_fine_page_hint, ev_p5_goal_no_stale_completion, ev_p6_goal_fast_requires_previous, ev_p7_goal_covered_zero, ev_p8_goal_bank_full, ev_p9_goal_four_issue_candidates, ev_p10_goal_multi, ev_p11_goal_suppressed], #[false, true, true, true, true, true, true, true, false, false, false, false]⟩)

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
  frame.events[0]! != .failed

def admissible (state : State) (inputs : Nat → Inputs) : Prop :=
  init state ∧ (∀ n, assumes (frameAt state inputs n) = true)

def admissibleThrough (state : State) (inputs : Nat → Inputs) (cycle : Nat) : Prop :=
  ∀ n ≤ cycle, assumes (frameAt state inputs n) = true

def p0_env_response_mode_constraint (frame : Frame) : Prop := frame.events[0]! ≠ .failed

def p1_goal_stall_hold_holds (frame : Frame) : Prop := frame.events[1]! ≠ .failed
def p1_goal_stall_hold_bounded (cycles : Nat) : Prop :=
  ∀ (s : State) (inputs : List Inputs), init s → inputs.length ≤ cycles →
    (∀ f ∈ runPrefix s inputs, assumes f = true) → ∀ f ∈ runPrefix s inputs, p1_goal_stall_hold_holds f
def p1_goal_stall_hold_safe : Prop :=
  ∀ s inputs n, init s → admissibleThrough s inputs n → p1_goal_stall_hold_holds (frameAt s inputs n)

def p2_goal_gpa_needs_hit_holds (frame : Frame) : Prop := frame.events[2]! ≠ .failed
def p2_goal_gpa_needs_hit_bounded (cycles : Nat) : Prop :=
  ∀ (s : State) (inputs : List Inputs), init s → inputs.length ≤ cycles →
    (∀ f ∈ runPrefix s inputs, assumes f = true) → ∀ f ∈ runPrefix s inputs, p2_goal_gpa_needs_hit_holds f
def p2_goal_gpa_needs_hit_safe : Prop :=
  ∀ s inputs n, init s → admissibleThrough s inputs n → p2_goal_gpa_needs_hit_holds (frameAt s inputs n)

def p3_goal_fine_page_accept_holds (frame : Frame) : Prop := frame.events[3]! ≠ .failed
def p3_goal_fine_page_accept_bounded (cycles : Nat) : Prop :=
  ∀ (s : State) (inputs : List Inputs), init s → inputs.length ≤ cycles →
    (∀ f ∈ runPrefix s inputs, assumes f = true) → ∀ f ∈ runPrefix s inputs, p3_goal_fine_page_accept_holds f
def p3_goal_fine_page_accept_safe : Prop :=
  ∀ s inputs n, init s → admissibleThrough s inputs n → p3_goal_fine_page_accept_holds (frameAt s inputs n)

def p4_goal_fine_page_hint_holds (frame : Frame) : Prop := frame.events[4]! ≠ .failed
def p4_goal_fine_page_hint_bounded (cycles : Nat) : Prop :=
  ∀ (s : State) (inputs : List Inputs), init s → inputs.length ≤ cycles →
    (∀ f ∈ runPrefix s inputs, assumes f = true) → ∀ f ∈ runPrefix s inputs, p4_goal_fine_page_hint_holds f
def p4_goal_fine_page_hint_safe : Prop :=
  ∀ s inputs n, init s → admissibleThrough s inputs n → p4_goal_fine_page_hint_holds (frameAt s inputs n)

def p5_goal_no_stale_completion_holds (frame : Frame) : Prop := frame.events[5]! ≠ .failed
def p5_goal_no_stale_completion_bounded (cycles : Nat) : Prop :=
  ∀ (s : State) (inputs : List Inputs), init s → inputs.length ≤ cycles →
    (∀ f ∈ runPrefix s inputs, assumes f = true) → ∀ f ∈ runPrefix s inputs, p5_goal_no_stale_completion_holds f
def p5_goal_no_stale_completion_safe : Prop :=
  ∀ s inputs n, init s → admissibleThrough s inputs n → p5_goal_no_stale_completion_holds (frameAt s inputs n)

def p6_goal_fast_requires_previous_holds (frame : Frame) : Prop := frame.events[6]! ≠ .failed
def p6_goal_fast_requires_previous_bounded (cycles : Nat) : Prop :=
  ∀ (s : State) (inputs : List Inputs), init s → inputs.length ≤ cycles →
    (∀ f ∈ runPrefix s inputs, assumes f = true) → ∀ f ∈ runPrefix s inputs, p6_goal_fast_requires_previous_holds f
def p6_goal_fast_requires_previous_safe : Prop :=
  ∀ s inputs n, init s → admissibleThrough s inputs n → p6_goal_fast_requires_previous_holds (frameAt s inputs n)

def p7_goal_covered_zero_holds (frame : Frame) : Prop := frame.events[7]! ≠ .failed
def p7_goal_covered_zero_bounded (cycles : Nat) : Prop :=
  ∀ (s : State) (inputs : List Inputs), init s → inputs.length ≤ cycles →
    (∀ f ∈ runPrefix s inputs, assumes f = true) → ∀ f ∈ runPrefix s inputs, p7_goal_covered_zero_holds f
def p7_goal_covered_zero_safe : Prop :=
  ∀ s inputs n, init s → admissibleThrough s inputs n → p7_goal_covered_zero_holds (frameAt s inputs n)

def p8_goal_bank_full_hit (frame : Frame) : Prop := frame.events[8]! = .hit
def p8_goal_bank_full_reachable : Prop :=
  ∃ (s : State) (inputs : List Inputs), init s ∧
    (∀ f ∈ runPrefix s inputs, assumes f = true) ∧ ∃ f ∈ runPrefix s inputs, p8_goal_bank_full_hit f

def p9_goal_four_issue_candidates_hit (frame : Frame) : Prop := frame.events[9]! = .hit
def p9_goal_four_issue_candidates_reachable : Prop :=
  ∃ (s : State) (inputs : List Inputs), init s ∧
    (∀ f ∈ runPrefix s inputs, assumes f = true) ∧ ∃ f ∈ runPrefix s inputs, p9_goal_four_issue_candidates_hit f

def p10_goal_multi_hit (frame : Frame) : Prop := frame.events[10]! = .hit
def p10_goal_multi_reachable : Prop :=
  ∃ (s : State) (inputs : List Inputs), init s ∧
    (∀ f ∈ runPrefix s inputs, assumes f = true) ∧ ∃ f ∈ runPrefix s inputs, p10_goal_multi_hit f

def p11_goal_suppressed_hit (frame : Frame) : Prop := frame.events[11]! = .hit
def p11_goal_suppressed_reachable : Prop :=
  ∃ (s : State) (inputs : List Inputs), init s ∧
    (∀ f ∈ runPrefix s inputs, assumes f = true) ∧ ∃ f ∈ runPrefix s inputs, p11_goal_suppressed_hit f

set_option maxRecDepth 8192 in
theorem p6_goal_fast_requires_previous_projection (state : State) (input : Inputs) :
    p6_goal_fast_requires_previous_holds (step state input).2 ↔ p6_goal_fast_requires_previous_failure state input = false := by
  unfold p6_goal_fast_requires_previous_holds
  rw [getElem!_pos _ _ (by exact Nat.lt_of_sub_eq_succ (by rfl))]
  exact RTL2Lean.assertion_not_failed (p6_goal_fast_requires_previous_failure state input)

set_option maxRecDepth 8192 in
theorem p7_goal_covered_zero_projection (state : State) (input : Inputs) :
    p7_goal_covered_zero_holds (step state input).2 ↔ p7_goal_covered_zero_failure state input = false := by
  unfold p7_goal_covered_zero_holds
  rw [getElem!_pos _ _ (by exact Nat.lt_of_sub_eq_succ (by rfl))]
  exact RTL2Lean.assertion_not_failed (p7_goal_covered_zero_failure state input)

end Model
