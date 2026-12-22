module PortCheck(
input         clock,
input         reset,
input         io_sfence_valid,
input         io_sfence_bits_rs1,
input         io_sfence_bits_rs2,
input  [49:0] io_sfence_bits_addr,
input  [15:0] io_sfence_bits_id,
input         io_sfence_bits_hv,
input         io_sfence_bits_hg,
input  [3:0]  io_csr_satp_mode,
input  [15:0] io_csr_satp_asid,
input         io_csr_satp_changed,
input  [3:0]  io_csr_vsatp_mode,
input  [15:0] io_csr_vsatp_asid,
input         io_csr_vsatp_changed,
input  [3:0]  io_csr_hgatp_mode,
input  [15:0] io_csr_hgatp_vmid,
input         io_csr_hgatp_changed,
input         io_csr_mbmc_BME,
input         io_csr_mbmc_CMODE,
input         io_csr_priv_mxr,
input         io_csr_priv_sum,
input         io_csr_priv_vmxr,
input         io_csr_priv_vsum,
input         io_csr_priv_virt,
input         io_csr_priv_virt_changed,
input         io_csr_priv_fenceVirt,
input         io_csr_priv_spvp,
input  [1:0]  io_csr_priv_imode,
input  [1:0]  io_csr_priv_dmode,
input  [1:0]  io_csr_pmm_mseccfg,
input  [1:0]  io_csr_pmm_menvcfg,
input  [1:0]  io_csr_pmm_henvcfg,
input  [1:0]  io_csr_pmm_hstatus,
input  [1:0]  io_csr_pmm_senvcfg,
input         io_requestor_0_req_valid,
input  [49:0] io_requestor_0_req_bits_vaddr,
input         io_requestor_0_req_bits_isPrefetch,
input         io_requestor_1_req_valid,
input  [49:0] io_requestor_1_req_bits_vaddr,
input         io_requestor_1_req_bits_isPrefetch,
input         io_requestor_2_req_valid,
input  [49:0] io_requestor_2_req_bits_vaddr,
input         io_requestor_2_req_bits_isPrefetch,
input         io_redirect_valid,
input         io_redirect_bits_level,
input         io_redirect_bits_robIdx_flag,
input  [7:0]  io_redirect_bits_robIdx_value,
input         io_redirect_bits_robIdx_isFormer,
input         io_ptw_resp_valid,
input  [1:0]  io_ptw_resp_bits_s2xlate,
input  [34:0] io_ptw_resp_bits_s1_entry_tag,
input  [15:0] io_ptw_resp_bits_s1_entry_asid,
input  [13:0] io_ptw_resp_bits_s1_entry_vmid,
input         io_ptw_resp_bits_s1_entry_n,
input  [1:0]  io_ptw_resp_bits_s1_entry_pbmt,
input         io_ptw_resp_bits_s1_entry_perm_d,
input         io_ptw_resp_bits_s1_entry_perm_a,
input         io_ptw_resp_bits_s1_entry_perm_g,
input         io_ptw_resp_bits_s1_entry_perm_u,
input         io_ptw_resp_bits_s1_entry_perm_x,
input         io_ptw_resp_bits_s1_entry_perm_w,
input         io_ptw_resp_bits_s1_entry_perm_r,
input  [1:0]  io_ptw_resp_bits_s1_entry_level,
input         io_ptw_resp_bits_s1_entry_v,
input  [40:0] io_ptw_resp_bits_s1_entry_ppn,
input  [2:0]  io_ptw_resp_bits_s1_addr_low,
input  [2:0]  io_ptw_resp_bits_s1_ppn_low_0,
input  [2:0]  io_ptw_resp_bits_s1_ppn_low_1,
input  [2:0]  io_ptw_resp_bits_s1_ppn_low_2,
input  [2:0]  io_ptw_resp_bits_s1_ppn_low_3,
input  [2:0]  io_ptw_resp_bits_s1_ppn_low_4,
input  [2:0]  io_ptw_resp_bits_s1_ppn_low_5,
input  [2:0]  io_ptw_resp_bits_s1_ppn_low_6,
input  [2:0]  io_ptw_resp_bits_s1_ppn_low_7,
input         io_ptw_resp_bits_s1_valididx_0,
input         io_ptw_resp_bits_s1_valididx_1,
input         io_ptw_resp_bits_s1_valididx_2,
input         io_ptw_resp_bits_s1_valididx_3,
input         io_ptw_resp_bits_s1_valididx_4,
input         io_ptw_resp_bits_s1_valididx_5,
input         io_ptw_resp_bits_s1_valididx_6,
input         io_ptw_resp_bits_s1_valididx_7,
input         io_ptw_resp_bits_s1_pteidx_0,
input         io_ptw_resp_bits_s1_pteidx_1,
input         io_ptw_resp_bits_s1_pteidx_2,
input         io_ptw_resp_bits_s1_pteidx_3,
input         io_ptw_resp_bits_s1_pteidx_4,
input         io_ptw_resp_bits_s1_pteidx_5,
input         io_ptw_resp_bits_s1_pteidx_6,
input         io_ptw_resp_bits_s1_pteidx_7,
input         io_ptw_resp_bits_s1_pf,
input         io_ptw_resp_bits_s1_af,
input  [37:0] io_ptw_resp_bits_s2_entry_tag,
input  [13:0] io_ptw_resp_bits_s2_entry_vmid,
input         io_ptw_resp_bits_s2_entry_n,
input  [1:0]  io_ptw_resp_bits_s2_entry_pbmt,
input  [37:0] io_ptw_resp_bits_s2_entry_ppn,
input         io_ptw_resp_bits_s2_entry_perm_d,
input         io_ptw_resp_bits_s2_entry_perm_a,
input         io_ptw_resp_bits_s2_entry_perm_x,
input         io_ptw_resp_bits_s2_entry_perm_w,
input         io_ptw_resp_bits_s2_entry_perm_r,
input  [1:0]  io_ptw_resp_bits_s2_entry_level,
input         io_ptw_resp_bits_s2_gpf,
input         io_ptw_resp_bits_s2_gaf,
input         io_ptw_resp_bits_getGpa,
input         io_robPendingPtr_flag,
input  [7:0]  io_robPendingPtr_value,
input         io_robPendingPtr_isFormer
);
wire        io_requestor_0_resp_valid;
wire [47:0] io_requestor_0_resp_bits_paddr_0;
wire [1:0]  io_requestor_0_resp_bits_pbmt_0;
wire        io_requestor_0_resp_bits_miss;
wire        io_requestor_0_resp_bits_excp_0_gpf_ld;
wire        io_requestor_0_resp_bits_excp_0_pf_ld;
wire        io_requestor_0_resp_bits_excp_0_af_ld;
wire        io_requestor_1_resp_valid;
wire [47:0] io_requestor_1_resp_bits_paddr_0;
wire [1:0]  io_requestor_1_resp_bits_pbmt_0;
wire        io_requestor_1_resp_bits_miss;
wire        io_requestor_1_resp_bits_excp_0_gpf_ld;
wire        io_requestor_1_resp_bits_excp_0_pf_ld;
wire        io_requestor_1_resp_bits_excp_0_af_ld;
wire        io_requestor_2_resp_valid;
wire [47:0] io_requestor_2_resp_bits_paddr_0;
wire [1:0]  io_requestor_2_resp_bits_pbmt_0;
wire        io_requestor_2_resp_bits_miss;
wire        io_requestor_2_resp_bits_excp_0_gpf_ld;
wire        io_requestor_2_resp_bits_excp_0_pf_ld;
wire        io_requestor_2_resp_bits_excp_0_af_ld;
wire        io_ptw_req_0_valid;
wire [37:0] io_ptw_req_0_bits_vpn;
wire [1:0]  io_ptw_req_0_bits_s2xlate;
wire        io_ptw_req_0_bits_getGpa;
wire        io_ptw_req_1_valid;
wire [37:0] io_ptw_req_1_bits_vpn;
wire [1:0]  io_ptw_req_1_bits_s2xlate;
wire        io_ptw_req_1_bits_getGpa;
wire        io_ptw_req_2_valid;
wire [37:0] io_ptw_req_2_bits_vpn;
wire [1:0]  io_ptw_req_2_bits_s2xlate;
wire        io_ptw_req_2_bits_getGpa;
wire        io_pmp_0_valid;
wire [47:0] io_pmp_0_bits_addr;
wire        io_pmp_1_valid;
wire [47:0] io_pmp_1_bits_addr;
wire        io_pmp_2_valid;
wire [47:0] io_pmp_2_bits_addr;
wire [1:0]  io_pmpMode_0;
wire [1:0]  io_pmpMode_1;
wire [1:0]  io_pmpMode_2;
TLB_3 dut(.*);
reg past=0, warm=0, was_reset;
reg [1:0] m1,m2;
reg [2:0] req;
always @(posedge clock) begin
  past<=1; warm<=past; was_reset<=reset;
  m1<=io_csr_priv_dmode; m2<=m1;
  req<={io_requestor_2_req_valid,io_requestor_1_req_valid,io_requestor_0_req_valid};
end
wire [2:0] resp={io_requestor_2_resp_valid,io_requestor_1_resp_valid,io_requestor_0_resp_valid};

always @(posedge clock) begin
  // description('[FG-CORE/FC-RESP-CONTRACT/CK-RESP-VALID] Each lane returns exactly the preceding sampled request outside reset.')
  goal_latency: assert (!past || reset || was_reset || resp==req);
  // description('[FG-CORE/FC-RESET/CK-RESET] Reset clears all response valid bits including the first released sample.')
  goal_clear: assert (!(reset || (past && was_reset)) || resp==0);
  // description('[FG-CORE/FC-PMP/CK-PMP] PMP tracks all response addresses and valids and the two-edge delayed mode.')
  goal_mirror: assert (!warm || ((io_pmp_0_valid==resp[0] && io_pmp_0_bits_addr==io_requestor_0_resp_bits_paddr_0 && io_pmpMode_0==m2) && (io_pmp_1_valid==resp[1] && io_pmp_1_bits_addr==io_requestor_1_resp_bits_paddr_0 && io_pmpMode_1==m2) && (io_pmp_2_valid==resp[2] && io_pmp_2_bits_addr==io_requestor_2_resp_bits_paddr_0 && io_pmpMode_2==m2)));
end
endmodule
