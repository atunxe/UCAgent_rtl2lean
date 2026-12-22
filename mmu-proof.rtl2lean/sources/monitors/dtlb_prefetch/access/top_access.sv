module AccessCheck(input clock,
input  [1:0] io_in_info_mode,
input        io_in_info_sum,
input        io_in_info_s1Mxr,
input        io_in_info_s2Mxr,
input        io_in_info_translateEnable,
input  [1:0] io_in_info_s2xlate,
input        io_in_perm_pf,
input        io_in_perm_af,
input        io_in_perm_v,
input        io_in_perm_d,
input        io_in_perm_a,
input        io_in_perm_u,
input        io_in_perm_x,
input        io_in_perm_w,
input        io_in_perm_r,
input        io_in_gPerm_pf,
input        io_in_gPerm_af,
input        io_in_gPerm_d,
input        io_in_gPerm_a,
input        io_in_gPerm_x,
input        io_in_gPerm_w,
input        io_in_gPerm_r,
input  [1:0] io_in_pbmt,
input  [1:0] io_in_gPbmt
);
wire       io_out_excp_isHyper;
wire       io_out_excp_gpf_ld;
wire       io_out_excp_gpf_st;
wire       io_out_excp_gpf_instr;
wire       io_out_excp_pf_ld;
wire       io_out_excp_pf_st;
wire       io_out_excp_pf_instr;
wire       io_out_excp_af_ld;
wire       io_out_excp_af_st;
wire       io_out_excp_af_instr;
wire       io_out_isForVSnonLeafPTE;
wire [1:0] io_out_pbmt;
TlbAccessCheck dut(.io_in_info_cmd(3'd0),.io_in_info_hlvx(1'b0),.io_in_info_ifetch(1'b0),.io_in_info_isHyper(1'b0),.*);
wire [1:0] stage=io_in_info_s2xlate;
wire en=io_in_info_translateEnable;
wire user_ok=io_in_info_mode==0 ? io_in_perm_u : io_in_info_mode!=1 || !io_in_perm_u || io_in_info_sum;
wire s1_ok=user_ok && io_in_perm_a && (io_in_perm_r || (io_in_info_s1Mxr && io_in_perm_x));
wire s2_ok=io_in_gPerm_a && (io_in_gPerm_r || (io_in_info_s2Mxr && io_in_gPerm_x));
wire leaf=io_in_perm_v && (io_in_perm_r || io_in_perm_w || io_in_perm_x);
wire [2:0] fault=!en ? 0 : ((stage!=2 && io_in_perm_af) || (stage>=2 && io_in_gPerm_af)) ? 4 :
  (stage!=2 && (io_in_perm_pf || (leaf && !s1_ok))) ? 2 : (stage>=2 && (io_in_gPerm_pf || !s2_ok)) ? 1 : 0;
wire [1:0] expected=!en ? 0 : stage<2 ? io_in_pbmt : stage==2 || io_in_gPbmt!=0 ? io_in_gPbmt : io_in_pbmt;

always @(posedge clock) begin
  // description('[FG-CORE/FC-PERM/CK-ACCESS-FAULT] Load fault priority AF then leaf PF then guest PF with read and accessed permission.')
  goal_fault: assert ({io_out_excp_af_ld,io_out_excp_pf_ld,io_out_excp_gpf_ld}==fault);
  // description('[FG-CORE/FC-TYPE/CK-PBMT] Nonzero S2 memory type takes priority for two-stage translation.')
  goal_pbmt: assert (io_out_pbmt==expected);
end
endmodule
