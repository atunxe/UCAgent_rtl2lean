module Check(input clock,reset,req,wr,alt,flush,hg,hv,input [5:0] way,input [1:0] mode,
output  io_r_resp_0_bits_hit,
output [35:0] io_r_resp_0_bits_ppn_0,
output [1:0] io_r_resp_0_bits_pbmt_0,
output [1:0] io_r_resp_0_bits_g_pbmt_0,
output  io_r_resp_0_bits_perm_0_pf,
output  io_r_resp_0_bits_perm_0_af,
output  io_r_resp_0_bits_perm_0_v,
output  io_r_resp_0_bits_perm_0_d,
output  io_r_resp_0_bits_perm_0_a,
output  io_r_resp_0_bits_perm_0_u,
output  io_r_resp_0_bits_perm_0_x,
output  io_r_resp_0_bits_perm_0_w,
output  io_r_resp_0_bits_perm_0_r,
output  io_r_resp_0_bits_g_perm_0_pf,
output  io_r_resp_0_bits_g_perm_0_af,
output  io_r_resp_0_bits_g_perm_0_d,
output  io_r_resp_0_bits_g_perm_0_a,
output  io_r_resp_0_bits_g_perm_0_x,
output  io_r_resp_0_bits_g_perm_0_w,
output  io_r_resp_0_bits_g_perm_0_r,
output [1:0] io_r_resp_0_bits_s2xlate_0,
output  io_access_0_touch_ways_valid,
output [5:0] io_access_0_touch_ways_bits);
TLBFA dut(
.clock(clock),
.reset(reset),
.io_sfence_valid(flush),
.io_sfence_bits_rs1(1),
.io_sfence_bits_rs2(1),
.io_sfence_bits_addr('0),
.io_sfence_bits_id('0),
.io_sfence_bits_hv(hv),
.io_sfence_bits_hg(hg),
.io_csr_satp_asid('0),
.io_csr_vsatp_asid('0),
.io_csr_hgatp_vmid('0),
.io_csr_mbmc_BME('0),
.io_csr_mbmc_CMODE('0),
.io_csr_priv_fenceVirt('0),
.io_r_req_0_valid(req),
.io_r_req_0_bits_vpn('0),
.io_r_req_0_bits_s2xlate(mode),
.io_r_resp_0_bits_hit(io_r_resp_0_bits_hit),
.io_r_resp_0_bits_ppn_0(io_r_resp_0_bits_ppn_0),
.io_r_resp_0_bits_pbmt_0(io_r_resp_0_bits_pbmt_0),
.io_r_resp_0_bits_g_pbmt_0(io_r_resp_0_bits_g_pbmt_0),
.io_r_resp_0_bits_perm_0_pf(io_r_resp_0_bits_perm_0_pf),
.io_r_resp_0_bits_perm_0_af(io_r_resp_0_bits_perm_0_af),
.io_r_resp_0_bits_perm_0_v(io_r_resp_0_bits_perm_0_v),
.io_r_resp_0_bits_perm_0_d(io_r_resp_0_bits_perm_0_d),
.io_r_resp_0_bits_perm_0_a(io_r_resp_0_bits_perm_0_a),
.io_r_resp_0_bits_perm_0_u(io_r_resp_0_bits_perm_0_u),
.io_r_resp_0_bits_perm_0_x(io_r_resp_0_bits_perm_0_x),
.io_r_resp_0_bits_perm_0_w(io_r_resp_0_bits_perm_0_w),
.io_r_resp_0_bits_perm_0_r(io_r_resp_0_bits_perm_0_r),
.io_r_resp_0_bits_g_perm_0_pf(io_r_resp_0_bits_g_perm_0_pf),
.io_r_resp_0_bits_g_perm_0_af(io_r_resp_0_bits_g_perm_0_af),
.io_r_resp_0_bits_g_perm_0_d(io_r_resp_0_bits_g_perm_0_d),
.io_r_resp_0_bits_g_perm_0_a(io_r_resp_0_bits_g_perm_0_a),
.io_r_resp_0_bits_g_perm_0_x(io_r_resp_0_bits_g_perm_0_x),
.io_r_resp_0_bits_g_perm_0_w(io_r_resp_0_bits_g_perm_0_w),
.io_r_resp_0_bits_g_perm_0_r(io_r_resp_0_bits_g_perm_0_r),
.io_r_resp_0_bits_s2xlate_0(io_r_resp_0_bits_s2xlate_0),
.io_w_valid(wr),
.io_w_bits_wayIdx(way),
.io_w_bits_data_s2xlate(mode),
.io_w_bits_data_s1_entry_tag('0),
.io_w_bits_data_s1_entry_asid('0),
.io_w_bits_data_s1_entry_vmid('0),
.io_w_bits_data_s1_entry_n('0),
.io_w_bits_data_s1_entry_pbmt(alt ? 2'd2 : 2'd1),
.io_w_bits_data_s1_entry_perm_d(alt),
.io_w_bits_data_s1_entry_perm_a('0),
.io_w_bits_data_s1_entry_perm_g('0),
.io_w_bits_data_s1_entry_perm_u('0),
.io_w_bits_data_s1_entry_perm_x('0),
.io_w_bits_data_s1_entry_perm_w('0),
.io_w_bits_data_s1_entry_perm_r(1),
.io_w_bits_data_s1_entry_level('0),
.io_w_bits_data_s1_entry_v(1),
.io_w_bits_data_s1_entry_ppn(alt ? 41'd2 : 41'd1),
.io_w_bits_data_s1_ppn_low_0(alt ? 3'd2 : 3'd1),
.io_w_bits_data_s1_ppn_low_1('0),
.io_w_bits_data_s1_ppn_low_2('0),
.io_w_bits_data_s1_ppn_low_3('0),
.io_w_bits_data_s1_ppn_low_4('0),
.io_w_bits_data_s1_ppn_low_5('0),
.io_w_bits_data_s1_ppn_low_6('0),
.io_w_bits_data_s1_ppn_low_7('0),
.io_w_bits_data_s1_valididx_0(1),
.io_w_bits_data_s1_valididx_1('0),
.io_w_bits_data_s1_valididx_2('0),
.io_w_bits_data_s1_valididx_3('0),
.io_w_bits_data_s1_valididx_4('0),
.io_w_bits_data_s1_valididx_5('0),
.io_w_bits_data_s1_valididx_6('0),
.io_w_bits_data_s1_valididx_7('0),
.io_w_bits_data_s1_pteidx_0(1),
.io_w_bits_data_s1_pteidx_1('0),
.io_w_bits_data_s1_pteidx_2('0),
.io_w_bits_data_s1_pteidx_3('0),
.io_w_bits_data_s1_pteidx_4('0),
.io_w_bits_data_s1_pteidx_5('0),
.io_w_bits_data_s1_pteidx_6('0),
.io_w_bits_data_s1_pteidx_7('0),
.io_w_bits_data_s1_pf('0),
.io_w_bits_data_s1_af('0),
.io_w_bits_data_s2_entry_tag('0),
.io_w_bits_data_s2_entry_vmid('0),
.io_w_bits_data_s2_entry_n('0),
.io_w_bits_data_s2_entry_pbmt(2'd3),
.io_w_bits_data_s2_entry_ppn(alt ? 38'd34 : 38'd17),
.io_w_bits_data_s2_entry_perm_d('0),
.io_w_bits_data_s2_entry_perm_a(alt),
.io_w_bits_data_s2_entry_perm_x(1),
.io_w_bits_data_s2_entry_perm_w('0),
.io_w_bits_data_s2_entry_perm_r('0),
.io_w_bits_data_s2_entry_level('0),
.io_w_bits_data_s2_gpf('0),
.io_w_bits_data_s2_gaf('0),
.io_access_0_touch_ways_valid(io_access_0_touch_ways_valid),
.io_access_0_touch_ways_bits(io_access_0_touch_ways_bits)
);
wire [58:0] resp = {io_r_resp_0_bits_hit, io_r_resp_0_bits_ppn_0, io_r_resp_0_bits_pbmt_0, io_r_resp_0_bits_g_pbmt_0, io_r_resp_0_bits_perm_0_pf, io_r_resp_0_bits_perm_0_af, io_r_resp_0_bits_perm_0_v, io_r_resp_0_bits_perm_0_d, io_r_resp_0_bits_perm_0_a, io_r_resp_0_bits_perm_0_u, io_r_resp_0_bits_perm_0_x, io_r_resp_0_bits_perm_0_w, io_r_resp_0_bits_perm_0_r, io_r_resp_0_bits_g_perm_0_pf, io_r_resp_0_bits_g_perm_0_af, io_r_resp_0_bits_g_perm_0_d, io_r_resp_0_bits_g_perm_0_a, io_r_resp_0_bits_g_perm_0_x, io_r_resp_0_bits_g_perm_0_w, io_r_resp_0_bits_g_perm_0_r, io_r_resp_0_bits_s2xlate_0};
wire touch = io_access_0_touch_ways_valid;
wire [5:0] idx = io_access_0_touch_ways_bits;
function automatic [58:0] value(input [1:0] m,input a);
  value = {1'b1, m[1] ? (a ? 36'd34 : 36'd17) : (a ? 36'd18 : 36'd9),
           a ? 2'd2 : 2'd1,2'd3,3'b001,a,5'b00001,3'b000,a,3'b100,m};
endfunction
// Track a reset-empty table, then one arbitrary line, optionally a second duplicate.
reg [1:0] count=3, space=0;
reg [5:0] slot=0, second=0;
reg data=0, data2=0, post=0, fenced=0, empty_reset=0;
reg [58:0] expected=0;
reg [5:0] route=0;
reg check_resp=0, check_touch=0, tw=0, mask=0, visible=0, gone=0;
reg multi=0, cross_mode=0, overrun=0, written=0;
wire one = count==1;
wire match_space = mode==space;
wire legal = wr && way<48;
wire same = legal && slot==way;
wire inv = flush && !(hg && hv) && ((hg || hv) == (space!=0));
wire [58:0] merged = value(space,data) | (count==2 ? value(space,data2) : 59'd0);
wire correct = resp==expected && (!check_touch || (touch==tw && (!tw || idx==route)));
always @(posedge clock) begin
  // description('[FG-RECOVERY/FC-RECOVERY/CK-RESET] Reset and empty release must suppress even a previously registered response.')
  goal_reset: assert (!(reset || empty_reset) || resp==0);
  if (!reset) begin
    // description('[FG-CORE/FC-BEHAVIOR/CK-EVENT-RESULT] Compare registered lookup against independent transaction data including misses.')
    goal_result: assert (!check_resp || resp==expected);
    // description('[FG-CORE/FC-BEHAVIOR/CK-REFILL-VISIBLE] Check overwrite exclusion, delayed visibility and touch priority.')
    goal_write: assert (!(mask || visible || overrun || check_touch) || correct);
    // description('[FG-RECOVERY/FC-RECOVERY/CK-RECOVERY] A matching global invalidation dominates even a simultaneous same-slot write.')
    goal_clear: assert (!gone || !io_r_resp_0_bits_hit);
    // description('[FG-CORE/FC-BEHAVIOR/CK-COVER-BOUNDARY] Read back line zero.')
    goal_zero: cover (visible && route==0 && correct);
    // description('[FG-CORE/FC-BEHAVIOR/CK-COVER-BOUNDARY] Read back line 47.')
    goal_last: cover (visible && route==47 && correct);
    // description('[FG-CORE/FC-BEHAVIOR/CK-COVER-BOUNDARY] Write 48 during a hit and confirm subsequent original data.')
    goal_out: cover (overrun && correct);
    // description('[FG-CORE/FC-BEHAVIOR/CK-COVER-BOUNDARY] Distinct payloads at duplicate tags merge including touch.')
    goal_merge: cover (multi && correct);
    // description('[FG-CORE/FC-BEHAVIOR/CK-COVER-BOUNDARY] Guest-stage query misses a resident S1 mapping.')
    goal_cross: cover (cross_mode && correct);
    // description('[FG-RECOVERY/FC-RECOVERY/CK-RECOVERY] Invalidation beats collision in a populated slot.')
    goal_collision: cover (gone && resp==0);
    // description('[FG-CORE/FC-BEHAVIOR/CK-REFILL-VISIBLE] A hit is masked by replacement.')
    goal_mask: cover (mask && correct);
  end
  empty_reset <= reset || (empty_reset && !legal);
  check_resp <= !reset && req && !flush && (count<2 || (count==2 && !wr));
  check_touch <= !reset && !flush && req && (legal && count<2 || !wr && count!=3);
  tw <= wr || (count!=0 && match_space);
  route <= wr ? way : slot | (count==2 ? second : 6'd0);
  expected <= count!=0 && match_space && !same ? merged : 0;
  mask <= !reset && one && match_space && req && same && !flush;
  visible <= !reset && one && match_space && req && !wr && !flush && written;
  multi <= !reset && count==2 && data!=data2 && match_space && req && !wr && !flush;
  cross_mode <= !reset && one && space==0 && mode==2 && req && !wr && !flush;
  post <= !reset && one && match_space && req && wr && way==48 && !flush;
  overrun <= post && resp==expected && !reset && req && !wr && !flush && match_space;
  written <= !reset && legal && !flush;
  fenced <= !reset && one && inv && (!wr || same);
  gone <= fenced && !reset && req && match_space && !wr && !flush;
  if(reset) count<=0;
  else if(flush) count<=one && inv && (!wr || same) ? 0 : 3;
  else if(legal) begin
    if(count==0 || (one && same)) begin
      count<=1; space<=mode; slot<=way; data<=alt;
    end else if(one && match_space) begin
      count<=2; second<=way; data2<=alt;
    end else count<=3;
  end
end
endmodule
