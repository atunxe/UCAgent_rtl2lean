module Control(input clock, reset, v0, v1, accept, flush, _wfiReq_delay_io_out,
 input _mem_arb_io_out_valid, auto_out_a_ready, input [47:0] _mem_arb_io_out_bits_addr,
 input [3:0] _mem_arb_io_out_bits_id, input [39:0] p0,p1,
 output r0,r1,auto_out_a_valid,output [47:0] auto_out_a_bits_address, output [3:0] auto_out_a_bits_source);
  Arbiter2_PtwReq arb1(.io_in_0_bits_vpn(p0[37:0]),.io_in_0_bits_s2xlate(p0[39:38]),.io_in_1_bits_vpn(p1[37:0]),.io_in_1_bits_s2xlate(p1[39:38]),.io_in_0_valid(v0),.io_in_1_valid(v1),.io_out_ready(accept),.io_in_0_ready(r0),.io_in_1_ready(r1));
  assign auto_out_a_valid = _mem_arb_io_out_valid & ~flush & ~_wfiReq_delay_io_out;
  assign auto_out_a_bits_source = _mem_arb_io_out_bits_id;
  assign auto_out_a_bits_address = {_mem_arb_io_out_bits_addr[47:6], 6'h0};
  reg stalled=0,withdrawn=0;
  reg [51:0] prev;
  wire [51:0] payload={auto_out_a_bits_source,auto_out_a_bits_address};
  always @(posedge clock) begin
    stalled<=!reset && auto_out_a_valid && !auto_out_a_ready;
    withdrawn<=!reset && stalled && !auto_out_a_valid && _wfiReq_delay_io_out;
    prev<=payload;
    // description('[FG-CORE/FC-BEHAVIOR/CK-REQ-PRIORITY] Port zero excludes port one.')
    goal_priority: assert(!(v0 && r1));
    // description('[FG-CORE/FC-BEHAVIOR/CK-REQ-PRIORITY] Both ports compete.')
    goal_both: cover(!reset && v0 && v1 && r0 && !r1);
    // description('[FG-CORE/FC-MEMORY/CK-MEM-ALIGN] Issued line starts on a 64 byte boundary.')
    goal_align: assert(!auto_out_a_valid || auto_out_a_bits_address[5:0]==0);
    // description('[FG-CORE/FC-MEMORY/CK-MEM-GATE] Neither cancellation window permits a valid A.')
    goal_gate: assert(!(auto_out_a_valid && (flush || _wfiReq_delay_io_out)));
    // description('[FG-CORE/FC-MEMORY/CK-MEM-GATE] Pending offer must persist with identical payload.')
    goal_hold: assert(reset || !stalled || (auto_out_a_valid && payload==prev));
    // description('[FG-CORE/FC-MEMORY/CK-MEM-GATE] WFI withdrawal followed by renewed offer matching gated bus.')
    goal_resume: cover(!reset && withdrawn && auto_out_a_valid && payload==prev);
  end
endmodule
