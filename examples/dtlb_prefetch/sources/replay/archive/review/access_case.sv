module access_case;
bit [2:0] io_in_info_cmd;
bit  io_in_info_hlvx;
bit [1:0] io_in_info_mode;
bit  io_in_info_sum;
bit  io_in_info_s1Mxr;
bit  io_in_info_s2Mxr;
bit  io_in_info_ifetch;
bit  io_in_info_translateEnable;
bit [1:0] io_in_info_s2xlate;
bit  io_in_info_isHyper;
bit  io_in_perm_pf;
bit  io_in_perm_af;
bit  io_in_perm_v;
bit  io_in_perm_d;
bit  io_in_perm_a;
bit  io_in_perm_u;
bit  io_in_perm_x;
bit  io_in_perm_w;
bit  io_in_perm_r;
bit  io_in_gPerm_pf;
bit  io_in_gPerm_af;
bit  io_in_gPerm_d;
bit  io_in_gPerm_a;
bit  io_in_gPerm_x;
bit  io_in_gPerm_w;
bit  io_in_gPerm_r;
bit [1:0] io_in_pbmt;
bit [1:0] io_in_gPbmt;
wire  io_out_excp_isHyper;
wire  io_out_excp_gpf_ld;
wire  io_out_excp_gpf_st;
wire  io_out_excp_gpf_instr;
wire  io_out_excp_pf_ld;
wire  io_out_excp_pf_st;
wire  io_out_excp_pf_instr;
wire  io_out_excp_af_ld;
wire  io_out_excp_af_st;
wire  io_out_excp_af_instr;
wire  io_out_isForVSnonLeafPTE;
wire [1:0] io_out_pbmt;
TlbAccessCheck dut(.*);
initial begin
 io_in_info_mode=1;io_in_info_translateEnable=1;io_in_info_s2xlate=3;
 io_in_perm_v=1;io_in_perm_a=1;io_in_perm_r=1;io_in_gPerm_a=1;io_in_gPerm_r=1;
 for(int a=0;a<3;a++) for(int b=0;b<3;b++) begin
  io_in_pbmt=a[1:0];io_in_gPbmt=b[1:0];#2;
  $display("PBMT S1=%d S2=%d result=%d faults=%b%b%b",io_in_pbmt,io_in_gPbmt,io_out_pbmt,io_out_excp_af_ld,io_out_excp_pf_ld,io_out_excp_gpf_ld);
  if(io_out_pbmt!=(a!=0?a[1:0]:b[1:0]) || io_out_excp_af_ld || io_out_excp_pf_ld || io_out_excp_gpf_ld) $fatal;
 end
 $finish;
end
endmodule
