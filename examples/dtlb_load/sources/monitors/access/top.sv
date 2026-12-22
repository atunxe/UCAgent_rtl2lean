module top_access(
input [2:0] io_in_info_cmd,
input  io_in_info_hlvx,
input [1:0] io_in_info_mode,
input  io_in_info_sum,
input  io_in_info_s1Mxr,
input  io_in_info_s2Mxr,
input  io_in_info_ifetch,
input  io_in_info_translateEnable,
input [1:0] io_in_info_s2xlate,
input  io_in_info_isHyper,
input  io_in_perm_pf,
input  io_in_perm_af,
input  io_in_perm_v,
input  io_in_perm_d,
input  io_in_perm_a,
input  io_in_perm_u,
input  io_in_perm_x,
input  io_in_perm_w,
input  io_in_perm_r,
input  io_in_gPerm_pf,
input  io_in_gPerm_af,
input  io_in_gPerm_d,
input  io_in_gPerm_a,
input  io_in_gPerm_x,
input  io_in_gPerm_w,
input  io_in_gPerm_r,
input [1:0] io_in_pbmt,
input [1:0] io_in_gPbmt);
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
wire pf = io_out_excp_pf_ld | io_out_excp_pf_st | io_out_excp_pf_instr;
wire gpf = io_out_excp_gpf_ld | io_out_excp_gpf_st | io_out_excp_gpf_instr;
wire af = io_out_excp_af_ld | io_out_excp_af_st | io_out_excp_af_instr;
always @* begin
  // description('[FG-LOAD/FC-PERM/CK-EXCP] At most one fault class is reported across all command types.')
  goal_exclusive: assert (!(af && (pf || gpf)) && !(pf && gpf));
  // description('[FG-LOAD/FC-PERM/CK-EXCP] Disabled translation suppresses all permission faults.')
  goal_bare: assert (io_in_info_translateEnable || !(af || pf || gpf));
end

endmodule
