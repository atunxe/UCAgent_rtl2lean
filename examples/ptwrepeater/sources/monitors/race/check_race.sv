module Race(
  input         clock,
  input         reset,
  input         io_sfence_valid,
  input         io_csr_satp_changed,
  input         io_csr_vsatp_changed,
  input         io_csr_hgatp_changed,
  input         io_csr_priv_virt_changed,
  output        io_tlb_req_0_ready,
  input         io_tlb_req_0_valid,
  input  [37:0] io_tlb_req_0_bits_vpn,
  input  [1:0]  io_tlb_req_0_bits_s2xlate,
  input         io_tlb_resp_ready,
  output        io_tlb_resp_valid,
  output [1:0]  io_tlb_resp_bits_s2xlate,
  output [34:0] io_tlb_resp_bits_s1_entry_tag,
  output [15:0] io_tlb_resp_bits_s1_entry_asid,
  output [13:0] io_tlb_resp_bits_s1_entry_vmid,
  output        io_tlb_resp_bits_s1_entry_n,
  output [1:0]  io_tlb_resp_bits_s1_entry_pbmt,
  output        io_tlb_resp_bits_s1_entry_perm_d,
  output        io_tlb_resp_bits_s1_entry_perm_a,
  output        io_tlb_resp_bits_s1_entry_perm_g,
  output        io_tlb_resp_bits_s1_entry_perm_u,
  output        io_tlb_resp_bits_s1_entry_perm_x,
  output        io_tlb_resp_bits_s1_entry_perm_w,
  output        io_tlb_resp_bits_s1_entry_perm_r,
  output [1:0]  io_tlb_resp_bits_s1_entry_level,
  output        io_tlb_resp_bits_s1_entry_v,
  output [40:0] io_tlb_resp_bits_s1_entry_ppn,
  output [2:0]  io_tlb_resp_bits_s1_addr_low,
  output [2:0]  io_tlb_resp_bits_s1_ppn_low_0,
  output [2:0]  io_tlb_resp_bits_s1_ppn_low_1,
  output [2:0]  io_tlb_resp_bits_s1_ppn_low_2,
  output [2:0]  io_tlb_resp_bits_s1_ppn_low_3,
  output [2:0]  io_tlb_resp_bits_s1_ppn_low_4,
  output [2:0]  io_tlb_resp_bits_s1_ppn_low_5,
  output [2:0]  io_tlb_resp_bits_s1_ppn_low_6,
  output [2:0]  io_tlb_resp_bits_s1_ppn_low_7,
  output        io_tlb_resp_bits_s1_valididx_0,
  output        io_tlb_resp_bits_s1_valididx_1,
  output        io_tlb_resp_bits_s1_valididx_2,
  output        io_tlb_resp_bits_s1_valididx_3,
  output        io_tlb_resp_bits_s1_valididx_4,
  output        io_tlb_resp_bits_s1_valididx_5,
  output        io_tlb_resp_bits_s1_valididx_6,
  output        io_tlb_resp_bits_s1_valididx_7,
  output        io_tlb_resp_bits_s1_pteidx_0,
  output        io_tlb_resp_bits_s1_pteidx_1,
  output        io_tlb_resp_bits_s1_pteidx_2,
  output        io_tlb_resp_bits_s1_pteidx_3,
  output        io_tlb_resp_bits_s1_pteidx_4,
  output        io_tlb_resp_bits_s1_pteidx_5,
  output        io_tlb_resp_bits_s1_pteidx_6,
  output        io_tlb_resp_bits_s1_pteidx_7,
  output        io_tlb_resp_bits_s1_pf,
  output        io_tlb_resp_bits_s1_af,
  output [37:0] io_tlb_resp_bits_s2_entry_tag,
  output [13:0] io_tlb_resp_bits_s2_entry_vmid,
  output        io_tlb_resp_bits_s2_entry_n,
  output [1:0]  io_tlb_resp_bits_s2_entry_pbmt,
  output [37:0] io_tlb_resp_bits_s2_entry_ppn,
  output        io_tlb_resp_bits_s2_entry_perm_d,
  output        io_tlb_resp_bits_s2_entry_perm_a,
  output        io_tlb_resp_bits_s2_entry_perm_x,
  output        io_tlb_resp_bits_s2_entry_perm_w,
  output        io_tlb_resp_bits_s2_entry_perm_r,
  output [1:0]  io_tlb_resp_bits_s2_entry_level,
  output        io_tlb_resp_bits_s2_gpf,
  output        io_tlb_resp_bits_s2_gaf,
  input         io_ptw_req_0_ready,
  output        io_ptw_req_0_valid,
  output [37:0] io_ptw_req_0_bits_vpn,
  output [1:0]  io_ptw_req_0_bits_s2xlate,
  output        io_ptw_resp_ready,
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
  input         io_ptw_resp_bits_s2_gaf
);
PTWRepeaterNB dut(.*);
wire [4:0] srcs={io_csr_priv_virt_changed,io_csr_hgatp_changed,io_csr_vsatp_changed,io_csr_satp_changed,io_sfence_valid};
wire q=io_ptw_req_0_valid, r=io_tlb_resp_valid;
wire a=io_tlb_req_0_valid && io_tlb_req_0_ready, b=io_ptw_resp_valid && io_ptw_resp_ready;
reg [4:0] f1=0,f2=0,f3=0; reg [1:0] occ=0;
reg aq=0,br=0,rel=0,dual=0,stall=0,firstq=0,post=0;
always @(posedge clock) begin
 f1<=srcs; f2<=f1; f3<=f2; occ<={r,q};
 aq<=a&&!reset; br<=b&&!reset; post<=reset; firstq<=post&&a&&!reset;
 stall<=q&&r&&!io_ptw_req_0_ready&&!io_tlb_resp_ready&&io_tlb_req_0_valid&&io_ptw_resp_valid;
 dual<=stall&&q&&r&&io_ptw_req_0_ready&&io_tlb_resp_ready;
 rel<=dual&&a&&b;
 // description('[FG-CORE/FC-REQ-FORWARD/CK-REQ-ACCEPT] goal_strict_req sampled at rising edge.')
 goal_strict_req: assert (reset || !aq || q);
 // description('[FG-CORE/FC-RESP-FORWARD/CK-RESP-ACCEPT] goal_strict_resp sampled at rising edge.')
 goal_strict_resp: assert (reset || !br || r);
 // description('[FG-RECOVERY/FC-RECOVERY/CK-RESET] goal_first sampled at rising edge.')
 goal_first: assert (reset || !firstq || q);
 // description('[FG-BOUNDARY/FC-BOUNDARY/CK-COVER-BOUNDARY] goal_release sampled at rising edge.')
 goal_release: cover (firstq&&q);
 // description('[FG-BOUNDARY/FC-BOUNDARY/CK-COVER-BOUNDARY] goal_dual sampled at rising edge.')
 goal_dual: cover (rel&&r&&q);
 // description('[FG-BOUNDARY/FC-BOUNDARY/CK-COVER-BOUNDARY] goal_cross sampled at rising edge.')
 goal_cross: cover (r&&io_tlb_resp_ready&&a);
 // description('[FG-RECOVERY/FC-RECOVERY/CK-COVER-FLUSH] goal_flush_1_0 sampled at rising edge.')
 goal_flush_1_0: cover (!reset && f3==1 && occ==0 && !q && !r && io_tlb_req_0_ready && io_ptw_resp_ready);
 // description('[FG-RECOVERY/FC-RECOVERY/CK-COVER-FLUSH] goal_flush_1_1 sampled at rising edge.')
 goal_flush_1_1: cover (!reset && f3==1 && occ==1 && !q && !r && io_tlb_req_0_ready && io_ptw_resp_ready);
 // description('[FG-RECOVERY/FC-RECOVERY/CK-COVER-FLUSH] goal_flush_1_2 sampled at rising edge.')
 goal_flush_1_2: cover (!reset && f3==1 && occ==2 && !q && !r && io_tlb_req_0_ready && io_ptw_resp_ready);
 // description('[FG-RECOVERY/FC-RECOVERY/CK-COVER-FLUSH] goal_flush_1_3 sampled at rising edge.')
 goal_flush_1_3: cover (!reset && f3==1 && occ==3 && !q && !r && io_tlb_req_0_ready && io_ptw_resp_ready);
 // description('[FG-RECOVERY/FC-RECOVERY/CK-COVER-FLUSH] goal_flush_2_0 sampled at rising edge.')
 goal_flush_2_0: cover (!reset && f3==2 && occ==0 && !q && !r && io_tlb_req_0_ready && io_ptw_resp_ready);
 // description('[FG-RECOVERY/FC-RECOVERY/CK-COVER-FLUSH] goal_flush_2_1 sampled at rising edge.')
 goal_flush_2_1: cover (!reset && f3==2 && occ==1 && !q && !r && io_tlb_req_0_ready && io_ptw_resp_ready);
 // description('[FG-RECOVERY/FC-RECOVERY/CK-COVER-FLUSH] goal_flush_2_2 sampled at rising edge.')
 goal_flush_2_2: cover (!reset && f3==2 && occ==2 && !q && !r && io_tlb_req_0_ready && io_ptw_resp_ready);
 // description('[FG-RECOVERY/FC-RECOVERY/CK-COVER-FLUSH] goal_flush_2_3 sampled at rising edge.')
 goal_flush_2_3: cover (!reset && f3==2 && occ==3 && !q && !r && io_tlb_req_0_ready && io_ptw_resp_ready);
 // description('[FG-RECOVERY/FC-RECOVERY/CK-COVER-FLUSH] goal_flush_4_0 sampled at rising edge.')
 goal_flush_4_0: cover (!reset && f3==4 && occ==0 && !q && !r && io_tlb_req_0_ready && io_ptw_resp_ready);
 // description('[FG-RECOVERY/FC-RECOVERY/CK-COVER-FLUSH] goal_flush_4_1 sampled at rising edge.')
 goal_flush_4_1: cover (!reset && f3==4 && occ==1 && !q && !r && io_tlb_req_0_ready && io_ptw_resp_ready);
 // description('[FG-RECOVERY/FC-RECOVERY/CK-COVER-FLUSH] goal_flush_4_2 sampled at rising edge.')
 goal_flush_4_2: cover (!reset && f3==4 && occ==2 && !q && !r && io_tlb_req_0_ready && io_ptw_resp_ready);
 // description('[FG-RECOVERY/FC-RECOVERY/CK-COVER-FLUSH] goal_flush_4_3 sampled at rising edge.')
 goal_flush_4_3: cover (!reset && f3==4 && occ==3 && !q && !r && io_tlb_req_0_ready && io_ptw_resp_ready);
 // description('[FG-RECOVERY/FC-RECOVERY/CK-COVER-FLUSH] goal_flush_8_0 sampled at rising edge.')
 goal_flush_8_0: cover (!reset && f3==8 && occ==0 && !q && !r && io_tlb_req_0_ready && io_ptw_resp_ready);
 // description('[FG-RECOVERY/FC-RECOVERY/CK-COVER-FLUSH] goal_flush_8_1 sampled at rising edge.')
 goal_flush_8_1: cover (!reset && f3==8 && occ==1 && !q && !r && io_tlb_req_0_ready && io_ptw_resp_ready);
 // description('[FG-RECOVERY/FC-RECOVERY/CK-COVER-FLUSH] goal_flush_8_2 sampled at rising edge.')
 goal_flush_8_2: cover (!reset && f3==8 && occ==2 && !q && !r && io_tlb_req_0_ready && io_ptw_resp_ready);
 // description('[FG-RECOVERY/FC-RECOVERY/CK-COVER-FLUSH] goal_flush_8_3 sampled at rising edge.')
 goal_flush_8_3: cover (!reset && f3==8 && occ==3 && !q && !r && io_tlb_req_0_ready && io_ptw_resp_ready);
 // description('[FG-RECOVERY/FC-RECOVERY/CK-COVER-FLUSH] goal_flush_16_0 sampled at rising edge.')
 goal_flush_16_0: cover (!reset && f3==16 && occ==0 && !q && !r && io_tlb_req_0_ready && io_ptw_resp_ready);
 // description('[FG-RECOVERY/FC-RECOVERY/CK-COVER-FLUSH] goal_flush_16_1 sampled at rising edge.')
 goal_flush_16_1: cover (!reset && f3==16 && occ==1 && !q && !r && io_tlb_req_0_ready && io_ptw_resp_ready);
 // description('[FG-RECOVERY/FC-RECOVERY/CK-COVER-FLUSH] goal_flush_16_2 sampled at rising edge.')
 goal_flush_16_2: cover (!reset && f3==16 && occ==2 && !q && !r && io_tlb_req_0_ready && io_ptw_resp_ready);
 // description('[FG-RECOVERY/FC-RECOVERY/CK-COVER-FLUSH] goal_flush_16_3 sampled at rising edge.')
 goal_flush_16_3: cover (!reset && f3==16 && occ==3 && !q && !r && io_tlb_req_0_ready && io_ptw_resp_ready);
 // description('[FG-RECOVERY/FC-RECOVERY/CK-COVER-FLUSH] goal_flush_31_0 sampled at rising edge.')
 goal_flush_31_0: cover (!reset && f3==31 && occ==0 && !q && !r && io_tlb_req_0_ready && io_ptw_resp_ready);
 // description('[FG-RECOVERY/FC-RECOVERY/CK-COVER-FLUSH] goal_flush_31_1 sampled at rising edge.')
 goal_flush_31_1: cover (!reset && f3==31 && occ==1 && !q && !r && io_tlb_req_0_ready && io_ptw_resp_ready);
 // description('[FG-RECOVERY/FC-RECOVERY/CK-COVER-FLUSH] goal_flush_31_2 sampled at rising edge.')
 goal_flush_31_2: cover (!reset && f3==31 && occ==2 && !q && !r && io_tlb_req_0_ready && io_ptw_resp_ready);
 // description('[FG-RECOVERY/FC-RECOVERY/CK-COVER-FLUSH] goal_flush_31_3 sampled at rising edge.')
 goal_flush_31_3: cover (!reset && f3==31 && occ==3 && !q && !r && io_tlb_req_0_ready && io_ptw_resp_ready);
end
endmodule
