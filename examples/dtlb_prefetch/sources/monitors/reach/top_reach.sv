module Reach(input clock,input [2:0] choice,input reset);
reg [2:0] t=0,cfg=0;
always @(posedge clock) begin
 if (t==0) cfg<=choice;
 if (t<7) t<=t+1;
end
wire resp,miss,walk;
wire [1:0] stage;
wire [47:0] pa;
wire [37:0] vpn;
TLB_3 dut(.io_requestor_0_resp_valid(resp),.io_requestor_0_resp_bits_miss(miss),.io_requestor_0_resp_bits_paddr_0(pa),.io_ptw_req_0_valid(walk),.io_ptw_req_0_bits_s2xlate(stage),.io_ptw_req_0_bits_vpn(vpn),
.clock(clock),
.reset(reset),
.io_sfence_valid('0),
.io_sfence_bits_rs1('0),
.io_sfence_bits_rs2('0),
.io_sfence_bits_addr('0),
.io_sfence_bits_id('0),
.io_sfence_bits_hv('0),
.io_sfence_bits_hg('0),
.io_csr_satp_mode(cfg==1 ? 8:0),
.io_csr_satp_asid('0),
.io_csr_satp_changed('0),
.io_csr_vsatp_mode(cfg==2 || cfg==4 ? 8:0),
.io_csr_vsatp_asid('0),
.io_csr_vsatp_changed('0),
.io_csr_hgatp_mode(cfg==3 || cfg==4 ? 8:0),
.io_csr_hgatp_vmid('0),
.io_csr_hgatp_changed('0),
.io_csr_mbmc_BME('0),
.io_csr_mbmc_CMODE('0),
.io_csr_priv_mxr('0),
.io_csr_priv_sum('0),
.io_csr_priv_vmxr('0),
.io_csr_priv_vsum('0),
.io_csr_priv_virt(cfg>=2),
.io_csr_priv_virt_changed('0),
.io_csr_priv_fenceVirt('0),
.io_csr_priv_spvp('0),
.io_csr_priv_imode('0),
.io_csr_priv_dmode(2'd1),
.io_csr_pmm_mseccfg('0),
.io_csr_pmm_menvcfg('0),
.io_csr_pmm_henvcfg('0),
.io_csr_pmm_hstatus('0),
.io_csr_pmm_senvcfg('0),
.io_requestor_0_req_valid(t==4),
.io_requestor_0_req_bits_vaddr(50'h12345),
.io_requestor_0_req_bits_isPrefetch(1'b1),
.io_requestor_1_req_valid('0),
.io_requestor_1_req_bits_vaddr('0),
.io_requestor_1_req_bits_isPrefetch('0),
.io_requestor_2_req_valid('0),
.io_requestor_2_req_bits_vaddr('0),
.io_requestor_2_req_bits_isPrefetch('0),
.io_redirect_valid('0),
.io_redirect_bits_level('0),
.io_redirect_bits_robIdx_flag('0),
.io_redirect_bits_robIdx_value('0),
.io_redirect_bits_robIdx_isFormer('0),
.io_ptw_resp_valid('0),
.io_ptw_resp_bits_s2xlate('0),
.io_ptw_resp_bits_s1_entry_tag('0),
.io_ptw_resp_bits_s1_entry_asid('0),
.io_ptw_resp_bits_s1_entry_vmid('0),
.io_ptw_resp_bits_s1_entry_n('0),
.io_ptw_resp_bits_s1_entry_pbmt('0),
.io_ptw_resp_bits_s1_entry_perm_d('0),
.io_ptw_resp_bits_s1_entry_perm_a('0),
.io_ptw_resp_bits_s1_entry_perm_g('0),
.io_ptw_resp_bits_s1_entry_perm_u('0),
.io_ptw_resp_bits_s1_entry_perm_x('0),
.io_ptw_resp_bits_s1_entry_perm_w('0),
.io_ptw_resp_bits_s1_entry_perm_r('0),
.io_ptw_resp_bits_s1_entry_level('0),
.io_ptw_resp_bits_s1_entry_v('0),
.io_ptw_resp_bits_s1_entry_ppn('0),
.io_ptw_resp_bits_s1_addr_low('0),
.io_ptw_resp_bits_s1_ppn_low_0('0),
.io_ptw_resp_bits_s1_ppn_low_1('0),
.io_ptw_resp_bits_s1_ppn_low_2('0),
.io_ptw_resp_bits_s1_ppn_low_3('0),
.io_ptw_resp_bits_s1_ppn_low_4('0),
.io_ptw_resp_bits_s1_ppn_low_5('0),
.io_ptw_resp_bits_s1_ppn_low_6('0),
.io_ptw_resp_bits_s1_ppn_low_7('0),
.io_ptw_resp_bits_s1_valididx_0('0),
.io_ptw_resp_bits_s1_valididx_1('0),
.io_ptw_resp_bits_s1_valididx_2('0),
.io_ptw_resp_bits_s1_valididx_3('0),
.io_ptw_resp_bits_s1_valididx_4('0),
.io_ptw_resp_bits_s1_valididx_5('0),
.io_ptw_resp_bits_s1_valididx_6('0),
.io_ptw_resp_bits_s1_valididx_7('0),
.io_ptw_resp_bits_s1_pteidx_0('0),
.io_ptw_resp_bits_s1_pteidx_1('0),
.io_ptw_resp_bits_s1_pteidx_2('0),
.io_ptw_resp_bits_s1_pteidx_3('0),
.io_ptw_resp_bits_s1_pteidx_4('0),
.io_ptw_resp_bits_s1_pteidx_5('0),
.io_ptw_resp_bits_s1_pteidx_6('0),
.io_ptw_resp_bits_s1_pteidx_7('0),
.io_ptw_resp_bits_s1_pf('0),
.io_ptw_resp_bits_s1_af('0),
.io_ptw_resp_bits_s2_entry_tag('0),
.io_ptw_resp_bits_s2_entry_vmid('0),
.io_ptw_resp_bits_s2_entry_n('0),
.io_ptw_resp_bits_s2_entry_pbmt('0),
.io_ptw_resp_bits_s2_entry_ppn('0),
.io_ptw_resp_bits_s2_entry_perm_d('0),
.io_ptw_resp_bits_s2_entry_perm_a('0),
.io_ptw_resp_bits_s2_entry_perm_x('0),
.io_ptw_resp_bits_s2_entry_perm_w('0),
.io_ptw_resp_bits_s2_entry_perm_r('0),
.io_ptw_resp_bits_s2_entry_level('0),
.io_ptw_resp_bits_s2_gpf('0),
.io_ptw_resp_bits_s2_gaf('0),
.io_ptw_resp_bits_getGpa('0),
.io_robPendingPtr_flag('0),
.io_robPendingPtr_value('0),
.io_robPendingPtr_isFormer('0));

always @(posedge clock) begin
  // description('[FG-CORE/FC-PTW/CK-COVER-WAIT] Cold translated miss launches VPN 0x12 without a matching return.')
  goal_wait_req: cover (t==5 && resp && miss && walk && vpn==18 && cfg==1);
  // description('[FG-CORE/FC-CONFIG/CK-COVER-CONFIG] Valid response for configuration 0 (bare or stage index plus one).')
  goal_config0: cover (t==5 && resp && cfg==0 && !miss && !walk && pa==48'h12345);
  // description('[FG-CORE/FC-CONFIG/CK-COVER-CONFIG] Valid response for configuration 1 (bare or stage index plus one).')
  goal_config1: cover (t==5 && resp && cfg==1 && walk && miss && stage==0);
  // description('[FG-CORE/FC-CONFIG/CK-COVER-CONFIG] Valid response for configuration 2 (bare or stage index plus one).')
  goal_config2: cover (t==5 && resp && cfg==2 && walk && miss && stage==1);
  // description('[FG-CORE/FC-CONFIG/CK-COVER-CONFIG] Valid response for configuration 3 (bare or stage index plus one).')
  goal_config3: cover (t==5 && resp && cfg==3 && walk && miss && stage==2);
  // description('[FG-CORE/FC-CONFIG/CK-COVER-CONFIG] Valid response for configuration 4 (bare or stage index plus one).')
  goal_config4: cover (t==5 && resp && cfg==4 && walk && miss && stage==3);
end
endmodule
