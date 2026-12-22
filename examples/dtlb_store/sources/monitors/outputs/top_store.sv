module top_store(
input  clock,
input  reset,
input  io_sfence_valid,
input  io_sfence_bits_rs1,
input  io_sfence_bits_rs2,
input [49:0] io_sfence_bits_addr,
input [15:0] io_sfence_bits_id,
input  io_sfence_bits_hv,
input  io_sfence_bits_hg,
input [3:0] io_csr_satp_mode,
input [15:0] io_csr_satp_asid,
input  io_csr_satp_changed,
input [3:0] io_csr_vsatp_mode,
input [15:0] io_csr_vsatp_asid,
input  io_csr_vsatp_changed,
input [3:0] io_csr_hgatp_mode,
input [15:0] io_csr_hgatp_vmid,
input  io_csr_hgatp_changed,
input  io_csr_mbmc_BME,
input  io_csr_mbmc_CMODE,
input  io_csr_priv_mxr,
input  io_csr_priv_sum,
input  io_csr_priv_vmxr,
input  io_csr_priv_vsum,
input  io_csr_priv_virt,
input  io_csr_priv_virt_changed,
input  io_csr_priv_fenceVirt,
input  io_csr_priv_spvp,
input [1:0] io_csr_priv_imode,
input [1:0] io_csr_priv_dmode,
input [1:0] io_csr_pmm_mseccfg,
input [1:0] io_csr_pmm_menvcfg,
input [1:0] io_csr_pmm_henvcfg,
input [1:0] io_csr_pmm_hstatus,
input [1:0] io_csr_pmm_senvcfg,
input  io_requestor_0_req_valid,
input [49:0] io_requestor_0_req_bits_vaddr,
input [63:0] io_requestor_0_req_bits_fullva,
input  io_requestor_0_req_bits_checkfullva,
input [2:0] io_requestor_0_req_bits_cmd,
input  io_requestor_0_req_bits_hyperinst,
input  io_requestor_0_req_bits_isPrefetch,
input  io_requestor_0_req_bits_debug_robIdx_flag,
input [7:0] io_requestor_0_req_bits_debug_robIdx_value,
input  io_requestor_0_req_bits_debug_robIdx_isFormer,
input  io_requestor_0_req_kill,
input  io_requestor_1_req_valid,
input [49:0] io_requestor_1_req_bits_vaddr,
input [63:0] io_requestor_1_req_bits_fullva,
input  io_requestor_1_req_bits_checkfullva,
input [2:0] io_requestor_1_req_bits_cmd,
input  io_requestor_1_req_bits_hyperinst,
input  io_requestor_1_req_bits_isPrefetch,
input  io_requestor_1_req_bits_debug_robIdx_flag,
input [7:0] io_requestor_1_req_bits_debug_robIdx_value,
input  io_requestor_1_req_bits_debug_robIdx_isFormer,
input  io_requestor_1_req_kill,
input  io_redirect_valid,
input  io_redirect_bits_level,
input  io_redirect_bits_robIdx_flag,
input [7:0] io_redirect_bits_robIdx_value,
input  io_redirect_bits_robIdx_isFormer,
input  io_ptw_resp_valid,
input [1:0] io_ptw_resp_bits_s2xlate,
input [34:0] io_ptw_resp_bits_s1_entry_tag,
input [15:0] io_ptw_resp_bits_s1_entry_asid,
input [13:0] io_ptw_resp_bits_s1_entry_vmid,
input  io_ptw_resp_bits_s1_entry_n,
input [1:0] io_ptw_resp_bits_s1_entry_pbmt,
input  io_ptw_resp_bits_s1_entry_perm_d,
input  io_ptw_resp_bits_s1_entry_perm_a,
input  io_ptw_resp_bits_s1_entry_perm_g,
input  io_ptw_resp_bits_s1_entry_perm_u,
input  io_ptw_resp_bits_s1_entry_perm_x,
input  io_ptw_resp_bits_s1_entry_perm_w,
input  io_ptw_resp_bits_s1_entry_perm_r,
input [1:0] io_ptw_resp_bits_s1_entry_level,
input  io_ptw_resp_bits_s1_entry_v,
input [40:0] io_ptw_resp_bits_s1_entry_ppn,
input [2:0] io_ptw_resp_bits_s1_addr_low,
input [2:0] io_ptw_resp_bits_s1_ppn_low_0,
input [2:0] io_ptw_resp_bits_s1_ppn_low_1,
input [2:0] io_ptw_resp_bits_s1_ppn_low_2,
input [2:0] io_ptw_resp_bits_s1_ppn_low_3,
input [2:0] io_ptw_resp_bits_s1_ppn_low_4,
input [2:0] io_ptw_resp_bits_s1_ppn_low_5,
input [2:0] io_ptw_resp_bits_s1_ppn_low_6,
input [2:0] io_ptw_resp_bits_s1_ppn_low_7,
input  io_ptw_resp_bits_s1_valididx_0,
input  io_ptw_resp_bits_s1_valididx_1,
input  io_ptw_resp_bits_s1_valididx_2,
input  io_ptw_resp_bits_s1_valididx_3,
input  io_ptw_resp_bits_s1_valididx_4,
input  io_ptw_resp_bits_s1_valididx_5,
input  io_ptw_resp_bits_s1_valididx_6,
input  io_ptw_resp_bits_s1_valididx_7,
input  io_ptw_resp_bits_s1_pteidx_0,
input  io_ptw_resp_bits_s1_pteidx_1,
input  io_ptw_resp_bits_s1_pteidx_2,
input  io_ptw_resp_bits_s1_pteidx_3,
input  io_ptw_resp_bits_s1_pteidx_4,
input  io_ptw_resp_bits_s1_pteidx_5,
input  io_ptw_resp_bits_s1_pteidx_6,
input  io_ptw_resp_bits_s1_pteidx_7,
input  io_ptw_resp_bits_s1_pf,
input  io_ptw_resp_bits_s1_af,
input [37:0] io_ptw_resp_bits_s2_entry_tag,
input [13:0] io_ptw_resp_bits_s2_entry_vmid,
input  io_ptw_resp_bits_s2_entry_n,
input [1:0] io_ptw_resp_bits_s2_entry_pbmt,
input [37:0] io_ptw_resp_bits_s2_entry_ppn,
input  io_ptw_resp_bits_s2_entry_perm_d,
input  io_ptw_resp_bits_s2_entry_perm_a,
input  io_ptw_resp_bits_s2_entry_perm_x,
input  io_ptw_resp_bits_s2_entry_perm_w,
input  io_ptw_resp_bits_s2_entry_perm_r,
input [1:0] io_ptw_resp_bits_s2_entry_level,
input  io_ptw_resp_bits_s2_gpf,
input  io_ptw_resp_bits_s2_gaf,
input  io_ptw_resp_bits_getGpa,
input  io_robPendingPtr_flag,
input [7:0] io_robPendingPtr_value,
input  io_robPendingPtr_isFormer);
wire  io_requestor_0_resp_valid;
wire [47:0] io_requestor_0_resp_bits_paddr_0;
wire [63:0] io_requestor_0_resp_bits_gpaddr_0;
wire [63:0] io_requestor_0_resp_bits_fullva;
wire [1:0] io_requestor_0_resp_bits_pbmt_0;
wire  io_requestor_0_resp_bits_miss;
wire  io_requestor_0_resp_bits_isForVSnonLeafPTE;
wire  io_requestor_0_resp_bits_excp_0_vaNeedExt;
wire  io_requestor_0_resp_bits_excp_0_isHyper;
wire  io_requestor_0_resp_bits_excp_0_gpf_ld;
wire  io_requestor_0_resp_bits_excp_0_gpf_st;
wire  io_requestor_0_resp_bits_excp_0_pf_ld;
wire  io_requestor_0_resp_bits_excp_0_pf_st;
wire  io_requestor_0_resp_bits_excp_0_af_ld;
wire  io_requestor_0_resp_bits_excp_0_af_st;
wire  io_requestor_1_resp_valid;
wire [47:0] io_requestor_1_resp_bits_paddr_0;
wire [63:0] io_requestor_1_resp_bits_gpaddr_0;
wire [63:0] io_requestor_1_resp_bits_fullva;
wire [1:0] io_requestor_1_resp_bits_pbmt_0;
wire  io_requestor_1_resp_bits_miss;
wire  io_requestor_1_resp_bits_isForVSnonLeafPTE;
wire  io_requestor_1_resp_bits_excp_0_vaNeedExt;
wire  io_requestor_1_resp_bits_excp_0_isHyper;
wire  io_requestor_1_resp_bits_excp_0_gpf_ld;
wire  io_requestor_1_resp_bits_excp_0_gpf_st;
wire  io_requestor_1_resp_bits_excp_0_pf_ld;
wire  io_requestor_1_resp_bits_excp_0_pf_st;
wire  io_requestor_1_resp_bits_excp_0_af_ld;
wire  io_requestor_1_resp_bits_excp_0_af_st;
wire  io_ptw_req_0_valid;
wire [37:0] io_ptw_req_0_bits_vpn;
wire [1:0] io_ptw_req_0_bits_s2xlate;
wire  io_ptw_req_0_bits_getGpa;
wire  io_ptw_req_1_valid;
wire [37:0] io_ptw_req_1_bits_vpn;
wire [1:0] io_ptw_req_1_bits_s2xlate;
wire  io_ptw_req_1_bits_getGpa;
wire  io_pmp_0_valid;
wire [47:0] io_pmp_0_bits_addr;
wire [2:0] io_pmp_0_bits_cmd;
wire  io_pmp_1_valid;
wire [47:0] io_pmp_1_bits_addr;
wire [2:0] io_pmp_1_bits_cmd;
wire [1:0] io_pmpMode_0;
wire [1:0] io_pmpMode_1;
wire [5:0] io_perf_0_value;
wire [5:0] io_perf_1_value;
TLB_2 dut(.*);

reg seen=0;
reg [1:0] accepted;
reg [5:0] commands;
always @(posedge clock) begin
  seen <= 1;
  accepted <= reset ? 0 : {io_requestor_1_req_valid,io_requestor_0_req_valid};
  commands <= {io_requestor_1_req_bits_cmd,io_requestor_0_req_bits_cmd};
  // description('[FG-CORE/FC-TRANSLATE/CK-EVENT-TRANSLATE] Both response valids follow prior requests outside reset.')
  goal_latency: assert (!seen || reset || {io_requestor_1_resp_valid,io_requestor_0_resp_valid} == accepted);
  // description('[FG-RECOVERY/FC-RECOVERY/CK-RESET] Active reset suppresses both response valids.')
  goal_reset: assert (!reset || !(io_requestor_0_resp_valid || io_requestor_1_resp_valid));
  // description('[FG-CORE/FC-PMP/CK-PMP] Both PMP ports mirror response valid and physical address.')
  goal_mirror: assert ({io_pmp_0_valid,io_pmp_1_valid,io_pmp_0_bits_addr,io_pmp_1_bits_addr} == {io_requestor_0_resp_valid,io_requestor_1_resp_valid,io_requestor_0_resp_bits_paddr_0,io_requestor_1_resp_bits_paddr_0});
  // description('[FG-CORE/FC-PMP/CK-PMP] Valid PMP commands match the previous input transactions.')
  goal_commands: assert (!seen || (!io_pmp_0_valid || io_pmp_0_bits_cmd == commands[2:0]) && (!io_pmp_1_valid || io_pmp_1_bits_cmd == commands[5:3]));
  // description('[FG-CORE/FC-PERF/CK-PERF] Both event samples are zero extended from two bits.')
  goal_width: assert (io_perf_0_value < 4 && io_perf_1_value < 4);
end
endmodule
