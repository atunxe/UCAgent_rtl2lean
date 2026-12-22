module EntryCheck(
  input         clock,
  input         reset,
  input  [15:0] io_csr_satp_asid,
  input  [15:0] io_csr_vsatp_asid,
  input  [15:0] io_csr_hgatp_vmid,
  input         io_tlb_req_0_valid,
  input  [37:0] io_tlb_req_0_bits_vpn,
  input  [1:0]  io_tlb_req_0_bits_s2xlate,
  input         io_tlb_req_0_bits_getGpa,
  input         io_tlb_req_1_valid,
  input  [37:0] io_tlb_req_1_bits_vpn,
  input  [1:0]  io_tlb_req_1_bits_s2xlate,
  input         io_tlb_req_1_bits_getGpa,
  input         io_tlb_req_2_valid,
  input  [37:0] io_tlb_req_2_bits_vpn,
  input  [1:0]  io_tlb_req_2_bits_s2xlate,
  input         io_tlb_req_2_bits_getGpa,
  input         io_tlb_req_3_valid,
  input  [37:0] io_tlb_req_3_bits_vpn,
  input  [1:0]  io_tlb_req_3_bits_s2xlate,
  input         io_tlb_req_3_bits_getGpa,
  input         io_ptw_req_0_ready,
  output        io_ptw_req_0_valid,
  output [37:0] io_ptw_req_0_bits_vpn,
  output [1:0]  io_ptw_req_0_bits_s2xlate,
  input         io_ptw_resp_valid,
  input  [1:0]  io_ptw_resp_bits_s2xlate,
  input  [34:0] io_ptw_resp_bits_s1_entry_tag,
  input  [15:0] io_ptw_resp_bits_s1_entry_asid,
  input  [13:0] io_ptw_resp_bits_s1_entry_vmid,
  input         io_ptw_resp_bits_s1_entry_n,
  input         io_ptw_resp_bits_s1_entry_perm_g,
  input  [1:0]  io_ptw_resp_bits_s1_entry_level,
  input  [2:0]  io_ptw_resp_bits_s1_addr_low,
  input         io_ptw_resp_bits_s1_valididx_0,
  input         io_ptw_resp_bits_s1_valididx_1,
  input         io_ptw_resp_bits_s1_valididx_2,
  input         io_ptw_resp_bits_s1_valididx_3,
  input         io_ptw_resp_bits_s1_valididx_4,
  input         io_ptw_resp_bits_s1_valididx_5,
  input         io_ptw_resp_bits_s1_valididx_6,
  input         io_ptw_resp_bits_s1_valididx_7,
  input  [37:0] io_ptw_resp_bits_s2_entry_tag,
  input  [13:0] io_ptw_resp_bits_s2_entry_vmid,
  input         io_ptw_resp_bits_s2_entry_n,
  input  [1:0]  io_ptw_resp_bits_s2_entry_level,
  output [3:0]  io_hint_req_0_id,
  output        io_hint_req_0_full,
  output [3:0]  io_hint_req_1_id,
  output        io_hint_req_1_full,
  output [3:0]  io_hint_req_2_id,
  output        io_hint_req_2_full,
  output        io_hint_resp_valid,
  output [3:0]  io_hint_resp_bits_id,
  output        io_hint_resp_bits_replay_all,
  input         io_flush,
  output        io_refill,
  output        io_getGpa,
  input         io_fastResp_valid,
  input  [1:0]  io_fastResp_bits_s2xlate,
  input  [34:0] io_fastResp_bits_s1_entry_tag,
  input  [2:0]  io_fastResp_bits_s1_addr_low,
  input  [37:0] io_fastResp_bits_s2_entry_tag,
  output        io_fastHint_valid,
  output [3:0]  io_fastHint_bits_id
);
PTWFilterEntry dut(.*);

wire [3:0] valids = {io_tlb_req_3_valid,io_tlb_req_2_valid,io_tlb_req_1_valid,io_tlb_req_0_valid};
wire [39:0] payload = {io_ptw_req_0_bits_s2xlate,io_ptw_req_0_bits_vpn};
reg stalled=0, cleared=0, clean=0, suppress=0, fine=0, hadfast=0, past_valid=0;
reg [39:0] saved;
wire empty_out = !io_ptw_req_0_valid && !io_refill && !io_hint_resp_valid && !io_fastHint_valid;
wire fine_case = clean && !reset && !io_flush && valids==1 && io_tlb_req_0_bits_s2xlate==1 && io_tlb_req_0_bits_vpn==1 && io_ptw_resp_valid && io_ptw_resp_bits_s2xlate==1 && io_ptw_resp_bits_s1_entry_level==1 && io_ptw_resp_bits_s2_entry_level==0 && !io_ptw_resp_bits_s2_entry_n && io_ptw_resp_bits_s1_entry_tag==0 && io_ptw_resp_bits_s1_addr_low==0 && io_ptw_resp_bits_s1_entry_asid==io_csr_vsatp_asid && io_ptw_resp_bits_s1_entry_vmid==io_csr_hgatp_vmid;
always @(posedge clock) begin
  past_valid <= 1;
  stalled <= !reset && !io_flush && !io_ptw_resp_valid && io_ptw_req_0_valid && !io_ptw_req_0_ready;
  saved <= payload;
  cleared <= reset || io_flush;
  clean <= reset || io_flush || (clean && !valids);
  fine <= fine_case;
  suppress <= clean && !reset && !io_flush && valids==1 && io_tlb_req_0_bits_s2xlate==0 && io_tlb_req_0_bits_vpn==0 && io_ptw_resp_valid && io_ptw_resp_bits_s2xlate==0 && io_ptw_resp_bits_s1_entry_tag==0 && io_ptw_resp_bits_s1_valididx_0 && io_ptw_resp_bits_s1_entry_asid==io_csr_satp_asid;
  hadfast <= !reset && !io_flush && io_fastResp_valid;
end
// description('[FG-API/FC-INPUT-CONTRACT/CK-API-INPUT] response mode')
env_response_mode: assume property ((!io_ptw_resp_valid || io_ptw_resp_bits_s2xlate!=3) && (!io_fastResp_valid || io_fastResp_bits_s2xlate!=3));
// description('[FG-CORE/FC-ISSUE/CK-ISSUE] stall hold')
goal_stall_hold: assert property (reset || io_flush || !stalled || (io_ptw_req_0_valid && saved==payload));
// description('[FG-CORE/FC-BEHAVIOR/CK-REFILL] gpa needs hit')
goal_gpa_needs_hit: assert property (reset || !io_getGpa || io_refill);
// description('[FG-CORE/FC-BEHAVIOR/CK-ACCEPT] fine page accept')
goal_fine_page_accept: assert property (reset || !fine || (io_ptw_req_0_valid && payload=={2'd1,38'd1}));
// description('[FG-CORE/FC-BEHAVIOR/CK-HINT] fine page hint')
goal_fine_page_hint: assert property (!fine_case || (!io_hint_req_0_full && io_hint_req_0_id==3));
// description('[FG-RECOVERY/FC-RECOVERY/CK-FLUSH] no stale completion')
goal_no_stale_completion: assert property (!cleared || (empty_out && !io_getGpa));
// description('[FG-CORE/FC-BEHAVIOR/CK-FAST] fast requires previous')
goal_fast_requires_previous: assert property (!past_valid || !io_fastHint_valid || (hadfast && !io_flush));
// description('[FG-CORE/FC-BEHAVIOR/CK-SUPPRESS] covered zero')
goal_covered_zero: assert property (reset || !suppress || !io_ptw_req_0_valid);
// description('[FG-CORE/FC-BEHAVIOR/CK-COVER-BOUNDARY] bank full')
goal_bank_full: cover property (!reset && !io_flush && !io_ptw_resp_valid && io_hint_req_0_full && valids[0]);
// description('[FG-CORE/FC-BEHAVIOR/CK-COVER-BOUNDARY] four issue candidates')
goal_four_issue_candidates: cover property (!reset && !io_flush && clean && !io_ptw_resp_valid && valids==15 && io_tlb_req_0_bits_vpn==0 && io_tlb_req_1_bits_vpn==1 && io_tlb_req_2_bits_vpn==2 && io_tlb_req_3_bits_vpn==3 && io_hint_req_0_id==3 && io_hint_req_1_id==7 && io_hint_req_2_id==11);
// description('[FG-CORE/FC-BEHAVIOR/CK-COVER-BOUNDARY] multi')
goal_multi: cover property (!reset && !io_flush && io_refill && io_hint_resp_bits_replay_all && io_hint_resp_bits_id==15);
// description('[FG-CORE/FC-BEHAVIOR/CK-COVER-BOUNDARY] suppressed')
goal_suppressed: cover property (!reset && !io_flush && suppress && !io_ptw_req_0_valid);
endmodule
