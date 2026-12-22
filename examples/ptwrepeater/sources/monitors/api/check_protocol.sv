module Protocol(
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
wire [267:0] rsp={io_ptw_resp_bits_s2xlate,io_ptw_resp_bits_s1_entry_tag,io_ptw_resp_bits_s1_entry_asid,io_ptw_resp_bits_s1_entry_vmid,io_ptw_resp_bits_s1_entry_n,io_ptw_resp_bits_s1_entry_pbmt,io_ptw_resp_bits_s1_entry_perm_d,io_ptw_resp_bits_s1_entry_perm_a,io_ptw_resp_bits_s1_entry_perm_g,io_ptw_resp_bits_s1_entry_perm_u,io_ptw_resp_bits_s1_entry_perm_x,io_ptw_resp_bits_s1_entry_perm_w,io_ptw_resp_bits_s1_entry_perm_r,io_ptw_resp_bits_s1_entry_level,io_ptw_resp_bits_s1_entry_v,io_ptw_resp_bits_s1_entry_ppn,io_ptw_resp_bits_s1_addr_low,io_ptw_resp_bits_s1_ppn_low_0,io_ptw_resp_bits_s1_ppn_low_1,io_ptw_resp_bits_s1_ppn_low_2,io_ptw_resp_bits_s1_ppn_low_3,io_ptw_resp_bits_s1_ppn_low_4,io_ptw_resp_bits_s1_ppn_low_5,io_ptw_resp_bits_s1_ppn_low_6,io_ptw_resp_bits_s1_ppn_low_7,io_ptw_resp_bits_s1_valididx_0,io_ptw_resp_bits_s1_valididx_1,io_ptw_resp_bits_s1_valididx_2,io_ptw_resp_bits_s1_valididx_3,io_ptw_resp_bits_s1_valididx_4,io_ptw_resp_bits_s1_valididx_5,io_ptw_resp_bits_s1_valididx_6,io_ptw_resp_bits_s1_valididx_7,io_ptw_resp_bits_s1_pteidx_0,io_ptw_resp_bits_s1_pteidx_1,io_ptw_resp_bits_s1_pteidx_2,io_ptw_resp_bits_s1_pteidx_3,io_ptw_resp_bits_s1_pteidx_4,io_ptw_resp_bits_s1_pteidx_5,io_ptw_resp_bits_s1_pteidx_6,io_ptw_resp_bits_s1_pteidx_7,io_ptw_resp_bits_s1_pf,io_ptw_resp_bits_s1_af,io_ptw_resp_bits_s2_entry_tag,io_ptw_resp_bits_s2_entry_vmid,io_ptw_resp_bits_s2_entry_n,io_ptw_resp_bits_s2_entry_pbmt,io_ptw_resp_bits_s2_entry_ppn,io_ptw_resp_bits_s2_entry_perm_d,io_ptw_resp_bits_s2_entry_perm_a,io_ptw_resp_bits_s2_entry_perm_x,io_ptw_resp_bits_s2_entry_perm_w,io_ptw_resp_bits_s2_entry_perm_r,io_ptw_resp_bits_s2_entry_level,io_ptw_resp_bits_s2_gpf,io_ptw_resp_bits_s2_gaf};
wire [39:0] rq={io_tlb_req_0_bits_vpn,io_tlb_req_0_bits_s2xlate};
reg [39:0] oldq;reg [267:0] oldr; reg waitq=0,waitr=0;
reg s1=0,s2=0;reg [3:0] phase=0;
always @(posedge clock) begin
 s1<=|srcs; s2<=s1; oldq<=rq; oldr<=rsp;
 waitq<= !reset && !s2 && io_tlb_req_0_valid && !io_tlb_req_0_ready;
 waitr<= !reset && !s2 && io_ptw_resp_valid && !io_ptw_resp_ready;
 if(!reset && !s2) begin
 // description('[FG-API/FC-INPUT-CONTRACT/CK-API-REQ] Keep stalled request input until cancellation or acceptance.')
 env_req: assume (!waitq || (io_tlb_req_0_valid && oldq==rq));
 // description('[FG-API/FC-INPUT-CONTRACT/CK-API-REQ] Keep stalled response input until cancellation or acceptance.')
 env_resp: assume (!waitr || (io_ptw_resp_valid && oldr==rsp));
 end
 if(reset) phase<=1;
 else case(phase)
  1: if(io_tlb_req_0_valid&&io_tlb_req_0_ready)phase<=2;
  2: if(io_ptw_req_0_valid&&io_ptw_req_0_ready)phase<=3;
  3: if(s2)phase<=4;
  4: if(io_ptw_resp_valid&&io_ptw_resp_ready&&io_tlb_req_0_valid&&io_tlb_req_0_ready)phase<=5;
  5: phase<=6;
 endcase
 // description('[FG-RECOVERY/FC-RECOVERY/CK-COVER-FLUSH] Response after clear concurrent with a new request.')
 goal_late: cover (phase==5 && io_tlb_resp_valid && io_ptw_req_0_valid);
 // description('[FG-BOUNDARY/FC-BOUNDARY/CK-COVER-BOUNDARY] Both input guards active during dual stall.')
 goal_wait: cover (!reset && !s2 && waitq && waitr && io_ptw_req_0_valid && io_tlb_resp_valid);
end
endmodule
